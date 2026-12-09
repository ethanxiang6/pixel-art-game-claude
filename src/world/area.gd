class_name GameArea
extends Node2D
## Builds a playable area from a data definition (res://data/areas/<id>.gd): terrain tiles, water,
## platforms, enemies, props, NPCs and scattered decoration. Also owns the area's edge exits and
## the short-lived state (dead enemies, dropped loot) described in game.gd.

const T := Tiles.SIZE
const ENEMY_SCENE := preload("res://src/enemies/enemy.tscn")
const EDGE := 6.0
const VIEW_H := 540
## Extra rows of earth drawn under every area so the ground sits in the lower third of the frame.
const PAD := 5

var id := ""
var def := {}
var region := "meadow"
var w := 0
var h := 17
var heights := PackedInt32Array()
var _waiting: Array[int] = []  ## indices of things whose "when" has not come true yet
var spawns := {}
var rt := {}
var player: Player

var _solid := {}
var _plat := {}
var _wet := {}
var _plat_rows: Array[Vector2i] = []  # (x, row) of each platform's first tile
var _leaving := false
var _markers: Array[Node] = []
var _elites := {}  # quest tag -> Enemy
var _tick := 0
var _back: Node2D
var _front: Node2D
var _ents: Node2D
var _ground: TileMapLayer
var _water: TileMapLayer


func build(area_id: String) -> void:
	id = area_id
	name = area_id
	def = DB.area(id)
	region = def.region
	h = int(def.get("height", 17))
	for seg: Array in def.terrain:
		for i in int(seg[0]):
			heights.append(int(seg[1]))
	w = heights.size()
	rt = Game.area_rt(id)
	if rt.left_at >= 0.0 and Game.now() - float(rt.left_at) > Game.RESPAWN_TIME:
		rt.dead.clear()

	var backdrop := ParallaxBackdrop.new()
	backdrop.setup(region, bottom())
	add_child(backdrop)
	_back = _layer(-10)
	_ground = _tilemap(0)
	_add_depth_shade()
	_ents = _layer(1)
	_water = _tilemap(10)
	_water.modulate.a = 0.85
	_front = _layer(12)
	_build_terrain()
	_build_things()
	_scatter()
	_scatter_resources()
	for npc_id: String in DB.NPCS:
		for s: Dictionary in DB.NPCS[npc_id].schedule:
			if s.area == id:
				var n := Npc.new()
				n.npc_id = npc_id
				n.area = self
				_ents.add_child(n)
				break
	var now := Game.now()
	for d: Dictionary in rt.drops:
		if now - float(d.t) < Game.RESPAWN_TIME:
			Pickup.spawn(self, _ents, Vector2(d.x, d.y), d.item, int(d.n), float(d.t), false)
	rt.drops = []
	Events.quest_changed.connect(_on_quest_changed)
	Events.flag_changed.connect(_recheck_things)
	_refresh_quest_things()
	spawns["left"] = Vector2(22, surface(1))
	spawns["right"] = Vector2(w * T - 22, surface(w - 2))
	if not spawns.has("start"):
		spawns["start"] = spawns["left"]


func bind_player(p: Player, tag: String) -> void:
	player = p
	p.area = self
	p.global_position = spawns.get(tag, spawns["start"])
	p.safe_pos = p.global_position
	p.velocity = Vector2.ZERO
	p.cam.limit_left = 0
	p.cam.limit_top = mini(0, int(bottom()) - VIEW_H)
	p.cam.limit_right = w * T
	p.cam.limit_bottom = int(bottom())
	p.cam.reset_smoothing()


## Remembers what should survive a short absence. Called by main.gd before the area is freed.
func leave() -> void:
	rt.left_at = Game.now()
	rt.drops = []
	for n in _ents.get_children():
		var p := n as Pickup
		if p != null and not p.taken:
			rt.drops.append({"x": p.position.x, "y": p.position.y, "item": p.item, "n": p.amount, "t": p.born})


# ------------------------------------------------------------------ queries

## Pixel y of the lowest visible row; the camera never looks below it.
func bottom() -> float:
	# Boss arenas show less earth so there is room above the ground for something enormous.
	return float((h + (0 if def.get("arena", false) else PAD)) * T)


