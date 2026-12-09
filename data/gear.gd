class_name GearDB
## Every weapon, bow and armour piece in the game, generated from a few tables.
##
## 13 materials (one per tier) x 8 archetypes = 104 armour sets of four pieces each, 39 weapons and
## 52 bows, plus the hand-written boss gear. Wearing all four pieces of one set grants its bonus;
## boss armour is "wild" and stands in for a piece of whatever set the rest of your armour belongs to.

const SLOTS := ["weapon", "bow", "helm", "chest", "gloves", "boots"]
const ARMOR_SLOTS := ["helm", "chest", "gloves", "boots"]
const SLOT_LABEL := {"weapon": "Weapon", "bow": "Bow", "helm": "Helm", "chest": "Chest", "gloves": "Hands", "boots": "Legs"}
const MAX_LEVEL := 5

## armour name, weapon name, element, colour. Tier = index + 1.
const MATERIALS := [
	["Meadowhide", "Wayfarer", "", "a87755"], ["Mossbark", "Thornwood", "poison", "76955d"],
	["Rainsteel", "Rainsteel", "shock", "7893a3"], ["Embermail", "Emberforged", "burn", "e76541"],
	["Rimeplate", "Rimeforged", "freeze", "9ac9e5"], ["Vinewoven", "Jadefang", "poison", "48a97f"],
	["Sunforged", "Sunforged", "burn", "fede5e"], ["Deepiron", "Deepiron", "", "6e7980"],
	["Crystalline", "Prism", "shock", "c7a3d9"], ["Stormfeather", "Stormcall", "shock", "d6dfeb"],
	["Cinderscale", "Cinder", "burn", "c1523c"], ["Seraphic", "Seraphic", "holy", "f5e7c3"],
	["Voidwrought", "Void", "void", "6d63c6"],
]
const ARCHETYPES := ["Vanguard", "Bulwark", "Duelist", "Ranger", "Sage", "Strider", "Reaver", "Warden"]
## The eighth archetype takes the material's element, when it has one.
const ELEMENT_ARCHETYPE := {"burn": "Pyre", "freeze": "Frost", "shock": "Storm", "poison": "Venom", "holy": "Dawn", "void": "Null"}
const ELEMENT_TEXT := {"burn": "set foes alight", "freeze": "chill foes", "shock": "stun foes", "poison": "poison foes", "holy": "smite foes", "void": "weaken foes"}
## piece name, share of the set's defence
const PIECES := {"helm": ["Helm", 0.22], "chest": ["Cuirass", 0.38], "gloves": ["Gauntlets", 0.16], "boots": ["Greaves", 0.24]}
## name, damage, speed, reach
const WEAPONS := {"sword": ["Sword", 1.0, 1.0, 1.0], "axe": ["Axe", 1.35, 0.8, 1.0], "spear": ["Spear", 0.9, 1.0, 1.4]}
## name, damage, draw time, range in pixels
const BOWS := {"short": ["Shortbow", 0.8, 0.28, 420.0], "recurve": ["Recurve Bow", 1.0, 0.42, 500.0], "long": ["Longbow", 1.3, 0.62, 620.0], "war": ["Warbow", 1.6, 0.85, 540.0]}

