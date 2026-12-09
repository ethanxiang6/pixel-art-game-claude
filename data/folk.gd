class_name Folk
## The people who fill out the world: eight townsfolk in each of the nine towns, a scout camped by
## every boss gate, travellers at roadside fires, and a few regulars elsewhere. None of them give
## quests; they keep schedules, wander, and say things that are sometimes useful.
##
## Each town row is [name, role]. A role sets the sprite, where the person stands through the day
## (as a share of the town's width, or relative to the square's fire), how far they stroll, and a few
## lines of their own; the rest of what they say comes from the town's pool below.

const TOWNS := {
	"village": {"w": 130, "fire": 93, "gates": [13, 119], "tint": "", "people": [
		["Hob", "guard_l"], ["Tansy", "guard_r"], ["Bram", "worker_a"], ["Elsie", "worker_b"],
		["Old Corwin", "elder"], ["Marla", "pilgrim"], ["Fenn the Fiddler", "bard"], ["Pip", "youth"]]},
	"aurelle": {"people": [
		["Sir Aldric", "guard_l"], ["Dame Ysa", "guard_r"], ["Garrow", "worker_a"], ["Linnet", "worker_b"],
		["Mother Edda", "elder"], ["Brother Tam", "pilgrim"], ["Lark the Minstrel", "bard"], ["Jory", "youth"]]},
	"hrimhold": {"people": [
		["Hakon", "guard_l"], ["Ingrid", "guard_r"], ["Torvald", "worker_a"], ["Sif", "worker_b"],
		["Grandmother Asa", "elder"], ["Bjarni", "pilgrim"], ["Eyvind Skald", "bard"], ["Runa", "youth"]]},
	"tal_oasis": {"people": [
		["Kadir", "guard_l"], ["Samira", "guard_r"], ["Yusuf", "worker_a"], ["Leila", "worker_b"],
		["Old Farid", "elder"], ["Zahra", "pilgrim"], ["Tariq the Singer", "bard"], ["Nour", "youth"]]},
	"deepforge": {"people": [
		["Durgan", "guard_l"], ["Hilde", "guard_r"], ["Korin", "worker_a"], ["Brenna", "worker_b"],
		["Elder Olm", "elder"], ["Tuck", "pilgrim"], ["Rasp the Piper", "bard"], ["Mica", "youth"]]},
	"skyhaven": {"people": [
		["Zephyr", "guard_l"], ["Alis", "guard_r"], ["Corin", "worker_a"], ["Wrenna", "worker_b"],
		["Old Gale", "elder"], ["Finch", "pilgrim"], ["Nimbus the Bard", "bard"], ["Kite", "youth"]]},
	"astral_court": {"people": [
		["Cassiel", "guard_l"], ["Liora", "guard_r"], ["Oriel", "worker_a"], ["Sela", "worker_b"],
		["Elder Amriel", "elder"], ["Tavi", "pilgrim"], ["Ilyth the Cantor", "bard"], ["Miri", "youth"]]},
	"brimhold": {"people": [
		["Scar", "guard_l"], ["Emba", "guard_r"], ["Cole", "worker_a"], ["Sinda", "worker_b"],
		["Old Char", "elder"], ["Flint", "pilgrim"], ["Smolder the Drummer", "bard"], ["Ashlyn", "youth"]]},
	"last_lantern": {"people": [
		["Hush", "guard_l"], ["Vesper", "guard_r"], ["Morrow", "worker_a"], ["Dim", "worker_b"],
		["Old Gloam", "elder"], ["Tallow", "pilgrim"], ["Echo", "bard"], ["Moth", "youth"]]},
}

## Brindlewick's people wear its nine original sheets; everywhere else a look is folk_<town>_<kind>.
const VILLAGE_LOOKS := {"guard": "guard", "man": "villager_b", "woman": "villager_a", "elder": "fisher", "youth": "stablehand"}

