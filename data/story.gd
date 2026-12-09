class_name Story
## The Long Year: the main storyline that runs through the twelve boss questlines (docs/STORY.md).
##
## One questline of four acts, each opening when enough of the twelve Keepers have been released,
## plus the people and conditions it needs. The cutscenes are in data/cutscenes.gd, the places in
## World.SPECS (the Twelve Stones, the Road of Fires, the Princess's Garden, the King's Undercroft,
## the Hollow Throne).

## The twelve great beasts, and who each of them was: [month, name, what they kept, the last thing they say, what they say when hurt].
const KEEPERS := {
	"abyssal_eye": ["January", "Orrin the Watcher", "the dark of the year", "...I can stop looking now.", "Do not look. I will look. Do not look."],
	"crimson_wyrm": ["February", "Brannoch Hearthwarden", "the fires of winter", "Bank the fire, somebody. Let it go down.", "Keep it lit. Keep it lit for her."],
	"storm_herald": ["March", "Aelwyn the Herald", "the winds", "There. The wind has changed.", "No word. No word from anywhere."],
	"rootmother": ["April", "Mother Hesper", "everything planted", "Let it up. Let it all come up.", "Let me out. Let me out."],
	"world_eater": ["May", "Garran the Provider", "the granaries", "Has everyone eaten? ...Good. Good.", "Eat. Please. There is plenty. Eat."],
	"sun_tyrant": ["June", "Taliesin of Tal", "the long light", "Ah. Evening. I had forgotten evening.", "It is still noon. Look. It is still noon."],
	"mountain_maw": ["July", "Durra Stonewife", "what is under the ground", "Set me down. I have carried it far enough.", "I am holding still. I am holding still."],
	"last_titan": ["August", "Marshal Bryn", "the walls", "Stand down the watch.", "Hold the wall. Hold. Hold."],
	"thousand_handed": ["September", "Sister Numer", "the count", "...and one. That is all of them.", "...nine hundred and fifty-six. Nine hundred and fifty-six. Nine hundred and..."],
	"bell_keeper": ["October", "Old Tollan", "the hours", "Twelve. Only twelve. Thank you.", "Thirteen. Thirteen. It is always thirteen."],
	"white_death": ["November", "Fenna the Huntmistress", "the hunt and the first snow", "Good dog. Home, now.", "Where is the hart? Where is the hart?"],
	"fallen_seraph": ["December", "Cassiel, First of the Keepers", "the turning itself", "You did not hesitate. Oh, child.", "Do not hesitate. I asked for someone who would not."],
}
const TWELVE := ["abyssal_eye", "crimson_wyrm", "storm_herald", "rootmother", "world_eater", "sun_tyrant",
	"mountain_maw", "last_titan", "thousand_handed", "bell_keeper", "white_death", "fallen_seraph"]

## A cutscene on first entering a place: area -> [cutscene, condition].
const AREA_CUTS := {
	"calendar_ring": ["the_ring", "flag:prologue_done"],
	"road_of_fires": ["ten_thousand", "released:4"],
	"princess_garden": ["pear_tree", ""],
	"undercroft_hours": ["the_stair", ""],
	"hollow_throne": ["hollow_king", "!flag:boss_hollow_king"],
	"hall_of_months": ["the_hall", ""],
	"aurelle": ["first_morning", "flag:year_turned"],
}

## People the story adds. "when" keeps someone out of sight until the story has put them there.
const PEOPLE := {
	"tam": {"name": "Tam Ashby", "sheet": "folk_aurelle_elder", "speed": 20.0, "schedule": [{"h": [0, 24], "area": "road_of_fires", "x": 20, "stroll": 2}],
		"lines": ["Mind the stones. Every one of them is somebody. The same somebody.", "I count them at dawn. It passes the time, and it is the only arithmetic I have ever been needed for.",
			"You came from the west. You always come from the west."],
		"lines_when": [
			["flag:year_turned", ["I went out at dawn to count them, from habit. Ten thousand nine hundred and fifty-seven. Then I stood there a good while, and nobody came from the west.", "I am going to learn the names of some flowers. I have had enough of stones.", "My lady. ...No. I shall never manage that. Knight."]],
			["flag:vigil_done", ["A nurse. I keep saying it over. A nurse.", "There is a mark on my wall that is not a tally. Do not count it.", "Mind the stones. I say it to everyone. There is only ever you."]],
			["flag:king_lives", ["Further east than you have ever been. I have started a clean wall for it.", "If you ever meet whoever lights that fire, tell them the warden says thank you. Thirty years, and I never once caught them at it.", "Mind the stones. I say it to everyone. There is only ever you."]]]},
	"maren_garden": {"name": "Elder Maren", "sheet": "elder", "speed": 16.0, "when": "flag:maren_east & !flag:year_turned",
		"schedule": [{"h": [0, 24], "area": "princess_garden", "x": 40, "stroll": 0}],
		"lines": ["Thirty years unpruned. Hesper would have had something to say about that.", "I am too old to walk back. I find I do not want to.",
			"Go on. I will be here. I have had a great deal of practice at waiting.",
			"Corwin has the fire while I am away. He grumbled. He will do it properly; he only grumbles at things he means to do properly."],
		"lines_when": [
			["released:12", ["All twelve. I heard the bells from here. Go down, then. Do not come and say goodbye first; I am no good at it, and you will only be back in the morning.", "If he asks for me... no. He will not ask for me. Tell him the child slept well. It is what I always told him.", "I buckled that armour. It has done thirty years. It will do one more stair."]]]},
}

