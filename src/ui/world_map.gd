class_name WorldMap
extends Control
## The [M] map. Each layer of the world is a row; areas are laid out by following their left/right
## links and the stairs between layers, and drawn as terrain silhouettes. Only the stretches you have
## walked are filled in; buying an area's map from a merchant charts all of it and marks its chests
## and fishing spots.

const PX := 2.0          ## map pixels per tile, horizontally
const PY := 2.0          ## map pixels per tile of ground height
const GAP := 6           ## tiles of space between neighbouring areas
const ROW_H := 64.0      ## vertical distance between layers
const FRAME := Rect2(14, 14, 452, 242)
const SCROLL_SPEED := 260.0
const LAYERS := {-2: "The Empyrean", -1: "The Skylands", 0: "The Surface", 1: "The Hollow", 2: "Cinderdeep", 3: "The Abyss", 4: "Places Apart"}
## Places reached by a door and not by walking off the edge of somewhere: they have a leaf of the
## map to themselves, below the rest.
const APART := ["calendar_ring", "road_of_fires", "princess_garden", "hall_of_months", "undercroft_hours"]
const APART_ROW := 4

const GROUND := {
	"meadow": [Color("addb70"), Color("7c634f")], "wood": [Color("8aa34e"), Color("463b36")],
	"moor": [Color("4c7063"), Color("3f3d54")], "autumn": [Color("f89646"), Color("463b36")],
	"snow": [Color("d6dfeb"), Color("2d648d")], "jungle": [Color("68d081"), Color("3e5a50")],
	"desert": [Color("e3c48e"), Color("f4a55e")], "cave": [Color("7893a3"), Color("1b3740")],
	"deep": [Color("6d63c6"), Color("3f3d54")], "sky": [Color("addb70"), Color("b5abc0")],
	"heaven": [Color("f5e7c3"), Color("ecd5c0")], "ash": [Color("7c634f"), Color("463b36")],
	"abyss": [Color("6d63c6"), Color("031a39")],
}
const WATER := Color("418dc1")
const STAIR := Color("d6dfeb")
const BOSS := Color("f06376")
const WAY := Color("b4dbdd")

var _layout := {}  # area id -> {"x": tile offset, "row": int, "w": int, "def": Dictionary, "heights": PackedInt32Array}
var _scroll := 0.0
var _scroll_y := 0.0
var _blink := 0.0
var _here := ""
var _here_tile := 0
var _ways: Array = []  # attuned waystones on the map: {"id", "area", "x", "title"}, left to right, top layer first
var _sel := -1         # which of them is picked as a fast travel destination


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_layout()
	_place_apart()


func _build_layout() -> void:
	var queue: Array[String] = [Game.START_AREA]
	_layout[Game.START_AREA] = _entry(Game.START_AREA, 0)
	while not queue.is_empty():
		var id: String = queue.pop_front()
		var here: Dictionary = _layout[id]
		for side: String in ["left", "right"]:
			var other: String = here.def.get(side, "")
			if other == "" or _layout.has(other):
				continue
			var w := _width(DB.area(other))
			var x: int = here.x + here.w + GAP if side == "right" else here.x - w - GAP
			_layout[other] = _entry(other, x)
			queue.append(other)
		# stairs and shafts place the next layer so the two ends line up vertically
		for t: Dictionary in here.def.get("things", []):
			if t.t != "door" or t.get("dir", "") not in ["up", "down"] or _layout.has(t.to):
				continue
			var other_x := 0
			for o: Dictionary in DB.area(t.to).get("things", []):
				if o.t == "door" and o.get("id", "") == t.spawn:
					other_x = int(o.x)
			_layout[t.to] = _entry(t.to, int(here.x) + int(t.x) - other_x)
			queue.append(t.to)


func _place_apart() -> void:
	var x := -120
	for id: String in APART:
		if not DB.has_area(id) or _layout.has(id):
			continue
		var e := _entry(id, x)
		e.row = APART_ROW
		_layout[id] = e
		x += int(e.w) + GAP * 4


func _width(def: Dictionary) -> int:
	var w := 0
	for seg: Array in def.terrain:
		w += int(seg[0])
	return w


