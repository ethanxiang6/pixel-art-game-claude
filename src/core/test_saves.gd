class_name TestSaves
## Makes a save part-way through the game, for trying a late thing without playing up to it.
## Nothing is written by hand: the game's own quests are finished one after another, with their
## rewards, flags and cutscenes, so the save is one a player could have reached.
##
##   godot --headless --path . -- --make-save=first_boss:2     (slot 2 is the third on the title page)
##   godot --headless --path . -- --make-save=final_boss:2
##
## A slot that holds somebody's own journey is never written over; only an empty slot, or one
## this made before.

const MARK := "test_save"   ## kept in the save, so a later run knows the slot is its own to replace

## The country a player has walked by the time they stand at the first Keeper's door.
const FIRST_BOSS_AREAS := ["lakeside", "meadow", "village", "whisperwood", "rainmoor", "emberfall", "kings_road", "aurelle", "calendar_ring",
	"pinewatch", "hrimhold", "rime_fields"]
const TIPS := ["move", "fight", "winded", "fire", "waystone", "pack", "bow", "journal", "low", "run"]
## What is in the pack at the door: [item, how many at the first Keeper's, how many at the King's].
const PACK := [["tonic", 5, 10], ["mana_tonic", 3, 6], ["herb_soup", 3, 6], ["grilled_fish", 3, 4], ["ramen", 0, 5], ["berry", 6, 6],
	["stick", 12, 20], ["gravel", 12, 20], ["scrap", 12, 20], ["ember", 4, 8]]


static func make(what: String, slot: int) -> bool:
	if slot < 0:
		push_error("no such slot: %d" % slot)
		return false
	if what not in ["first_boss", "final_boss"]:
		push_error("unknown save: " + what)
		return false
	var there := Game.read_slot(slot)
	if not there.is_empty() and not there.has(MARK):
		push_error("slot %d holds a real save; choose an empty slot" % slot)
		return false
	Game.erase(slot)
	Game.cutscenes = false   # cutscenes that would have played are marked as seen
	Game.begin(slot)
	Game.slot = -1           # nothing is written until it is all done
	Game.data.flags["cut_dead_fire"] = true   # the opening has been watched
	match what:
		"first_boss":
			_first_boss()
		"final_boss":
			_final_boss()
	Game.data[MARK] = what
	Game.slot = slot
	Game.save()
	Game.playing = false
	return true


# ------------------------------------------------------------------ the first Keeper's door

## Everything the road to the White Death asks, done; the door open; nothing beyond it touched.
static func _first_boss() -> void:
	var boss := "white_death"
	var areas: Array = FIRST_BOSS_AREAS
	_walked(areas)
	for id: String in DB.LINE_QUESTS["prologue"]:
		_finish(id)
	var line: Array = DB.LINE_QUESTS[boss]
	for i in line.size() - 1:
		_finish(line[i])
	_everything_else(areas)
	_seen(areas)
	Quests.start(line[-1])   # "the sealed door": walk up to it, go in
	Quests.tracked = line[-1]
	_outfit(int(World.BOSSES[boss].tier), 0, 600, 1)
	for tip: String in TIPS:   # not "boss": that hint is for the fight itself
		Game.data.flags["tip_" + tip] = true
	_stand_at_door(boss)


# ------------------------------------------------------------------ the last door

## All twelve Keepers released and paid for, every story told that can be told before the King,
## and the knight at the fire outside the last door with the best that can be forged.
static func _final_boss() -> void:
	var boss := "hollow_king"
	var areas: Array = DB.area_ids().filter(func(id: String) -> bool: return id != _arena(boss))
	_walked(areas)
	for id: String in DB.LINE_QUESTS["prologue"]:
		_finish(id)
	var keepers: Array = Story.TWELVE.duplicate()
	keepers.sort_custom(func(a: String, b: String) -> bool: return int(World.BOSSES[a].tier) < int(World.BOSSES[b].tier))
	for keeper: String in keepers:   # in the order the road meets them
		var line: Array = DB.LINE_QUESTS[keeper]
		for i in line.size() - 1:
			_finish(line[i])
		Boss.spoils(keeper)
		Events.enemy_killed.emit(keeper)
		_finish(line[-1])
		_everything_else(areas)   # the main story moves as the stones are lit
	_everything_else(areas)
	_seen(areas)
	if Quests.state("year_17") == "none":
		Quests.start("year_17")   # "The Hollow Throne": go in
	Quests.tracked = "year_17"
	Game.data.upgrades = {"focus": 5, "quiver": 5}
	_outfit(GearDB.MATERIALS.size(), GearDB.MAX_LEVEL, 0, 2)
	for tip: String in TIPS + ["boss"]:
		Game.data.flags["tip_" + tip] = true
	_stand_at_door(boss)


# ------------------------------------------------------------------ the parts

## The road so far: walked, charted, every waystone on it attuned.
static func _walked(areas: Array) -> void:
	for id: String in areas:
		Game.reveal_area(id)
	for way: String in DB.ways():
		if DB.ways()[way].area in areas:
			Game.data.ways[way] = true


