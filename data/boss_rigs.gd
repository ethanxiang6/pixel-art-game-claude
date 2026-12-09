class_name BossRigs
## How each boss stands, moves and idles. The art generator exports every boss as separate, pivoted
## layers (tools/art/bosses_*.py); this file says what those layers do when nothing else is asking.
##
## move: "walk" (stomps toward you, legs lifting), "float" (drifts and leans), "creep" (slow, rumbling).
## keep: how far to one side of the player the boss tries to stand.
## idle: layer -> [[kind, amount, speed, phase], ...]. kind: "rot" (degrees), "x" / "y" (pixels),
##   "sy" (breathing: the layer swells by this share of its height), "spin" (turns for ever, radians a second).
## rest / poses: layer -> [rotation in degrees, x, y]. Poses are blended over the rest pose.
##   Keys may be a layer base ("arm": both sides, mirrored), one side ("arm_l") or a prefix ("tendril*").
##   For mirrored pairs the numbers describe the left one: positive rotation raises a left arm or wing.
## track: layer -> [x reach, y reach]: it leans toward the knight (a head, a pupil).
## blink: layer -> [0, x, y]: where it goes for the instant of a blink (eyelids).
## Soft layers (cloth, chains, tails, wingtips) swing on springs by themselves; that is set in the art.
## The only pose kept here is "roar" (waking, and turning enraged). Every attack's own body language
## lives beside the attack, in the POSES of that boss's move set (src/bosses/moves).

