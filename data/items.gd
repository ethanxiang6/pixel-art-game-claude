extends RefCounted
## Items, recipes, shops and upgrades. "icon" is a key of SheetMeta.ICONS.

const ITEMS := {
	"herb": {"name": "Meadow Herb", "desc": "A fragrant green herb. Chew it for a little health.", "icon": "herb", "price": 4, "heal": 8},
	"berry": {"name": "Brambleberry", "desc": "Sweet and sharp. Restores a little health.", "icon": "berry", "price": 3, "heal": 6},
	"mushroom": {"name": "Capshroom", "desc": "Earthy forest mushroom. Better cooked.", "icon": "mushroom", "price": 5, "heal": 5},
	"fish": {"name": "River Perch", "desc": "A common catch. Grill it at a campfire.", "icon": "fish", "price": 8},
	"gold_fish": {"name": "Sunscale Carp", "desc": "A rare golden fish. Merchants pay well for it.", "icon": "gold_fish", "price": 45},
	"slime_gel": {"name": "Slime Gel", "desc": "Wobbly residue. Used in tonics.", "icon": "slime_gel", "price": 5},
	"scrap": {"name": "Iron Scrap", "desc": "Salvaged metal. A smith can reforge it.", "icon": "scrap", "price": 10},
	"ember": {"name": "Wisp Ember", "desc": "It hums with cold light. Sharpens the mind.", "icon": "ember", "price": 18},
	"grilled_fish": {"name": "Grilled Perch", "desc": "Crisp skin, flaky inside.", "icon": "grilled_fish", "price": 20, "heal": 40},
	"berry_tart": {"name": "Berry Tart", "desc": "A warm tart baked over coals.", "icon": "berry_tart", "price": 16, "heal": 30},
	"herb_soup": {"name": "Herb Soup", "desc": "Hearty soup that mends wounds.", "icon": "herb_soup", "price": 26, "heal": 55},
	"ramen": {"name": "Moor Ramen", "desc": "Hana's famous bowl. Restores everything.", "icon": "ramen", "price": 35, "heal": 120, "mana": 60},
	"tonic": {"name": "Red Tonic", "desc": "Restores a good deal of health.", "icon": "tonic", "price": 30, "heal": 60},
	"mana_tonic": {"name": "Blue Tonic", "desc": "Restores mana.", "icon": "mana_tonic", "price": 30, "mana": 50},
	"sigil": {"name": "Warden's Sigil", "desc": "Opens the sealed gate at Emberfall.", "icon": "sigil", "key": true},
	# Maps are not carried: buying one charts the whole area on the [M] map.
	"map_lakeside": {"name": "Map: Stillwater Shore", "icon": "map", "price": 20, "map": "lakeside"},
	"map_meadow": {"name": "Map: Greenhollow", "icon": "map", "price": 20, "map": "meadow"},
	"map_whisperwood": {"name": "Map: Whisperwood", "icon": "map", "price": 45, "map": "whisperwood"},
	"map_rainmoor": {"name": "Map: Rainmoor Road", "icon": "map", "price": 60, "map": "rainmoor"},
	"map_emberfall": {"name": "Map: Emberfall", "icon": "map", "price": 60, "map": "emberfall"},
}

## Cooked at any campfire: result -> ingredients.
const RECIPES := {
	"grilled_fish": {"fish": 1},
	"berry_tart": {"berry": 3},
	"herb_soup": {"herb": 2, "mushroom": 1},
	"tonic": {"herb": 2, "slime_gel": 1},
}

const SHOPS := {
	"merchant": {"title": "Pell's Wares", "stock": ["tonic", "mana_tonic", "berry", "herb", "map_meadow", "map_lakeside", "map_whisperwood"]},
	"ramen": {"title": "Hana's Ramen", "stock": ["ramen", "herb_soup", "map_rainmoor", "map_emberfall"]},
}

## No equipment slots: gear grows through upgrades. Cost per level = base * (level + 1).
const UPGRADES := {
	"quiver": {"name": "Quiver", "icon": "g_arrow", "desc": "+5 arrows carried", "coins": 40, "mats": {"scrap": 2}, "max": 5},
	"focus": {"name": "Focus", "icon": "focus", "desc": "+15 max mana, +3 spell damage", "coins": 50, "mats": {"ember": 1}, "max": 5},
}

## Fishing tables per region: [item, weight].
const FISH := {
	"meadow": [["fish", 9], ["gold_fish", 1]],
	"moor": [["fish", 6], ["gold_fish", 2], ["slime_gel", 2]],
}