## Pixel y of the ground surface in tile column x.
func surface(x: int) -> float:
	return float((h - heights[clampi(x, 0, w - 1)]) * T)


func cell_of(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / T), floori(pos.y / T))


func solid_at(pos: Vector2) -> bool:
	var c := cell_of(pos)
	return _solid.has(c) or _plat.has(c)


func platform_at(pos: Vector2) -> bool:
	return _plat.has(cell_of(pos))


## True when a body whose bottom centre is at `feet` overlaps a one-way platform, meaning it is
## beside or passing through one rather than standing on it. Bodies switch their platform collision
## off while this is true, so platform edges never act as walls.
func inside_platform(feet: Vector2, half_w: float, height: float) -> bool:
	var x0 := floori((feet.x - half_w) / T)
	var x1 := floori((feet.x + half_w) / T)
	for r in range(floori((feet.y - height) / T), floori((feet.y - 0.5) / T) + 1):
		var top := float(r * T)
		if top >= feet.y - 0.5 or top + 4.0 <= feet.y - height:
			continue
		for x in range(x0, x1 + 1):
			if _plat.has(Vector2i(x, r)):
				return true
	return false


func mark_dead(key: String) -> void:
	if key != "":
		rt.dead[key] = true


func drop(pos: Vector2, item: String, n: int) -> void:
	Pickup.spawn(self, _ents, pos, item, n, Game.now(), true)


func entities() -> Node2D:
	return _ents


## Where a thing from the definition stands: on a platform ("plat" + "dx") or on the ground at "x".
func thing_pos(t: Dictionary) -> Vector2:
	if t.has("plat"):
		var p := _plat_rows[int(t.plat)]
		return Vector2((p.x + int(t.get("dx", 0))) * T + T * 0.5, p.y * T)
	var x := int(t.x)
	return Vector2(x * T + T * 0.5, surface(x) - float(t.get("up", 0)) * T + float(t.get("sink", 0)))


# ------------------------------------------------------------------ construction

func _layer(z: int) -> Node2D:
	var n := Node2D.new()
	n.z_index = z
	add_child(n)
	return n


func _tilemap(z: int) -> TileMapLayer:
	var t := TileMapLayer.new()
	t.tile_set = Tiles.tileset(region)
	t.z_index = z
	add_child(t)
	return t


## Darkens the earth in stepped bands toward the bottom of the frame, so the eye stays on the surface.
func _add_depth_shade() -> void:
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.offsets = PackedFloat32Array([0.0, 0.16, 0.33, 0.5, 0.66, 0.83])
	var colors := PackedColorArray()
	for i in 6:
		colors.append(Color(0.03, 0.03, 0.07, 0.14 * i))
	g.colors = colors
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 4
	tex.height = 96
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = Vector2(0, bottom() - 112.0)
	s.scale = Vector2(w * T / 4.0, 112.0 / 96.0)
	add_child(s)


func _is_solid(x: int, r: int) -> bool:
	return x < 0 or x >= w or h - r <= heights[x]


func _in_ranges(x: int, key: String) -> bool:
	for r: Array in def.get(key, []):
		if x >= int(r[0]) and x <= int(r[1]):
			return true
	return false


