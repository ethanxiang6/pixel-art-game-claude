extends RefCounted
## Enemy stats. ai: "hop" (contact damage), "melee" (telegraphed swing), "ranged" (keeps distance and shoots).

const ENEMIES := {
	"slime": {"sheet": "slime", "hp": 26, "dmg": 8, "speed": 42.0, "sight": 120.0, "size": [16, 12], "ai": "hop",
		"coins": [2, 5], "drops": [["slime_gel", 0.6]]},
	"moss_slime": {"sheet": "moss_slime", "hp": 44, "dmg": 12, "speed": 48.0, "sight": 140.0, "size": [16, 12], "ai": "hop",
		"coins": [4, 8], "drops": [["slime_gel", 0.7], ["mushroom", 0.25]]},
	"bandit": {"sheet": "bandit", "hp": 60, "dmg": 16, "speed": 58.0, "sight": 170.0, "size": [12, 48], "ai": "melee",
		"contact": false, "swing": {"windup": 0.42, "active": 0.16, "total": 0.95}, "coins": [8, 14], "drops": [["scrap", 0.55]]},
	"archer": {"sheet": "archer", "hp": 36, "dmg": 11, "speed": 46.0, "sight": 230.0, "size": [12, 48], "ai": "ranged",
		"contact": false, "range": 180.0, "shot": {"anim": "arrow", "speed": 230.0, "windup": 0.5, "frame": 3},
		"coins": [6, 12], "drops": [["scrap", 0.3], ["herb", 0.3]]},
	"wisp": {"sheet": "wisp", "hp": 22, "dmg": 10, "speed": 38.0, "sight": 210.0, "size": [14, 14], "ai": "ranged",
		"flying": true, "range": 150.0, "shot": {"anim": "orb", "speed": 120.0, "windup": 0.45},
		"coins": [5, 10], "drops": [["ember", 0.6]]},
}