func _entry(id: String, x: int) -> Dictionary:
	var def := DB.area(id)
	var heights := PackedInt32Array()
	for seg: Array in def.terrain:
		for i in int(seg[0]):
			heights.append(int(seg[1]))
	return {"x": x, "row": int(def.get("map_row", 0)), "w": heights.size(), "def": def, "heights": heights}


## Centres the map on the player. Called by the UI when the map opens.
func open() -> void:
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if p != null and p.area != null:
		_here = p.area.id
		_here_tile = int(p.global_position.x / GameArea.T)
		if not _layout.has(_here) and World.SPECS.get(_here, {}).has("back"):
			# inside a boss arena: show the door it was entered by
			var back: Array = World.SPECS[_here].back
			_here = back[0]
			for t: Dictionary in DB.area(_here).get("things", []):
				if t.t == "door" and t.get("id", "") == back[1]:
					_here_tile = int(t.x)
		if _layout.has(_here):
			_scroll = (float(_layout[_here].x) + _here_tile) * PX
			_scroll_y = float(_layout[_here].row) * ROW_H
	_ways = []
	_sel = -1
	var all := DB.ways()
	for id: String in all:
		if Game.way_unlocked(id) and _layout.has(all[id].area):
			_ways.append({"id": id, "area": all[id].area, "x": all[id].x, "title": all[id].title})
	_ways.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var la: Dictionary = _layout[a.area]
		var lb: Dictionary = _layout[b.area]
		return la.row < lb.row if la.row != lb.row else la.x + a.x < lb.x + b.x)
	queue_redraw()


## Picks the next attuned waystone (skipping `avoid`, usually the one you are standing at) and
## centres the map on it.
func cycle(step := 1, avoid := "") -> void:
	if _ways.is_empty():
		return
	for i in _ways.size():
		_sel = posmod(_sel + step, _ways.size())
		if _ways[_sel].id != avoid:
			break
	var a: Dictionary = _layout[_ways[_sel].area]
	_scroll = (float(a.x) + float(_ways[_sel].x)) * PX
	_scroll_y = float(a.row) * ROW_H


func selected_way() -> Dictionary:
	return _ways[_sel] if _sel >= 0 and _sel < _ways.size() else {}


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_blink += delta
	_scroll += Input.get_axis(&"ui_left", &"ui_right") * SCROLL_SPEED * delta
	_scroll_y += Input.get_axis(&"ui_up", &"ui_down") * SCROLL_SPEED * 0.5 * delta
	var lo := INF
	var hi := -INF
	var top := INF
	var bottom := -INF
	for id: String in _layout:
		if Game.discovered(id):
			lo = minf(lo, _layout[id].x * PX)
			hi = maxf(hi, (_layout[id].x + _layout[id].w) * PX)
			top = minf(top, _layout[id].row * ROW_H)
			bottom = maxf(bottom, _layout[id].row * ROW_H)
	if lo <= hi:
		_scroll = clampf(_scroll, lo, hi)
		_scroll_y = clampf(_scroll_y, top, bottom)
	queue_redraw()


func _sx(tile: float) -> float:
	return roundf(FRAME.get_center().x + tile * PX - _scroll)


func _base(row: int) -> float:
	return roundf(FRAME.position.y + 140.0 + float(row) * ROW_H - _scroll_y)


func _row_visible(base: float) -> bool:
	return base > FRAME.position.y + 60.0 and base < FRAME.end.y - 26.0


