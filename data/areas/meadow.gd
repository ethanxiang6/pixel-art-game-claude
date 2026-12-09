extends RefCounted
## terrain: [width, ground height] in tiles, left to right. platforms: [x, tiles above ground at x, length].
## things: placed on the ground at "x" unless "plat" (platform index) + "dx" is given.

const DEF := {
	"title": "Greenhollow Meadow", "region": "meadow", "height": 17,
	"left": "lakeside", "right": "village",
	"terrain": [[14, 4], [6, 5], [10, 4], [4, 3], [12, 4], [8, 5], [6, 6], [10, 5], [6, 4], [3, 2], [5, 4], [14, 5], [8, 6], [10, 7], [8, 6], [10, 5], [16, 4]],
	"water": [[76, 78, 3]],
	"platforms": [[86, 3, 3], [91, 6, 4]],
	"things": [
		{"t": "waystone", "x": 30, "id": "way_meadow"},
		{"t": "start", "x": 20},
		{"t": "sign", "x": 16, "text": "A/D move  -  W jump  -  Shift: dodge, hold on to sprint\nLeft click sword  -  Right click spell  -  E interact\nTab pack and quests  -  M map  -  Q quick item  -  F horse"},
		{"t": "campfire", "x": 24, "id": "meadow_camp"},
		{"t": "read", "id": "first_fire", "x": 29, "label": "Look at the fire-pit", "tip": 40},
		{"t": "enemy", "k": "slime", "x": 42}, {"t": "enemy", "k": "slime", "x": 58}, {"t": "enemy", "k": "slime", "x": 70},
		{"t": "enemy", "k": "slime", "x": 100}, {"t": "enemy", "k": "slime", "x": 112}, {"t": "enemy", "k": "slime", "x": 128},
		{"t": "harvest", "k": "herb", "x": 33}, {"t": "harvest", "k": "herb", "x": 64}, {"t": "harvest", "k": "herb", "x": 106},
		{"t": "harvest", "k": "berry", "x": 38}, {"t": "harvest", "k": "berry", "x": 50}, {"t": "harvest", "k": "berry", "x": 88}, {"t": "harvest", "k": "berry", "x": 120},
		{"t": "chest", "plat": 1, "dx": 2, "loot": {"coins": 35, "items": {"tonic": 1}}},
		{"t": "prop", "name": "lantern", "x": 27, "light": true},
		{"t": "fold", "x": 141, "sheep": [109, 120, 129], "min": 85, "max": 147},
		{"t": "sign", "x": 136, "text": "Tobin's fold. His sheep stray out over the meadow. A purse for whoever walks them home: go round behind one and it will go the other way."},
		{"t": "prop", "name": "lantern", "x": 146, "light": true},
	],
}