## role -> which of the town's shared looks (man, woman, elder, youth, guard), speed, and a schedule
## of [from hour, to hour, place, stroll radius in tiles]. People are not all different: a town has
## five looks and its townsfolk share them.
## place: a number below 1 is a share of the town's width; "gl"/"gr" are the gates; "f+3" is the fire plus 3.
const ROLES := {
	"guard_l": {"sheet": "guard", "speed": 26.0, "slots": [[0, 24, "gl", 4]]},
	"guard_r": {"sheet": "guard", "speed": 26.0, "slots": [[0, 24, "gr", 4]]},
	"worker_a": {"sheet": "man", "speed": 30.0, "slots": [[6, 18, 0.22, 5], [18, 22, "f-7", 1]]},
	"worker_b": {"sheet": "woman", "speed": 30.0, "slots": [[7, 18, 0.8, 5], [18, 23, "f+8", 1]]},
	"elder": {"sheet": "elder", "speed": 18.0, "slots": [[8, 17, 0.38, 2], [17, 21, "f-4", 0]]},
	"pilgrim": {"sheet": "woman", "speed": 30.0, "slots": [[9, 21, 0.64, 10]]},
	"bard": {"sheet": "man", "speed": 28.0, "slots": [[15, 24, "f+5", 1]]},
	"youth": {"sheet": "youth", "speed": 46.0, "slots": [[8, 19, 0.5, 16]]},
}

const ROLE_LINES := {
	"guard_l": ["Keep your blade sheathed inside the walls.", "Swing at a man in the middle of his blow and you only bleed for it. Step out, let him miss, then answer.",
		"Rest at the fire before you head out. Mind, whatever you felled will be back."],
	"guard_r": ["Road is clear as far as I can see. Which is not far.", "Roll through a blow, not away from it. You come out with your wind back and a harder strike in hand.",
		"If you fall out there, you wake at the last fire you rested by."],
	"worker_a": ["Sticks under the trees, gravel by the water. That is all an arrow needs.",
		"My back aches, but the work will not do itself.", "The smith can make good steel better. Five times, no more."],
	"worker_b": ["Cook what you gather at any fire. A hot meal mends more than a raw one.",
		"Long day. Ask me again after supper.", "Loot left on the ground does not wait for you. Pick it up."],
	"elder": ["I have seen more winters than this town has stones.", "Sit a while. The road will still be there.",
		"Wear four pieces alike and the armour answers you. Old soldiers know it."],
	"pilgrim": ["I touch every waystone I pass. You never know when you will want to come back.",
		"The merchants sell maps. Cheaper than getting lost.", "They say there are lands above the clouds and lands below the roots."],
	"bard": ["I am writing a song about a knight. It needs an ending.", "Twelve great beasts, twelve verses. I have the tune for six.",
		"Stay for the next song? No? Everyone is a critic."],
	"youth": ["Is that a real sword? Can I hold it? No? Fine.", "I am going to be a knight too. Or a baker.",
		"I saw a chest nobody else can see. Honest!"],
}

