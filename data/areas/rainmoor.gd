extends RefCounted

const DEF := {
	"title": "Rainmoor Road", "region": "moor", "height": 17,
	"left": "whisperwood", "right": "emberfall",
	"terrain": [[12, 5], [10, 4], [6, 3], [12, 4], [10, 5], [8, 4], [6, 2], [8, 4], [14, 5], [10, 6], [12, 5], [8, 4], [6, 3], [10, 4], [14, 5], [14, 4]],
	"water": [[22, 27, 4], [58, 63, 4], [116, 121, 4]],
	"platforms": [[66, 3, 4], [100, 3, 4]],
	"things": [
		{"t": "waystone", "x": 51, "id": "way_rainmoor"},
		{"t": "start", "x": 6},
		{"t": "prop", "name": "ramen", "x": 44, "back": true, "light": true},
		{"t": "prop", "name": "lantern", "x": 40, "light": true}, {"t": "prop", "name": "lantern", "x": 49, "light": true},
		{"t": "campfire", "x": 47, "id": "moor_camp"},
		{"t": "fish", "x": 57, "dir": 1},
		{"t": "enemy", "k": "bandit", "x": 32}, {"t": "enemy", "k": "bandit", "x": 78}, {"t": "enemy", "k": "bandit", "x": 106}, {"t": "enemy", "k": "bandit", "x": 138},
		{"t": "enemy", "k": "wisp", "x": 68, "up": 5}, {"t": "enemy", "k": "wisp", "x": 92, "up": 4}, {"t": "enemy", "k": "wisp", "x": 126, "up": 4}, {"t": "enemy", "k": "wisp", "x": 150, "up": 5},
		{"t": "enemy", "k": "archer", "x": 112},
		{"t": "harvest", "k": "shroom", "x": 16}, {"t": "harvest", "k": "shroom", "x": 84},
		{"t": "chest", "plat": 1, "dx": 2, "loot": {"coins": 60, "items": {"tonic": 2}}},
		{"t": "prop", "name": "lantern", "x": 154, "light": true},
	],
}