const RIGS := {
	"hollow_king": {"move": "still", "speed": 0.0, "keep": 0.0,
		"idle": {"hand_m": [["rot", 1.2, 6.0, 0.0]], "hand_h": [["rot", 0.4, 0.7, 0.0]], "head": [["y", 1.2, 0.5, 0.0]], "body": [["sy", 0.008, 0.5, 0.0]],
			"key": [["rot", 0.8, 0.5, 0.0]], "frost": [["sy", 0.01, 0.4, 0.0]]},
		"rest": {"head": [0, 0, 6], "hand_m": [-4, 0, 0], "hand_h": [-1, 0, 0]},
		"track": {"head": [3.0, 0.0]},
		"poses": {"roar": {"head": [-6, 0, -10], "arm": [10, 0, -4], "body": [0, 0, -3], "pendulum": [14, 0, 0], "hand_m": [-12, 0, 0]}}},
	"white_death": {"move": "walk", "speed": 34.0, "keep": 190.0, "walk": [10.0, 4.0, 2.2],
		"idle": {"head": [["y", 2.0, 1.1, 0.0], ["rot", 1.2, 0.6, 0.0]], "back": [["sy", 0.014, 1.1, 0.0]], "horn": [["rot", 1.0, 1.1, 0.6]],
			"jaw": [["y", 1.8, 1.7, 0.0]], "leg": [["sy", 0.008, 1.1, 0.5]]},
		"rest": {"jaw": [0, 0, -14]},
		"track": {"head": [9.0, 3.0]},
		"poses": {"roar": {"head": [0, 0, -14], "jaw": [0, 0, 10], "horn": [5, 0, 0], "leg": [-3, 0, -8], "spines": [0, 0, -4]}}},
	"mountain_maw": {"move": "creep", "speed": 14.0, "keep": 240.0,
		"idle": {"body": [["sy", 0.008, 0.8, 0.0]], "brow": [["rot", 1.5, 0.7, 0.0]], "jaw": [["y", 2.0, 0.8, 0.5]], "rock": [["y", 6.0, 0.9, 0.0], ["rot", 5.0, 0.6, 1.0]],
			"fire": [["sy", 0.03, 2.3, 0.0]], "crown": [["rot", 0.6, 0.8, 0.0]]},
		"rest": {"jaw": [0, 0, -30]},
		"poses": {"roar": {"jaw": [0, 0, 14], "brow": [10, 0, -8], "rock": [0, 0, -16], "crown": [0, 0, -4]}}},
	"last_titan": {"move": "walk", "speed": 28.0, "keep": 200.0, "walk": [12.0, 6.0, 1.5],
		"idle": {"arm": [["rot", 1.5, 0.9, 0.0]], "fore": [["rot", 2.0, 0.9, 0.7]], "head": [["y", 1.5, 0.8, 0.0], ["rot", 1.0, 0.5, 0.0]],
			"body": [["sy", 0.008, 0.9, 0.0]], "shoulder": [["y", 1.0, 0.9, 0.3]], "club": [["rot", 2.0, 0.7, 0.0]]},
		"track": {"head": [5.0, 2.0]},
		"poses": {"roar": {"arm": [26, 0, -6], "fore": [20, 0, 0], "head": [0, 0, -8], "shoulder": [6, 0, -5], "club": [-14, 0, 0]}}},
	"bell_keeper": {"move": "walk", "speed": 30.0, "keep": 170.0, "walk": [12.0, 5.0, 1.8],
		"idle": {"head": [["y", 2.0, 0.9, 0.0]], "arm": [["rot", 2.0, 0.9, 0.5]], "fore": [["rot", 2.5, 0.9, 1.1]], "body": [["sy", 0.012, 0.9, 0.0]],
			"jaw": [["y", 1.5, 1.4, 0.0]], "horn": [["rot", 0.8, 0.9, 0.2]]},
		"rest": {"jaw": [0, 0, -8]},
		"track": {"head": [6.0, 2.0]},
		"poses": {"roar": {"head": [0, 0, -8], "jaw": [0, 0, 10], "arm": [30, 0, -8], "fore": [26, 0, 0], "bell": [0, 0, 6]}}},
	"sun_tyrant": {"move": "walk", "speed": 30.0, "keep": 180.0, "walk": [10.0, 5.0, 1.7],
		"idle": {"crown": [["spin", 0.25, 0.0, 0.0]], "head": [["y", 1.5, 0.9, 0.0]], "arm": [["rot", 1.5, 0.9, 0.0]], "fore": [["rot", 2.0, 0.9, 0.6]],
			"body": [["sy", 0.01, 0.9, 0.0]], "spear": [["rot", 1.0, 0.8, 0.0]]},
		"track": {"head": [5.0, 2.0]},
		"poses": {"roar": {"arm": [44, 0, -10], "fore": [30, 0, 0], "head": [0, 0, -8], "spear": [-10, 0, 0]}}},
	"world_eater": {"move": "creep", "speed": 18.0, "keep": 200.0,
		"idle": {"head": [["x", 7.0, 0.8, 0.0], ["rot", 2.0, 0.7, 0.0], ["y", 3.0, 1.1, 0.0]], "neck": [["x", 3.0, 0.8, 0.4]], "fang": [["rot", 3.0, 1.4, 0.0]],
			"jaw": [["y", 2.0, 1.3, 0.0]], "coil": [["sy", 0.012, 0.6, 0.0]]},
		"rest": {"jaw": [0, 0, -8], "fang": [-10, 0, 0]},
		"track": {"head": [12.0, 4.0]},
		"poses": {"roar": {"head": [0, 0, -22], "jaw": [0, 0, 12], "fang": [26, 0, 0], "neck": [0, 0, -8]}}},
	"crimson_wyrm": {"move": "walk", "speed": 30.0, "keep": 200.0, "walk": [12.0, 4.0, 1.8],
		"idle": {"wing": [["rot", 3.0, 1.2, 0.0]], "head": [["y", 2.0, 1.0, 0.0], ["rot", 1.5, 0.6, 0.0]], "jaw": [["y", 2.0, 1.5, 0.0]],
			"body": [["sy", 0.014, 1.0, 0.0]], "horn": [["rot", 0.8, 1.0, 0.4]], "maw": [["sy", 0.03, 2.2, 0.0]]},
		"rest": {"jaw": [0, 0, -24]},
		"track": {"head": [9.0, 3.0]},
		"poses": {"roar": {"wing": [24, 0, -12], "head": [0, 0, -12], "jaw": [0, 0, 12], "leg": [-3, 0, -6]}}},
	"abyssal_eye": {"move": "float", "speed": 34.0, "keep": 60.0,
		"idle": {"tent": [["rot", 5.0, 0.9, 0.0]], "tusk": [["rot", 3.0, 1.0, 0.0]], "body": [["sy", 0.012, 0.8, 0.0]], "lid_u": [["y", 2.0, 0.7, 0.0]], "lid_d": [["y", 1.5, 0.7, 1.5]],
			"tendril0": [["rot", 6.0, 1.1, 0.0]], "tendril1": [["rot", 6.0, 1.1, 0.8]], "tendril2": [["rot", 6.0, 1.1, 1.6]],
			"tendril3": [["rot", 6.0, 1.1, 2.4]], "tendril4": [["rot", 6.0, 1.1, 3.2]]},
		"track": {"pupil": [26.0, 8.0], "eye": [4.0, 2.0]},
		"blink": {"lid_u": [0, 0, 44], "lid_d": [0, 0, -38]},
		"poses": {"roar": {"tent": [30, 0, -6], "tendril*": [0, 0, 8], "lid_u": [0, 0, -14], "lid_d": [0, 0, 10], "tusk": [14, 0, 0]}}},
	"fallen_seraph": {"move": "float", "speed": 55.0, "keep": 90.0,
		"idle": {"wing_u": [["rot", 4.0, 1.6, 0.0]], "wing_m": [["rot", 5.0, 1.6, 0.5]], "wing_d": [["rot", 5.0, 1.6, 1.0]], "halo": [["y", 3.0, 1.3, 0.0]],
			"head": [["y", 1.2, 1.0, 0.0]], "arm": [["rot", 2.0, 1.0, 0.0]], "fore": [["rot", 2.5, 1.0, 0.6]], "body": [["sy", 0.01, 1.0, 0.0]], "leg": [["rot", 1.5, 0.9, 0.3]]},
		"track": {"head": [3.0, 1.0]},
		"poses": {"roar": {"arm": [50, 0, 0], "fore": [30, 0, 0], "wing_u": [22, 0, -6], "wing_m": [18, 0, 0], "wing_d": [-16, 0, 0], "halo": [0, 0, -10], "head": [0, 0, -3]}}},
	"thousand_handed": {"move": "float", "speed": 40.0, "keep": 70.0,
		"idle": {"arm_a": [["rot", 4.0, 1.1, 0.0]], "arm_b": [["rot", 5.0, 1.3, 1.0]], "arm_c": [["rot", 6.0, 0.9, 2.0]],
			"fore_a": [["rot", 7.0, 1.4, 0.3]], "fore_b": [["rot", 8.0, 1.2, 1.4]], "fore_c": [["rot", 7.0, 1.0, 2.5]],
			"head": [["y", 2.0, 1.0, 0.0], ["rot", 1.5, 0.5, 0.0]], "disc": [["sy", 0.006, 0.5, 0.0]], "body": [["sy", 0.01, 1.0, 0.0]]},
		"track": {"head": [3.0, 1.0]},
		"poses": {"roar": {"arm_a": [30, 0, 0], "arm_b": [0, 0, 0], "arm_c": [-30, 0, 0], "fore_a": [40, 0, 0], "fore_b": [30, 0, 0], "fore_c": [-30, 0, 0], "head": [0, 0, -6]}}},
	"rootmother": {"move": "creep", "speed": 16.0, "keep": 210.0,
		"idle": {"arm": [["rot", 3.0, 0.9, 0.0]], "fore": [["rot", 4.0, 0.9, 0.7]], "head": [["y", 1.5, 0.9, 0.0], ["rot", 1.5, 0.5, 0.0]],
			"body": [["sy", 0.01, 0.8, 0.0]], "root": [["rot", 1.5, 0.7, 0.0]]},
		"track": {"head": [5.0, 2.0]},
		"poses": {"roar": {"arm": [40, 0, -10], "fore": [30, 0, 0], "head": [0, 0, -8], "root": [8, 0, 0], "crown": [0, 0, -6]}}},
	"storm_herald": {"move": "float", "speed": 60.0, "keep": 110.0,
		"idle": {"wing": [["rot", 7.0, 2.2, 0.0]], "wingtip": [["rot", 9.0, 2.2, -0.7]], "leg": [["rot", 3.0, 1.3, 0.0]], "head": [["y", 2.0, 1.2, 0.0], ["rot", 2.0, 0.7, 0.0]],
			"body": [["sy", 0.012, 2.2, 0.0]], "beak": [["y", 1.0, 1.6, 0.0]]},
		"track": {"head": [6.0, 3.0]},
		"poses": {"roar": {"wing": [30, 0, -10], "wingtip": [24, 0, 0], "head": [0, 0, -10], "beak": [0, 0, 8], "leg": [-12, 0, 0], "crest": [0, 0, -6]}}},
}