func _build_terrain() -> void:
	for x in w:
		var top_row := h - heights[x]
		for r in range(top_row, h + PAD):
			var l_air := not _is_solid(x - 1, r)
			var r_air := not _is_solid(x + 1, r)
			var tile := Tiles.FILL_B if (x * 7 + r * 13) % 5 == 0 else Tiles.FILL_A
			if r == top_row:
				if _in_ranges(x, "cobble"):
					tile = Tiles.COBBLE
				elif l_air and r_air:
					tile = Tiles.TOP_LR
				elif l_air:
					tile = Tiles.TOP_L
				elif r_air:
					tile = Tiles.TOP_R
				else:
					tile = Tiles.TOP
			elif l_air:
				tile = Tiles.WALL_L
			elif r_air:
				tile = Tiles.WALL_R
			_ground.set_cell(Vector2i(x, r), 0, Vector2i(tile, 0))
			_solid[Vector2i(x, r)] = true
	for p: Array in def.get("platforms", []):
		var x0 := int(p[0])
		var row := h - (heights[x0] + int(p[1]))
		var n := int(p[2])
		_plat_rows.append(Vector2i(x0, row))
		for i in n:
			var tile := Tiles.PLAT_L if i == 0 else (Tiles.PLAT_R if i == n - 1 else Tiles.PLAT)
			_ground.set_cell(Vector2i(x0 + i, row), 0, Vector2i(tile, 0))
			_plat[Vector2i(x0 + i, row)] = true
	for wt: Array in def.get("water", []):
		var level := int(wt[2])
		for x in range(int(wt[0]), int(wt[1]) + 1):
			for hb in range(heights[x] + 1, level + 1):
				var tile := Tiles.WATER_TOP if hb == level else Tiles.WATER
				_water.set_cell(Vector2i(x, h - hb), 0, Vector2i(tile, 0))
				_wet[x] = true


func _build_things() -> void:
	for i in (def.get("things", []) as Array).size():
		_build_thing(i)


## Things with a "when" are not there until the story has put them there, and then they are: a
## fire that has been lit, a candle at a chair, a thirteenth stone.
func _recheck_things(_what: Variant = null) -> void:
	for i: int in _waiting.duplicate():
		if Dialogue.check(def.things[i].when):
			_waiting.erase(i)
			_build_thing(i)


func _build_thing(i: int) -> void:
	var t: Dictionary = def.things[i]
	if t.has("when") and not Dialogue.check(t.when):
		if not _waiting.has(i):
			_waiting.append(i)
		return
	var pos := thing_pos(t)
	var key := "%s%d" % [t.t, i]
	match t.t:
		"start":
			spawns["start"] = pos
		"campfire":
			var c := Campfire.new()
			c.camp_id = t.id
			c.position = pos
			_ents.add_child(c)
			spawns["camp:" + str(t.id)] = pos + Vector2(-24, 0)
		"enemy":
			if not rt.dead.has(key):
				var e: Enemy = ENEMY_SCENE.instantiate()
				e.kind = t.k
				e.key = key
				e.area = self
				e.position = pos + Vector2(0, -1)
				_ents.add_child(e)
		"chest":
			var c := Chest.new()
			c.key = "chest:%s:%d" % [id, i]
			c.loot = t.get("loot", {})
			c.secret = t.get("hidden", false)
			c.position = pos
			_ents.add_child(c)
		"fold":
			# a sheepfold and its flock: {"x": tile, "sheep": [tiles they stray to], "min": tile, "max": tile}
			var fold := SheepFold.new()
			fold.area = self
			fold.position = pos
			fold.strays = t.get("sheep", [])
			fold.x0 = pos.x - 52.0
			fold.x1 = pos.x + 52.0
			fold.range_x0 = float(t.get("min", 2)) * T
			fold.range_x1 = float(t.get("max", w - 2)) * T
			_ents.add_child(fold)
		"harvest":
			var hv := Harvestable.new()
			hv.kind = t.k
			hv.key = key
			hv.area = self
			hv.position = pos
			_ents.add_child(hv)
		"fish":
			var f := FishingSpot.new()
			f.region = region
			f.cast = Vector2(28.0 * float(t.get("dir", -1)), float(t.get("drop", 0)) + 3.0)
			f.position = pos
			_ents.add_child(f)
		"gate":
			var g := Gate.new()
			g.flag = t.flag
			g.position = pos
			_ents.add_child(g)
		"door":
			_add_door(t, pos)
		"waystone":
			var ws := Waystone.new()
			ws.way_id = t.id
			ws.position = pos
			_ents.add_child(ws)
			spawns["way:" + str(t.id)] = pos + Vector2(22, 0)
		"boss":
			if not Game.flag("boss_" + str(t.k)):
				var b := Boss.new()
				b.kind = t.k
				b.area = self
				b.position = pos
				_ents.add_child(b)
		"calstone":
			var stone := CalendarStone.new()
			stone.boss = t.k
			stone.position = pos
			_ents.add_child(stone)
		"graves":
			# the Road of Fires: a small stone, and often a cold fire-pit, every pace or two for as far as it runs
			var grng := RandomNumberGenerator.new()
			grng.seed = hash(id)
			var gx := int(t.x0)
			while gx < int(t.x1):
				var at := thing_pos({"x": gx})
				_sprite(Art.prop("tally_stone%d" % grng.randi_range(0, 2)), at + Vector2(grng.randi_range(-4, 4), 0), _back)
				if grng.randf() < 0.5:
					_sprite(Art.prop("cold_fire"), at + Vector2(12, 0), _back)
				gx += grng.randi_range(1, 2)
		"read":
			# something the story has left lying about: a stone, a toy, a stopped clock
			if t.has("prop"):
				var rtex := Art.prop(t.prop, region, id)
				var rs := _sprite(rtex, pos, _back if t.get("back", false) else _ents)
				if t.get("light", false):
					var rl := Art.light()
					rl.position = Vector2(0, -rtex.get_height() * 0.5)
					rs.add_child(rl)
			var spot := Node2D.new()
			spot.position = pos
			_ents.add_child(spot)
			var rit := Interactable.make(spot, t.get("label", "Read"), Vector2(30, 44))
			rit.prompt_offset = Vector2(0, -float(t.get("tip", 52)))
			var rid: String = t.id
			rit.interacted.connect(func(_p: Player) -> void: Story.read(rid))
		"sign":
			var s := _sprite(Art.prop("sign"), pos, _ents)
			var it := Interactable.make(s, "Read", Vector2(26, 30))
			var text: String = t.text
			it.interacted.connect(func(_p: Player) -> void: Dialogue.say(text))
		"prop":
			var tex := Art.prop(t.name, region, id)
			var s := _sprite(tex, pos, _back if t.get("back", false) else _ents)
			if t.get("light", false):
				var l := Art.light()
				l.position = Vector2(0, -tex.get_height() + (6 if tex.get_height() < 50 else 18))
				s.add_child(l)