## Things that can be read, looked at or listened to: id -> [[condition, [pages]], ...]; the first
## row whose condition holds is what is there now. The last row of each has no condition.
const READS := {
	# ---- the meadow where it starts
	"first_fire": [
		["flag:year_turned", ["Corwin's fire. He has got better at it. Do not tell him.", "The stones of the pit are black right through. There is room on the grass beside it for one person to sit, worn there by one person sitting."]],
		["flag:maren_east", ["The fire-pit in the meadow. It has been stacked badly, by somebody who has watched it done right for thirty years from a window and never once paid attention.", "It is burning well all the same."]],
		["quest:year_10:done", ["Thirty years of fires in one pit. Ten thousand nine hundred and fifty-seven of them.", "You find the place beside it where the grass does not grow, the width of an old woman kneeling. You try to imagine her knees."]],
		["", ["A fire-pit, older than it looks. The stones are black right through.", "Somebody has swept the ash out, not long ago, and laid the kindling small and dry, the way you would for someone who might be cold when they woke."]]],
	# ---- the Twelve Stones
	"socket": [
		["flag:year_turned", ["The key is in the socket. Nobody carried it up here. It is turned as far as it will go, and warm."]],
		["released:12", ["All twelve stones are lit, and the socket in the middle of them is dark. It is cut for a key: a round bow, a long shank, two wards."]],
		["", ["A flat stone with a hole cut in it, a hand deep. Thirty years of rain have never filled it."]]],
	"lunes_notebook": [
		["flag:year_turned", ["The camp stool is gone. She has left the notebook under its stone, open at the last page.", "THE FIRST OF JANUARY. NOTHING TO REPORT. And then, underlined twice: NOTHING TO REPORT."]],
		["released:12", ["Lune's notebook, under its stone. TWELVE. IT LOOKS LIKE A TOWN FROM MY WINDOW.", "THE SOCKET IS STILL DARK. I KNOW WHAT GOES IN IT. I HAVE KNOWN FOR A YEAR AND NOT WRITTEN IT DOWN, WHICH IS NOT LIKE ME."]],
		["released:8", ["Lune's notebook, under its stone. EIGHT. I CAN READ BY THEM NOW.", "I WISH I COULD NOT READ WHAT THEY SAY."]],
		["released:4", ["Lune's notebook, under its stone. FOUR.", "I HAVE STOPPED WRITING 'BEASTS' IN THESE NOTES. IT TOOK ME A WEEK TO NOTICE THAT I HAD."]],
		["", ["A camp stool and a shuttered lantern, by the path. Somebody comes up here at night and sits.", "In the grass beside it there is a notebook, held open under a stone. ONE LIT. I AM NOT IMAGINING IT. I HAVE CHECKED WHETHER I AM IMAGINING IT."]]],
	"kings_stone": [
		["", ["A thirteenth stone, new, not yet weathered, set a little apart from the ring. ALDEMAR.", "Under the name somebody has cut, carefully: HE COULD NOT PUT A THING DOWN.", "And under that, smaller, cut by somebody who talks too much, on behalf of a friend: NO MORE COULD SHE. SHE SAID TO SAY SO."]]],
	# ---- the Road of Fires
	"newest_stone": [
		["flag:year_turned", ["The last stone. There is a season's moss on it now. Nobody has had to put up another."]],
		["", ["The newest stone. This month's moss and no more.", "The fire-pit beside it is warm. It is always warm."]]],
	"first_stone": [
		["flag:king_lives", ["The first stone, under the postern wall. Somebody cut a year on it, with care.", "From up on the wall a nineteen-year-old in a guard's coat could have watched a warden dig here. He would have had to choose not to ask."]],
		["", ["The first stone, under the city wall. It is bigger than the rest, and somebody cut a year on it, with care, as you would for a stranger you were sorry for.", "The next stone has the same year. And the next. By the tenth they had stopped cutting the year."]]],
	"stone_year_two": [
		["", ["A stone like the others, except that somebody has scratched a question on it with a knife: WHO ARE YOU", "The stone after it says: WHO ARE YOU. The one after that says nothing. He had stopped asking by the second year."]]],
	"stone_named": [
		["flag:year_turned", ["The stone with the name scratched out. Somebody has cut a new one under it, deep, and got it right this time."]],
		["", ["One stone has a name on it. It has been cut, and then scratched out, and cut again, and scratched out. Underneath, small: I AM SORRY. I DO NOT KNOW IT."]]],
	"tam_tally": [
		["flag:year_turned", ["The tally on the wall of the hut. The last five-bar gate is one stroke short, and has stayed one stroke short."]],
		["flag:vigil_done", ["Tally marks, in fives, from the floor to the rafters. And by the door, at the height of a man's heart, one mark that is not part of any five. It has been cut deep, and then rubbed smooth with a thumb."]],
		["", ["Tally marks, in fives, from the floor to the rafters, on every wall, and begun again smaller in the gaps.", "In one corner there is a second tally, much shorter. It is headed: TIMES I NEARLY SAID SOMETHING."]]],
	"lit_pit": [
		["flag:year_turned", ["The fire you laid on the Road of Fires. It has burned down to a good bed of embers, the way a fire is supposed to."]],
		["", ["The fire you laid. It is still burning. Nobody is feeding it.", "Every other fire on this road was lit for you. This is the first one you have ever left behind."]]],
	# ---- the Princess's Garden
	"nursery_window": [
		["", ["Through the nursery window: a narrow bed, made. A stand for armour, empty. A shelf of wooden animals, in order of size.", "There is a pale square on the floor beside the bed where a chair stood for a long time. The chair is gone."]]],
	"hound_place": [
		["flag:year_turned", ["The worn place under the nursery window has grassed over. In Hrimhold, they say, there is an old hound asleep by the Jarl's fire, and nobody dares to move him."]],
		["flag:boss_white_death", ["The worn place under the nursery window is empty. The earth is still warm.", "There are tracks going out through the garden gate: a big dog's, old, unhurried, heading north."]],
		["", ["Under the nursery window the grass is worn down to bare earth in the shape of a large dog. There is a large dog in it: grey, very old, asleep.", "He opens one eye at you. He does not get up. His tail moves once against the ground, and then he goes back to waiting."]]],
	"toy_horse": [
		["", ["A wooden horse on wheels, gone grey with weather. One wheel has been mended with a brass washer, the kind they use on a bell-rope.", "Whoever mended it stamped the washer with the hour it was done. It says a quarter past three."]]],
	"bench": [
		["flag:year_turned", ["The bench under the pear tree, with blossom on it. The little sword is where you left it. You find you can leave it there now."]],
		["", ["A child's wooden sword, left on the bench where it was put down. The grip is worn to the shape of a small hand.", "Your own hand has closed on it before you have decided to pick it up. It fits. You put it back exactly where it was."]]],
	"pear_bark": [
		["flag:year_turned", ["Y, and A, and M, cut in the bark. And under them now a fourth letter, new, by somebody who talks too much: C."]],
		["flag:maren_east", ["Letters cut in the bark. Low down, where a child could reach: Y. Much higher, in a bigger hand: A.", "Beside them, quite new, and not cut well: M. She has been busy with a kitchen knife."]],
		["", ["Letters cut in the bark. Low down, where a child could reach: Y. Much higher, in a bigger hand: A."]]],
	"garden_wall": [
		["", ["A ladder of marks on the garden wall, one above the next, each with a date beside it: a child's height, year by year. The dates are all the first of January.", "There are nineteen dates and then a bare wall. Somebody has kept the ivy off the place where the twentieth would go."]]],
	# ---- the King's Undercroft: he is speaking, very quietly, to nobody
	"clock_1": [
		["flag:year_turned", ["It is ticking. It is thirty years wrong and it does not care."]],
		["", ["A longcase clock, its door hanging open. It says a little before midnight.", "So does the next one. So, you find, do all of them."]]],
	"clock_2": [
		["flag:year_turned", ["It is ticking. They are all ticking, each a little out with the next, like a room full of people breathing."]],
		["", ["Under the tick that is not there you can hear a man's voice, a long way down.", "\"...not yet. Not yet, sweetheart. It is not morning. Go back to sleep.\""]]],
	"clock_3": [
		["flag:year_turned", ["Ticking. You stand and listen to a whole minute go by, start to finish. It is the most extraordinary thing."]],
		["", ["The voice again, patient, the voice of a man reading to a child who is nearly off.", "\"...and when you are well we shall ride out to the Ring, and I will show you where the year is kept. I promised you that. I have not forgotten. I do not forget things.\""]]],
	"clock_4": [
		["flag:year_turned", ["Ticking. This one strikes the quarters. It has thirty years of them saved up and seems to mean to get through them all."]],
		["", ["\"...they all said yes, in the end. Even Cassiel. Do you hear? That is how much they love you. Nobody is going anywhere.\"", "A pause, as if for an answer. Then, satisfied: \"No. Quite right. Nobody.\""]]],
	"clock_5": [
		["flag:year_turned", ["Ticking. Somebody has wound it. There is only one person down here who could have, and he was a guardsman once, and good with his hands."]],
		["", ["\"...Maren? Is that Maren on the stair? Tell her the child is sleeping. Tell her not to come in; she will only wake her.\"", "It is not Maren on the stair. It is you. He does not seem to know the difference, and that is the first time today you have wanted to sit down."]]],
	"hourglass": [
		["flag:year_turned", ["The great hourglass has run out. The top is empty. Somebody will have to turn it over, and for the first time in thirty years that is nobody's tragedy."]],
		["", ["An hourglass taller than you are. The sand has stopped in the neck, mid-fall, every grain exactly where it was when the bell rang.", "If you put your ear to the glass you can hear it not landing."]]],
	"supper_tray": [
		["flag:year_turned", ["The tray is gone. Somebody has finally washed the bowls."]],
		["", ["A supper tray on the floor outside the door. Two bowls. Both full, both frozen solid.", "Odric must have carried it down, that first night, before he barred the door. Supper for two. He was nineteen; he had been told there was a child in there."]]],
	# ---- the Year of Trying: what the King's last year of looking for a cure left behind
	"hart_cairn": [
		["", ["A cairn with a rack of antlers set on top: the northern mark for the place a hart was taken. The antlers are white.",
			"There is no arrow-scar on the skull. Whoever built this found the white hart, and stood here at twenty paces, and did not shoot.",
			"Under the top stone is a hound's lead, coiled. The leather has been cut through with a knife. The hound was let go on purpose."]]],
	"physic_case": [
		["", ["A ring of tent-pegs fused into the glass of the Sunscar, and a physician's case, lead-lined, still shut. Inside: instruments, never used, and a letter-book.",
			"JUNE. We have told the King there is nothing to be done. He thanked us and doubled the fee.",
			"JULY. He asks only that we say, each morning, that she is no worse than yesterday. Each morning it is true. We say it.",
			"DECEMBER. We are ashamed of the money. We stay for the girl, who has begun asking us the questions he will not."]]],
	"kings_camp": [
		["", ["The frame of a campaign pavilion, burned to its poles. The royal arms can still be made out on a scrap of the valance. Beside it a row of spear-butts stands in the glass, where a guard grounded arms and went on down.",
			"On the camp table, under the ash, a letter, begun and not sent:",
			"Maren. Tell her I have only gone to see about a sword. Do not tell her wh"]]],
	"gardeners_stone": [
		["", ["A stone the gardeners cut, half under the leaves, in the plain letters of people who were not scholars.",
			"IN THE APRIL OF THE LAST YEAR THE KING'S CHILD COULD NOT COME DOWN TO SEE THE PEAR IN BLOSSOM, AND WAS SORRY FOR IT. SO THE MOTHER HELD THE DAY. FROM ONE DAWN TO THE NEXT IT WAS THE SAME MORNING IN THAT GARDEN AND NO PETAL FELL, UNTIL THE CHILD HAD BEEN CARRIED DOWN AND HAD LOOKED HER FILL.",
			"THEN THE MOTHER LET IT GO, AS A THING MUST BE LET GO. THE KING STOOD BY. HE ASKED HER HOW LONG A DAY COULD BE HELD. SHE SAID: AS LONG AS YOU CAN BEAR TO, AND NOT ONE MOMENT AFTER."]]],
	"kings_daybook": [
		["", ["The King's study, off the keep stair. Dust, a cold grate, a small portrait turned to face the chair. His daybook is open on the desk, in a hand that gets worse as the year goes on.",
			"APRIL. H. held the blossom a whole day for her. She laughed. I had forgotten the sound. Is it only days that can be held?",
			"JUNE. The physicians say what physicians say. T. says let go. He would; he never had anything he could not bear to put down. SEPTEMBER. Numer counts with her, aloud. I cannot be in the room.",
			"OCTOBER. She asked Tollan what would happen if the bell rang thirteen. He said there is no such hour. I have been awake all night with that. Where there is no hour, nothing can happen in it.",
			"NOVEMBER. F. is not back. DECEMBER. Cassiel knighted her today. She could not stand, so he knelt.",
			"The last entry has no date. One line, very neat, the hand of a man who has stopped arguing with himself: If the year does not end, then neither does she. I shall ask them tonight. They will say yes. They love her."]]],
	# ---- the Keepers' Hall: each chair, what was left on it, and what Sister Numer wrote down
	"numers_desk": [
		["", ["The foot of the long table. A writing slope, an inkwell gone dry, a pen worn down on one side. This was Sister Numer's place.",
			"She has headed the page: THE LAST NIGHT OF DECEMBER. THE KING HAS ASKED EACH KEEPER, IN THE ORDER OF THE YEAR, TO HOLD THEIR MONTH WHERE IT STANDS. I SET DOWN WHAT EACH REPLIED.",
			"The answers are not on this page. She wrote each one on a slip and set it at that Keeper's place, as she would have set out a reckoning."]]],
	"seat_abyssal_eye": [["", ["The chair of January. On the seat, a dark-lantern, shuttered.", "Numer's slip: ORRIN. He said: I have watched worse things than this go by. Yes."]]],
	"seat_crimson_wyrm": [["", ["The chair of February. On the seat, a smith's glove with the palm burned through.", "Numer's slip: BRANNOCH. He said: He owes me for a sword and forty men. ...Yes. For her. Write that down: for her, not for him."]]],
	"seat_storm_herald": [["", ["The chair of March. A hawking glove, and one jess.", "Numer's slip: AELWYN. She asked whether the child had been told. She had not. She said: Then yes, and may we be forgiven."]]],
	"seat_rootmother": [["", ["The chair of April. A pruning knife, and a twist of raffia.", "Numer's slip: HESPER. She did not speak for some time. Then: I showed him how. It is mine to carry. Yes."]]],
	"seat_world_eater": [["", ["The chair of May. A carving fork, laid very straight.", "Numer's slip: GARRAN. He asked: Will she eat, if there is more time? The King said she would. He said: Then yes."]]],
	"seat_sun_tyrant": [["", ["The chair of June. A plain circlet, set down on the seat the way you would set down a hat.", "Numer's slip: TALIESIN. He said: Brother, you fool. (I have written what he said.) Then he said yes."]]],
	"seat_mountain_maw": [["", ["The chair of July. A miner's candle-spike, driven a finger deep into the stone of the arm.", "Numer's slip: DURRA. She said: I can hold a thing still. I have held up roofs. Yes."]]],
	"seat_last_titan": [["", ["The chair of August. A ring of gate keys, each one tagged in a neat hand.", "Numer's slip: BRYN. He asked: Is it an order? The King said that it was. He said: Then it is not for me to say yes or no."]]],
	"seat_thousand_handed": [["", ["The chair of September. A counting frame, with every bead pushed over to one side.", "The slip here is in the first person. FOR MYSELF I SAID: I have counted the days she has left, and I do not like the number. Yes."]]],
	"seat_bell_keeper": [["", ["The chair of October. A leather striker's pad, and a brass washer.", "Numer's slip: TOLLAN. He wept. He said: there is no such hour. The King said: then make one. He went down to the bell."]]],
	"seat_white_death": [["", ["The chair of November. It is the only one with dust on the seat as well as the back. Nothing was left on it. Nobody sat in it that night.",
		"Numer's slip: FENNA. Not in the room; not yet back from the north. The King said: her month is held where she stands, whether she says so or not. I have set that down because I do not think it was right."]]],
	"seat_fallen_seraph": [["", ["The chair of December. A sword, laid flat across the arms, with the point toward the head of the table.", "Numer's slip: CASSIEL. He said: No.",
		"There is a space on the slip the width of a hand. Then: He asked again. Not as the King. Cassiel has agreed."]]],
	"seat_king": [
		["flag:year_turned", ["The thirteenth chair. Somebody has pushed it in. The floor still shows where it was."]],
		["", ["The thirteenth chair, at the head of the table. It has been pushed back hard enough to mark the floor.", "There is no slip at this place. There is the last of Numer's pages, and under her writing, in a bigger hand, pressed nearly through the paper: I will not turn it. A. R.",
			"And crowded in at the very foot, where her ink was running out: The child is not in the bed. Nobody has told him."]]],
	# ---- what each Keeper left where they fell (set down in their arenas once they are released)
	"left_abyssal_eye": [["", ["Where the Eye hung there is a dark-lantern on the stone, shutter open, wick trimmed, burning.", "He left it lit for whoever came after."]]],
	"left_crimson_wyrm": [["", ["A smith's hammer, the haft burned away, lying in a ring of floor that is merely warm.", "It is the first merely warm thing you have found under Brimhold."]]],
	"left_storm_herald": [["", ["One long grey feather, and a herald's badge. The wind has left both exactly where they fell.", "There is no wind. You had not noticed it stop."]]],
	"left_rootmother": [["", ["A trowel, worn thin as a leaf.", "Beside it a single pear seedling has come up between the flagstones. It was not there an hour ago."]]],
	"left_world_eater": [["", ["A steward's ring of keys, to granaries that are all, now, unlocked. And a ladle.", "The ladle has been set down the right way up, so as not to drip."]]],
	"left_sun_tyrant": [["", ["A spear-shaft without a head, driven upright into the temple floor.", "It casts a shadow. You watch the shadow for a while. It is moving."]]],
	"left_mountain_maw": [["", ["A miner's pick with a haft as thick as your leg. Nobody else could have swung it.", "It has been set down neatly against the wall, the way you set a tool down at the end of a shift."]]],
	"left_last_titan": [["", ["A marshal's whistle on a broken chain.", "And every stone of the Bastion, lying still, exactly where it fell: a wall, at last, with nothing to keep in."]]],
	"left_thousand_handed": [["", ["A counting frame small enough for one hand. Every bead is pushed over to the right.", "On the floor beside it, in chalk, somebody has made one last stroke, and underlined it."]]],
	"left_bell_keeper": [["", ["A grip of worn leather from a bell-rope, the shape of two hands.", "The great bell hangs still above it. You could ring it. You do not. It is not the hour."]]],
	"left_white_death": [["", ["A hunting horn, green with age, and in the frost beside it the print of one bare human foot.", "The frost is melting from the edges of the print inward."]]],
	"left_fallen_seraph": [["", ["A plain sword, laid flat, with the point toward the door. Six feathers. There is no blood on any of them.", "It is the sword that knighted you. You know it the way you know your own hand."]]],
	# ---- the last room, afterwards
	"year_clock": [
		["", ["The Year-Clock. It is going. It says a little after midnight, and then, while you watch, a little more.", "The key is in it, turned. It is cool now.",
			"Every monarch of this kingdom has come down here once a year, at midnight, alone, and turned it. Next December that will be you. You find that you do not mind. It is only a key."]]],
	"nursery_chair": [
		["", ["The chair from the nursery. Plain wood. The seat is worn pale where somebody sat in it for thirty years, and before that, beside a small bed, for nineteen.", "Somebody ought to carry it back upstairs. You pick it up. It is not heavy. It only ever looked heavy."]]],
	# ---- one thing in every town that remembers its Keeper
	"wall_of_names": [
		["flag:boss_white_death", ["The wall of names. Near the top, older than the rest: FENNA, HUNTMISTRESS. LOST TO THE SNOW.", "Under it there is a new line, cut with a Jarl's own knife, not well: CAME HOME."]],
		["", ["The wall of names: everyone the White Death has taken, cut in rows, thirty years of them.", "Near the top, older than the rest, and weathered: FENNA, HUNTMISTRESS. LOST TO THE SNOW. It is the first name on the wall."]]],
	"coronation_stone": [
		["flag:boss_sun_tyrant", ["The Coronation Stone of Tal. It is cool to the touch. It is evening, and the Stone is cool, and somebody has left a cup of water on it for nobody in particular."]],
		["", ["The Coronation Stone of Tal. It is hot enough to blister. Two footprints are worn into the top where kings have stood.", "Beside them is a second pair, smaller and much newer, scuffed and scuffed again: somebody was drilled here with a spear at noon until they could not stand."]]],
	"bell_mould": [
		["flag:boss_bell_keeper", ["The mould of the great bell. The founder's note is still pinned to it: KNOWN. T. SAYS A BELL THAT CANNOT CRACK CANNOT RING TRUE.", "Under it, new, in a Thane's square hand: HE WAS RIGHT. RECASTING ANYWAY. B."]],
		["", ["The mould of the great bell, kept by the Bellfounders. There is a flaw in the lip, the width of a hair.", "A founder's note is pinned to it: KNOWN. T. SAYS A BELL THAT CANNOT CRACK CANNOT RING TRUE."]]],
	"mews": [
		["flag:boss_storm_herald", ["The old mews. There is a hawk on the perch. She has not been hooded and does not seem to need it. She looks at you the way you look at a door you came in by.", "The card is still on the wall. Somebody has added, in a grown hand, under the child's: SHE IS BACK."]],
		["", ["The old mews on the high stair. One perch, one hood, a block worn smooth by thirty years of nothing standing on it.", "A card is tacked to the wall in a child's writing: MOTHER SAYS SHE IS OUT WITH THE WIND AND WILL BE BACK."]]],
	"hymn_board": [
		["flag:boss_fallen_seraph", ["The hymn board of the Court. Somebody has chalked up a second note after the first. It is the right one. You do not know how you know that."]],
		["", ["The hymn board of the Court. The first note of a hymn is chalked up. The rest has been written and rubbed out so many times that the slate has gone grey.", "They cannot remember the second note. It was his to give."]]],
	"the_bill": [
		["flag:boss_crimson_wyrm", ["The bill over Vorn's forge. PAID is chalked across it, fresh this morning. There is a sword hanging beside it now."]],
		["", ["Nailed over the forge, brown with thirty years of smoke: TO HIS MAJESTY. ONE SWORD, TO HIS OWN MEASURE. Unpaid.", "Under it, in a different hand: AND FORTY MEN, WHICH ARE NOT ON THE BILL."]]],
	"lantern_post": [
		["flag:boss_abyssal_eye", ["The names on the post of the Last Lantern. Beside ORRIN somebody has cut a small lamp, shuttered.", "Under the last name there is room for one more. The Lamplighter has stopped looking at that space as though it were a debt."]],
		["", ["The names of the Lamplighters, cut one under another down the post of the Last Lantern. The first is ORRIN.", "It has been cut deeper than all the others, by many hands, as if each of them had been afraid it would wear away."]]],
	"keep_gate": [
		["flag:year_turned", ["Over the gate of the keep, the arms of Aurelle: a key, upright, and twelve stars. Somebody has hung a wreath on it. January greenery, which is to say, mostly sticks."]],
		["flag:names_read", ["Over the gate of the keep, the arms of Aurelle: a key, upright, and twelve stars.", "Twelve. You have walked under it a dozen times. You count them again anyway."]],
		["", ["Over the gate of the keep, the arms of Aurelle: a key, upright, and twelve stars. You have walked under it without looking up."]]],
	# ---- Brindlewick
	"maren_chair": [
		["flag:year_turned", ["Her chair, by the first house. Somebody has put a lantern on the seat so that it is not empty, and somebody lights it."]],
		["flag:maren_east", ["Her chair, empty. She left in a hurry, on a borrowed horse, at her age, and still folded the blanket."]],
		["", ["Elder Maren's chair. Nobody else sits in it. You notice it does not face the square, like the others. It faces west, down the road, toward the meadow and the fire."]]],
}

