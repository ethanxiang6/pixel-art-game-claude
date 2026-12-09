extends RefCounted

const DEF := {
	"title": "Stillwater Shore", "region": "meadow", "height": 17,
	"left": "pinewatch", "right": "meadow",
	"terrain": [[26, 1], [4, 2], [4, 3], [10, 4], [8, 5], [14, 4], [10, 5], [14, 4]],
	"water": [[0, 33, 3]],
	"platforms": [[13, 3, 21]],
	"things": [
		{"t": "waystone", "x": 50, "id": "way_lakeside"},
		{"t": "start", "x": 80},
		{"t": "fish", "plat": 0, "dx": 2, "drop": 16},
		{"t": "prop", "name": "boat", "x": 6, "up": 2, "sink": 5},
		{"t": "prop", "name": "lantern", "x": 35, "light": true},
		{"t": "prop", "name": "barrel", "plat": 0, "dx": 18}, {"t": "prop", "name": "crate", "plat": 0, "dx": 19},
		{"t": "sign", "x": 38, "text": "Stillwater dock. Mind the float, strike when it dips."},
		{"t": "campfire", "x": 46, "id": "lake_camp"},
		{"t": "enemy", "k": "slime", "x": 60}, {"t": "enemy", "k": "slime", "x": 72},
		{"t": "harvest", "k": "herb", "x": 42}, {"t": "harvest", "k": "herb", "x": 66}, {"t": "harvest", "k": "berry", "x": 56},
		{"t": "chest", "x": 2, "loot": {"coins": 20, "items": {"mana_tonic": 1}}},
	],
}