const TOWN_LINES := {
	"village": ["Elder Maren knows more than she lets on.", "Tobin's mare will follow anyone with brambleberries.",
		"Odo fishes the Stillwater at dawn. Says the carp shine gold then.", "The lanterns come on at dusk. Prettiest hour in Brindlewick.",
		"East through Whisperwood the rain never stops.", "There is a hole under the Whisperwood roots. Leads somewhere deep, they say."],
	"aurelle": ["Welcome to Aurelle. Mind the Castellan, he has no patience.", "The undercroft lift goes all the way down to Deepforge.",
		"Archivist Lune keeps asking about a stair in the Golden Vale.", "A titan walks the Cinder March, far to the east. With a tower for a club!",
		"The crown pays well for cleared roads.", "Past the Vale the old ruins have gone green. Something big lives there."],
	"hrimhold": ["Winter does not end here. You get used to it.", "The White Death took my brother's whole hunting party.",
		"Jarl Sigrun opens the Frozen Keep for no one. Almost no one.", "Frost shards keep meat fresh. And keep the seal shut.",
		"South and east the snow gives way to a lake. Good fishing.", "Mind the raiders' blades. The cold gets into the wound."],
	"tal_oasis": ["Water is life. Guard yours.", "The Sun Tyrant was a king once. Now he only burns.",
		"Isra speaks to the sun. Sometimes it answers.", "East of the Sunscar the ground itself is cinders.",
		"Jump his beam. That is what the survivors say.", "Sun glass fetches a fine price, if the wisps let you keep it."],
	"deepforge": ["No sun down here. We keep time by the forge bells.", "The Bell Keeper's toll will drop you where you stand. Jump the wave.",
		"Borik guards the shaft to Cinderdeep. Earn his trust.", "The Crystal Veins hum if you listen.",
		"Ysolde has a book about a serpent that ate a kingdom.", "The lift to Aurelle runs day and night."],
	"skyhaven": ["Do not look down. That is the first rule.", "Harpies steal the washing. And the occasional goat.",
		"Aeris reads the storm like a book.", "Above the storm there is a gate of gold. I have seen it glint.",
		"Feathers from the high winds light the way up.", "The stair down takes six hours. Use the waystone."],
	"astral_court": ["Speak softly. The Court is listening.", "He was the best of us, before he fell.",
		"The halo broke into shards. The guards carry the pieces.", "Beyond the Halo Fields the light just stops.",
		"Something under the eclipse counts on a thousand fingers.", "Auriel's work is the finest you will ever wear."],
	"brimhold": ["Mind the heat. And the imps. Mostly the imps.", "The Wyrm sleeps with a king's sword in its back.",
		"Old Garrick mined that mountain before it woke up.", "Brimstone keeps the hearths lit. Kessa always needs more.",
		"There is a stair past the Magma Shelf nobody takes twice.", "Fire cannot touch the one who carries a wyrm's heart."],
	"last_lantern": ["Keep close to the light.", "The Lamplighter has not slept in years.",
		"Shades walk the Span. You will not see them until they are on you.", "It has been watching since before there was light.",
		"The dark eats sound first. Then everything else.", "If the lantern ever goes out, run."],
}

## What the scout camped outside each boss gate has worked out.
const BOSS_HINTS := {
	"white_death": ["It charges the length of the keep. Roll through it, do not run.", "Ice falls where the ground glitters. Keep moving."],
	"last_titan": ["When the tower goes up, be somewhere else.", "The shockwave runs both ways along the ground. Jump it."],
	"sun_tyrant": ["His beam comes at chest height. Jump.", "Pillars of light fall where you stood. So do not stand."],
	"bell_keeper": ["When the bell swings, jump. The toll stuns whoever it touches.", "It is slow. Punish it after a slam."],
	"world_eater": ["Nobody has come back out. I only count who goes in.", "It rears before it lunges. That is all I know."],
	"thousand_handed": ["The orbs follow you. Lead them into the ground.", "It calls bats when it is bored. Kill them quickly."],
	"crimson_wyrm": ["Its fire rolls along the floor. Jump the wave.", "When the jaw snaps shut, it is about to charge."],
	"mountain_maw": ["Rocks fall where the ground glows. Watch your feet.", "It is a mountain. Be patient with it."],
	"fallen_seraph": ["The sword comes down where you stand. Then the wings follow.", "He was merciful once. Do not count on it."],
	"rootmother": ["Her arms come down like falling trees. Roll past, not back.", "She calls her slimes when she is hurt. Clear them before they crowd you."],
	"storm_herald": ["Light falls in pillars where you stand. Never stop moving.", "It dives after it screams. Have your roll ready."],
	"abyssal_eye": ["Do not stare back at it. Watch the floor.", "The low beam follows the high one."],
}

## Others, placed by hand: [id, name, sheet, area, tile x, from hour, to hour, stroll, lines]
const WAYSIDE := [
	["patron_a", "Dag", "villager_b", "rainmoor", 41, 17, 26, 0, ["Best bowl on the moor. Only bowl on the moor.", "Hana lost her capshrooms to bandits. The broth has not been the same."]],
	["patron_b", "Sorrel", "villager_a", "rainmoor", 47, 18, 27, 0, ["I came for one bowl. That was three days ago.", "Wisps drift along this road. Their embers are worth something to the right elder."]],
	["gate_guard_b", "Gate Guard", "guard", "emberfall", 97, 0, 24, 2, ["Orders are orders. No sigil, no passage.", "Beyond the gate the King's Road runs to Aurelle."]],
	["angler", "Wyn", "stablehand", "lakeside", 30, 6, 20, 0, ["Strike when the float dips. Not before, not after.", "Gravel all along this shore, if you need arrowheads."]],
	["road_a", "Pilgrim Osk", "folk_aurelle_elder", "kings_road", 86, 0, 24, 2, ["Aurelle is east of here. You cannot miss the towers.", "Bandits work this road in threes. Do not let them surround you."]],
	["road_b", "Carter Benn", "folk_aurelle_man", "golden_vale", 66, 6, 22, 3, ["There is a stair in this vale that climbs out of sight. Warded, though.", "Lovely country. Shame about the bats."]],
	["road_c", "Trapper Ylva", "folk_hrimhold_woman", "pinewatch", 71, 0, 24, 2, ["Hrimhold lies west along the trail. Dress warm.", "The hunters in these pines shoot first. Close the distance quickly."]],
	["road_d", "Skyfarer Tol", "folk_skyhaven_man", "gale_isles", 62, 0, 24, 2, ["Stormspire is east. The way up from there is hidden in the weather.", "Shoot the harpies before they dive. A bow earns its keep up here."]],
]