## Boss rewards. "wild" armour counts toward any set.
const BOSS_GEAR := {
	"frostfang": {"name": "Frostfang", "slot": "weapon", "tier": 9, "atk": 46, "speed": 1.0, "reach": 1.1, "proc": {"freeze": 1.0},
		"tint": "9ac9e5", "icon": "g_sword", "desc": "Anything it wounds begins to freeze: every hit chills, the third freezes solid."},
	"titanbreaker": {"name": "Titanbreaker", "slot": "weapon", "tier": 11, "atk": 78, "speed": 1.0, "reach": 1.8, "kb": 280.0,
		"tint": "c1c8b1", "icon": "g_axe", "desc": "A colossal weapon that is weightless in your hands: huge reach, no loss of speed."},
	"worldscale": {"name": "Worldscale Armor", "slot": "chest", "tier": 13, "def": 52, "hp": 40, "wild": true, "tint": "48a97f", "icon": "g_chest",
		"desc": "Forged from the World Eater's scales. Nearly indestructible."},
	"seraph_crown": {"name": "Seraph's Thorned Crown", "slot": "helm", "tier": 13, "def": 20, "hp": 16, "wild": true, "tint": "d6dfeb", "icon": "g_helm"},
	"whitefang_grips": {"name": "Whitefang Grips", "slot": "gloves", "tier": 8, "def": 9, "hp": 8, "wild": true, "tint": "d6dfeb", "icon": "g_gloves"},
	"tollkeeper_greaves": {"name": "Tollkeeper Greaves", "slot": "boots", "tier": 10, "def": 16, "hp": 12, "wild": true, "tint": "b5ae5e", "icon": "g_boots"},
	"eclipse_veil": {"name": "Eclipse Veil", "slot": "helm", "tier": 12, "def": 18, "hp": 14, "wild": true, "tint": "4c589e", "icon": "g_helm"},
	"titan_gauntlets": {"name": "Titan Gauntlets", "slot": "gloves", "tier": 10, "def": 12, "hp": 10, "wild": true, "tint": "7893a3", "icon": "g_gloves"},
	"magma_treads": {"name": "Magma Treads", "slot": "boots", "tier": 13, "def": 20, "hp": 16, "wild": true, "tint": "f89646", "icon": "g_boots"},
	"tyrant_crown": {"name": "Tyrant's Sun Crown", "slot": "helm", "tier": 10, "def": 15, "hp": 12, "wild": true, "tint": "fede5e", "icon": "g_helm"},
	"wyrmscale_grips": {"name": "Wyrmscale Grips", "slot": "gloves", "tier": 12, "def": 14, "hp": 12, "wild": true, "tint": "b63a49", "icon": "g_gloves"},
	"heartwood_cuirass": {"name": "Heartwood Cuirass", "slot": "chest", "tier": 7, "def": 30, "hp": 22, "wild": true, "tint": "7c634f", "icon": "g_chest"},
	"herald_plume": {"name": "Herald's Plume", "slot": "helm", "tier": 10, "def": 15, "hp": 12, "wild": true, "tint": "c2d9fa", "icon": "g_helm"},
	"skysplitter": {"name": "Skysplitter", "slot": "bow", "tier": 11, "atk": 44, "draw": 0.4, "range": 640.0, "proc": {"shock": 0.25},
		"tint": "c2d9fa", "icon": "g_bow", "desc": "A bow strung with lightning. One arrow in four stuns what it hits."},
	"abyss_striders": {"name": "Abyss Striders", "slot": "boots", "tier": 13, "def": 21, "hp": 17, "wild": true, "tint": "6d63c6", "icon": "g_boots"},
}

## Relics are kept forever once won; they are not equipped.
const RELICS := {
	"relic_wing": ["Sixth Wing", "Hold jump in the air to fly. Flying drains stamina."],
	"relic_bell": ["The Last Bell", "[1] Ring it to stun every enemy who hears it. 40 second cooldown."],
	"relic_palm": ["All-Seeing Palm", "Reveals hidden chests and unseen enemies."],
	"relic_mountain": ["Heart of the Mountain", "+25% melee damage and skin like stone (+30 defence)."],
	"relic_sun": ["Heart of the Sun", "[2] Call down a beam of sunlight at the cursor. Once each day."],
	"relic_wyrm": ["Wyrmheart", "Immune to burning; fire attacks deal half damage."],
	"relic_eye": ["Eye of the Abyss", "See clearly in the dark places of the world."],
	"relic_root": ["Heartroot", "Wounds close by themselves: 1 health every two seconds."],
	"relic_gale": ["Gale Feather", "Jump once more in mid-air."],
}

static var items := {}
static var sets := {}


