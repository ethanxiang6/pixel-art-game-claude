extends RefCounted
## NPC definitions, daily schedules and dialogue trees.
##
## schedule: the first entry whose hour range [from, to) contains the clock decides where the NPC is.
##   No match means they are at home (not present anywhere).
## dialogue "start": ordered [condition, node] pairs, first true condition wins.
##   Conditions (join with " & "): flag:x  !flag:x  quest:id:none|active|done  stage:id:n  has:item:n
##   Actions ("do"): flag:x  quest:id  advance:id  give:item:n  take:item:n  coins:n  shop:id  upgrade

const NPCS := {
	"elder": {"name": "Elder Maren", "sheet": "elder", "dialogue": "elder",
		"schedule": [{"h": [7, 19], "area": "village", "x": 30}, {"h": [19, 22], "area": "village", "x": 94}]},
	"merchant": {"name": "Pell", "sheet": "merchant", "dialogue": "merchant",
		"schedule": [{"h": [8, 18], "area": "village", "x": 36}, {"h": [18, 22], "area": "village", "x": 97}]},
	"smith": {"name": "Brakka", "sheet": "smith", "dialogue": "smith",
		"schedule": [{"h": [6, 20], "area": "village", "x": 66}]},
	"stablehand": {"name": "Tobin", "sheet": "stablehand", "dialogue": "stablehand",
		"schedule": [{"h": [6, 21], "area": "village", "x": 110}]},
	"fisher": {"name": "Odo", "sheet": "fisher", "dialogue": "fisher",
		"schedule": [{"h": [5, 13], "area": "lakeside", "x": 22, "up": 3}, {"h": [13, 22], "area": "village", "x": 89}]},
	"cook": {"name": "Hana", "sheet": "cook", "dialogue": "cook",
		"schedule": [{"h": [0, 24], "area": "rainmoor", "x": 44}]},
	"guard": {"name": "Gate Guard", "sheet": "guard", "dialogue": "guard",
		"schedule": [{"h": [0, 24], "area": "emberfall", "x": 92}]},
	"villager_a": {"name": "Wren", "sheet": "villager_a", "dialogue": "villager_a",
		"schedule": [{"h": [7, 12], "area": "village", "x": 52}, {"h": [12, 17], "area": "village", "x": 40}, {"h": [17, 21], "area": "village", "x": 90}]},
	"villager_b": {"name": "Aldous", "sheet": "villager_b", "dialogue": "villager_b",
		"schedule": [{"h": [9, 15], "area": "village", "x": 80}, {"h": [15, 22], "area": "village", "x": 99}]},
}