static func _place(spot: Variant, w: int, fire: int, gates: Array) -> int:
	if spot is float:
		return int(w * float(spot))
	var s := str(spot)
	if s == "gl":
		return int(gates[0])
	if s == "gr":
		return int(gates[1])
	return fire + s.substr(1).to_int()


static func npcs() -> Dictionary:
	var out := {}
	var town_n := 0
	for town: String in TOWNS:
		var cfg: Dictionary = TOWNS[town]
		var w: int = cfg.get("w", int(World.SPECS.get(town, {}).get("w", 120)))
		@warning_ignore("integer_division")
		var fire: int = cfg.get("fire", w / 2)
		var gates: Array = cfg.get("gates", [15, w - 9])
		var tint: String = cfg.get("tint", "")
		if World.HUBS.has(town):
			tint = World.HUBS[town][-1][4]
		var people: Array = cfg.people
		for i in people.size():
			var role: Dictionary = ROLES[people[i][1]]
			var sheet: String = VILLAGE_LOOKS[role.sheet] if town == "village" else "folk_%s_%s" % [town, role.sheet]
			var schedule := []
			for slot: Array in role.slots:
				schedule.append({"h": [slot[0], slot[1]], "area": town, "x": _place(slot[2], w, fire, gates), "stroll": int(slot[3])})
			# own lines first, then two from the town's pool, so neighbours do not all say the same thing
			var lines: Array = (ROLE_LINES[people[i][1]] as Array).duplicate()
			var pool: Array = TOWN_LINES[town]
			lines.insert(1, pool[i % pool.size()])
			lines.append(pool[(i + 3) % pool.size()])
			out["folk_%s_%d" % [town, i]] = {"name": people[i][0], "sheet": sheet, "tint": "", "speed": role.speed, "schedule": schedule, "lines": lines}
		town_n += 1
	# a scout by the fire outside every boss gate
	for area: String in World.SPECS:
		for d: Array in World.SPECS[area].get("doors", []):
			if d[6] != "boss" or not BOSS_HINTS.has(World.SPECS[d[1]].arena):
				continue   # (nobody camps outside the last door)
			var boss: String = World.SPECS[d[1]].arena
			var lines: Array = (BOSS_HINTS[boss] as Array).duplicate()
			lines.append("The gate is sealed. Someone in the nearest town decides who goes in.")
			out["scout_" + boss] = {"name": "Scout", "sheet": "folk_scout", "tint": "", "speed": 28.0, "lines": lines,
				"schedule": [{"h": [0, 24], "area": area, "x": int(d[0]) - 9, "stroll": 1}]}
	for row: Array in WAYSIDE:
		var sheet: String = row[2] if row[2] is String else "folk_%d" % int(row[2])
		var schedule := [{"h": [int(row[5]), mini(24, int(row[6]))], "area": row[3], "x": int(row[4]), "stroll": int(row[7])}]
		if int(row[6]) > 24:  # stays past midnight
			schedule.append({"h": [0, int(row[6]) - 24], "area": row[3], "x": int(row[4]), "stroll": int(row[7])})
		if row[0] == "angler":
			schedule[0]["up"] = 3  # on the dock
		out[row[0]] = {"name": row[1], "sheet": sheet, "tint": "", "speed": 28.0, "schedule": schedule, "lines": row[8]}
	return out
