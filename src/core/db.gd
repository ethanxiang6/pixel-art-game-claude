extends Node
## Static game data, gathered from the scripts in res://data. Hand-written starting content is merged
## with the generated wider world (World) when the game boots.

const RECIPES: Dictionary = preload("res://data/items.gd").RECIPES
const UPGRADES: Dictionary = preload("res://data/items.gd").UPGRADES
const FISH: Dictionary = preload("res://data/items.gd").FISH

## Mood per region: ambient tint, how strongly the sky is pulled toward "sky", weather, cloud cover.
## "dark" regions ignore the clock and sit at a fixed gloom; "trees" is how densely scenery is scattered.
const REGIONS := {
	"meadow": {"tint": Color(1, 1, 1), "sky": Color("70b3e4"), "sky_mix": 0.0, "weather": "", "clouds": 1.0, "trees": 0.07},
	"wood": {"tint": Color(0.92, 1.0, 0.86), "sky": Color("b0c962"), "sky_mix": 0.55, "weather": "motes", "clouds": 0.0, "trees": 0.13},
	"moor": {"tint": Color(0.6, 0.7, 0.88), "sky": Color("13304b"), "sky_mix": 0.8, "weather": "rain", "clouds": 0.35, "trees": 0.06},
	"autumn": {"tint": Color(1.0, 0.92, 0.84), "sky": Color("f29279"), "sky_mix": 0.5, "weather": "leaves", "clouds": 0.8, "trees": 0.1},
	"snow": {"tint": Color(0.88, 0.94, 1.0), "sky": Color("a2b9dd"), "sky_mix": 0.45, "weather": "snow", "clouds": 0.7, "trees": 0.09},
	"jungle": {"tint": Color(0.88, 1.0, 0.92), "sky": Color("b4dbdd"), "sky_mix": 0.6, "weather": "motes", "clouds": 0.0, "trees": 0.13},
	"desert": {"tint": Color(1.0, 0.95, 0.84), "sky": Color("e3c48e"), "sky_mix": 0.55, "weather": "dust", "clouds": 0.25, "trees": 0.03},
	"cave": {"tint": Color(0.5, 0.56, 0.66), "sky": Color("082230"), "sky_mix": 1.0, "weather": "motes", "clouds": 0.0, "trees": 0.05, "dark": true},
	"deep": {"tint": Color(0.56, 0.5, 0.74), "sky": Color("031a39"), "sky_mix": 1.0, "weather": "motes", "clouds": 0.0, "trees": 0.07, "dark": true},
	"sky": {"tint": Color(1, 1, 1), "sky": Color("70b3e4"), "sky_mix": 0.4, "weather": "", "clouds": 1.0, "trees": 0.05},
	"heaven": {"tint": Color(1.0, 0.98, 0.9), "sky": Color("f5e7c3"), "sky_mix": 0.8, "weather": "motes", "clouds": 1.0, "trees": 0.05},
	"ash": {"tint": Color(0.86, 0.62, 0.56), "sky": Color("78313c"), "sky_mix": 0.95, "weather": "embers", "clouds": 0.0, "trees": 0.06, "dark": true},
	"abyss": {"tint": Color(0.5, 0.44, 0.72), "sky": Color("031a39"), "sky_mix": 1.0, "weather": "motes", "clouds": 0.0, "trees": 0.05, "dark": true},
}

var ITEMS := {}
var SHOPS := {}
var ENEMIES := {}
var QUESTS := {}
var NPCS := {}
var DIALOGUES := {}
var LINE_QUESTS := {}  ## questline id -> its quest ids in order (prologue, the twelve lines, epilogue)

var _areas := {}


func _enter_tree() -> void:
	ITEMS = (preload("res://data/items.gd").ITEMS as Dictionary).duplicate(true)
	ITEMS.merge(World.ITEMS)
	SHOPS = (preload("res://data/items.gd").SHOPS as Dictionary).duplicate(true)
	ENEMIES = (preload("res://data/enemies.gd").ENEMIES as Dictionary).duplicate(true)
	ENEMIES.merge(World.enemies())
	NPCS = (preload("res://data/npcs.gd").NPCS as Dictionary).duplicate(true)
	NPCS.merge(World.npcs())
	NPCS.merge(Folk.npcs())
	DIALOGUES = preload("res://data/npcs.gd").DIALOGUES
	QUESTS = (preload("res://data/quests.gd").QUESTS as Dictionary).duplicate(true)
	Questlines.install(self)
	Story.install(self)
	for id: String in QUESTS:
		var line: String = QUESTS[id].get("line", "")
		if line != "":
			if not LINE_QUESTS.has(line):
				LINE_QUESTS[line] = []
			LINE_QUESTS[line].append(id)
	SHOPS.merge(World.shops())
	# Brindlewick's merchant also carries starter gear.
	SHOPS["merchant"].stock.append_array(["stick", "gravel", "w0_axe", "w0_spear", "b0_recurve",
		"a0_0_helm", "a0_0_chest", "a0_0_gloves", "a0_0_boots", "a0_1_helm", "a0_1_chest", "a0_1_gloves", "a0_1_boots"])


func area(id: String) -> Dictionary:
	if not _areas.has(id):
		var path := "res://data/areas/%s.gd" % id
		if ResourceLoader.exists(path):
			_areas[id] = load(path).DEF
		elif World.SPECS.has(id):
			_areas[id] = AreaGen.make(id, World.SPECS[id])
		else:
			push_error("Unknown area: " + id)
			return {}
	return _areas[id]


const HAND_AREAS := ["lakeside", "meadow", "village", "whisperwood", "rainmoor", "emberfall"]
var _ways := {}


func area_ids() -> Array:
	return HAND_AREAS + World.SPECS.keys()


## Every waystone in the world: id -> {"area", "x" (tile), "title"}.
func ways() -> Dictionary:
	if _ways.is_empty():
		for id: String in area_ids():
			var def := area(id)
			for t: Dictionary in def.get("things", []):
				if t.t == "waystone":
					_ways[t.id] = {"area": id, "x": int(t.x), "title": def.title}
	return _ways


func has_area(id: String) -> bool:
	return World.SPECS.has(id) or ResourceLoader.exists("res://data/areas/%s.gd" % id)


## Items and gear share shops and loot, so lookups fall through to the gear tables.
func item(id: String) -> Dictionary:
	return ITEMS.get(id, GearDB.items.get(id, {}))


func item_name(id: String) -> String:
	return item(id).get("name", id)


func is_gear(id: String) -> bool:
	return GearDB.items.has(id)


func upgrade_cost(id: String, level: int) -> Dictionary:
	var u: Dictionary = UPGRADES[id]
	var mats := {}
	for m: String in u.mats:
		mats[m] = int(u.mats[m]) * (level + 1)
	return {"coins": int(u.coins) * (level + 1), "mats": mats}
