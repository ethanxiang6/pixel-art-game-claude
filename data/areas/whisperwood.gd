extends RefCounted

const DEF := {
	"title": "Whisperwood", "region": "wood", "height": 22,
	"left": "village", "right": "rainmoor",
	"terrain": [[10, 4], [8, 5], [12, 6], [6, 4], [10, 5], [4, 3], [10, 5], [12, 7], [8, 8], [10, 6], [6, 4], [12, 5], [10, 7], [8, 9], [12, 7], [10, 5], [8, 4], [14, 5]],
	"platforms": [[40, 3, 4], [45, 6, 5], [92, 3, 3], [112, 3, 4], [130, 3, 4], [135, 6, 4]],
	"things": [
		{"t": "waystone", "x": 90, "id": "way_whisperwood"},
		{"t": "start", "x": 6},
		{"t": "enemy", "k": "moss_slime", "x": 24}, {"t": "enemy", "k": "moss_slime", "x": 54}, {"t": "enemy", "k": "moss_slime", "x": 66},
		{"t": "enemy", "k": "moss_slime", "x": 100}, {"t": "enemy", "k": "moss_slime", "x": 142},
		{"t": "enemy", "k": "archer", "x": 76}, {"t": "enemy", "k": "archer", "x": 122}, {"t": "enemy", "k": "archer", "x": 150},
		{"t": "harvest", "k": "shroom", "x": 14}, {"t": "harvest", "k": "shroom", "x": 32}, {"t": "harvest", "k": "shroom", "x": 58},
		{"t": "harvest", "k": "shroom", "x": 94}, {"t": "harvest", "k": "shroom", "x": 140}, {"t": "harvest", "k": "herb", "x": 110},
		{"t": "prop", "name": "bigshroom0", "x": 18, "back": true}, {"t": "prop", "name": "bigshroom1", "x": 62, "back": true},
		{"t": "prop", "name": "bigshroom3", "x": 104, "back": true}, {"t": "prop", "name": "bigshroom2", "x": 152, "back": true},
		{"t": "prop", "name": "bigshroom1", "x": 36, "back": true}, {"t": "prop", "name": "bigshroom0", "x": 128, "back": true},
		{"t": "campfire", "x": 86, "id": "wood_camp"},
		{"t": "chest", "plat": 1, "dx": 3, "loot": {"coins": 50, "items": {"scrap": 2}}},
		{"t": "chest", "plat": 5, "dx": 2, "loot": {"coins": 40, "items": {"ember": 1}}},
		{"t": "door", "x": 144, "to": "rootways", "id": "whisperwood_down", "spawn": "rootways_up", "label": "Descend into the Rootways", "flag": "gate_open", "dir": "down"},
		{"t": "sign", "x": 164, "text": "East: Rainmoor Road. It never stops raining there."},
	],
}