const DIALOGUES := {
	"elder": {
		"start": [
			["quest:wardens_road:done & released:4", "after_four"],
			["quest:wardens_road:done & released:1", "after_one"],
			["quest:wardens_road:done", "after"],
			["stage:wardens_road:2", "road_go"],
			["stage:wardens_road:1 & has:ember:2", "road_turnin"],
			["stage:wardens_road:1", "road_missing"],
			["quest:wardens_road:active", "road_wait"],
			["quest:slime_trouble:done", "road_offer"],
			["stage:slime_trouble:1", "slime_turnin"],
			["quest:slime_trouble:active", "slime_wait"],
			["", "intro"],
		],
		"nodes": {
			"intro": {"text": ["She looks at you for rather longer than is polite. At the helm, mostly. At the buckles.",
					"Elder Maren: Ah. A knight on the old road. We have not seen one since the Wardens sealed the passes. ...Forgive me. You put me in mind of someone.",
					"Elder Maren: I am Maren, elder of Brindlewick. If you mean to help this kingdom, start small: the meadow west of here is thick with slimes. You were always... a knight is always better for having something to do."],
				"choices": [{"text": "I will clear them.", "do": ["quest:slime_trouble"], "goto": "accept"}, {"text": "Not now."}]},
			"accept": {"text": "Four should thin them out. Come back when it is done."},
			"slime_wait": {"text": "The slimes still trouble Greenhollow. Four of them, west of here."},
			"slime_turnin": {"do": ["advance:slime_trouble"],
				"text": ["The meadow is quiet again. You have our thanks, and a little coin.",
					"Tobin at the stable has a mare that needs a rider. Speak with him. And come see me again when you are ready for the road east."]},
			"road_offer": {"text": ["The eastern road ends at Emberfall Gate. A Warden sealed it, and the guard opens it only for one who carries a sigil.",
					"I can forge one, but it needs the cold fire of wisps. They drift along Rainmoor Road, past Whisperwood."],
				"choices": [{"text": "I will bring the embers.", "do": ["quest:wardens_road"], "goto": "road_accept"}, {"text": "Later."}]},
			"road_accept": {"text": "Two embers. Mind the bandits on the moor."},
			"road_wait": {"text": "Two wisp embers from Rainmoor, and the sigil is yours."},
			"road_missing": {"text": "You had the embers, did you not? Bring two and I will forge the sigil."},
			"road_turnin": {"do": ["take:ember:2", "give:sigil:1", "advance:wardens_road"],
				"text": ["Cold fire. Yes, this will do.", "Here. The Warden's Sigil. Show it to the guard at Emberfall and the gate will open."]},
			"road_go": {"text": "Take the sigil to the guard at Emberfall, east beyond the moor."},
			"after": {"text": "The gate stands open. Whatever waits beyond, go carefully, knight."},
			"after_one": {"text": ["You have been remembering. No, do not tell me which. I can see it in how you are standing.",
					"Was it a good one, the one that came back? ...Good. They were mostly good ones. I should know."]},
			"after_four": {"text": ["Four of them. You have never managed four. Listen to me: sit by the fire tonight, the square one, where people can see you.",
					"Whatever you find, on whatever road Corwin has been muttering about: I did the only thing I could think of. That is all the defence I have, and I have had thirty years to find a better one."]},
		},
	},
	"stablehand": {
		"start": [["flag:has_horse", "after"], ["stage:steady_mount:1 & has:berry:3", "turnin"], ["quest:steady_mount:active", "wait"], ["", "intro"]],
		"nodes": {
			"intro": {"text": ["Easy, girl. Oh! A knight. This mare has been restless since her last rider left.",
					"She will follow anyone who brings her brambleberries. Three ought to win her over."],
				"choices": [{"text": "I will find some.", "do": ["quest:steady_mount"], "goto": "accept"}, {"text": "Maybe later."}]},
			"accept": {"text": "They grow on the bushes out in the meadow."},
			"wait": {"text": "Three brambleberries. She can smell them a mile off."},
			"turnin": {"do": ["take:berry:3", "advance:steady_mount"],
				"text": ["Look at that, she likes you already.", "She is yours. Whistle with [{k:mount}] and she will come running."]},
			"after": {"text": "She looks happy. Treat her well."},
		},
	},
	"merchant": {
		"start": [["", "shop"]],
		"nodes": {"shop": {"text": "Tonics, berries, odds and ends. Have a look.",
			"choices": [{"text": "Show me your wares.", "do": ["shop:merchant"]}, {"text": "Just passing."}]}},
	},
	"smith": {
		"start": [["", "forge"]],
		"nodes": {"forge": {"text": "Bring me scrap and coin and I will make that steel sing.",
			"choices": [{"text": "Improve my gear.", "do": ["upgrade"]}, {"text": "Not today."}]}},
	},
	"fisher": {
		"start": [["quest:perch_supper:done", "after"], ["stage:perch_supper:1 & has:fish:2", "turnin"], ["quest:perch_supper:active", "wait"], ["", "intro"]],
		"nodes": {
			"intro": {"text": ["Quiet, quiet. You will scare the perch.",
					"The fishing spot is at the end of the Stillwater dock. Cast with [{k:interact}] and strike the moment the float dips.",
					"Tell you what: catch me two perch for supper and I will make it worth your while."],
				"choices": [{"text": "Two perch. Done.", "do": ["quest:perch_supper"]}, {"text": "Another time."}]},
			"wait": {"text": "Two perch. Strike when the float dips, not before."},
			"turnin": {"do": ["take:fish:2", "advance:perch_supper"], "text": "Fine fish! Here, some coin, and one I grilled earlier."},
			"after": {"text": "Dawn is the best hour. The carp shine gold then."},
		},
	},
	"cook": {
		"start": [["stage:missing_broth:1 & has:mushroom:2", "turnin"], ["quest:missing_broth:active", "wait"], ["quest:missing_broth:done", "shop"], ["", "intro"]],
		"nodes": {
			"intro": {"text": ["Come in out of the rain. Sit, sit.",
					"I would feed you properly, but bandits took my capshrooms and the broth is thin. Bring me two from Whisperwood?"],
				"choices": [{"text": "I will find some.", "do": ["quest:missing_broth"], "goto": "accept"},
					{"text": "Just a bowl, please.", "do": ["shop:ramen"]}, {"text": "Not now."}]},
			"accept": {"text": "Bless you. They grow in the shade under the big trees."},
			"wait": {"text": "Two capshrooms, knight. The broth is waiting.",
				"choices": [{"text": "A bowl, please.", "do": ["shop:ramen"]}, {"text": "I will be back."}]},
			"turnin": {"do": ["take:mushroom:2", "advance:missing_broth"], "text": "Now that is a broth. Two bowls, on the house."},
			"shop": {"text": "Hot ramen, best on the moor.",
				"choices": [{"text": "A bowl, please.", "do": ["shop:ramen"]}, {"text": "Not now."}]},
		},
	},
	"guard": {
		"start": [["flag:gate_open", "open"], ["stage:wardens_road:2 & has:sigil:1", "turnin"], ["", "closed"]],
		"nodes": {
			"closed": {"text": "Halt. Emberfall Gate is sealed by order of the Warden. None pass without a sigil."},
			"turnin": {"do": ["advance:wardens_road"],
				"text": ["That sigil... Maren's work. Then it is true, a knight walks the road again.",
					"The gate is open. The first Warden holds the pass beyond. Steel yourself."]},
			"open": {"text": "The gate stands open. May your blade hold."},
		},
	},
	"villager_a": {"start": [["", "a"]], "nodes": {"a": {"text": "The lanterns come on at dusk. Prettiest hour in Brindlewick."}}},
	"villager_b": {"start": [["", "a"]], "nodes": {"a": {"text": "They say the castle on the mountain used to ring bells you could hear from here."}}},
	"gate": {"start": [["", "a"]], "nodes": {"a": {"text": "An iron portcullis, cold to the touch. The guard may know how it opens."}}},
}
