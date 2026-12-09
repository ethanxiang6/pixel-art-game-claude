class_name AreaGen
## Turns a compact World.SPECS entry into a full area definition (the same shape as the hand-written
## files in res://data/areas). Generation is seeded by the area id, so an area is identical every visit.

const ARENA_WIDTH := 72


static func make(id: String, s: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var arena: String = s.get("arena", "")
	var hub: bool = s.get("hub", false)
	var w: int = ARENA_WIDTH if arena != "" else int(s.get("w", 140))
	var tier := int(s.get("tier", 1))
	var def := {"title": s.title, "region": s.region, "height": 17, "tier": tier, "map_row": int(s.get("row", 0)),
		"terrain": [], "platforms": [], "water": [], "things": [], "arena": arena != ""}
	for side: String in ["left", "right"]:
		if s.has(side):
			def[side] = s[side]

	# ---- terrain: flat for hubs and arenas, rolling steps elsewhere
	var heights := PackedInt32Array()
	var h := 5
	var x := 0
	while x < w:
		var seg := w if (hub or arena != "" or s.get("flat", false)) else mini(rng.randi_range(5, 13), w - x)
		if x == 0 and seg < 12:
			seg = mini(12, w)
		def.terrain.append([seg, h])
		for i in seg:
			heights.append(h)
		x += seg
		h = clampi(h + rng.randi_range(-1, 1) * (2 if rng.randf() < 0.18 else 1), 2, 8)
	if hub:
		def.cobble = [[8, w - 9]]
		def.safe = true

	if s.get("safe", false):
		def.safe = true
	var things: Array = def.things
	things.append({"t": "start", "x": 5})
	var reserved: Array[int] = [5]
	for t: Dictionary in s.get("things", []):   # what the story has put here by hand
		things.append(t.duplicate())
		if t.has("x"):
			reserved.append(int(t.x))

	# ---- doors between layers and into boss arenas
	for d: Array in s.get("doors", []):
		things.append({"t": "door", "x": int(d[0]), "to": d[1], "id": d[2], "spawn": d[3], "label": d[4], "flag": d[5], "dir": d[6],
			"barred": d[7] if d.size() > 7 else ""})   # what it says while its flag is not set, if not the usual
		reserved.append(int(d[0]))
		if d[6] == "boss":
			things.append({"t": "campfire", "x": int(d[0]) - 6, "id": "%s_rest" % d[2]})
			reserved.append(int(d[0]) - 6)
	if arena != "":
		var back: Array = s.back
		things.append({"t": "door", "x": 4, "to": back[0], "id": "arena_out", "spawn": back[1], "label": "Leave", "flag": "", "dir": "boss"})
		things.append({"t": "boss", "k": arena, "x": 48})
		# the ruin this boss has made its own, standing the length of the arena
		for ax in range(13, w - 6, 17):
			things.append({"t": "prop", "name": "arena_" + arena, "x": ax, "back": true})
		# and, once it has been let go, what it left where it fell
		if Story.READS.has("left_" + arena):
			things.append({"t": "read", "id": "left_" + arena, "prop": "remnant", "x": 48, "label": "Look", "tip": 40, "light": true, "when": "flag:boss_" + arena})
		return def

	# ---- a waystone in every town, and wherever a stair, shaft or boss gate stands
	var doors: Array = s.get("doors", [])
	if hub or not doors.is_empty():
		var wx := 11 if hub else clampi(int(doors[0][0]) + 5, 8, w - 6)
		things.append({"t": "waystone", "x": wx, "id": "way_" + id})
		reserved.append(wx)

	# ---- campfires
	var camps := [w / 2] if w < 170 else [w / 3, 2 * w / 3]
	for i in camps.size():
		things.append({"t": "campfire", "x": camps[i], "id": "%s_camp%d" % [id, i]})
		things.append({"t": "prop", "name": "lantern", "x": camps[i] + 3, "light": true})
		reserved.append(camps[i])

	if hub:
		_dress_hub(id, s, things, w)
		return def

	if s.get("quiet", false):
		_enemies(rng, s, things, reserved, w)
		return def

	# ---- water in low pockets
	x = 0
	for seg: Array in def.terrain:
		var x0 := x
		x += int(seg[0])
		if int(seg[1]) <= 3 and x0 > 14 and x < w - 6 and heights[x0 - 1] > int(seg[1]) and heights[mini(x, w - 1)] > int(seg[1]):
			def.water.append([x0, x - 1, int(seg[1]) + 1])

	# ---- platforms, some with a second tier and a chest
	x = rng.randi_range(18, 30)
	while x < w - 16:
		if not _near(reserved, x, 8):
			def.platforms.append([x, 3, rng.randi_range(3, 5)])
			if rng.randf() < 0.45:
				def.platforms.append([x + 5, 6, 4])
				things.append({"t": "chest", "plat": def.platforms.size() - 1, "dx": 2, "loot": _loot(rng, tier, false)})
		x += rng.randi_range(22, 36)
	# one hidden chest per area, visible only with the All-Seeing Palm
	var hx := rng.randi_range(20, w - 20)
	things.append({"t": "chest", "x": hx, "hidden": true, "loot": _loot(rng, tier, true)})

	_enemies(rng, s, things, reserved, w)
	return def


static func _near(list: Array[int], x: int, dist: int) -> bool:
	for v in list:
		if absi(v - x) <= dist:
			return true
	return false


## Scatters the area's enemy table along it.
## Scatters the area's enemy table along it, clear of anything already placed, then (unless the
## place is a quiet one) the things that can be gathered there.
static func _enemies(rng: RandomNumberGenerator, s: Dictionary, things: Array, reserved: Array[int], w: int) -> void:
	var table: Array = s.get("enemies", [])
	if not table.is_empty():
		var total := 0
		for e: Array in table:
			total += int(e[1])
		var count := int(w * float(s.get("density", 0.075)))
		for i in count:
			var ex := 16 + int((w - 28) * (i + rng.randf()) / count)
			if _near(reserved, ex, 7):
				continue
			var roll := rng.randi_range(1, total)
			var kind: String = table[0][0]
			for e: Array in table:
				roll -= int(e[1])
				if roll <= 0:
					kind = e[0]
					break
			var thing := {"t": "enemy", "k": kind, "x": ex}
			if DB.ENEMIES[kind].get("flying", false):
				thing["up"] = rng.randi_range(4, 6)
			things.append(thing)
	var res: Array = s.get("res", [])
	if not res.is_empty():
		var x := rng.randi_range(10, 18)
		while x < w - 8:
			if not _near(reserved, x, 3):
				things.append({"t": "harvest", "k": res[rng.randi() % res.size()], "x": x})
			x += rng.randi_range(11, 20)


static func _loot(rng: RandomNumberGenerator, tier: int, rich: bool) -> Dictionary:
	var loot := {"coins": (30 if rich else 12) * tier + rng.randi_range(0, 10 * tier)}
	if rich or rng.randf() < 0.5:
		var pool := GearDB.armor_of_tier(tier)
		loot["gear"] = [pool[rng.randi() % pool.size()]]
	return loot


static func _dress_hub(id: String, s: Dictionary, things: Array, w: int) -> void:
	# every town is built in its own manner around its own landmark (tools/art/towns.py)
	@warning_ignore("integer_division")
	things.append({"t": "prop", "name": "keep", "x": w / 2 + 8, "back": true})
	var n := 0
	for hx in range(18, w - 14, 30):
		@warning_ignore("integer_division")
		if absi(hx - (w / 2 + 8)) < 14:
			continue
		things.append({"t": "prop", "name": "house%d" % (n % 3), "x": hx, "back": true})
		things.append({"t": "prop", "name": "lantern", "x": hx + 9, "light": true})
		n += 1
	for row: Array in World.HUBS.get(id, []):
		if row[5] == "merchant":
			things.append({"t": "prop", "name": "stall%d" % (n % 2), "x": int(row[3]), "back": true})
		elif row[5] == "smith":
			things.append({"t": "prop", "name": "forge", "x": int(row[3]), "back": true})
			things.append({"t": "prop", "name": "anvil", "x": int(row[3]) + 4})
