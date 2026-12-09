class_name Cutscenes
## The story's cutscenes: painted stills (tools/art/scenes.py) with a few lines under each, shown
## one line at a time. See docs/STORY.md, section 7, for where each belongs.
##
## SCENES: id -> [[image, [lines...]], ...].
## ON_FLAG: a game flag that plays a cutscene the first time it is set (a Keeper falling, a place
## reached). Story quests can also name one in their reward ("cut").
## Each cutscene plays once per save (flag "cut_<id>") and can be watched again from the journal.

const TITLES := {
	"dead_fire": "The Dead Fire", "the_ring": "The Twelve Stones", "first_stone": "The First Stone",
	"memory_january": "Orrin's Lamp", "memory_february": "Brannoch's Forge", "memory_march": "Aelwyn's Hawk",
	"memory_april": "Hesper's Pear Tree", "memory_may": "Garran's Table", "memory_june": "Taliesin's Spear",
	"memory_july": "Durra's Shoulders", "memory_august": "Bryn's Wall", "memory_september": "Numer's Count",
	"memory_october": "Tollan's Bell", "memory_november": "Fenna's Hound", "memory_december": "Cassiel's Sword",
	"the_household": "The Household", "ten_thousand": "Ten Thousand Fires", "postern": "The Postern", "pear_tree": "The Pear Tree",
	"thirteenth_stroke": "One Stroke Too Many", "twelve_lit": "Twelve Lit", "the_stair": "The Stair", "hollow_king": "The Hollow King",
	"the_hall": "The Keepers' Hall", "held_morning": "The Blossom That Stayed", "daybook": "His Daybook",
	"the_key": "The Key", "year_turns": "The Key Turns", "thirteenth_hour": "The Frost Closes", "first_morning": "The Thaw", "the_road": "A Knight's Road",
}

const ON_FLAG := {
	"boss_abyssal_eye": "memory_january", "boss_crimson_wyrm": "memory_february", "boss_storm_herald": "memory_march",
	"boss_rootmother": "memory_april", "boss_world_eater": "memory_may", "boss_sun_tyrant": "memory_june",
	"boss_mountain_maw": "memory_july", "boss_last_titan": "memory_august", "boss_thousand_handed": "memory_september",
	"boss_bell_keeper": "memory_october", "boss_white_death": "memory_november", "boss_fallen_seraph": "memory_december",
	"boss_hollow_king": "the_key",
	"epilogue_done": "the_road",
}

