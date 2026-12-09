extends Node
## Save data, save slots and the short-lived per-area runtime state.
##
## Persisted (in `data`): inventory, coins, upgrades, flags, quests and one-time world state (chests).
## Not persisted (in `runtime`): which enemies are dead and what loot lies on the ground. Both reset
## after RESPAWN_TIME away from the area, and enemies also return whenever the player rests.

const SLOTS := 3
const INV_SIZE := 24
const RESPAWN_TIME := 300.0
const START_AREA := "meadow"
const MAP_CHUNK := 8  ## the map is revealed in chunks of this many tiles

var slot := -1
var data := {}
var runtime := {}
var playing := false
var cutscenes := true  ## the scripted playthrough turns these off so nothing waits on a key press


func _ready() -> void:
	get_tree().auto_accept_quit = false   # closing the window saves first: see _notification


func _notification(what: int) -> void:
	# The window's own close button (or Alt+F4) is as good as "Save and quit".
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if playing:
			stop()
		get_tree().quit()


func _process(delta: float) -> void:
	if playing:
		data.playtime += delta


func now() -> float:
	return data.get("playtime", 0.0)


# ------------------------------------------------------------------ slots

func slot_path(i: int) -> String:
	return "user://save_%d.json" % i


func new_data() -> Dictionary:
	var inv := []
	inv.resize(INV_SIZE)
	return {
		"version": 1, "playtime": 0.0, "hour": 15.0, "day": 1,
		"area": START_AREA, "spawn": "start", "camp": {},
		"hp": -1, "coins": 0, "inventory": inv, "quick": "",
		"upgrades": {"focus": 0, "quiver": 0},
		"flags": {}, "once": {}, "quests": {}, "map": {},
		"gear": [], "equip": {"weapon": {"id": "w0_sword", "lvl": 0}, "bow": {"id": "b0_short", "lvl": 0}},
		"arrows": 10, "relics": {}, "sun_day": -1, "ways": {}, "aside": {},
	}


func read_slot(i: int) -> Dictionary:
	# the save itself or, if that cannot be read, the one written before it
	for path: String in [slot_path(i), slot_path(i) + ".bak"]:
		if FileAccess.file_exists(path):
			var json := JSON.new()
			if json.parse(FileAccess.get_file_as_string(path)) == OK and json.data is Dictionary and json.data.has("area"):
				return json.data
	return {}


func begin(i: int) -> void:
	slot = i
	runtime = {}
	data = new_data()
	var loaded := read_slot(i)
	for k: String in loaded:
		data[k] = loaded[k]
	# JSON turns every number into a float; restore the integers we rely on.
	data.coins = int(data.coins)
	data.hp = int(data.hp)
	data.day = int(data.day)
	data.inventory.resize(INV_SIZE)
	for s: Variant in data.inventory:
		if s != null:
			s.n = int(s.n)
	for k: String in data.upgrades:
		data.upgrades[k] = int(data.upgrades[k])
	data.arrows = int(data.arrows)
	data.sun_day = int(data.sun_day)
	for k: String in data.aside:
		data.aside[k] = int(data.aside[k])
	for inst: Dictionary in data.gear + data.equip.values():
		inst.lvl = int(inst.lvl)
	for qid: String in data.quests.keys():
		if not DB.QUESTS.has(qid):
			data.quests.erase(qid)  # quests from an older version of the game
	for q: Dictionary in data.quests.values():
		q.stage = int(q.stage)
		q.count = int(q.count)
	playing = true
	if loaded.is_empty():
		Quests.start("prologue_01")  # a new journey opens with the prologue


func save() -> void:
	if not playing or slot < 0:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player:
		data.hp = player.health.hp if player.health.hp > 0 else -1
	# Written beside the save and then swapped in, so a crash or a power cut part-way through
	# cannot leave half a file. The save before this one is kept as a spare.
	var path := slot_path(slot)
	var text := JSON.stringify(data)
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(text)
	f.close()
	if FileAccess.get_file_as_string(path + ".tmp").length() != text.length():
		return
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.rename_absolute(path + ".tmp", path)
	Events.saved.emit()


func stop() -> void:
	save()
	playing = false


func erase(i: int) -> void:
	for path: String in [slot_path(i), slot_path(i) + ".bak", slot_path(i) + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


# ------------------------------------------------------------------ flags / world state

func flag(f: String) -> bool:
	return data.flags.get(f, false)


func set_flag(f: String, v := true) -> void:
	var was: bool = data.flags.get(f, false)
	data.flags[f] = v
	Events.flag_changed.emit(f)
	# some flags are moments in the story, and have a cutscene the first time they come true
	if v and not was and Cutscenes.ON_FLAG.has(f):
		Events.cutscene_requested.emit(Cutscenes.ON_FLAG[f], 2.6 if f.begins_with("boss_") else 0.4)


## How many of the twelve Keepers have been released.
func released() -> int:
	var n := 0
	for boss: String in Story.TWELVE:
		if flag("boss_" + boss):
			n += 1
	return n


## One-time world state, e.g. opened chests. Saved forever.
func once(key: String) -> bool:
	return data.once.has(key)


func mark_once(key: String) -> void:
	data.once[key] = true


func upgrade(id: String) -> int:
	return int(data.upgrades.get(id, 0))


func add_coins(n: int) -> void:
	data.coins = maxi(0, int(data.coins) + n)
	Events.coins_changed.emit()


# ------------------------------------------------------------------ map

## Map progress per area: {"seen": "0110..." one character per chunk, "full": bought from a merchant}.
func discovered(id: String) -> bool:
	return data.map.has(id)


func map_full(id: String) -> bool:
	return data.map.get(id, {}).get("full", false)


func chunk_seen(id: String, chunk: int) -> bool:
	var e: Dictionary = data.map.get(id, {})
	if e.is_empty():
		return false
	var seen: String = e.seen
	return e.full or (chunk >= 0 and chunk < seen.length() and seen[chunk] == "1")


## Reveals the chunks within `radius` tiles of the player. Called by the current area as you walk.
func explore(id: String, tile_x: int, width: int, radius := 14) -> void:
	if not data.map.has(id):
		data.map[id] = {"seen": "", "full": false}
		Events.toast.emit("Map updated  [M]")
	var e: Dictionary = data.map[id]
	@warning_ignore("integer_division")
	var count := (width + MAP_CHUNK - 1) / MAP_CHUNK
	var seen := (e.seen as String).rpad(count, "0").to_ascii_buffer()
	@warning_ignore("integer_division")
	for c in range(maxi(0, (tile_x - radius) / MAP_CHUNK), mini(count - 1, (tile_x + radius) / MAP_CHUNK) + 1):
		seen[c] = 49  # "1"
	e.seen = seen.get_string_from_ascii()


## Charts a whole area, as a bought map does.
func reveal_area(id: String) -> void:
	if not data.map.has(id):
		data.map[id] = {"seen": "", "full": false}
	data.map[id].full = true


# ------------------------------------------------------------------ waystones (fast travel)

func way_unlocked(id: String) -> bool:
	return data.ways.has(id)


func unlock_way(id: String) -> void:
	data.ways[id] = true
	save()


func area_rt(id: String) -> Dictionary:
	if not runtime.has(id):
		runtime[id] = {"dead": {}, "drops": [], "left_at": -1.0}
	return runtime[id]


func respawn_all() -> void:
	for rt: Dictionary in runtime.values():
		rt.dead.clear()