func _draw() -> void:
	var font := UiTheme.font()
	draw_style_box(UiTheme.panel(), FRAME)
	draw_rect(FRAME.grow(-4.0), Color("031a39"))   # a chart is not something to see through
	var x_min := FRAME.position.x + 5.0
	var x_max := FRAME.end.x - 5.0 - PX
	for id: String in _layout:
		if not Game.discovered(id):
			continue
		var a: Dictionary = _layout[id]
		var def: Dictionary = a.def
		var base := _base(a.row)
		if not _row_visible(base):
			continue
		var cols: Array = GROUND.get(def.region, GROUND["meadow"])
		var full := Game.map_full(id)
		for tx in int(a.w):
			var x := _sx(a.x + tx)
			if x < x_min or x > x_max:
				continue
			@warning_ignore("integer_division")
			if Game.chunk_seen(id, tx / Game.MAP_CHUNK):
				var hgt: float = a.heights[tx] * PY
				draw_rect(Rect2(x, base - hgt, PX, hgt + 10.0), cols[1])
				draw_rect(Rect2(x, base - hgt, PX, 2.0), cols[0])
				var wl := _water_level(def, tx)
				if wl > a.heights[tx]:
					draw_rect(Rect2(x, base - wl * PY, PX, (wl - a.heights[tx]) * PY), WATER)
			elif tx % 2 == 0:
				draw_rect(Rect2(x, base - 6.0, PX, 12.0), Color(1, 1, 1, 0.07))  # uncharted
		_draw_points(id, a, base, full, x_min, x_max)
		# exits that lead somewhere you have not been yet
		for side: String in ["left", "right"]:
			var other: String = def.get(side, "")
			@warning_ignore("integer_division")
			var edge_chunk: int = 0 if side == "left" else (a.w - 1) / Game.MAP_CHUNK
			if other != "" and not Game.discovered(other) and Game.chunk_seen(id, edge_chunk):
				var qx := _sx(a.x - 3 if side == "left" else a.x + a.w + 2)
				if qx > x_min and qx < x_max - 6.0:
					_text(font, Vector2(qx - 2.0, base - 4.0), "?", UiTheme.DIM)
		var title: String = def.title
		var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE).x
		var title_x := _sx(a.x + a.w * 0.5) - tw * 0.5
		if title_x > x_min + 8.0 and title_x + tw < x_max:
			_text(font, Vector2(title_x, base - 34.0), title, UiTheme.CREAM if id == _here else UiTheme.DIM)
			if full:
				draw_rect(Rect2(title_x - 7.0, base - 41.0, 4, 5), UiTheme.GOLD)  # bought map
	# attuned waystones; the chosen destination is boxed
	for i in _ways.size():
		var wa: Dictionary = _layout[_ways[i].area]
		var wx := _sx(wa.x + int(_ways[i].x))
		var wbase := _base(wa.row)
		if wx < x_min + 4.0 or wx > x_max - 4.0 or not _row_visible(wbase):
			continue
		var wy: float = wbase - wa.heights[clampi(int(_ways[i].x), 0, wa.w - 1)] * PY - 12.0
		draw_colored_polygon(PackedVector2Array([Vector2(wx, wy - 5.0), Vector2(wx + 4.0, wy), Vector2(wx, wy + 5.0), Vector2(wx - 4.0, wy)]), UiTheme.INK)
		draw_colored_polygon(PackedVector2Array([Vector2(wx, wy - 3.0), Vector2(wx + 2.5, wy), Vector2(wx, wy + 3.0), Vector2(wx - 2.5, wy)]), WAY)
		if i == _sel:
			draw_rect(Rect2(wx - 7.0, wy - 8.0, 14, 16), Color.WHITE, false, 1.0)
	# you are here
	if _layout.has(_here):
		var here: Dictionary = _layout[_here]
		var hx := _sx(here.x + _here_tile)
		var hy: float = _base(here.row) - here.heights[clampi(_here_tile, 0, here.w - 1)] * PY
		if hx > x_min and hx < x_max and _row_visible(_base(here.row)) and fmod(_blink, 0.8) < 0.55:
			draw_rect(Rect2(hx - 2.0, hy - 9.0, 5, 8), UiTheme.INK)
			draw_rect(Rect2(hx - 1.0, hy - 8.0, 3, 6), Color("c1523c"))
			draw_rect(Rect2(hx - 1.0, hy - 8.0, 3, 2), Color.WHITE)
	# header and legend, drawn last over anything that scrolled under them
	var band := Color("031a39")
	draw_rect(Rect2(FRAME.position + Vector2(4, 4), Vector2(FRAME.size.x - 8.0, 19.0)), band)
	draw_rect(Rect2(FRAME.position.x + 4.0, FRAME.end.y - 23.0, FRAME.size.x - 8.0, 19.0), band)
	UiTheme.rule(self, Rect2(FRAME.position.x + 8.0, FRAME.position.y + 22.0, FRAME.size.x - 16.0, 2), false)
	UiTheme.rule(self, Rect2(FRAME.position.x + 8.0, FRAME.end.y - 25.0, FRAME.size.x - 16.0, 2), false)
	@warning_ignore("narrowing_conversion")
	var layer: String = LAYERS.get(roundi(_scroll_y / ROW_H), "")
	UiTheme.dtext(self, "head", Vector2(FRAME.position.x + 12, FRAME.position.y + 16), "Map", UiTheme.GOLD)
	_text(font, Vector2(FRAME.position.x + 14 + UiTheme.dwidth("head", "Map") + 8.0, FRAME.position.y + 16), layer, UiTheme.CREAM)
	var leg_y := FRAME.end.y - 10.0
	var leg_x := FRAME.position.x + 12.0
	for item: Array in [[Color("f89646"), "camp"], [UiTheme.GOLD, "chest"], [STAIR, "stair"], [BOSS, "boss"], [WAY, "waystone"]]:
		draw_rect(Rect2(leg_x, leg_y - 6.0, 4, 5), item[0])
		_text(font, Vector2(leg_x + 7.0, leg_y), item[1], UiTheme.DIM)
		leg_x += 14.0 + font.get_string_size(item[1], HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE).x
	var hint := "Tab waystone   M close"
	var hw := UiTheme.hints(self, Vector2.ZERO, hint, UiTheme.DIM, true).x
	UiTheme.hints(self, Vector2(FRAME.end.x - hw - 12.0, leg_y - 10.0), hint)
	var note := "Attune a waystone to travel to it" if _ways.is_empty() else "Tab picks a waystone to travel to"
	var note_color := UiTheme.DIM
	if not selected_way().is_empty():
		note = "[E] travel to %s" % selected_way().title
		note_color = WAY
	var nw := font.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE).x
	_text(font, Vector2(FRAME.end.x - nw - 12.0, FRAME.position.y + 16.0), note, note_color)