const SCENES := {
	"dead_fire": [
		["dead_fire_a", ["Every night, for longer than she will say, an old woman has walked out to the meadow at dusk.",
			"She lays a fire. She lights it. She does not wait to see who it is for.",
			"She has waited before."]],
		["dead_fire_b", ["In the morning there is a knight beside it.",
			"A sword. A helm. No orders, and no name that comes when it is called.",
			"A road runs east. It seems to want walking."]],
	],
	"the_ring": [
		["ring_dark", ["Twelve stones on a hill, older than the road.",
			"A month is cut into each, and under the month a name, and under the name a date.",
			"It is the same date on all twelve.",
			"In the middle there is a socket for a thirteenth thing. It is empty, and it is the shape of nothing you have seen."]],
	],
	"first_stone": [
		["ring_first", ["One stone is lit.",
			"Somewhere a long way off, weather that has not changed in thirty years has changed.",
			"You remembered something, as the beast came apart. A face. A month.",
			"It did not feel like something you had been told. It felt like something you had been given back."]],
	],
	"memory_january": [
		["memory_january", ["January. An old man with a lamp takes you down a great many stairs to look at the dark.",
			"\"Nothing to be afraid of,\" says Orrin. \"It is only where the old year goes to be forgotten. Somebody has to watch it go.\"",
			"You ask him if it hurts, being forgotten.",
			"\"I have always meant to find that out last,\" he says, and holds the lamp a little higher for you."]],
	],
	"memory_february": [
		["memory_february", ["February. A forge. You are on the bellows and your arms are shaking.",
			"Brannoch draws the blade out white and lays it on the anvil. It is too long for you, and too heavy, and he knows it.",
			"\"You will grow into it,\" he says.",
			"You tell him you will not have the time. He does not answer. He quenches it, and the steam fills the room, and when it clears he is not looking at you."]],
	],
	"memory_march": [
		["memory_march", ["March. The high stair, and a wind you can lean on. Aelwyn sets a hawk on your glove.",
			"It will not fly. You lift your arm; it grips harder.",
			"\"She is not afraid of going,\" Aelwyn says. \"A bird only goes when it is sure of somewhere to come back to.\"",
			"She puts her own hand under yours to steady it. The hawk goes."]],
	],
	"memory_april": [
		["memory_april", ["April. The garden behind the nursery. Mother Hesper has cut the old pear tree back to a stump and is setting a slip of it in the ground.",
			"She planted the first one the day you were born. You ask why she cut it.",
			"\"A thing is not wasted because it is cut,\" she says. \"Hold that straight for me. Straighter.\"",
			"You press the earth down round it with your hands. She pretends not to see that you are tired."]],
	],
	"memory_may": [
		["memory_may", ["May. The feast, and the whole hall at one table. Garran carves and will not sit down.",
			"He never sits. He fills your plate twice and you manage a third of it.",
			"\"The trick of plenty,\" he tells you, \"is to keep it moving. A full barn that never opens is only a slow famine.\"",
			"He takes what you could not eat down the table himself, to someone who can."]],
	],
	"memory_june": [
		["memory_june", ["June. Noon on the Coronation Stone, and your uncle will not let you put the spear down.",
			"Taliesin gave your father the crown and took the desert. He drills you until you cannot lift your arms, and then once more.",
			"\"Better than I was,\" he says at last, which he has never said to anyone.",
			"\"Your father was never any good at letting go of things. Somebody in this family had better be.\""]],
	],
	"memory_july": [
		["memory_july", ["July. The deep workings. Durra carries you through them on her shoulders, as she did when you were six, and does not mention that you are nineteen.",
			"The lamps go by under you. The rock is warm.",
			"\"A mountain is patient,\" she says, \"because it knows it will be sand one day, and it does not mind.\"",
			"She sets you down at the lift. She stands there until it has taken you all the way up."]],
	],
	"memory_august": [
		["memory_august", ["August. The city wall at evening. Marshal Bryn walks you the whole length of it and names every tower.",
			"\"A wall,\" he says, \"is a promise that the people inside it will be the same people tomorrow.\"",
			"You say that nobody is.",
			"\"No,\" says Bryn. \"That is why it wants mending every year.\" He gives you his arm for the stairs down, and you take it."]],
	],
	"memory_september": [
		["memory_september", ["September. You are in bed now, most days. Sister Numer, who taught you your numbers, sits beside it with her counting frame.",
			"You count together, out loud, how many days there are until the turn of the year.",
			"It is not very many. She does not pretend it is.",
			"\"Counting a thing,\" she says, \"is how you hold it without closing your hand.\""]],
	],
	"memory_october": [
		["memory_october", ["October. They carry you down to the bell, because you asked, and Old Tollan lets you ring the evening yourself.",
			"It takes both hands and most of what you have. Twelve.",
			"You ask him what would happen if it rang thirteen.",
			"He laughs. \"There is no such hour, my lady. That is what makes the other twelve worth anything.\""]],
	],
	"memory_november": [
		["memory_november", ["November. First snow. From the window you watch Fenna ride out with her hound, after a white hart whose blood is said to cure what you have.",
			"She does not believe it either. She goes anyway.",
			"Weeks later the hound comes back alone. It lies down in the snow under your window.",
			"It is still there in the morning. It is still there every morning. You ask them to leave it be."]],
	],
	"memory_december": [
		["memory_december", ["December. You cannot kneel, so Cassiel does. He lays the flat of the sword on the blanket, where your shoulder is.",
			"\"The year turns whether anyone is ready or not,\" he tells you. \"I have always thought that was a mercy.\"",
			"On the last night your father asks him to hold it still. Cassiel says no.",
			"Your father asks again. Not as a king. Cassiel looks at you for a long time. Then he says yes."]],
	],
	"the_household": [
		["stroke_twelve", ["One page of the palace rolls, in a book that does not leave its room.",
			"THE KEEPERS OF THE MONTHS, BEING THE HOUSEHOLD OF THE KING.",
			"A lamplighter. A smith. A falconer. A gardener. A steward. The King's own brother. A miner. A marshal. A woman who counted the linen. A bell-ringer. A huntress. A knight.",
			"Twelve names. You have read three of them already, cut into stone, under the months that three beasts were holding.",
			"You find that you know some of their faces."]],
	],
	"ten_thousand": [
		["ten_thousand", ["A road nobody uses. Beside it a fire-pit, cold. Beside the fire-pit, a stone.",
			"Then another. Then another.",
			"They go on past where the road bends, and past where the eye gives up.",
			"A man is sitting among them. He looks at your helm for a long time, the way you look at a thing you have buried."]],
	],
	"postern": [
		["postern", ["The door at the end of the road is locked from the inside.",
			"It opens anyway. The Castellan has been standing behind it since the watch-horn sounded.",
			"\"Ten thousand,\" he says. \"I was told there was one grave. I was told there was a grave.\"",
			"\"There is something under this city that I was ordered never to speak of. I find I am going to speak of it.\""]],
	],
	"pear_tree": [
		["pear_tree", ["It has been April in this garden for thirty years.",
			"The pear tree has never been pruned and has never stopped flowering. The grass is to your waist.",
			"There is a bench under the tree, and on the bench a wooden sword, small enough for a child.",
			"You know the weight of it before you pick it up."]],
	],
	"the_hall": [
		["stroke_twelve", ["A long room under the keep. Twelve stone chairs in the order of the year, and a thirteenth at the head, pushed back as if somebody rose in a hurry.",
			"They were asked here, one at a time, on the last night of December.",
			"Sister Numer sat at the foot of the table and wrote down what each of them said. She set every answer at its own place, like a reckoning.",
			"Nobody has been in to clear."]],
	],
	"held_morning": [
		["held_morning", ["April, the last one. You were too ill to come down and see the pear tree in flower, and you minded, more than you said.",
			"So Mother Hesper held the day. From one dawn to the next it was the same morning in that garden. Not a petal fell.",
			"They carried you down. You looked until you had looked your fill. Then she let it go, the way you let go of a breath, and the blossom came down all at once like snow.",
			"Your father was standing by the wall. He was not looking at the tree. He asked her, very quietly, how long a day could be held."]],
	],
	"daybook": [
		["daybook", ["A man at a desk, late, with one candle, writing in a book and crossing nothing out.",
			"He has a held morning. He has a number of days, counted aloud in the next room. He has an hour that a bell-ringer swears does not exist.",
			"He turns the little portrait on the desk so that it faces him.",
			"If the year does not end, he writes, then neither does she."]],
	],
	"thirteenth_stroke": [
		["stroke_bed", ["The last night of December. A girl of nineteen, in the armour she asked to be dressed in.",
			"\"I will meet it standing,\" she had said. She could not stand."]],
		["stroke_bell", ["At midnight the King should have gone down under the city and turned the year.",
			"He sent word to the bell instead. Strike twelve, he said. And then strike once more."]],
		["stroke_twelve", ["Eleven people who loved her stood where he asked them to stand, and a twelfth was held where she stood, out in the snow, unasked. They held on.",
			"The first of them said no. The King asked again, as a father, and he said yes.",
			"A month is not meant to be held. It is meant to be handed on."]],
		["stroke_empty", ["At the thirteenth stroke the bed was empty.",
			"Her nurse was the only one looking.",
			"Nobody told the King. He had already gone down, to sit beside the clock and not turn it."]],
	],
	"twelve_lit": [
		["ring_full", ["Twelve stones, lit. From the city, at night, it looks like a town on the hill.",
			"A whole year standing in a ring: January to December, each of them handed on at last.",
			"And in the middle the socket, dark, cut for a key.",
			"There was always one thing more that turned."]],
	],
	"the_stair": [
		["stair", ["Under the city every clock says a little before midnight.",
			"They have said it for thirty years.",
			"The Castellan comes as far as the first landing. He is forty-nine, and has stood one watch since he was nineteen. He would like it noted that he came.",
			"\"Whatever he says to you,\" Odric tells you, \"he is not saying it to you.\""]],
	],
	"hollow_king": [
		["hollow_king", ["A small room. A chair. A man with his hand on a key.",
			"He does not look up.",
			"\"Is she still asleep?\" he says. \"Do not wake her. If she sleeps through midnight she will be well.\""]],
		["helm_off", ["You take off the helm.",
			"It is the first time in thirty years, and ten thousand nine hundred and fifty-seven fires.",
			"He is looking straight at you. He is looking at a bed, upstairs, thirty years ago.",
			"\"You must not be here,\" says the King. \"I gave orders.\""]],
	],
	"the_key": [
		["the_key", ["The frost breaks.",
			"He lifts his head. It takes him a moment. It takes him thirty years.",
			"\"Ysmay,\" he says.",
			"\"If I turn it, you die. That was the whole of it. That was all I ever thought.\"",
			"His hand is still on the key. He holds it out to you."]],
	],
	"year_turns": [
		["turn_clocks", ["You turn it.",
			"Every clock under the city strikes midnight at once, and then goes on.",
			"Thirty winters go by in a breath.",
			"Your father has a minute, perhaps. He spends all of it looking at you."]],
		["turn_chair", ["An old woman who swore she was too old to walk back rides west that same day, on a borrowed horse, to a meadow outside Brindlewick.",
			"She lays one more fire, out of habit, and watches it burn down into morning. It is the first morning she has seen in thirty years.",
			"She is very tired. She has earned it. She sits back in her chair by the first house.",
			"She does not need to light it again."]],
		["turn_morning", ["You do not die.",
			"Whatever was going to kill you ran out of nights to do it in a long time ago.",
			"You climb the stair into January."]],
	],
	"thirteenth_hour": [
		["hold_frost", ["You put your hand over his, and you do not turn it.",
			"The frost closes. It is very quiet. It is always a little before midnight.",
			"You understand him now. That is the worst of it."]],
		["dead_fire_a", ["A long way west, some nights after, an old woman who swore she was too old to walk back walks out to a meadow at dusk, and lays a fire.",
			"In case."]],
	],
	"the_road": [
		["the_road", ["The meadow, at dusk. Old Corwin is laying a fire. He is doing it wrong, and he knows you are watching, and he does not hurry.",
			"\"Somebody ought to,\" he says, without turning round. \"You never know who is on the road.\"",
			"You sit down by it. For the first time in thirty years, and ten thousand nine hundred and fifty-seven fires, you are not here to wake up. You are only warm.",
			"In the morning there will be a road. It goes east. It also goes anywhere else you like."]],
	],
	"first_morning": [
		["first_morning", ["It is January everywhere.",
			"In Hrimhold the eaves are dripping. Nobody there under forty has heard that sound before.",
			"There is a great deal of kingdom to tell."]],
	],
}
