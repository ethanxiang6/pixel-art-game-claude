extends RefCounted

const DEF := {
	"title": "Brindlewick", "region": "meadow", "height": 17, "safe": true,
	"left": "meadow", "right": "whisperwood",
	"terrain": [[12, 4], [40, 5], [6, 6], [30, 5], [32, 5], [10, 4]],
	"cobble": [[13, 119]],
	"things": [
		{"t": "waystone", "x": 103, "id": "way_village"},
		{"t": "start", "x": 8},
		{"t": "prop", "name": "house0", "x": 23, "back": true}, {"t": "prop", "name": "house1", "x": 46, "back": true},
		{"t": "prop", "name": "house2", "x": 76, "back": true}, {"t": "prop", "name": "house0", "x": 106, "back": true},
		{"t": "prop", "name": "stall0", "x": 36, "back": true},
		{"t": "prop", "name": "forge", "x": 64, "back": true}, {"t": "prop", "name": "anvil", "x": 68},
		{"t": "prop", "name": "lantern", "x": 15, "light": true}, {"t": "prop", "name": "lantern", "x": 31, "light": true},
		{"t": "prop", "name": "lantern", "x": 59, "light": true}, {"t": "prop", "name": "lantern", "x": 86, "light": true},
		{"t": "prop", "name": "lantern", "x": 100, "light": true}, {"t": "prop", "name": "lantern", "x": 117, "light": true},
		{"t": "prop", "name": "barrel", "x": 40}, {"t": "prop", "name": "crate", "x": 41}, {"t": "prop", "name": "crate", "x": 61},
		{"t": "prop", "name": "barrel", "x": 113}, {"t": "prop", "name": "fence", "x": 114}, {"t": "prop", "name": "fence", "x": 116},
		{"t": "campfire", "x": 93, "id": "village_camp"},
		{"t": "sign", "x": 11, "text": "Brindlewick. Smith, market and stable. Rest by the square fire."},
		{"t": "read", "id": "maren_chair", "prop": "maren_chair", "x": 19, "label": "Look", "tip": 50, "when": "!flag:year_turned"},
		{"t": "read", "id": "maren_chair", "prop": "maren_chair_lit", "x": 19, "label": "Look", "tip": 50, "light": true, "when": "flag:year_turned"},
		{"t": "sign", "x": 121, "text": "East: Whisperwood. Beware archers in the trees."},
	],
}