## What the people of a town say once its month has moved on: town -> [[condition, [lines]], ...].
## The first row whose condition holds is mixed in with what they always said.
const TOWN_AFTER := {
	"village": [
		["flag:year_turned", ["Maren's chair has a lantern on it. Corwin does that. Do not tell him you noticed.", "The carp in the Stillwater have gone to the bottom for the winter. There is a winter. Imagine.",
			"My mother died on Tuesday. Ninety-four. She said it was about time and she was right. Thank you, knight. I mean that."]],
		["flag:maren_east", ["Maren went east on Tobin's mare. At her age. Did not even stop for her shawl.", "Corwin has been walking out to the meadow at dusk with an armful of sticks. Says it is none of our business."]],
		["released:1", ["They say it has stopped snowing somewhere. Or stopped something. News is not what it was.", "Elder Maren has taken to looking down the east road of an evening. As if it might have post."]]],
	"aurelle": [
		["flag:year_turned", ["There are twelve bells in this city and they have all been rung today. Some of them twice.", "The Castellan was seen laughing. On a landing. There are witnesses.",
			"The crown? Nobody knows. There is talk of a knight. There is always talk of a knight, but this time it has a name on it."]],
		["flag:boss_rootmother & flag:boss_last_titan", ["The east wall is rubble and the Vale is only a vale. I do not know what to be afraid of. It is a wonderful feeling.", "Lune goes up the hill at night to look at her stones. She says there are more of them lit each time."]],
		["flag:boss_last_titan", ["No smoke on the eastern sky this morning. First time I can remember.", "The refugees are talking of going home. To the March! There is nothing there. But it is theirs."]],
		["flag:boss_rootmother", ["The roots in the Vale road have stopped growing. Carters measured. Not an inch since Tuesday.", "My pear tree dropped its blossom. All of it, in a night. I thought it was sick. It is setting fruit."]]],
	"hrimhold": [
		["flag:year_turned", ["The eaves are dripping. I stood under one for an hour. My wife thinks I have gone soft.", "There is water in the ford. Running water. The raiders came down to look at it too. Nobody drew."]],
		["flag:boss_white_death", ["It stopped snowing. I keep going out to check.", "Jarl Sigrun had a name cut on the wall last night. An old one. She cut it herself.",
			"They say an old hound that lay under a window in Aurelle for thirty years has got up and started north. He will be here by spring."]]],
	"tal_oasis": [
		["flag:year_turned", ["It rained. On the Sunscar. The children did not know what to do with their hands.", "We had an evening and then a night and then, would you believe it, another morning."]],
		["flag:boss_sun_tyrant", ["The sun went down. I watched it go. I cried, and I am not ashamed.", "There are stars over the temple. Isra is teaching the little ones their names.",
			"I slept in the dark last night. Proper dark. I had forgotten what it is for."]]],
	"deepforge": [
		["flag:year_turned", ["The lift brought down snow on its roof. Real snow. Petra tried to forge it.", "The bells rang twelve at midnight and then stopped. Borik stood there waiting for another. It did not come."]],
		["flag:boss_bell_keeper & flag:boss_world_eater", ["Quiet in the deep halls and quiet in the Veins. A dwarf could get some work done.", "Ysolde has taken her serpent book down off the high shelf. She is writing in the back of it."]],
		["flag:boss_bell_keeper", ["The forge bells keep the right hour now. I had forgotten there was a right hour.", "No thirteenth stroke last night. I lay awake waiting for it. Old habits."]],
		["flag:boss_world_eater", ["The Veins have gone still. No more breathing in the walls.", "They found a barn down in the Coil. A whole barn. Full of good grain, dry as the day it was stacked."]]],
	"skyhaven": [
		["flag:year_turned", ["Frost on the rail this morning. The goats were scandalised.", "You can see the whole kingdom from the stair, and every chimney in it is smoking. It must be cold down there. Good."]],
		["flag:boss_storm_herald", ["Stars. I had been told about stars. They undersold it.", "The wind dropped. The whole town went out on the decks and just stood there in it.",
			"Aeris has a hawk on her glove these days. She will not say where it came from."]]],
	"astral_court": [
		["flag:year_turned", ["The Court sang the hymn through. We remembered the second note. Then the third.", "Vael has put away the ledger. She says there is nothing left that wants counting."]],
		["flag:boss_thousand_handed & flag:boss_fallen_seraph", ["The eclipse is over and the Sanctum is quiet. We do not know what to pray for. It is restful.", "Seren reads a letter every evening. The same one. He does not look unhappy."]],
		["flag:boss_thousand_handed", ["The sun came out over the Reach. Thirty years. It is smaller than I remembered.", "The sleepers have stopped counting. One of them asked for soup."]],
		["flag:boss_fallen_seraph", ["The red has gone out of the cracks. The light in the Sanctum is only light.", "He asked for someone who would not hesitate. I hope they did not. I hope it was quick."]]],
	"brimhold": [
		["flag:year_turned", ["Kessa let a hearth go out. On purpose. Just to see it lit again.", "It is cold on the upper stair. Cold! I have sent up for a coat. I have never owned a coat."]],
		["flag:boss_crimson_wyrm & flag:boss_mountain_maw", ["The mountain is a mountain and the Cathedral is a hole in the ground. Garrick is staking claims on both.", "No ash this week. You can see clear across the Shelf."]],
		["flag:boss_crimson_wyrm", ["There is a sword over Vorn's forge with PAID chalked under it. He chalks it fresh every morning.", "The ash has stopped falling. I swept my step and it stayed swept."]],
		["flag:boss_mountain_maw", ["No tremors. I set a cup on the table last night and it was still there this morning.", "Garrick went up to the Crucible and sat by it a good while. Talking, somebody said. To the rock."]]],
	"last_lantern": [
		["flag:year_turned", ["The Lamplighter slept. Two days. We took turns with the wick and did not wake him.", "Somebody went out on the black shore without a light, for a dare. Came back bored."]],
		["flag:boss_abyssal_eye", ["It is only dark out there now. You would not think there was a difference. There is a difference.", "Nothing is listening. I said a rude word at the Pit to be sure."]]],
}