func _on_quest_changed(_id: String) -> void:
	_refresh_quest_things.call_deferred()
	_recheck_things.call_deferred()


## Plants a pennant wherever an active quest wants the knight to stand in this area, and brings out
## the named beast a quest has sent him to hunt.
func _refresh_quest_things() -> void:
	for m in _markers:
		if is_instance_valid(m):
			m.queue_free()
	_markers.clear()
	if not Game.playing:
		return
	for qid: String in Quests.active_ids():
		var st := Quests.current(qid)
		if st.get("area", "") != id:
			continue
		var at := Vector2(int(st.x) * T + 8, surface(int(st.x)))
		if st.type == "visit":
			var flag := SheetSprite.new()
			flag.sheet = "marker"
			flag.position = at
			flag.z_index = 2
			var glow := Art.light(Color(1.0, 0.85, 0.4), 0.7, 0.6, 0.6)
			glow.position = Vector2(0, -24)
			flag.add_child(glow)
			_ents.add_child(flag)
			_markers.append(flag)
		elif st.type == "hunt" and not is_instance_valid(_elites.get(st.tag)):
			var e: Enemy = ENEMY_SCENE.instantiate()
			e.kind = st.kind
			e.tag = st.tag
			e.elite_name = st.name
			e.area = self
			e.position = at + Vector2(0, -1)
			_ents.add_child(e)
			_elites[st.tag] = e


## A stair, shaft or sealed gate leading to another area. Sealed doors need a quest flag.
func _add_door(t: Dictionary, pos: Vector2) -> void:
	var s := _sprite(Art.prop("archway", region), pos, _back)
	var boss: bool = t.dir == "boss"
	if boss:
		s.modulate = Color(1.0, 0.72, 0.68)
	spawns["door:" + str(t.id)] = pos
	var it := Interactable.make(s, t.label, Vector2(48, 60))
	it.prompt_offset = Vector2(0, -100)
	var flag: String = t.get("flag", "")
	var to: String = t.to
	var tag := "door:" + str(t.spawn)
	var barred: String = t.get("barred", "")
	it.interacted.connect(func(_p: Player) -> void:
		if flag != "" and not Game.flag(flag):
			if barred != "":
				Dialogue.say(barred)
			else:
				Dialogue.say("Sealed. Someone in the nearest town will know what it takes to open." if boss else "The way is barred. Someone nearby must hold the key to it.")
		else:
			Events.area_exit_requested.emit(to, tag))


