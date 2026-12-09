extends RefCounted

const DEF := {
	"title": "Emberfall Approach", "region": "autumn", "height": 17,
	"left": "rainmoor", "right": "kings_road",
	"terrain": [[14, 4], [10, 5], [8, 6], [10, 5], [6, 4], [12, 5], [10, 6], [10, 7], [30, 7]],
	"cobble": [[80, 109]],
	"platforms": [[34, 3, 4]],
	"things": [
		{"t": "waystone", "x": 90, "id": "way_emberfall"},
		{"t": "start", "x": 6},
		{"t": "enemy", "k": "bandit", "x": 28}, {"t": "enemy", "k": "bandit", "x": 54}, {"t": "enemy", "k": "archer", "x": 44},
		{"t": "enemy", "k": "archer", "x": 68}, {"t": "enemy", "k": "wisp", "x": 60, "up": 5},
		{"t": "harvest", "k": "berry", "x": 20}, {"t": "harvest", "k": "berry", "x": 38}, {"t": "harvest", "k": "herb", "x": 50},
		{"t": "chest", "plat": 0, "dx": 2, "loot": {"coins": 70, "items": {"mana_tonic": 2}}},
		{"t": "campfire", "x": 84, "id": "ember_camp"},
		{"t": "prop", "name": "lantern", "x": 88, "light": true}, {"t": "prop", "name": "lantern", "x": 96, "light": true},
		{"t": "gate", "x": 100, "flag": "gate_open"},
		{"t": "sign", "x": 106, "text": "East: the King's Road, and Aurelle beyond it."},
	],
}