## What the people who matter say between errands, as the story goes on: npc -> [[condition, [lines]], ...].
const LEADERS_AFTER := {
	"odric": [
		["flag:year_turned", ["Forty-nine. I looked in a glass this morning. I had been walking about as though I were nineteen and tired.", "There is a queen, and she will not sit on anything. I have had the throne dusted regardless."]],
		["flag:king_lives", ["You know what is under my feet. So do I. We need not discuss it on the stairs.", "Thirty years I let this city think he was dead. Nobody ever asked to see a grave. People are kinder than you would think, or lazier."]],
		["flag:boss_last_titan", ["The east wall is rubble and I have never slept so well. Do not tell the garrison.", "I laid the first new stone myself. Crooked. Bryn would have had it out again."]]],
	"lune": [
		["flag:year_turned", ["I dated a page this morning. An actual date. The first of January. I sat and looked at it for an hour.", "Every ledger in this building has started again where it stopped, mid-line. They do not know there was a gap. I know."]],
		["flag:names_read", ["Twelve names. I say them over before I sleep. Somebody should.", "I go up the hill most nights now. I tell myself it is to take measurements."]],
		["flag:boss_rootmother", ["I dreamed of her again. She was only gardening. She looked up and nodded, the way you nod to a neighbour.", "The Vale's maps hold. I check them every morning, the way you check a wound."]]],
	"sigrun": [
		["flag:year_turned", ["We have had a thaw, and a flood, and an argument about whose field the flood was in. It is the best week I can remember.", "The hound came back. Old and thin and very pleased with himself. He sleeps in the hall. Nobody has dared to move him."]],
		["flag:boss_white_death", ["It has stopped snowing. My people keep looking at me as if I had done it. I tell them who did.", "Thirty-one swords. We have given them back to the families. Some of the families cried. Some asked for the scabbard as well."]]],
	"isra": [
		["flag:year_turned", ["I have seen four sunsets now. I am told one stops counting them eventually. I do not intend to.", "It is cold at night! Nobody told me the desert was cold at night. Nobody alive knew."]],
		["flag:boss_sun_tyrant", ["The sun does not answer me any more. I talk to it anyway. It is restful, talking to something that is not listening.", "The burned pilgrims have their shadows back. They keep turning round to look at them."]]],
	"borik": [
		["flag:year_turned", ["We are casting a new bell. No crack in this one. I have had every apprentice check, and then I checked the apprentices.", "Twelve. I count them every night. Twelve, and then I can sleep."]],
		["flag:boss_bell_keeper", ["The forge bells ring the right hour and I had forgotten how much I hated the wrong one.", "The belfry is quiet. I went down and stood in it. It is just a room with a bell in it. That is all it ever should have been."]]],
	"ysolde": [
		["flag:year_turned", ["The book is finished. Do not ask to read it. It leaves this room over my dead body, which I am now, I understand, entitled to have.", "I am ninety-one. I found that out on Tuesday. I had been eighty for some time."]],
		["flag:boss_world_eater", ["They found a barn in the Coil with the tally still chalked on the door. His hand. Every sack accounted for.", "I have crossed out the word serpent four hundred times. My wrist aches. It is worth it."]]],
	"aeris": [
		["flag:year_turned", ["Snow on the high stair. Proper winter. I have had to learn how to grit a deck.", "She would have loved this wind. It goes somewhere. You can tell it means to arrive."]],
		["flag:boss_storm_herald", ["Stars, every night. I have stopped the children pointing; they were getting cricks in their necks.", "The storm is gone and I keep looking up for it. You miss a thing you have stood under for thirty years. Even that."]]],
	"vael": [
		["flag:year_turned", ["One bead back, for January. I moved a second one this morning. It is the second of January. I am told this will go on.", "Nothing to count but days. I had forgotten that days were for counting."]],
		["flag:boss_thousand_handed", ["The sun came out and I had nothing to write. Thirty years of ledger and the last entry is a blank line.", "The sleepers woke on different numbers. They have been arguing about it since. It is a very good sign."]]],
	"seren": [
		["flag:year_turned", ["I have answered his letter. I burned the answer, as one does. I think he had it.", "The Court will want a new first Keeper for December. I have told them to ask me again in eleven months. Nobody should be asked in a hurry."]],
		["flag:boss_fallen_seraph", ["You did not hesitate. He asked for that. I am grateful and I cannot look at you. Give me a week.", "I polished that armour for him every morning. I am going to polish it once more, and then put it away."]]],
	"kessa": [
		["flag:year_turned", ["I let the great hearth go out, and lit it again, and it lit. I did that four times. Do not tell anyone.", "My father is dead. I can say it now and have it be over. Thirty years I could only say it and have it be going on."]],
		["flag:boss_crimson_wyrm", ["The Cathedral is cold. I walked in. First living thing through that door in thirty years that was not on fire.", "Vorn has his sword. He is unbearable. Let him be unbearable."]]],
	"garrick": [
		["flag:year_turned", ["Winter on the upper stair, they tell me. I have not seen a winter since I had hair.", "Staked a new claim. Named the seam for her. Durra's Reach. It is a good seam. Patient."]],
		["flag:boss_mountain_maw", ["Mountain's a mountain again. I went and sat by the Crucible and told her about it. She always liked to be told how a shift ended.", "No tremors. My cup stays where I put it. I keep checking the cup."]]],
	"lamplighter": [
		["flag:year_turned", ["I slept. Two days, they say. I dreamed of nothing at all. It was the finest thing I ever saw.", "I shall keep the lantern lit. Not because of what is out there. Because it is a nice thing to see from a long way off."]],
		["flag:boss_abyssal_eye", ["It is only dark out there now. I had forgotten that dark could be only dark.", "Nothing is listening. I talk to myself and nobody takes it down."]]],
	"folk_village_4": [
		["flag:year_turned", ["I light it of an evening. Somebody ought to. You never know who is on the road.", "I told her she talked nonsense for thirty years. I had it cut on a stone that I was wrong. Small letters. But cut."]],
		["flag:maren_east", ["She left me the fire. Did not ask. Just looked at me, and then at the woodpile, and got on Tobin's mare.", "I stack it wrong, apparently. Thirty years of watching her from my window and I stack it wrong."]],
		["released:4", ["Maren does not sleep, you know. Has not for years. Goes out at dusk with an armful of sticks. I have decided it is none of my business.", "You have a look about you lately. As if you had remembered where you left something."]]],
}

## What a scout says once the beast behind their gate is gone.
const SCOUT_AFTER := ["It is done, then. I have been camped at this door longer than I like to say.", "I heard it. At the end. It sounded like a person. I am going to tell myself I imagined that.",
	"I think I shall go home. I think I have a home. It has been a while since I looked."]

## What it is like to wake at the fire again. The first times it says so; after that, what there is to notice.
const WAKING := ["You wake beside the fire.", "You wake beside the fire. It was lit for you.", "A fire. Somebody has been here, and gone.",
	"You wake beside the fire. The kindling was laid the way a nurse lays it: small, and dry, and plenty."]