## What he saw on first walking into each of those places, he has seen.
static func _seen(areas: Array) -> void:
	for id: String in areas:
		if Story.AREA_CUTS.has(id) and Dialogue.check(Story.AREA_CUTS[id][1]):
			Game.data.flags["cut_" + str(Story.AREA_CUTS[id][0])] = true


## The main story and its side lines as far as they go from here, and every favour and side story
## anybody in these places has to offer. (The Keepers' own lines are the caller's business.)
static func _everything_else(areas: Array) -> void:
	var more := true
	while more:
		more = false
		for id: String in DB.QUESTS:
			var def: Dictionary = DB.QUESTS[id]
			if def.get("line", "") in World.BOSSES or def.get("line", "") in ["prologue", "epilogue"]:
				continue
			if Quests.state(id) != "done" and (Quests.state(id) == "active" or Quests.available(id)) and _can_finish(def, areas):
				_finish(id)
				more = true


## What a knight has in hand by now: the steel of that tier, the whole of one set of its armour
## (worked at the forge `forged` times), every kind of weapon and bow to try, and a full pack.
static func _outfit(tier: int, forged: int, coins: int, pack: int) -> void:
	var m := clampi(tier, 1, GearDB.MATERIALS.size()) - 1
	for id: String in ["w%d_axe" % m, "w%d_spear" % m, "b%d_short" % m, "b%d_long" % m, "b%d_war" % m]:
		Gear.add(id, false)
	for id: String in ["w%d_sword" % m, "b%d_recurve" % m, "a%d_0_helm" % m, "a%d_0_chest" % m, "a%d_0_gloves" % m, "a%d_0_boots" % m]:
		Gear.add(id, false)
		Gear.equip(Game.data.gear.size() - 1)
	for inst: Dictionary in Game.data.equip.values():
		inst.lvl = forged
	Events.gear_changed.emit()
	for row: Array in PACK:
		if int(row[pack]) > 0:
			Inv.add(row[0], int(row[pack]))
	Game.data.quick = "tonic"
	Game.add_coins(coins)
	Game.data.arrows = Gear.arrow_cap()


## Standing at the fire nearest the door, in the morning, rested.
static func _stand_at_door(boss: String) -> void:
	var road := _boss_road(boss)
	var def := DB.area(road)
	var door_x := 0
	for d: Array in World.SPECS[road].get("doors", []):
		if d[6] == "boss":
			door_x = int(d[0])
	var fire := ""
	var best := 100000
	for t: Dictionary in def.get("things", []):
		if t.t == "campfire" and absi(int(t.x) - door_x) < best:
			best = absi(int(t.x) - door_x)
			fire = t.id
	Game.data.area = road
	Game.data.spawn = "camp:" + fire
	Game.data.camp = {"area": road, "id": fire}
	Game.data.hour = 9.0
	Game.data.hp = -1
	print("%s: %s at %s, %d Keepers released, %d quests done, %d under way, %d coins, door %s" % [boss, road, fire, Game.released(),
		Quests.done_ids().size(), Quests.active_ids().size(), int(Game.data.coins), "open" if _door_open(boss) else "SHUT"])
	print("  under way: ", Quests.active_ids())
	print("  wearing: ", Game.data.equip.values().map(func(i: Dictionary) -> String: return "%s +%d" % [GearDB.items[i.id].name, int(i.lvl)]))
	print("  relics: ", Game.data.relics.keys())


static func _arena(boss: String) -> String:
	for id: String in World.SPECS:
		if World.SPECS[id].get("arena", "") == boss:
			return id
	return ""


## The area whose sealed door leads to this boss.
static func _boss_road(boss: String) -> String:
	var arena := _arena(boss)
	return World.SPECS[arena].back[0] if arena != "" else Game.START_AREA


static func _door_open(boss: String) -> bool:
	for d: Array in World.SPECS[_boss_road(boss)].get("doors", []):
		if d[6] == "boss":
			return d[5] == "" or Game.flag(d[5])
	return false


static func _finish(id: String) -> void:
	var def: Dictionary = DB.QUESTS[id]
	for st: Dictionary in def.stages:   # what the quest had him read, he has read
		if st.type == "read":
			Game.data.flags["read_" + str(st.id)] = true
	Quests.complete(id)


## Whether a quest can be done from here: nothing in it waits on a Keeper still held or a boss
## still standing, and it sends him nowhere he has not been.
static func _can_finish(def: Dictionary, areas: Array) -> bool:
	if DB.NPCS.has(def.get("giver", "")):
		var home: String = DB.NPCS[def.giver].schedule[0].area
		if home not in areas:
			return false
	for st: Dictionary in def.stages:
		match st.type:
			"released":
				if int(st.n) > Game.released():
					return false
			"kill":
				if World.BOSSES.has(st.target) and not Game.flag("boss_" + str(st.target)):
					return false
			"visit", "hunt":
				if st.get("area", "") not in areas:
					return false
			"way":
				if not Game.way_unlocked(st.id):
					return false
			"quest":
				if Quests.state(st.id) != "done":
					return false
			"talk":
				if DB.NPCS.has(st.get("at", "")) and DB.NPCS[st.at].schedule[0].area not in areas:
					return false
	return true
