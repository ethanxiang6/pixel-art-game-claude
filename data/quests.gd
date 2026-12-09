extends RefCounted
## Quest stages advance automatically for "kill" and "have"; "talk" stages are advanced by dialogue actions.

const QUESTS := {
	"slime_trouble": {
		"title": "Slime Trouble",
		"stages": [
			{"text": "Clear slimes from Greenhollow Meadow", "type": "kill", "target": "slime", "n": 4},
			{"text": "Return to Elder Maren in Brindlewick", "type": "talk"},
		],
		"reward": {"coins": 40, "items": {"tonic": 2}},
	},
	"steady_mount": {
		"title": "A Steady Mount",
		"stages": [
			{"text": "Bring Tobin brambleberries for the mare", "type": "have", "item": "berry", "n": 3},
			{"text": "Give the berries to Tobin at the stable", "type": "talk"},
		],
		"reward": {"flags": ["has_horse"]},
	},
	"wardens_road": {
		"title": "The Sealed Road",
		"stages": [
			{"text": "Gather wisp embers on Rainmoor Road", "type": "have", "item": "ember", "n": 2},
			{"text": "Bring the embers to Elder Maren", "type": "talk"},
			{"text": "Show the sigil to the guard at Emberfall", "type": "talk"},
		],
		"reward": {"coins": 80, "flags": ["gate_open"]},
	},
	"perch_supper": {
		"title": "Supper for Odo",
		"stages": [
			{"text": "Catch river perch at Stillwater Shore", "type": "have", "item": "fish", "n": 2},
			{"text": "Bring the perch to Odo", "type": "talk"},
		],
		"reward": {"coins": 30, "items": {"grilled_fish": 1}},
	},
	"missing_broth": {
		"title": "Missing Broth",
		"stages": [
			{"text": "Find capshrooms in Whisperwood", "type": "have", "item": "mushroom", "n": 2},
			{"text": "Bring the capshrooms to Hana", "type": "talk"},
		],
		"reward": {"items": {"ramen": 2}},
	},
}