## The questline. Rows: [title, giver, [offer pages], [stages], [closing pages], extra condition, reward].
## Stages: ["visit", area, tile x, text]  ["talk", npc, [what they say], text]  ["released", n, text]
##         ["kill", kind, n, text]  ["have", item, n, text]
const QUESTS := [
	# ------------------------------------------------------------ Act I: The Stopped Calendar
	["The Archivist's Question", "lune",
		["Archivist Lune: You are the knight Maren sent. Good. Can you read the old court script? No. Nobody can. Can you walk up a hill?",
			"There is a ring of standing stones above the King's Road. Twelve of them. I have been up there forty times and I am no longer sure I am seeing what is there, or what I expect to be there.",
			"Go and look at them with eyes that have no theory. Then come and tell me what you saw."],
		[["visit", "calendar_ring", 47, "Climb the hill path from the King's Road to the standing stones"],
			["talk", "lune", ["Archivist Lune: Twelve stones. A month on each. A name under each month, in a script I cannot read, and a date I can.", "It is the same date on all twelve. I thought I had made that up."], "Tell Archivist Lune what you saw"]],
		["Archivist Lune: And the socket in the middle. You saw that too. Then it is real, and something is meant to go in it."],
		"flag:prologue_done", {"coins": 120}],
	["The Gap in the Ledgers", "lune",
		["Archivist Lune: I keep the city's records. I should say: I keep what there is. Come and look at this ledger.",
			"Grain tallies. Every day, in the same hand, for sixty years. And then on one night, in the middle of a line, they stop. The next entry is the following morning, in different handwriting, and it does not mention the gap.",
			"It is the date on the stones. Every book in this archive does the same thing on the same night. Ask the oldest people you can find what happened. I have asked. I would like to know whether they say to you what they say to me. And ask them about the bell. They all mention the bell."],
		[["talk", "folk_aurelle_4", ["Mother Edda: Thirty years ago? I was a girl. It was a hard winter. It has been a hard winter ever since, has it not, or a hard something.", "I remember the bell. I remember thinking it had rung too many times. And then I remember the next morning. I could not tell you what was in between. I do not think anything was."], "Ask Mother Edda in Aurelle what she remembers"],
			["talk", "folk_village_4", ["Old Corwin: That night? I was on the road with a cart. The horse stopped. Would not go on. Stood there shaking till it was light.", "I have never told Maren that. She gets a look."], "Ask Old Corwin in Brindlewick"],
			["talk", "borik", ["Thane Borik: How many? You come down my lift to ask a bellfounder how many? Twelve. It is always twelve at midnight. That is what midnight is.", "...Thirteen. All right. Thirteen. They say the old master rang it himself, with his own hands, and was never seen above the belfry again. We do not speak of it. The great bell has not been right since; you will hear it yourself, at the wrong hours.", "There is no thirteenth hour, knight. It is the first thing an apprentice is taught. So do not ask me what it was that he rang."], "Take the lift down to Deepforge and ask Thane Borik how many times the bell rang"],
			["talk", "lune", ["Archivist Lune: The bell. A horse that would not walk. And nothing in between. Yes. That is what they say to me.", "And thirteen strokes, from a guild that has not miscounted an hour in five hundred years. So it is not that nobody wrote that night down. It is that there was nothing to write. A night with a hole in it, and the hole is exactly one hour wide."], "Return to Archivist Lune"]],
		["Archivist Lune: I am going to say something unscholarly. I do not think that night ever finished."],
		"", {"coins": 160}],
	["One Stone Lit", "lune",
		["Archivist Lune: I have no more questions that walking can answer. The towns have beasts; Castellan Odric will tell you that is your proper work, and he is right.",
			"But do this for me. When you have put one of the twelve down, come back by way of the hill. I want to know if the stones care."],
		[["released", 1, "Release one of the twelve great beasts"],
			["visit", "calendar_ring", 47, "Return to the Twelve Stones"],
			["talk", "lune", ["Archivist Lune: Lit. One of them is lit. I went up at dawn and stood there like a fool with my mouth open.", "And there is word from that country. The weather has changed there. Do you understand me? The weather has not changed anywhere in this kingdom since before I was born."], "Tell Archivist Lune"]],
		["Archivist Lune: The beasts are holding the months. Kill a beast and the month moves on. I have it nearly right. I can feel that I have it nearly right, which is the most irritating feeling there is."],
		"", {"coins": 220, "flags": ["stone_one"], "cut": "first_stone"}],
	["Names Under the Stones", "lune",
		["Archivist Lune: I have worked out the script. Not all of it. Enough for names.",
			"I need three lit stones to check my reading against, and I need the old palace rolls, and the only fair copy of those is under the mountain with the Lorekeeper of Deepforge, who does not lend.",
			"She might read from them aloud, to a knight. Take her these three names and ask her who they were."],
		[["released", 3, "Release three of the twelve"],
			["visit", "calendar_ring", 47, "Read the lit stones on the hill"],
			["talk", "ysolde", ["Lorekeeper Ysolde: Who wants to know? Lune. Of course. Tell her the rolls do not leave this room.", "Read me the names. ...Yes. Yes, I have them. All three. And nine more beside them on the same page, under one heading.", "The heading is THE KEEPERS OF THE MONTHS, BEING THE HOUSEHOLD OF THE KING. They were not beasts, knight. It is a list of people. A smith. A gardener. A bell-ringer."], "Ask Lorekeeper Ysolde in Deepforge who they were"],
			["talk", "lune", ["Archivist Lune: The household. The King's own household, one for every month.", "Then what you are killing has a name. They all do. I wish I had not wanted to know that quite so much."], "Bring the answer to Archivist Lune"]],
		["Archivist Lune: It changes nothing about what has to be done. I notice it changes how I feel about asking you to do it."],
		"", {"coins": 300, "flags": ["names_read"], "cut": "the_household"}],

	# ------------------------------------------------------------ Act II: Ten Thousand Fires
	["What Corwin Would Not Say", "folk_village_4",
		["Old Corwin: Sit down. You have a look I have seen on Maren. You have been remembering things.",
			"Do not tell me what. I am an old man and I sleep badly enough. But there is a road I ought to have told you about, and I did not, because I went down it once, the year my beard went grey, and I have been trying not to think about it ever since.",
			"South of the King's Road, where the brambles close over. Nobody uses it. Because of the stones. Go and ask Maren first if you like. She will tell you I talk too much."],
		[["talk", "elder", ["Elder Maren: Corwin talks too much.", "...Go, then. I will not stop you. I could never stop you. Only come back by the fire afterwards, whatever you find. Promise an old woman that."], "Ask Elder Maren about the road"],
			["visit", "road_of_fires", 14, "Take the overgrown road south from the King's Road"],
			["talk", "tam", ["Tam Ashby: ...Ah.", "Give me a moment. I will be all right in a moment. It is only that you are usually lying down when I see you."], "Speak to the man among the stones"]],
		["Tam Ashby: Tam Ashby. Warden of this road, when it was one. You do not know me. You never do. I know that helm better than my own face."],
		"released:4", {"coins": 260, "start_flags": ["fires_open"]}],
	["The First Stone and the Last", "tam",
		["Tam Ashby: Thirty years ago, the morning after the bell, I found a knight lying dead under the city wall, by the postern. No wound on them. I buried them decently and put up a stone.",
			"A week later I found another, a pace to the west of the first. Same armour. Same helm. I thought: a brother. I buried that one too.",
			"Then another. I stopped thinking it was brothers. I do not find you where you fall, you understand. I find you here, on my road, one pace further west each time, laid out as though somebody had carried you. Nobody carries you. I have sat up and watched. Walk the road, end to end. The first stone is at the eastern end, by the city wall. The newest is at the west. Look at both and then tell me I am mad. I would take it as a kindness."],
		[["visit", "road_of_fires", 246, "Walk east to the first stone, under the city wall"],
			["visit", "road_of_fires", 8, "Walk west to the newest stone"],
			["talk", "tam", ["Tam Ashby: The first is worn smooth. The last has this month's moss on it and no more.", "And the fire-pit beside the last one is warm. It is always warm. Somebody lights it. I have never once caught them at it."], "Return to Tam Ashby"]],
		["Tam Ashby: Ten thousand nine hundred and fifty-seven. I count them every dawn in case I have got it wrong. I have never got it wrong."],
		"", {"coins": 300}],
	["Somebody Lights It", "tam",
		["Tam Ashby: You always come from the west and you always go east and you never get there. Something on the road, or the cold, or nothing at all: you just stop. And the next night there is a fire, and in the morning you are beside it, walking east.",
			"I stopped asking your name the second year. You never had one.",
			"Do something for me that you have never done. Every other time, the fire was lit for you. Light one yourself. Any of the cold pits. I want to see whether the road notices."],
		[["have", "stick", 3, "Gather sticks for a fire"],
			["visit", "road_of_fires", 130, "Lay a fire in a cold pit, halfway down the Road of Fires"],
			["talk", "tam", ["Tam Ashby: It took. Look at that. Thirty years of cold pits and that one is burning.", "You have never got this far east before. Not once. Something is different this time. It may be that there is less holding the year than there was."], "Return to Tam Ashby"]],
		["Tam Ashby: The road ends at the old postern of Aurelle. It is locked from the inside. It has been since the night I found the first of you. I would knock."],
		"", {"coins": 320}],
	["The Postern", "tam",
		["Tam Ashby: I was a warden. I took the King's coin. So I will tell you what a warden is not supposed to tell.",
			"The night before I found the first of you, a rider came out of that postern at a gallop, going west, and the door was barred behind them. A grey-haired woman, riding like a girl. And a boy in a guard's coat stood on the wall above it and watched her go, and did not raise the alarm.",
			"The boy is Castellan now. Go and knock on his door from this side. I should like to be there, but somebody has to mind the stones."],
		[["visit", "road_of_fires", 250, "Walk the Road of Fires to its eastern end"],
			["talk", "odric", ["Castellan Odric: The watch says there is a knight at the postern. Nobody has come to the postern in thirty years. I knew who it would be before I got down the stairs.", "How many? ...Say it again.", "I was nineteen. I was told to bar that door and tell no one what was under the city, and I have done both of those things every day since. I was not told about any stones."], "Knock at the postern, and face Castellan Odric"]],
		["Castellan Odric: The King is not dead. He went down under the city that night and he did not come up, and I locked the door after him because he ordered me to. That is the thing I have kept. I have kept it very well. I am beginning to think I should be ashamed of how well."],
		"", {"coins": 400, "flags": ["postern_open", "king_lives"], "cut": "postern"}],

	# ------------------------------------------------------------ Act III: The Thirteenth Stroke
	["The Nursery Key", "odric",
		["Castellan Odric: I will not open the door under the city. Do not ask me. He ordered it shut and I am the last man alive who took an order from him, and if that stops meaning anything then I do not know what the last thirty years were.",
			"But he gave no order about the nursery. Nobody did. It was simply shut, that night, and nobody has had the heart.",
			"Here. It is the small key. I have carried it so long it has worn a mark in my coat. The door is past the keep, at the east end. Go alone."],
		[["visit", "aurelle", 140, "Find the door of the nursery wing, at the east end of Aurelle"],
			["visit", "princess_garden", 36, "Walk into the garden behind the nursery"],
			["talk", "maren_garden", ["Elder Maren: They sent a boy to Brindlewick on a fast horse. He said the nursery door was open. I was on the road before he had finished saying it.", "Thirty years I have not come east of that meadow. I did not think these knees would do it. It turns out they only wanted a reason."], "Speak to the woman under the pear tree"]],
		["Elder Maren: Sit down by me. On the bench. Mind the little sword. I have something to tell you, and I have told it to you before, and this time I should like it to keep."],
		"released:8", {"coins": 420, "start_flags": ["nursery_open", "maren_east"]}],
	["What Maren Kept", "maren_garden",
		["Elder Maren: I was nurse to the King's daughter. From the day she was born. Her mother did not live to hold her, so I did.",
			"She had the Grey Sleep, in her nineteenth year. There is no cure. The whole household spent that year trying to give her one more good day apiece, and I think they managed it, mostly.",
			"On the last night of December she asked to be dressed in her armour. I did the buckles. At midnight the bell rang twelve, and then it rang once more, and I was looking straight at her, and the bed was empty.",
			"Not dead. I have seen dead. Gone, like a word you had a moment ago. And I knew, the way you know a pan is hot, that she had not been saved and she had not been let go. She had been dropped."],
		[["visit", "princess_garden", 52, "Stand a while under the pear tree"],
			["talk", "maren_garden", ["Elder Maren: I rode west that night. I do not know why west. I rode until the horse would not, and in a meadow at the far end of the old road I found a knight lying by a dead fire, with no mark on them, in armour I had buckled myself. Not breathing.", "I sat by them until dark. Then I lit the fire, because I could not think what else to do with my hands. And in the morning the knight was breathing, and got up, and did not know me, and walked east.", "So I lit it again. Every night. Thirty years. I never knew if it was a kindness. Every night I thought, perhaps tonight I let her rest. And then I thought of you waking in the dark with nothing at all, and I lit it."], "Hear the rest from Elder Maren"]],
		["Elder Maren: I cannot tell you who you are. I have tried, more than once. It does not keep; it is gone from you by morning. You have to get there on your own feet. I think this time you might. You have never come this far."],
		"", {"coins": 440}],
	["Numer's Account", "maren_garden",
		["Elder Maren: I can tell you what I saw. I cannot tell you how it was done; I was a nurse, not a Keeper.",
			"Sister Numer wrote everything down. Everything. She counted the linen. If there is an account of that night it is in her hand, and her pupil has it: the watcher at the Astral Court, Vael, who counts the dark.",
			"And there was a boy who squired for Cassiel. He will be an old man. He carries a letter. Ask them both, and then come back and tell me whether I was right to keep lighting it."],
		[["talk", "vael", ["Vael: I wondered when someone would ask. I have had it thirty years and I have read it once.", "It is the night, in order. The King refuses to go down and turn the year. He has the twelve brought to the Keepers' Hall and asks them, one at a time, in the order of the year, to hold their months where they stand, and she writes down what each of them said. Eleven lines. Then Cassiel says no.", "Then there is a gap. Then, in her hand: He asked again. Not as the King. Cassiel has agreed. Then: the bell-ringer has gone down. And under that, in a hand that is not hers: I will not turn it. A. R.", "And the very last line, crowded in at the bottom, where the ink runs out: The child is not in the bed. Nobody has told him."], "Ask Vael at the Astral Court for Sister Numer's account"],
			["talk", "seren", ["Herald Seren: I was his squire. I polished that armour. I know what he became and I know what he asked for, because I am the one he asked.", "He kept himself longer than any of them. Years. Long enough to write. He wrote: send someone who will not hesitate. He did not know who he was asking for. I do not think I could have carried the letter if I had.", "He told her the year turns whether anyone is ready or not, and that it was a mercy. Then he was the one who stopped it. He knew exactly what he was doing. That is what the wings are, knight. That is the whole of what he fell from."], "Ask Herald Seren about Cassiel"],
			["talk", "maren_garden", ["Elder Maren: Nobody has told him. No. Nobody could. He was already under the city with the door barred, and the only people who knew the bed was empty were me, and a woman turning into something with a thousand hands.", "So he has sat there thirty years keeping a girl alive who is not there to be kept. And she has spent thirty years dying on a road, because he will not let midnight come."], "Return to Elder Maren in the garden"]],
		["Elder Maren: You asked me nothing. You never do. But I will answer it anyway: yes. I think I was right to light it. I think it is the only thing in all of this that anybody did for her and not for themselves."],
		"", {"coins": 480, "cut": "thirteenth_stroke"}],
	["Eleven Lines", "maren_garden",
		["Elder Maren: She wrote down what each of them said. Of course she did. And she would not have carried it away with her; Numer never took a paper out of the room it belonged to.",
			"The room is still there. The Keepers' Hall, under the keep, where the Keepers sat. Twelve chairs and his. I was never let into it. Nurses were not.",
			"Odric will have the key. Odric has the key to everything. Go and read it where it lies, and then come and tell me one thing: whether any of them said no."],
		[["talk", "odric", ["Castellan Odric: The Keepers' Hall. I stood outside that door, that night. I heard the bell-ringer come out crying. I was nineteen; I thought he had been dismissed.", "Take it. I am running out of doors to stand in front of."], "Ask Castellan Odric for the key to the Keepers' Hall"],
			["visit", "hall_of_months", 14, "Go down to the Keepers' Hall, by the keep in Aurelle"],
			["read", "seat_fallen_seraph", "Read what was left at the chair of December"],
			["read", "seat_white_death", "Find the chair nobody sat in"],
			["read", "seat_king", "Read what is at the head of the table"],
			["talk", "maren_garden", ["Elder Maren: One said no, and was asked again. One said it was an order. And one was not even in the room.", "Fenna. Out in the snow after a deer for my girl, and he bound her to it without so much as sending a rider. I had not known that. I do not think I wanted to.", "Eleven lines, and not one of them says: for the King. Did you see that? They say: for her. They say: will she eat. He was the only one in that room who was doing it for himself, and he was the only one who did not know it."], "Tell Elder Maren whether any of them said no"]],
		["Elder Maren: Well. Now you have stood where they stood. You had better go and tell their people. They ought to hear it from somebody who has read the slips."],
		"", {"coins": 480, "start_flags": ["hall_open"]}],
	["What They Were", "maren_garden",
		["Elder Maren: There are people in this kingdom who have spent thirty years living next door to a monster and never knew it had been somebody's aunt.",
			"You know now. They ought to. Not to make it harder. Because when it is over they will want to have known.",
			"Start with the ones under the sky. Tell them who their beast was. You have the names; Lune will have written them on your hand by now."],
		[["talk", "sigrun", ["Jarl Sigrun: Fenna. My mother's sister. She rode out after a white hart and the hound came back without her. We put her name on the wall with the others the Death took.", "We put her name on the wall of the thing she became. Well. That is a northern sort of joke. She would have laughed."], "Tell Jarl Sigrun who the White Death was"],
			["talk", "isra", ["Sun-Speaker Isra: I carried his cup. Taliesin of Tal, who was crowned on the Stone and gave the high crown to his brother because he preferred the sky. He would stand there at noon with his arms out.", "He kept the long light. Of course he did. Of course that is what it turned into. He never could bear for a good day to end."], "Tell Sun-Speaker Isra who the Sun Tyrant was"],
			["talk", "aeris", ["Windwarden Aeris: My mother flew hawks from the high stair. Aelwyn. She said a bird only goes when it is sure of somewhere to come back to.", "She never came back. I thought the storm took her. It is worse and better than that. She is the storm. She has been over my head the whole time."], "Tell Windwarden Aeris who the Storm Herald was"],
			["talk", "odric", ["Castellan Odric: Marshal Bryn. He taught me to stand a watch. He used to say a wall was a promise that the people inside it would be the same people tomorrow.", "He is what walked out of the east with a tower in its fist. I manned a wall against him for thirty years and called him the Titan. He would have approved of the wall. That is the horrible part."], "Tell Castellan Odric who the Last Titan was"],
			["talk", "lune", ["Archivist Lune: Hesper. The gardener. The woman in the dream who asked to be let out.", "I burned my notes on that dream. I am going to write them out again from memory, and this time I am going to put her name at the top of the page."], "Tell Archivist Lune who the Rootmother was"],
			["talk", "maren_garden", ["Elder Maren: They took it the way people take things here. Badly, and then they put the kettle on.", "It will matter to them afterwards. Things you were told in time always do."], "Return to Elder Maren"]],
		["Elder Maren: That is the half of them. The rest are under the ground, where it is harder to say a thing out loud."],
		"", {"coins": 500}],
	["The Ones Below", "maren_garden",
		["Elder Maren: Deepforge. Brimhold. The Last Lantern. I have never seen any of them and I do not suppose I shall.",
			"The people down there have had it worst and said least. Tell them gently. Or tell them the way you tell everything, which is to stand there in a helm until they have finished talking.",
			"And then come back. There is one more who ought to be told, after these."],
		[["talk", "borik", ["Thane Borik: Old Tollan. Master of my guild before I was apprenticed. He rang the hours for fifty years and never once got one wrong.", "And they asked him to ring a thirteenth. You do not know what you are saying, knight. That man would have cut his hand off first. He must have loved somebody very much."], "Tell Thane Borik who the Bell Keeper was"],
			["talk", "ysolde", ["Lorekeeper Ysolde: Garran the Provider. Keeper of the granaries. I have his accounts; he never let a barn stand full while a table stood empty.", "My book says the serpent ate a kingdom. It was feeding one. It simply could not stop. Give me a moment. I have to change a chapter heading."], "Tell Lorekeeper Ysolde who the World Eater was"],
			["talk", "kessa", ["Ashmother Kessa: Brannoch. Say it again. ...That was my father's name.", "The King came down here the autumn before, with his guard and a sword he never paid for, to cut the heart out of my father's old wyrm. Somebody had told him a wyrm's heart burns out any sickness. He struck first and missed, and the guard burned, and my father dragged him out of the Cathedral by the collar.", "And two months later that same King asked him to hold February still, and he did it. For the girl. They told me the Wyrm ate him. Go away for a little while, knight. Come back, but go away."], "Tell Ashmother Kessa who the Crimson Wyrm was"],
			["talk", "garrick", ["Old Garrick: Durra. Forty years on the same seam, her and me. She could carry two men's ore, and I saw her carry the King's girl through the deep workings on her shoulders, the summer before.", "The mountain woke up angry and I thought: that is not like a mountain. It was not the mountain. It was Durra, and somebody had asked her to hold still."], "Tell Old Garrick who the Mountain Maw was"],
			["talk", "lamplighter", ["The Lamplighter: Orrin. I trimmed his wicks. He said the dark month was where the old year went to be forgotten, and that somebody had to watch it go so nobody else need look.", "Nothing has been forgotten down there in thirty years. It has all been piling up, and looking back at him. Of course he became an eye. What else was there for him to become?"], "Tell the Lamplighter who the Abyssal Eye was"],
			["talk", "maren_garden", ["Elder Maren: A wyrm's heart. Yes. He tried everything, that year, before he tried the worst thing. I had forgotten the wyrm.", "He was not a bad man, you know. I should like you to go down there knowing that. He was a man who could not put a thing down."], "Return to Elder Maren"]],
		["Elder Maren: There is one more who ought to be told, and he is under the city, and I am too old for stairs. That one is yours."],
		"", {"coins": 600}],

	# ------------------------------------------------------------ Act IV: The Hollow Throne
	["The Empty Socket", "lune",
		["Archivist Lune: Twelve. All twelve stones are lit. I can see the hill from my window at night now; it looks like a town.",
			"And the socket. I have had my theory about the socket for a year and I have not wanted to say it. Go up and look, and then tell me the shape of it. I want to hear it from someone else first."],
		[["visit", "calendar_ring", 47, "Look into the socket at the heart of the Twelve Stones"],
			["talk", "lune", ["Archivist Lune: A key. It is cut for a key. The year is a lock, knight, and the twelve were the wards of it, and there was always one thing more that turned.", "Under the city there is a clock. I have found it in the oldest plans. Every monarch of this kingdom has gone down to it once a year, at midnight, alone. The plans call it the Year-Clock, and they do not say what it is for, because everybody knew."], "Tell Archivist Lune it is the shape of a key"],
			["talk", "odric", ["Castellan Odric: You need not say it. I have been standing in front of that door since yesterday.", "He ordered me to let no one down. I have decided he was not himself when he gave that order. And I have decided I should have decided that twenty-nine years ago. Both of those are going to be hard to live with. I intend to manage."], "Ask Castellan Odric to open the door under the city"]],
		["Castellan Odric: It is open. I am coming with you as far as my legs go. Do not argue; I outrank you, and I locked it."],
		"released:12", {"coins": 700, "flags": ["undercroft_open"], "cut": "twelve_lit"}],
	["The King's Undercroft", "odric",
		["Castellan Odric: Nobody has been down there in thirty years. I do not know what thirty years of one night does to a place.",
			"He will be at the bottom. There is a small room and a chair. I carried the chair. I remember thinking it was a poor sort of chair for a king, and he said it was the one from the nursery.",
			"Whatever he says to you, he is not saying it to you. Remember that when it gets hard."],
		[["visit", "undercroft_hours", 12, "Go down the stair under Aurelle"],
			["visit", "undercroft_hours", 110, "Cross the King's Undercroft"],
			["visit", "undercroft_hours", 204, "Reach the door at the bottom"]],
		["The door is plain wood. There is a light under it, the colour of a quarter to midnight. Someone on the other side is speaking, very quietly, to nobody."],
		"", {"coins": 800}],
	["The Hollow Throne", "",
		["Behind the door there is a small room, and in the room a chair.", "Thirty years. Ten thousand nine hundred and fifty-seven fires. You have never come this far."],
		[["visit", "hollow_throne", 26, "Go in"], ["kill", "hollow_king", 1, "Wake the Hollow King"]],
		["His hand is still on the key."],
		"", {"coins": 0}],
]