static func _static_init() -> void:
	for m in MATERIALS.size():
		var mat: Array = MATERIALS[m]
		var t := m + 1
		var element: String = mat[2]
		for a in ARCHETYPES.size():
			var arch: String = ARCHETYPES[a]
			if a == 7 and element != "":
				arch = ELEMENT_ARCHETYPE[element]
			var set_id := "s%d_%d" % [m, a]
			var bonus := _bonus(a, t, element)
			sets[set_id] = {"name": "%s %s" % [mat[0], arch], "tier": t, "bonus": bonus, "text": bonus_text(bonus)}
			for slot: String in ARMOR_SLOTS:
				var share: float = PIECES[slot][1]
				items["a%d_%d_%s" % [m, a, slot]] = {
					"name": "%s %s %s" % [mat[0], arch, PIECES[slot][0]], "slot": slot, "tier": t, "set": set_id,
					"def": roundi((6.0 + 5.0 * t) * share), "hp": roundi((4.0 + 3.0 * t) * share),
					"price": int(14.0 * pow(t, 1.8) * (0.6 + share)), "tint": mat[3], "icon": "g_" + slot,
				}
		for kind: String in WEAPONS:
			var w: Array = WEAPONS[kind]
			var item := {"name": "%s %s" % [mat[1], w[0]], "slot": "weapon", "tier": t, "atk": roundi((10.0 + 4.0 * t) * float(w[1])),
				"speed": w[2], "reach": w[3], "price": int(26.0 * pow(t, 1.8)), "tint": mat[3], "icon": "g_" + kind}
			if element != "":
				item["proc"] = {element: 0.1}
			items["w%d_%s" % [m, kind]] = item
		for kind: String in BOWS:
			var b: Array = BOWS[kind]
			var item := {"name": "%s %s" % [mat[1], b[0]], "slot": "bow", "tier": t, "atk": roundi((7.0 + 3.0 * t) * float(b[1])),
				"draw": b[2], "range": b[3], "price": int(22.0 * pow(t, 1.8)), "tint": mat[3], "icon": "g_bow"}
			if element != "":
				item["proc"] = {element: 0.1}
			items["b%d_%s" % [m, kind]] = item
	for id: String in BOSS_GEAR:
		items[id] = BOSS_GEAR[id]


## Set bonuses grow with tier: early sets give plain stats, late elemental sets reach 25% procs.
static func _bonus(arch: int, t: int, element: String) -> Dictionary:
	match arch:
		0:
			return {"hp": 10 + 8 * (t - 1)}
		1:
			return {"def": 10 + 4 * (t - 1)}
		2:
			return {"atk": 10 + 2 * (t - 1)}
		3:
			return {"bow_pct": 10 + 4 * (t - 1), "arrows": 5 if t < 7 else 10}
		4:
			return {"mana": 10 + 6 * (t - 1), "spell": 2 * t}
		5:
			return {"stamina": 10 + 5 * (t - 1), "speed_pct": 2 + t / 2}
		6:
			return {"crit": 5 + t, "leech": 2 + t / 2}
	if element == "":
		return {"hp": 6 + 4 * (t - 1), "def": 5 + 2 * (t - 1)}
	var pct := mini(25, 7 + roundi(1.5 * t))
	return {"proc": {element: pct / 100.0}, "elem_pct": pct}


static func bonus_text(b: Dictionary) -> String:
	var parts: Array[String] = []
	for k: String in b:
		match k:
			"hp":
				parts.append("+%d health" % b[k])
			"def":
				parts.append("+%d defence" % b[k])
			"atk":
				parts.append("+%d attack" % b[k])
			"bow_pct":
				parts.append("+%d%% bow damage" % b[k])
			"arrows":
				parts.append("+%d arrows carried" % b[k])
			"mana":
				parts.append("+%d mana" % b[k])
			"spell":
				parts.append("+%d spell damage" % b[k])
			"stamina":
				parts.append("+%d stamina" % b[k])
			"speed_pct":
				parts.append("+%d%% speed" % b[k])
			"crit":
				parts.append("%d%% critical hits" % b[k])
			"leech":
				parts.append("criticals heal %d" % b[k])
			"elem_pct":
				parts.append("+%d%% damage on those hits" % b[k])
			"proc":
				for e: String in b[k]:
					parts.append("%d%% of hits %s" % [roundi(float(b[k][e]) * 100.0), ELEMENT_TEXT[e]])
	return ", ".join(parts)


static func material_index(item_id: String) -> int:
	if item_id.length() > 1 and item_id[0] in ["a", "w", "b"] and item_id[1].is_valid_int():
		return item_id.substr(1).to_int()
	return -1


## Which of the knight's silhouettes a chest piece gives: its archetype, the heavy one for boss
## armour, and 8 for no armour at all.
static func archetype_index(item_id: String) -> int:
	if item_id == "":
		return 8
	var parts := item_id.split("_")
	if item_id[0] == "a" and parts.size() == 3 and parts[1].is_valid_int():
		return clampi(parts[1].to_int(), 0, 7)
	return 1


## sword, axe or spear: decides the knight's weapon sprite and attack animations.
static func weapon_kind(item_id: String) -> String:
	var kind := String(items.get(item_id, {}).get("icon", "g_sword")).trim_prefix("g_")
	return kind if WEAPONS.has(kind) else "sword"


## Every armour piece of a tier, for drops and chests.
static func armor_of_tier(t: int) -> Array:
	var out := []
	for a in ARCHETYPES.size():
		for slot: String in ARMOR_SLOTS:
			out.append("a%d_%d_%s" % [t - 1, a, slot])
	return out