func _draw_points(id: String, a: Dictionary, base: float, full: bool, x_min: float, x_max: float) -> void:
	var things: Array = a.def.get("things", [])
	for i in things.size():
		var t: Dictionary = things[i]
		var kind: String = t.t
		if kind not in ["campfire", "door"] and not (full and kind in ["chest", "fish", "gate"]):
			continue
		if kind == "chest" and (Game.once("chest:%s:%d" % [id, i]) or (t.get("hidden", false) and not Gear.relic("relic_palm"))):
			continue
		var tx := _thing_tile(a.def, t)
		@warning_ignore("integer_division")
		if not Game.chunk_seen(id, tx / Game.MAP_CHUNK):
			continue
		var x := _sx(a.x + tx)
		if x < x_min or x > x_max - 4.0:
			continue
		var y: float = base - a.heights[clampi(tx, 0, a.w - 1)] * PY - 7.0
		var color := Color("f89646")
		match kind:
			"chest":
				color = UiTheme.GOLD
			"fish":
				color = WATER
			"gate":
				color = Color("b1b3b4")
			"door":
				color = BOSS if t.get("dir", "") == "boss" else STAIR
		draw_rect(Rect2(x - 2.0, y - 1.0, 6, 7), UiTheme.INK)
		draw_rect(Rect2(x - 1.0, y, 4, 5), color)
		if kind == "door" and t.get("dir", "") in ["up", "down"]:
			var dy := -8.0 if t.dir == "up" else 14.0
			draw_rect(Rect2(x, y + dy, 2, 6), STAIR)  # which way the stair goes
		if kind == "campfire" and Game.data.camp.get("id", "") == t.get("id", "-"):
			draw_rect(Rect2(x - 3.0, y - 2.0, 8, 9), Color.WHITE, false, 1.0)  # where you last rested


func _thing_tile(def: Dictionary, t: Dictionary) -> int:
	if t.has("plat"):
		return int(def.platforms[int(t.plat)][0]) + int(t.get("dx", 0))
	return int(t.x)


func _water_level(def: Dictionary, tx: int) -> int:
	for wt: Array in def.get("water", []):
		if tx >= int(wt[0]) and tx <= int(wt[1]):
			return int(wt[2])
	return 0


func _text(font: Font, at: Vector2, text: String, color: Color) -> void:
	draw_string(font, at + Vector2.ONE, text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE, UiTheme.INK)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE, color)