## A second, shorter line that runs beside the first: where the King's last year went. Same rows.
##         ["read", id, text] waits for one of READS to be found.
const CURES := [
	["The Physicians' Accounts", "ysolde",
		["Lorekeeper Ysolde: You again. Sit. The rolls you had me read go on after the list of names, and I have not been able to leave them alone.",
			"It is the King's privy purse for one year. The last one. Six physicians of Tal, paid in gold and then paid again to stay. A hunt, provisioned for a month. A sword, never settled. A gardener's bill for a single day, with no sum entered: only the word gratis.",
			"He spent a kingdom on one bed. I should like to know what he bought with it. I am too old for the surface; you are not. Ask the old ones up top what they saw go by, and then take the list to the Archivist. She will pretend she has not been wondering."],
		[["talk", "folk_aurelle_4", ["Mother Edda: The year the King's girl was ill? Oh, I remember the wagons. Physicians, with their own tents, who would not sleep indoors. A huntress going north with one hound.", "And the King himself riding out in the autumn with forty of the guard, all polished. He came back alone, on foot, with his arm in a sling. Nobody asked. You did not ask him things, that year."], "Ask Mother Edda in Aurelle what she saw go by, that year"],
			["talk", "lune", ["Archivist Lune: The privy purse. She let you see the privy purse. She has never once let me see the privy purse.", "A hunt in the north in November. Physicians in June. A sword from the under-forges. I can place all of those. Things that were paid for leave marks, knight. Go where the money went."], "Take the accounts to Archivist Lune in Aurelle"]],
		["Archivist Lune: I shall keep a page for it. Everything He Tried. It wants a better title. ...No. It does not."],
		"quest:year_04:done", {"coins": 200}],
	["The White Hart", "lune",
		["Archivist Lune: Provisions for a month's hunting, drawn at Hrimhold in November. One rider, one hound. There is a northern story that the blood of the white hart cures any sleep but the last.",
			"It does not, by the way. I have looked. It is only a deer. But somebody rode out after it, and up there the place a hart is taken is always marked. Find the cairn on the Rime Fields."],
		[["read", "hart_cairn", "Find the hart's cairn on the Rime Fields"],
			["talk", "sigrun", ["Jarl Sigrun: You found Fenna's cairn. Then you know she never loosed. My grandmother had it from the hound-boy: she had the hart at twenty paces and unstrung her bow.", "She knew the blood was only blood. She told the King so in his own hall. And then she rode out anyway, because the girl was at the window and wanted there to be a hart.", "She meant to come home and say it had got away from her. She cut the hound loose to run ahead with the news that she was coming. Then it was December."], "Ask Jarl Sigrun in Hrimhold about the hunt"]],
		["Jarl Sigrun: We tell it as a hunt that failed. It did not fail. She went out to fetch a sick child one more thing to hope for, and she fetched it."],
		"", {"coins": 260}],
	["The Physicians of Tal", "lune",
		["Archivist Lune: Six physicians of the Tal school, engaged in June. Paid off in June as well; there is a receipt. And then the same six, paid again, every month to December. For what, if they had already given their answer?",
			"They camped out on the Sunscar by the old temple road. Desert physicians will not sleep under a roof. See what they left."],
		[["read", "physic_case", "Find the physicians' camp on the Sunscar"],
			["talk", "isra", ["Sun-Speaker Isra: The six. Yes. My teacher was the youngest of them. She said the King never once asked whether the girl would live.", "He asked whether she was worse than yesterday. As if a life were only ever one day long, and you could keep it for ever if you never let the day change.", "His brother told him so. Taliesin, out on the Stone, in front of the child: you were never any good at letting go of things. I carried the cup that day. Nobody drank."], "Ask Sun-Speaker Isra in Tal Oasis about the six physicians"]],
		["Sun-Speaker Isra: Take the letter-book to your Archivist. It is the only honest thing anybody was paid for in that whole year."],
		"", {"coins": 320}],
	["The Wyrm's Heart", "lune",
		["Archivist Lune: One sword, to the King's own measure, from the Brimhold forges. Unpaid. And in the same week, the wages of forty of the King's guard, marked: not to be continued.",
			"He went down there in the autumn with forty men and came back with none, and never spoke of it. There is a road of black glass below Brimhold. Something of his will still be on it."],
		[["read", "kings_camp", "Find the King's camp on the Obsidian Road"],
			["talk", "vorn", ["Vorn Cinderfist: That pavilion. Aye. My master pitched it. The King sat in it three days afterwards, burned to the elbow, not speaking.", "The sword was good. Best thing this forge ever made. He put it in the wyrm's back and missed the heart by a hand, and forty men burned for that hand. Old Brannoch carried him out. Brannoch, whose wyrm it was.", "He never paid, and I keep the bill, and it is not for the gold. A man who will not settle a small debt has got a larger one somewhere that he cannot bear to look at."], "Ask Vorn the smith in Brimhold about the sword"]],
		["Vorn Cinderfist: When you put that wyrm down, bring me the sword. I should like to write PAID on something before I die."],
		"", {"coins": 420}],
	["The Blossom That Stayed", "lune",
		["Archivist Lune: A gardener's bill. April. One day's work. No sum: the word gratis, and under it, in the King's own hand: I did not know that could be done.",
			"That is not what a man writes when he pays a bill. That is what a man writes when he has seen something. The gardeners of the Verdant Ruins keep Hesper's doings cut in stone. I should very much like to know what she did in April."],
		[["read", "gardeners_stone", "Read the gardeners' stone in the Verdant Ruins"],
			["talk", "lune", ["Archivist Lune: She held a day. For a sick child, to look at a tree. And he was standing there.", "That is where he had it from. Not from any book in this building. From the kindest thing anyone did all year. He watched a gardener stop a morning, and he thought: then it can be done, and the only question is for how long.", "And she told him. As long as you can bear to. Oh, Hesper. You were talking to the one man in the kingdom who could bear it for ever."], "Tell Archivist Lune what Hesper did"]],
		["Archivist Lune: I have stopped enjoying this, in case you were wondering. I go on because it is true."],
		"", {"coins": 380, "cut": "held_morning"}],
	["His Daybook", "odric",
		["Castellan Odric: Lune tells me you have been following the money. She would. There is a thing the money does not show.",
			"His study is off the keep stair. I shut it that night with everything as it lay. I have the key to that as well. I seem to have the key to everything in this city but the one that matters.",
			"He kept a daybook. I have never opened it. I find I would rather it were you."],
		[["read", "kings_daybook", "Read the King's daybook in his study, by the keep in Aurelle"],
			["talk", "odric", ["Castellan Odric: Do not read it to me. Tell me one thing. Did he know what it would do to them?", "...He did not think of them at all. That is what it says, is it not. He thought about her, and about an hour with nothing in it, and it never once crossed his mind that he was asking twelve people for everything they had.", "I served that man. I would have said yes as well. That is the part I cannot get round."], "Tell Castellan Odric what it says"]],
		["Castellan Odric: The blossom. The bell. The counting. He built it out of the best things anybody did for her that year. Leave the book where it lies. Somebody ought to shut that room, and this time I think it should be from the outside."],
		"flag:king_lives", {"coins": 600, "flags": ["daybook_read"], "cut": "daybook"}],
]