## Sticks under trees and gravel by the water: the makings of arrows. They regrow like any plant.
func _scatter_resources() -> void:
	if def.get("safe", false) or def.get("arena", false):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id + "res")
	for x in range(8, w - 6):
		var wet := _wet.has(x - 1) or _wet.has(x + 1) or _wet.has(x)
		var roll := rng.randf()
		var kind := ""
		if wet and roll < 0.3:
			kind = "gravel"
		elif roll < 0.035:
			kind = "stick"
		elif roll < 0.05:
			kind = "gravel"
		if kind == "":
			continue
		var hv := Harvestable.new()
		hv.kind = kind
		hv.key = "auto%d" % x
		hv.area = self
		hv.position = Vector2(x * T + 8, surface(x))
		_ents.add_child(hv)


func _sprite(tex: Texture2D, pos: Vector2, parent: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	if tex != null:
		s.offset = Vector2(-floorf(tex.get_width() * 0.5), -tex.get_height())
	s.position = pos
	parent.add_child(s)
	return s


## Seeded decoration so an area looks the same on every visit.
func _scatter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var tree_p: float = DB.REGIONS[region].trees
	if def.get("arena", false):
		tree_p = 0.0
	elif def.get("safe", false):
		tree_p *= 0.4
	var last_tree := -10
	for x in range(1, w - 1):
		var pos := Vector2(x * T + rng.randi_range(2, 13), surface(x))
		var roll := rng.randf()
		if _wet.has(x):
			if heights[x] + 1 >= _wet_level(x) and roll < 0.5:
				_sprite(Art.prop("tuft2", region), pos, _front)
			continue
		if _in_ranges(x, "cobble"):
			continue
		if roll < tree_p and x - last_tree > 3 and heights[x] == heights[x - 1] and heights[x] == heights[x + 1]:
			last_tree = x
			_sprite(Art.prop("tree%d" % rng.randi_range(0, 2), region), pos, _back)
		elif roll < tree_p + 0.06:
			_sprite(Art.prop("bush%d" % rng.randi_range(0, 1), region), pos, _back)
		elif roll < tree_p + 0.09:
			_sprite(Art.prop("rock%d" % rng.randi_range(0, 1), region), pos, _back)
		if rng.randf() < 0.5:
			var near_water := _wet.has(x - 1) or _wet.has(x + 1)
			var tuft := 2 if near_water else rng.randi_range(0, 1)
			_sprite(Art.prop("tuft%d" % tuft, region), pos + Vector2(rng.randi_range(-4, 4), 0), _front if rng.randf() < 0.4 else _back)
		if rng.randf() < 0.16:
			_sprite(Art.prop("flower%d" % rng.randi_range(0, 3), region), pos + Vector2(rng.randi_range(-6, 6), 0), _back)


func _wet_level(x: int) -> int:
	for wt: Array in def.get("water", []):
		if x >= int(wt[0]) and x <= int(wt[1]):
			return int(wt[2])
	return 0


# ------------------------------------------------------------------ edges

func _physics_process(_delta: float) -> void:
	if player == null or _leaving:
		return
	_tick += 1
	if _tick % 12 == 0:
		Game.explore(id, int(player.global_position.x / T), w)
	var x := player.global_position.x
	var right_edge := w * T - EDGE
	if x < EDGE:
		_edge("left", "right", EDGE)
	elif x > right_edge:
		_edge("right", "left", right_edge)


func _edge(side: String, arrive: String, clamp_x: float) -> void:
	if def.has(side) and not player.health.is_dead():
		_leaving = true
		Events.area_exit_requested.emit(def[side], arrive)
	else:
		player.global_position.x = clamp_x
		player.velocity.x = 0.0