## And one errand that belongs to nobody's act: the man who buries the knight and the woman who
## lights the fire have kept the two ends of one vigil for thirty years and never met.
const VIGIL := [
	["The Two Ends of the Road", "tam",
		["Tam Ashby: You have found out who lights it. I can see it on you. No: do not tell me who. I have gone thirty years not knowing and I should like to get used to the idea slowly.",
			"Only take them a message, from the warden at the other end of the road. Thank you. That is all of it.",
			"Thirty years I have dug, and every morning I have thought: well, at least somebody is doing the other half."],
		[["talk", "maren_garden", ["Elder Maren: A man who buries you. Every time. ...Oh. Oh, I never once thought. I only ever thought about the waking.", "Somebody had to do the other part, and I never asked who. Thirty years. He must have thought he was alone with it. So did I.", "Tell him the nurse says she is sorry she left him the worse half. And tell him the fires would have been easier, had I known that somebody was counting."], "Carry Tam Ashby's thanks to whoever lights the fire"],
			["talk", "tam", ["Tam Ashby: A nurse. Of course it was. Who else lights a fire for somebody and does not stay to be thanked.", "The worse half. No. You tell her: I only ever had to bury a knight. She had to look at one every morning, and say nothing.", "...You need not actually tell her. It is a long road for a message, and I have a feeling she knows."], "Bring her answer back to Tam Ashby"]],
		["Tam Ashby: I have put a mark on my wall that is not a tally. It is only a mark. It is for her end of the road."],
		"quest:year_10:done & !flag:year_turned", {"coins": 300, "flags": ["vigil_done"]}],
]


## What a Keeper says as it is let go. Until the names are read it is only a voice.
static func last_words(boss: String, otherwise: String) -> String:
	if not KEEPERS.has(boss):
		return otherwise
	var k: Array = KEEPERS[boss]
	return "%s: \"%s\"" % [(k[1] as String).split(",")[0], k[3]] if Game.flag("names_read") else "A voice, a person's voice: \"%s\"" % k[3]


## What someone in a town says: what they always said, and once their month has moved on, that too.
static func town_lines(npc_id: String, lines: Array) -> Array:
	if PEOPLE.has(npc_id):
		for row: Array in (PEOPLE[npc_id] as Dictionary).get("lines_when", []):
			if Dialogue.check(row[0]):
				return row[1]
		return lines
	if LEADERS_AFTER.has(npc_id):
		for row: Array in LEADERS_AFTER[npc_id]:
			if Dialogue.check(row[0]):
				return row[1]
		return lines
	if npc_id.begins_with("scout_"):
		return SCOUT_AFTER if Game.flag("boss_" + npc_id.trim_prefix("scout_")) else lines
	if not npc_id.begins_with("folk_"):
		return lines
	for town: String in TOWN_AFTER:
		if npc_id.begins_with("folk_%s_" % town):
			for row: Array in TOWN_AFTER[town]:
				if Dialogue.check(row[0]):
					return (row[1] as Array) + lines.slice(0, 2)
	return lines


## The line for waking at a fire after dying. It depends on who is lighting it.
static func waking() -> String:
	var n := int(Game.data.get("deaths", 0))
	if Game.flag("year_turned"):
		return "You wake beside the fire. It is morning, and a different morning from the last one."
	if Game.flag("maren_east"):
		return "You wake beside the fire. It is stacked badly and burning well. Corwin's work."
	return WAKING[mini(n - 1, WAKING.size() - 1)] if n < WAKING.size() else WAKING[n % WAKING.size()]


## What a Keeper says, in a person's voice, when it has been hurt badly enough to remember it had one.
static func rage_words(boss: String) -> String:
	return (KEEPERS[boss] as Array)[4] if KEEPERS.has(boss) else ""


## What the knight knows so far, as she would put it if she ever said anything: for the Memories page.
static func recap() -> Array:
	var out := ["You woke beside a fire somebody else had lit, with a sword and a helm and no orders. A road ran east."]
	var rows := [
		["flag:prologue_done", "Elder Maren of Brindlewick sent you east to Aurelle. She looked at you for a long time first, and what she said was about slimes."],
		["quest:year_01:done", "Above the King's Road there is a ring of twelve standing stones. A month on each, a name under the month, and the same date on all twelve."],
		["quest:year_02:done", "On that date, thirty years ago, every record in the kingdom stops in the middle of a line. People remember a bell that rang too many times, and then the next morning, and nothing between."],
		["released:1", "When one of the twelve great beasts dies its month moves on, its stone lights, and something comes back to you: a month, a face, a voice saying something kind."],
		["flag:names_read", "They were not beasts. They were the King's own household: the twelve Keepers of the Months."],
		["quest:year_06:done", "South of the King's Road, a man called Tam Ashby has buried you ten thousand nine hundred and fifty-seven times. You always come from the west. You never get there."],
		["flag:king_lives", "The King is not dead. He went down under the city that night, and Castellan Odric, who was nineteen, barred the door behind him and has stood in front of it since."],
		["quest:year_10:done", "Maren was nurse to the King's daughter, who was dying, and who was gone from her bed at the thirteenth stroke. She has lit a fire for a knight every night for thirty years."],
		["quest:year_11:done", "The King would not turn the year. He asked the twelve to hold their months so that midnight should never come. Nobody has told him the bed is empty."],
		["quest:year_12:done", "Eleven of them said yes. Not one said it was for him. One was never asked."],
		["flag:daybook_read", "He made it out of a held morning, a number counted aloud, and an hour that a bell-ringer swore did not exist: out of every kind thing anybody did for her that year."],
		["flag:undercroft_open", "All twelve stones are lit. The socket in the middle of the Ring is the shape of a key, and the key is under the city."],
		["flag:boss_hollow_king & !flag:year_turned", "He knows you. His hand is still on the key."],
		["flag:year_turned", "You turned it. It is January. Your name is Ysmay, and you did not die."],
	]
	for row: Array in rows:
		if Dialogue.check(row[0]):
			out.append(row[1])
	var n := Game.released()
	if n > 0 and n < 12:
		out.append("%d of the twelve stones %s lit." % [n, "is" if n == 1 else "are"])
	return out


## Why the next part of one of the story's lines is not open yet, in words: for the journal.
static func waiting(id: String) -> Array:
	var out := []
	var q: Dictionary = DB.QUESTS[id]
	for part: String in (q.get("requires", "") as String).split(" & ", false):
		if Dialogue.check(part):
			continue
		var p := part.split(":")
		match p[0]:
			"released":
				out.append("Opens when %s of the twelve are released. (%d so far.)" % [p[1], Game.released()])
			"quest":
				var other: Dictionary = DB.QUESTS[p[1]]
				if other.get("line", "") != q.get("line", ""):
					out.append("Opens after \"%s\", in %s." % [other.title, other.line_title])
			"flag":
				out.append("Begins once the prologue is finished." if p[1] == "prologue_done" else "Opens further on in The Stopped Kingdom.")
			"!flag":
				out.append("The year has turned. This was for before.")
	return out


## Read, look at or listen to one of the things the story has left lying about.
static func read(id: String) -> void:
	for row: Array in READS.get(id, []):
		if row[0] == "" or Dialogue.check(row[0]):
			if not Game.flag("read_" + id):
				Game.set_flag("read_" + id)
			var pages: Array = (row[1] as Array).duplicate()
			if id.begins_with("seat_") and Game.flag("boss_" + id.trim_prefix("seat_")):
				pages.append("There is a candle burning at this place now. Nobody lit it. The chair has been pushed in, the way you push in a chair when you are leaving and do not mean to come back.")
			var deaths := int(Game.data.get("deaths", 0))
			if id == "tam_tally" and deaths > 0 and not Game.flag("year_turned"):
				pages.append("The last %s on the wall %s fresher than the rest. He has not mentioned %s. You have not asked." % [
					"stroke" if deaths == 1 else "%d strokes" % deaths, "is" if deaths == 1 else "are", "it" if deaths == 1 else "them"])
			Dialogue.say_pages(pages)
			return


## How many of those have been found, of how many.
static func reads_found() -> Vector2i:
	var n := 0
	for id: String in READS:
		if Game.flag("read_" + id):
			n += 1
	return Vector2i(n, READS.size())


## Whether a region's months have moved on: every Keeper whose arena lies in it has been released
## (or the year itself has turned).
static func region_released(region: String) -> bool:
	if Game.flag("year_turned"):
		return true
	var held := 0
	var freed := 0
	for area: String in World.SPECS:
		var boss: String = World.SPECS[area].get("arena", "")
		if boss in TWELVE and World.SPECS[area].region == region:
			held += 1
			if Game.flag("boss_" + boss):
				freed += 1
	return held > 0 and freed == held


## The weather of a region: the snow, dust, embers or rain a held month keeps falling stop once
## that month is let go.
static func weather(region: String, usual: String) -> String:
	return "" if usual in ["snow", "dust", "embers", "rain"] and region_released(region) else usual


static func install(db: Node) -> void:
	for id: String in PEOPLE:
		var def: Dictionary = (PEOPLE[id] as Dictionary).duplicate(true)
		def["tint"] = ""
		def["quests"] = []
		db.NPCS[id] = def
	# Maren leaves Brindlewick when the nursery is opened, and is not there to come back to afterwards
	if db.NPCS.has("elder"):
		db.NPCS["elder"]["when"] = "!flag:maren_east"
	_line(db, QUESTS, "year", "The Stopped Kingdom")
	_line(db, CURES, "cures", "Everything He Tried")
	_line(db, VIGIL, "vigil", "The Two Ends of the Road")


static func _line(db: Node, rows: Array, line: String, line_title: String) -> void:
	var prev := ""
	for i in rows.size():
		var r: Array = rows[i]
		var id := "%s_%02d" % [line, i + 1]
		var stages := []
		for s: Array in r[3]:
			match s[0]:
				"visit":
					stages.append({"type": "visit", "area": s[1], "x": int(s[2]), "text": s[3]})
				"talk":
					stages.append({"type": "talk", "at": s[1], "say": s[2], "text": s[3]})
				"released":
					stages.append({"type": "released", "n": int(s[1]), "text": s[2]})
				"read":
					stages.append({"type": "read", "id": s[1], "text": s[2]})
				"kill":
					stages.append({"type": "kill", "target": s[1], "n": int(s[2]), "text": s[3]})
				"have":
					stages.append({"type": "have", "item": s[1], "n": int(s[2]), "text": s[3]})
		var need: Array[String] = []
		if prev != "":
			need.append("quest:%s:done" % prev)
		if r[5] != "":
			need.append(r[5])
		db.QUESTS[id] = {"title": r[0], "line": line, "line_title": line_title, "n": i + 1, "of": rows.size(), "giver": r[1], "offer": r[2],
			"stages": stages, "done": r[4], "side": false, "auto": r[1] == "", "requires": " & ".join(need), "reward": r[6],
			"start_flags": (r[6] as Dictionary).get("start_flags", [])}
		if db.NPCS.has(r[1]):
			if not db.NPCS[r[1]].has("quests"):
				db.NPCS[r[1]]["quests"] = []
			db.NPCS[r[1]].quests.append(id)
		prev = id
