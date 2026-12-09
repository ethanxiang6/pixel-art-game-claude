class_name Questlines
## Every quest in the game beyond the five hand-written ones in quests.gd.
##
## - A prologue (8 quests) that walks the knight from the meadow to Aurelle.
## - Twelve main questlines, one per great beast. Each is thirteen chapters of four quests (52 quests):
##   the chapter titles, story beats and endings below are written by hand; the four quests inside a
##   chapter are built from them (a scouting quest, a supply quest, a purge and a hunt for a named foe).
## - Three-quest personal stories for every one of the 72 townsfolk, plus one each for the scouts and
##   wayside travellers: 236 side quests.
## - An epilogue (8 quests, "The Thaw") once the year has turned (the true ending of data/story.gd).
##
## Stage types understood by Quests: kill, have, talk, visit, hunt (a named elite), way (attune a
## waystone), quest (wait for another quest).

const SUPPLY_PARTS := ["What Is Needed", "Stores", "A Fair Trade", "The Quartermaster's List", "Provisions", "Hands and Materials",
	"The Reckoning", "Short Rations", "Tools for the Task", "Paying the Smith", "Counting Stock", "The Last Cartload", "Everything We Have"]
const PURGE_PARTS := ["Thinning Them Out", "Clearing the Ground", "No Quarter", "The Long Sweep", "Driving Them Back", "Holding the Line",
	"Two Fronts", "The Culling", "A Hard Day's Work", "Breaking Their Nerve", "Room to Breathe", "The Push", "Until It Is Quiet"]

## cast: [leader, smith, merchant, left guard, right guard, scout]. places: [area, share of its width, name].
## chapters: [title, the story so far (told when the chapter opens), how it ends].
const LINES := {
	"white_death": {"title": "The Snow That Stays", "boss": "white_death", "tier": 5, "elite": "frost_raider",
		"cast": ["sigrun", "ulf", "marta", "folk_hrimhold_0", "folk_hrimhold_1", "scout_white_death"],
		"foes": ["frost_slime", "snow_hunter", "frost_raider", "frost_wisp"], "mats": ["frost_shard", "stick"],
		"places": [["pinewatch", 0.3, "the hunters' blind"], ["pinewatch", 0.75, "the frozen ford"], ["rime_fields", 0.8, "the cairn field"],
			["rime_fields", 0.55, "the old watchtower"], ["rime_fields", 0.3, "the Keep's shadow"], ["pinewatch", 0.5, "the trail's high bend"]],
		"names": ["Hrafn Ice-Eye", "Skadi the Pale", "Old Bitterjaw", "Gorm Snowblind", "Yrsa Frostbitten", "Keld Nine-Fingers",
			"Halla Rimeheart", "Stig the Unburied", "Vigdis Whitecloak", "Orm Hollow-Helm", "Rind the Last", "The Ward's Hound"],
		"chapters": [
			["A Stranger at the Longfire", "Hrimhold does not trust outsiders. Jarl Sigrun will hear you only after you have bled a little for her people.", "The Jarl nods. It is as much welcome as Hrimhold gives."],
			["Tracks in the Snow", "Hunters are vanishing on Pinewatch Trail. The tracks they leave end in a single enormous print.", "Whatever made that print walks on four legs and carries iron in its back."],
			["The Empty Larder", "The stores are failing early. Without frost shards to keep the meat, Hrimhold starves before midwinter.", "The larder is cold again. The town will eat."],
			["Raiders at the Ford", "Frost raiders have taken the frozen ford. They are not here to plunder; they are running from something.", "A captured raider says only: it took our chieftain's sword and kept walking."],
			["The Swords in Its Back", "Ulf Ironbrow has forged for every hunter who went after the beast. He wants to know how many blades it carries now.", "Ulf counts them twice. Thirty-one."],
			["Grandmother's Count", "The oldest woman in Hrimhold remembers the last long winter, and what the town did to end it.", "She tells you what they did. It did not work then either."],
			["The Wisp Lights", "Blue lights drift over the Rime Fields at night, always toward the Keep. Sigrun wants them followed.", "The lights gather where the beast sleeps, like moths at a cold lamp."],
			["A Bargain with Raiders", "Sigrun sends you to the raiders with an offer no Jarl has made in a hundred years: fight beside us.", "The raiders will stand at the ford. It is not friendship. It will do."],
			["The Old Watchtower", "A tower older than Hrimhold overlooks the Frozen Keep. Its last watchman left a record carved in the wall.", "The record ends mid-word. The claw marks begin where it stops."],
			["Thirty-One Names", "Marta keeps the names of the dead hunters sewn into a fur. She asks you to carry it to the Keep's door, so they see it done.", "The fur hangs at the gate. The wind leaves it alone."],
			["The Third Blow", "The old lore says a wound from winter's own tooth freezes on the third strike. Ulf thinks the beast's ice can be turned on it.", "The edge Ulf shows you is so cold it smokes."],
			["The Seal on the Keep", "Sigrun's line sealed the Frozen Keep. Only she can open it, and only with shards enough to feed the ward.", "The ward takes the shards and goes dark. The door is only a door now."],
			["The White Death", "There is nothing left to prepare. The Jarl walks you to the Keep herself and does not say goodbye.", "Hrimhold lights the Longfire for you. Winter, for the first time in memory, begins to end."],
		]},
	"rootmother": {"title": "The Green Hunger", "boss": "rootmother", "tier": 6, "elite": "vine_slime", "grants": {6: ["stair_open"]},
		"cast": ["lune", "hale", "venn", "folk_aurelle_0", "folk_aurelle_1", "scout_rootmother"],
		"foes": ["moss_slime", "road_hunter", "vine_slime", "jungle_bat"], "mats": ["vine_heart", "stick"],
		"places": [["golden_vale", 0.25, "the broken road"], ["golden_vale", 0.6, "the last farm"], ["golden_vale", 0.85, "the Vale's edge"],
			["verdant_ruins", 0.2, "the drowned gate"], ["verdant_ruins", 0.5, "the gardeners' shrine"], ["verdant_ruins", 0.65, "the root wall"]],
		"names": ["The Creeping Bailiff", "Old Mossback", "Thornling Prime", "The Seed-Carrier", "Gullet-in-the-Green", "The First Gardener",
			"Briar Abbot", "The Page-Keeper", "Tidewalker", "Salt-Hater", "The Dreaming One", "The Gate's Knot"],
		"chapters": [
			["The Archivist's Errand", "Archivist Lune has maps of the Golden Vale that no longer match the land. The forest has moved, she says, and she wants proof.", "Your sketches match nothing in her archive. She is delighted and afraid."],
			["Roots in the Road", "Carters report roots breaking through the Vale road overnight, thick as a man. Something below is growing toward Aurelle.", "The roots all point the same way: east, to the ruins."],
			["The Farmers Who Stayed", "Three farms in the Vale refused to leave. Lune wants them brought in before the green reaches their doors.", "Two families come. The third door is already overgrown."],
			["Spores", "The bats of the Vale carry something on their wings now. Hale the smith wants a sample kept well away from his forge.", "Under Lune's glass the spores are tiny seeds, each with a root already reaching."],
			["The Verdant Ruins", "East of the Vale an old city has drowned in leaves. Lune believes the hunger started there, and that it was planted.", "Among the ruins stands a gate wrapped in living wood. It is breathing."],
			["A Stair Out of Sight", "Lune's oldest map shows a stair in the Vale that climbs above the clouds. Its ward answers only to living green.", "The ward drinks the vine hearts and parts. The Endless Stair is open."],
			["The Gardeners", "The hunters in the ruins are not bandits. They tend the growth, and they call something in the Heartwood 'Mother'.", "A dying gardener tells you she was a queen once, buried alive to feed her city."],
			["What Was Planted", "The archive holds a record of the burial. Lune needs the missing pages, which the gardeners keep as scripture.", "The pages name the rite. It was meant to last one harvest."],
			["The Slime Tide", "The green has learned to walk. A tide of vine slimes is rolling out of the ruins toward the Vale farms.", "The tide breaks at the Vale's edge. It will come again."],
			["Salt and Iron", "Venn the quartermaster remembers what kills roots: salt, iron, patience. He has two of the three.", "The salted line holds. For now the Vale is Aurelle's again."],
			["The Mother's Voice", "Those who sleep near the ruins dream of a woman asking to be let out. Lune has started dreaming it too.", "Lune burns her notes on the dream. Then she asks you what the woman looked like."],
			["The Seal on the Heartwood", "The wooden gate will open for vine hearts given freely. Lune hates that she knows this.", "The living gate unknots. Beyond it something very old turns its attention to you."],
			["The Rootmother", "Lune will not come further. She asks only that you remember the queen had a name, though the archive has lost it.", "The Vale's maps match the land again. Lune writes a name in the margin and will not say whose."],
		]},
	"last_titan": {"title": "Titanfall", "boss": "last_titan", "tier": 7, "elite": "ash_raider",
		"cast": ["odric", "hale", "venn", "folk_aurelle_0", "folk_aurelle_1", "scout_last_titan"],
		"foes": ["road_bandit", "road_hunter", "ash_raider", "ash_wisp"], "mats": ["cinder_coal", "scrap"],
		"places": [["kings_road", 0.3, "the toll ruin"], ["kings_road", 0.7, "the bandits' crossroads"], ["cinder_march", 0.2, "the ash line"],
			["cinder_march", 0.45, "the last garrison"], ["cinder_march", 0.7, "the fallen wall"], ["kings_road", 0.5, "the milestone"]],
		"names": ["Red Hobb", "The Toll-Taker", "Ash-Mouth Gerrit", "Captain Vane", "The Deserter King", "Cinder Bram",
			"Old Smoke", "The Mortar-Eater", "Mason's Bane", "Grey Sergeant", "The Wall-Walker", "The Bastion's Dog"],
		"chapters": [
			["The Castellan's Test", "Castellan Odric does not hire heroes. He hires people who clear roads and come back.", "Odric grunts. You are on the roll."],
			["Wardens of the Road", "Bandits own the King's Road from Emberfall to the city gates. The crown wants it back.", "The road is quiet. Carts are moving again."],
			["The Refugees", "Families are walking in from the east with ash in their hair. They all tell the same story about a walking hill.", "A child draws it for you: a man made of walls, carrying a tower."],
			["Old Stone", "The Titan wears Aurelle's own masonry. Odric wants to know which fortress it was before it stood up.", "It was the eastern bastion. Odric served there as a boy."],
			["Arrows in Its Shoulders", "A whole garrison emptied its quivers into the thing. The survivors are still on the road and still armed.", "The deserters fall in behind you. Odric pretends not to notice."],
			["The Long Road East", "To reach the Cinder March you must cross the Vale, the ruins and the desert. Odric wants the way scouted and marked.", "The way is marked. It is longer than anyone hoped."],
			["Cinders", "The March burns without flame. The raiders who live there have learned to breathe it; you will have to learn faster.", "You can breathe the March now. It tastes of old chimneys."],
			["The Tower Club", "The Titan swings a watchtower. Hale wants a piece of its mortar to learn why it has not crumbled.", "The mortar is mixed with something that was once alive."],
			["The Builders' Mark", "Every stone in the Titan carries the same mason's mark. The mason's line still lives in Aurelle.", "The mason's granddaughter gives you the word that wakes stone. And the one that stills it."],
			["The Last Garrison", "A handful of soldiers still hold a ruin in the March out of pure spite. They will not leave without orders.", "They take Odric's orders, and salute east before they go."],
			["Where It Sleeps", "The Titan returns each dusk to the Fallen Bastion and stands in the gap where it was once a wall.", "It is trying to be a wall again. It has forgotten how."],
			["The Seal on the Bastion", "Odric sealed the Bastion himself to keep fools out. He needs cinder coal to burn the ward away.", "The ward burns off like fog. Odric looks older without it."],
			["The Last Titan", "Odric cannot go. He asks you to use the stilling word if you can, and the sword if you cannot.", "Aurelle's eastern wall is rubble at last. Odric lays the first new stone himself."],
		]},
	"sun_tyrant": {"title": "The King Who Burns", "boss": "sun_tyrant", "tier": 7, "elite": "sand_raider",
		"cast": ["isra", "dakar", "nima", "folk_tal_oasis_0", "folk_tal_oasis_1", "scout_sun_tyrant"],
		"foes": ["sand_raider", "sand_slime", "sun_wisp", "sand_raider"], "mats": ["sun_glass", "gravel"],
		"places": [["sunscar", 0.15, "the fouled well"], ["sunscar", 0.35, "the glass road"], ["sunscar", 0.55, "the caravan hollow"],
			["sunscar", 0.7, "the raiders' rock"], ["sunscar", 0.85, "the temple steps"], ["tal_oasis", 0.5, "the oasis square"]],
		"names": ["Well-Poisoner Hask", "The Glass Walker", "Shadowless Imran", "Dune-Maw", "The Hollow Camel", "Noon Jackal",
			"Standard-Bearer Oz", "The King's Eye", "General Saffar", "Clothcutter", "The Kneeling One", "The Temple's Flame"],
		"chapters": [
			["Water Rights", "In Tal Oasis a stranger earns the right to drink. Sun-Speaker Isra sets the price.", "You may drink. Isra watches to see how much."],
			["Raiders of the Dunes", "The dune raiders take water at spear-point and leave the wells fouled behind them.", "The wells run clear. The raiders have gone to ground."],
			["The Sun-Speaker's Burden", "Isra hears the sun, and lately it screams. She needs sun glass to quiet it long enough to listen.", "Through the glass the scream becomes a voice. It is giving orders."],
			["A King's Road of Glass", "The sand of the Sunscar has fused into a road that leads straight to the old temple. People walk it and do not return.", "The road is warm underfoot at midnight."],
			["The Burned Pilgrims", "Pilgrims come back from the temple without shadows. Dakar the smith says they do not sleep either.", "The pilgrims say the king is generous. They cannot say with what."],
			["Slimes of the Deep Sand", "Something is hollowing the dunes under the caravan route. Nima's traders will not move until it is dug out.", "The caravans roll. Nima pays in full, which is rare."],
			["The Coronation Stone", "Isra's order keeps the stone on which the Tyrant was crowned. It has started to glow.", "The stone shows his face as it was. He looks tired."],
			["Wisps at Noon", "Sun wisps now hunt in daylight and in packs. Each one carries a spark of the king's attention.", "With the wisps gone the oasis feels unwatched for the first time in years."],
			["The Raider Queen", "The raiders have a queen who once served the Tyrant as a general. She will talk, if you can reach her.", "She tells you how he fights: from above, and never twice the same way."],
			["Shade", "Isra asks for the oldest thing in the desert: shade. Enough cloth to roof the square against what is coming.", "The square is roofed. The children think it is a festival."],
			["The Beam", "Survivors agree on one thing. When he levels his spear, the light comes at chest height, then low.", "You have practised until your knees remember."],
			["The Seal on the Temple", "The temple's ward is sunlight itself. Only sun glass enough to drink a noon can break it.", "For one breath the Sunscar is dark at midday. The temple door stands open."],
			["The Sun Tyrant", "Isra blesses you in the sun's name, then in her own, which she says counts for more.", "The sun over Tal Oasis is quiet. Isra sleeps for a day and a night."],
		]},
	"bell_keeper": {"title": "The Last Bell", "boss": "bell_keeper", "tier": 8, "elite": "skeleton", "grants": {6: ["cinder_open"]},
		"cast": ["borik", "grum", "petra", "folk_deepforge_0", "folk_deepforge_1", "scout_bell_keeper"],
		"foes": ["cave_slime", "cave_bat", "skeleton", "cave_bat"], "mats": ["deep_ore", "mushroom"],
		"places": [["rootways", 0.3, "the root gate"], ["rootways", 0.7, "the collapsed stair"], ["glowcap_grotto", 0.2, "the glowcap beds"],
			["glowcap_grotto", 0.4, "the bone hall"], ["glowcap_grotto", 0.75, "the old city's arch"], ["glowcap_grotto", 0.55, "the Belfry stair"]],
		"names": ["The Dripstone Thing", "Ringer Hod", "Thirteen-Strokes", "Foreman Null", "The Screech", "Warden of the Shaft",
			"Founder's Ghost", "The Clock-Thief", "Chainlink", "Capwarden", "The Counter", "The Belfry's Latch"],
		"chapters": [
			["Under the Mountain", "Deepforge has no sky and little patience. Thane Borik will judge you by what you carry out of the dark.", "Borik weighs the ore in his hand and finds you worth feeding."],
			["The Rootways", "The tunnels up to Whisperwood are thick with slimes. Until they are cleared, Deepforge is cut off from the surface.", "The Rootways are passable. The first surface trader in a year comes down them."],
			["Bells at the Wrong Hour", "The forge bells that keep Deepforge's time are ringing by themselves. Somewhere deeper, another bell is answering.", "Grum counts the answering strokes. Thirteen."],
			["The Old City", "Below the Grotto lies the city Deepforge was dug to replace. Its dead have started walking the upper halls.", "The dead carry bell-ringers' tools. They are going to work."],
			["Bat Season", "Cave bats are pouring up from the deep in numbers nobody has seen. Bats flee noise.", "The bats thin. The noise that drove them does not."],
			["The Shaft to Cinderdeep", "Borik guards the only shaft to the underworld. He will show it to someone who has laid Deepforge's dead to rest.", "Borik unbars the burning shaft. Cinderdeep lies open below."],
			["The Bellfounders' Guild", "The old city cast one great bell to call its people home. Petra's family were its founders.", "Petra shows you the mould. The bell was cast with a crack already in it."],
			["What the Toll Does", "Miners caught by the toll fall where they stand and wake hours later, older. Borik wants it understood.", "The toll does not stun. It takes a little time from you and keeps it."],
			["The Keeper's Chains", "Something huge was chained to the bell as its ringer. The chain was forged in Deepforge, and Grum has the tally.", "The tally is short four links. It can reach further than anyone thought."],
			["Glowcap Light", "The Sunken Belfry is black as a sealed vein. Glowcaps will hold a light there when nothing else will.", "The path to the Belfry glows a soft green. It is almost pretty."],
			["Thirteen Strokes", "The Keeper rings thirteen and then rests. Borik's scouts died learning that.", "You know the count now. You know when to jump."],
			["The Seal on the Belfry", "Borik's grandfather sealed the Belfry with deep ore and a promise. Borik will break both.", "The ore runs like water. The promise, Borik says, was a bad one."],
			["The Bell Keeper", "Borik gives you no speech. He hands you a wad of wax for your ears and laughs when you take it seriously.", "The forge bells ring the right hour. Deepforge sleeps through the night."],
		]},
	"world_eater": {"title": "What the Serpent Ate", "boss": "world_eater", "tier": 9, "elite": "skeleton",
		"cast": ["ysolde", "grum", "petra", "folk_deepforge_0", "folk_deepforge_1", "scout_world_eater"],
		"foes": ["crystal_slime", "deep_hunter", "glow_wisp", "vine_slime"], "mats": ["crystal_shard", "vine_heart"],
		"places": [["crystal_veins", 0.25, "the humming wall"], ["crystal_veins", 0.5, "the offering tunnel"], ["crystal_veins", 0.85, "the prism gallery"],
			["verdigris_deep", 0.2, "the green threshold"], ["verdigris_deep", 0.5, "the eaten castle"], ["verdigris_deep", 0.75, "the warm wall"]],
		"names": ["The Hum", "Offering-Bearer", "Captain of Bones", "Prism Glutton", "The Gardener Below", "Three-Rune",
			"The Librarian", "Sergeant Unending", "Scale-Thief", "The Underliner", "Old Forty-Breaths", "The Coil's Knot"],
		"chapters": [
			["The Lorekeeper's Price", "Ysolde keeps the one book about the serpent. She will let you read it for a favour, and then another.", "She opens the book to the first page. Most of it is bite marks."],
			["The Crystal Veins", "The Veins hum, and lately the hum has a rhythm, like something breathing against the far wall.", "The rhythm is slow. One breath to every forty of yours."],
			["The Hunters in the Dark", "Deep hunters stalk the Veins, and they have stopped taking prey. They are leaving it as offerings.", "The offerings all lie pointing down the same tunnel."],
			["A Kingdom's Worth of Bones", "The book says the serpent ate a kingdom. Ysolde wants to know whether that is a figure of speech.", "It is not a figure of speech. You found the granaries of a whole province, barns and all, inside it."],
			["Prisms", "Crystal slimes grow fat on whatever the serpent sheds. Their cores might show what it is made of.", "Under the lens the core is a scale, folded a thousand times."],
			["The Verdigris Deep", "Past the Veins the stone turns green and wet. Things grow there that should need the sun.", "The growth follows the serpent's warmth like a garden follows a wall."],
			["Six Eyes", "Every account mentions the eyes. Ysolde thinks the runes between them are a name, and names can be read.", "You copied three runes before the wall moved."],
			["The Second Book", "A second copy of the serpent's book was kept in the eaten castle. It may hold the pages Ysolde's lacks.", "The second book is whole. Its last page is a recipe."],
			["Skeleton Crews", "The dead of the eaten kingdom still man their walls inside the Coil. They do not know they lost.", "You tell the dead captain the war is over. He thanks you and lies down."],
			["The Armourer's Dream", "Grum has heard that a single scale would make armour nothing could pierce. He wants one more than he wants to be sensible.", "Grum holds the shed scale and is quiet for a long time."],
			["Sure Death", "Ysolde's book rates every beast. Beside the serpent someone has written two words and underlined them.", "You have read the two words. You are going anyway."],
			["The Seal on the Coil", "The Coil is sealed with crystal and living vine, grown together. Ysolde can unpick it, given enough of both.", "The seal comes apart in her hands like wet paper. Warm air rolls out."],
			["The World Eater", "Ysolde asks you to bring back the name between its eyes. She would like to know what to call the end of the world.", "Ysolde writes the name in her book, closes it, and puts it on the highest shelf."],
		]},
	"storm_herald": {"title": "The Sky Is Falling", "boss": "storm_herald", "tier": 10, "elite": "sky_sentinel", "grants": {8: ["empyrean_open"]},
		"cast": ["aeris", "corvin", "lira", "folk_skyhaven_0", "folk_skyhaven_1", "scout_storm_herald"],
		"foes": ["harpy", "gale_wisp", "sky_hunter", "sky_sentinel"], "mats": ["sky_feather", "stick"],
		"places": [["cloud_stair", 0.4, "the porters' rest"], ["cloud_stair", 0.8, "the harpy ledges"], ["gale_isles", 0.3, "the first beacon"],
			["gale_isles", 0.7, "the silent isle"], ["stormspire", 0.25, "the glass wreck"], ["stormspire", 0.6, "the sentinel causeway"]],
		"names": ["Ledge-Queen Skree", "The Porter-Taker", "Sparkfeather", "Beacon-Breaker", "High Priest of Rain", "The Wreck's Shadow",
			"Stormwarden Kaul", "Lantern-Eater", "First Sentinel", "The Last Verse", "Coppertongue", "The Eyrie's Gale"],
		"chapters": [
			["Thin Air", "Skyhaven hangs where the air is thin and trust is thinner. Windwarden Aeris wants to see how you move on a ledge.", "You did not fall. Aeris has seen worse first days."],
			["The Endless Stair", "Harpies nest all along the stair, and the supply porters have stopped climbing.", "The porters are climbing again, complaining the whole way."],
			["Feathers in the Wind", "Feathers longer than a man keep drifting down onto the isles, crackling. Corvin the smith will not touch them barehanded.", "Corvin grounds the feather with a nail. It burns a hole in his bench."],
			["The Gale Isles", "The outer isles have gone silent. Aeris fears the storm has taken them and wants every beacon relit.", "The beacons burn. Two isles answer; one does not."],
			["Skyward Hunters", "The sky hunters have turned from raiding to worship. They leave their kills on the high rocks for the storm.", "The offerings are gone by morning. Something collects."],
			["Lira's Missing Ship", "Lira of the Docks lost a cloudship to a single stroke of lightning that came from below.", "The wreck's mast is fused into glass. The crew's shadows are burned into the deck."],
			["The Storm That Stays", "Storms pass. This one has circled Stormspire for a year. Aeris reads weather like a book, and this page frightens her.", "It is not weather. It is a nest."],
			["Storm Lanterns", "The way up to the Empyrean is hidden inside the storm. Feathers from the high winds will light it.", "The lanterns catch. A golden stair shows through the cloud."],
			["Sentinels", "The Spire's old guardians have woken and taken the Herald's side. They hold the only path to the Eyrie.", "The sentinels fall back up the Spire. They will not fall further."],
			["What It Heralds", "The old songs call it a herald. Aeris wants to know what it is announcing.", "The song's last verse says: when the Herald falls silent, look up."],
			["Reading the Lightning", "Before it strikes, the air tastes of copper and the hair on your arms stands. Aeris can teach you to notice.", "You taste copper in your sleep now. That is the lesson working."],
			["The Seal on the Eyrie", "The Eyrie is warded by wind that never drops. Enough sky feathers will give it something else to carry.", "The wind takes the feathers and forgets the door."],
			["The Storm Herald", "Aeris ties a red cord to your wrist. Skyfarers do it so that the body can be known.", "The storm over Stormspire unwinds. For the first time in thirty years, Skyhaven sees stars."],
		]},
	"thousand_handed": {"title": "The Counting Dark", "boss": "thousand_handed", "tier": 12, "elite": "seraph_guard",
		"cast": ["vael", "auriel", "thessaly", "folk_astral_court_0", "folk_astral_court_1", "scout_thousand_handed"],
		"foes": ["seraph_guard", "void_wisp", "void_bat", "choir_hunter"], "mats": ["halo_shard", "void_dust"],
		"places": [["halo_fields", 0.6, "the edge of light"], ["halo_fields", 0.85, "the healers' post"], ["eclipse_reach", 0.15, "the turned picket"],
			["eclipse_reach", 0.4, "the dust drifts"], ["eclipse_reach", 0.65, "the lamp-line's end"], ["eclipse_reach", 0.8, "the Dais stair"]],
		"names": ["The Eleventh Pace", "Counter Ansel", "Captain Turned-About", "Shard-Hoarder", "The Dust Merchant", "Fingerless",
			"Palm-Bearer", "The Tally-Bat", "Lamp-Snuffer", "The Small Number", "Vael's Shadow", "The Dais Warden"],
		"chapters": [
			["The Eclipse-Watcher", "Vael has watched the same eclipse for thirty years. It has not ended. She needs hands that are not hers.", "Vael marks your name in a ledger with a great many crossed-out names."],
			["The Edge of Light", "Beyond the Halo Fields the light of the Empyrean simply stops. Vael wants the edge measured.", "The edge has moved eleven paces since her last measure. Inward."],
			["Counting", "Those who linger at the Reach start counting and cannot stop. The Court's healers have a ward full of them.", "Every patient is on the same number."],
			["Guardians Gone Dark", "Seraph guards posted at the Reach have turned their spears around. They stand facing the Court.", "The fallen guards had tally marks cut into their gauntlets."],
			["Halo Shards", "Light itself shatters near the eclipse. Auriel the Maker thinks the shards can be set into a lamp the dark cannot eat.", "Auriel's lamp burns black-white. It hurts to look at and you are glad of it."],
			["Void Dust", "The dark sheds. Thessaly sells the dust at a scandalous price to people who should know better.", "Thessaly agrees to stop. She does not agree to refund."],
			["A Thousand Fingers", "A survivor says it counts on its fingers, and that it has enough of them to count everyone.", "It is counting the living. It is nearly done."],
			["The Six Palms", "Vael's oldest chart shows six hands raised around a black sun, each with an eye in the palm.", "The eyes are open in her chart now. They were closed last year."],
			["Bats of the Reach", "Void bats carry the count from the Dais out into the world, a number at a time.", "With the bats gone the count stutters. It starts again from one."],
			["The Lamp-Line", "Vael wants a line of Auriel's lamps from the Court to the Dais, so that there is a way back.", "The line is lit. From far off it looks like a seam in the dark."],
			["The Last Number", "Vael has worked out what number it is counting to. She will not say it aloud and writes it down instead.", "You have read the number. It is not very large."],
			["The Seal on the Dais", "The Dais is sealed by the eclipse itself. Enough broken light will open it for a moment.", "The black sun blinks. The Dais is open."],
			["The Many-Handed", "Vael closes her ledger. She says that whatever happens, the count ends today.", "The eclipse ends after thirty years. Vael watches the sun come out and has nothing to write."],
		]},
	"crimson_wyrm": {"title": "The Sword in the Wyrm", "boss": "crimson_wyrm", "tier": 11, "elite": "cinder_knight", "grants": {8: ["abyss_open"]},
		"cast": ["kessa", "vorn", "sable", "folk_brimhold_0", "folk_brimhold_1", "scout_crimson_wyrm"],
		"foes": ["imp", "lava_slime", "cinder_knight", "ember_wisp"], "mats": ["brimstone", "gravel"],
		"places": [["ashfall", 0.3, "the buried road"], ["ashfall", 0.7, "the ash drifts"], ["obsidian_road", 0.2, "the glass under the glass"],
			["obsidian_road", 0.4, "the knights' picket"], ["obsidian_road", 0.75, "the dreaming hollow"], ["obsidian_road", 0.55, "the Cathedral steps"]],
		"names": ["Coal-Thief Prime", "The Ash Drowner", "Sir Unpaid", "Glasswalker", "Captain of the Burning Guard", "Hearth-Eater",
			"The Stair's Toll", "Sable's Loss", "Dream-Singed", "The Heart-Seeker", "Bootburner", "The Cathedral's Breath"],
		"chapters": [
			["Ash and Welcome", "Brimhold welcomes anyone who can stand the heat. Ashmother Kessa decides who can.", "You are still standing. Kessa hands you water that is nearly cool."],
			["Imps", "Imps are stealing coal from the hearths, and a town down here lives or dies by its hearths.", "The hearths are safe. The imps have learned your face."],
			["Ashfall", "The road down from the Veins is buried deeper every week. Kessa wants it cleared before Brimhold is sealed in.", "The road is open. Ash is already settling on it again."],
			["The King's Sword", "There is a sword in the Wyrm's back. Vorn the smith says it was forged in Brimhold, for a king who never paid.", "Vorn still has the bill. He has kept it for the principle."],
			["The Obsidian Road", "The road to the Cathedral is black glass, laid by the Wyrm's breath over an older road of stone.", "Under the glass you can see the old road, and the people still on it."],
			["Cinder Knights", "The king's guard followed him down and burned with him. They walk the Obsidian Road still, on fire and on duty.", "A knight speaks before he falls: the king struck first, and missed the heart."],
			["Hearth Coal", "Brimstone keeps Brimhold breathing. Kessa needs it stockpiled before she will spare anyone for a hunt.", "The stockpile is full. Kessa counts it and almost smiles."],
			["The Stair Nobody Takes Twice", "Past the Magma Shelf a stair goes down into something worse than fire. Kessa will show it, for a price in brimstone.", "Kessa unlocks the stair to the Abyss, and tells you she will not come looking."],
			["Sable's Wager", "Sable is taking bets on whether the Wyrm is asleep or waiting. She wants someone to go and look.", "It is asleep. It is also dreaming, and the dreams are setting things alight."],
			["The Heart It Guards", "They say a wyrm's heart burns any sickness out of the one who is given it. The king wanted exactly that.", "The king wanted it for someone. No one down here remembers who."],
			["Fire on the Floor", "Its fire rolls along the ground like water. Kessa makes you practise on burning oil until you stop singeing your boots.", "Your boots survived the last run. Kessa calls that ready."],
			["The Seal on the Cathedral", "The Cathedral was sealed to keep the Wyrm asleep. Breaking the seal will wake it. That is the point.", "The seal cracks. From inside comes one long breath, drawn in."],
			["The Crimson Wyrm", "Vorn asks you to bring back the sword. Kessa asks you to bring back yourself.", "The king's sword hangs over Vorn's forge, paid for at last."],
		]},
	"mountain_maw": {"title": "The Mountain Wakes", "boss": "mountain_maw", "tier": 11, "elite": "cinder_knight",
		"cast": ["garrick", "vorn", "sable", "folk_brimhold_0", "folk_brimhold_1", "scout_mountain_maw"],
		"foes": ["lava_slime", "ember_wisp", "cinder_knight", "imp"], "mats": ["brimstone", "deep_ore"],
		"places": [["magma_shelf", 0.2, "Garrick's old seam"], ["magma_shelf", 0.4, "the ring of lamps"], ["magma_shelf", 0.65, "the grey gallery"],
			["magma_shelf", 0.8, "the heart seam"], ["obsidian_road", 0.85, "the banner rocks"], ["magma_shelf", 0.5, "the Crucible's rim"]],
		"names": ["Seam-Squatter", "The Chewing", "Shift-Boss Ember", "Lamp-Keeper", "Greyhand", "Four Banners",
			"Roof-Bringer", "The Slow Pulse", "Powder-Thief", "Patient Stone", "The Hurry", "The Crucible's Jaw"],
		"chapters": [
			["Forty Years a Miner", "Old Garrick dug the mountain for forty years before it opened its eyes. He wants someone to hear what he knows.", "Garrick talks until the fire burns low. You understand perhaps half."],
			["The Magma Shelf", "The Shelf was Garrick's best seam. Now it crawls with things born out of the heat.", "The Shelf is quieter. The mountain is not."],
			["Tremors", "Brimhold shakes on a schedule. Garrick has been timing it and says the mountain is chewing.", "The tremors match a jaw closing. Something is still in it."],
			["The Lost Shift", "Twenty miners went in on the day the mountain woke. Their lamps were seen moving for a week afterward.", "You found their lamps arranged in a ring, still warm."],
			["Embers That Think", "The ember wisps on the Shelf move like a crew working a seam. Garrick recognises the pattern.", "The wisps are the lost shift. They are still digging."],
			["Skin Like Stone", "Miners who breathe the Shelf too long turn grey and slow. Vorn thinks the same thing happened to the mountain, the other way round.", "The mountain was alive first. It only looked like stone."],
			["The Castles on Its Brow", "There are fortresses built on the Maw's head by people who took it for a hill. Some still fly banners.", "The banners are all Aurelle's: four garrisons, sent up in thirty years to hold it down. None of them came back."],
			["Falling Sky", "When it roars, the cavern roof comes down. Garrick can read where from the dust.", "You can read the dust too. It gives you one heartbeat's warning."],
			["The Heart Seam", "Garrick's last dig struck something that beat. He covered it over and told no one.", "You uncovered it. It is as wide as a house, and slow."],
			["Brimstone for the Crucible", "Only heat answers heat. Sable can get the brimstone, and Garrick knows where to pack it.", "The charges are set along the Crucible's rim."],
			["A Mountain's Patience", "Garrick says the trick with a mountain is never to hurry. It has already waited longer than you can.", "You have learned to wait through a roar and move in the quiet after."],
			["The Seal on the Crucible", "The miners sealed the Crucible in a panic, with whatever burned. Garrick can open it the same way.", "The seal burns through. The heat beyond is like a held breath."],
			["The Mountain Maw", "Garrick walks you to the edge and stops. He says he has been in there once, and that once is what a man gets.", "The mountain is only a mountain. Garrick stakes a new claim on it the same day."],
		]},
	"fallen_seraph": {"title": "The Best of Us", "boss": "fallen_seraph", "tier": 12, "elite": "seraph_guard",
		"cast": ["seren", "auriel", "thessaly", "folk_astral_court_0", "folk_astral_court_1", "scout_fallen_seraph"],
		"foes": ["light_wisp", "seraph_guard", "choir_hunter", "seraph_guard"], "mats": ["halo_shard", "stick"],
		"places": [["empyrean_gate", 0.3, "the outward post"], ["empyrean_gate", 0.7, "the two torn wings"], ["halo_fields", 0.2, "the shard field"],
			["halo_fields", 0.4, "the held note"], ["halo_fields", 0.55, "the archers' vigil"], ["halo_fields", 0.7, "the Sanctum steps"]],
		"names": ["Gate-Captain Uriel", "The Wing-Bearer", "Shard-Follower", "First of the Choir", "The Lawful Order", "Thornsmith's Regret",
			"Archer Penitent", "The Altar Guard", "Red-in-the-Seam", "The One Who Hesitated", "Letter-Carrier", "The Sanctum's Halo"],
		"chapters": [
			["The Herald's Grief", "Herald Seren speaks for the Court, and the Court does not speak of him. Prove you can keep a confidence.", "Seren says his name once, quietly, and then never again."],
			["The Empyrean Gate", "The gate guards answer to no one now. They stand where he posted them and attack what approaches.", "The gate is passable. The guards died facing outward, as ordered."],
			["Six Wings", "He had six wings. Two were taken as punishment, which is how the Court tells it.", "A guard's journal says he tore them off himself."],
			["The Broken Halo", "When he fell his halo shattered across the Halo Fields. The shards still try to return to him.", "The shards in your pack all lean the same way."],
			["Wisps of the Choir", "The lights in the Fields are what is left of his choir. They sing a single held note.", "The note is the first of a hymn. They cannot remember the second."],
			["What He Refused", "Seren admits there was an order. He will say only that it was lawful.", "It was lawful. Auriel made the blade for it and has not forged a weapon since."],
			["The Thorned Crown", "The crown he wears was not a punishment either. Thessaly sold him the thorns.", "He asked for thorns that would not stop hurting. He paid double."],
			["The Choir Hunters", "Some of the Court's archers followed him down. They hunt anyone who comes to end his penance.", "The last archer says he does not want to be saved. He wants to be stopped."],
			["The Sanctum", "He fell into the oldest sanctum in the Court and has stood on its altar ever since, sword in hand.", "The altar stone is worn into two footprints."],
			["Red in the Cracks", "His armour is splitting, and what shows through is not light. Seren needs to know how far it has gone.", "It has gone to the heart. There is not long."],
			["Mercy", "Seren asks whether you would rather fight him angry or grieving. It is not a rhetorical question.", "You chose. Seren writes it down and seals the letter."],
			["The Seal on the Sanctum", "The Sanctum is sealed with his own halo. Bring enough of it together and it will open, wanting to be whole.", "The shards fuse and the door swings wide. The light inside is red."],
			["The Fallen Seraph", "Seren gives you the sealed letter to read afterward. He says it will make sense then.", "The letter says: thank you. He asked us to send someone who would not hesitate."],
		]},
	"abyssal_eye": {"title": "Before There Was Light", "boss": "abyssal_eye", "tier": 13, "elite": "void_slime",
		"cast": ["lamplighter", "nyx", "wick", "folk_last_lantern_0", "folk_last_lantern_1", "scout_abyssal_eye"],
		"foes": ["void_slime", "void_bat", "shade", "void_wisp"], "mats": ["void_dust", "stick"],
		"places": [["abyss_descent", 0.3, "the held stair"], ["abyss_descent", 0.7, "the oil seep"], ["chained_span", 0.3, "the scored links"],
			["chained_span", 0.7, "the great anchors"], ["lightless_sea", 0.3, "the first marker"], ["lightless_sea", 0.7, "the black shore"]],
		"names": ["Stair-Crawler", "The Oil Drinker", "Listener", "Link-Tester", "The Bowing Shade", "Anchor-Breaker",
			"Wick's Debtor", "Tide-in-the-Dark", "The False Floor", "Nameless Lamplighter", "The Blank Space", "The Pit's Lid"],
		"chapters": [
			["Close to the Light", "At the bottom of the world one lantern burns, and one old man keeps it. He asks what you are willing to see.", "The Lamplighter trims the wick and says you will do."],
			["The Long Descent", "The stair from the Magma Shelf is the only way in or out. It needs holding.", "The stair is held. For now things only come up it slowly."],
			["Oil", "The lantern burns void dust rendered to oil. Without it the Last Lantern is only a name.", "The reservoir is full. The flame stands a hand taller."],
			["The Ones Who Listen", "Nyx forges in the dark by ear. She says the Abyss has a sound, and that it changed when you arrived.", "It is listening for you now, Nyx says. Specifically."],
			["The Chained Span", "A bridge of chain crosses the dark, forged by the first people to come down here. Something is testing every link.", "The Span holds. Three links are scored halfway through."],
			["Shades", "The shades on the Span were lamplighters once. Each one let the lantern go out, one time.", "A shade stops at the edge of your light and bows before it goes."],
			["What the Chains Hold", "The chains were not made to cross the dark. They were made to hold something in it.", "The great chains run down into the Pit. Two have already broken."],
			["Wick's Ledger", "Wick sells light by the hour and keeps a ledger of who did not come back for change.", "Wick asks you to read him the last page. He can no longer make himself."],
			["The Lightless Sea", "Beyond the Span the dark is deep enough to have tides. The Lamplighter wants its shore marked.", "Your markers are still burning. Nothing has ever burned there before."],
			["Seeing Through", "It shows you things that are not there and hides those that are. Nyx can teach you to trust the floor.", "You crossed the forge blindfolded. Nyx is nearly impressed."],
			["The First Lamplighter", "The Lamplighter is not the first. He shows you the names, and the space left under his own.", "He offers you the chisel. You hand it back for now."],
			["The Seal on the Pit", "The Pit opens for those who have walked in the dark long enough to stop fearing it. Or for enough dust to pass for it.", "The dark around the Pit draws back like a lid."],
			["The Abyssal Eye", "The Lamplighter gives you a candle stub. He says the lantern started as one of these.", "The Last Lantern burns steady. For the first time the Lamplighter sleeps."],
		]},
}

## Personal stories for the townsfolk. Each role has three quests: [title, [offer pages], [stages], [closing pages]].
## Stage shorthand: v0.3 = visit the wild at 30%, V0.5 = visit the far side country, kA/kB/kC = defeat the local foes,
## hM = gather the local material, hS/hG = sticks/gravel, E0.6 = hunt a named beast in the wild, W = attune the town's waystone,
## t = return. Words in braces are filled in per town.
const SIDE_ARCS := {
	"guard_l": [
		["Eyes Past the Gate", ["I stand this gate from dark to dark, and I cannot leave it. Something has been moving out in {wild}, just past where my eyes give out.", "Walk it for me. Tell me what is there, and thin out the {foeA} while you are at it."],
			["v0.3", "kA", "t"], ["So it is only {foeA}. Only. I will sleep a little better, on the nights I sleep."]],
		["A Blade Kept Sharp", ["The watch's spare blades are rust and good intentions. The smith will reforge them, but not for nothing.", "Bring {mat}, and deal with the {foeB} that have been testing the wall. I will see you get something for your trouble."],
			["kB", "hM", "t"], ["That will keep an edge on the watch through the season. {town} owes you, though {town} will not say so."]],
		["The One That Got Away", ["There is one out there I have watched for a season. Bigger than the rest, and clever. It watches me back.", "The others call it {elite}. I cannot leave the gate. You can. End it, and the watch is in your debt."],
			["v0.7", "E0.7", "t"], ["Dead? You are sure. Good.", "I have stood here every night wondering which of us would blink first. Strange to have it settled by someone else. Take this; it was meant for whoever relieved me."]],
	],
	"guard_r": [
		["Counting Travellers", ["Fewer people come down this road each week. I count them. It is most of my job.", "Go out along {far} and see what is stopping them. If it is {foeC}, stop them back."],
			["V0.5", "kC", "t"], ["Then the road is only dangerous, not closed. I can work with dangerous."]],
		["The Watch Fire", ["A watch fire burns out in {far} to guide people in. Nobody has fed it in days.", "Sticks to burn and {mat} to trade for oil. Light it, stand by it a while, and come back."],
			["hS", "hM", "V0.4", "t"], ["I saw it from here. First time in a week. Somebody out there saw it too, I hope."]],
		["A Proper Patrol", ["I have asked for a patrol for a year. The answer is always next year.", "So I am asking you. Both sides of {town}: the {foeA} and the {foeC}. Make it look as though we have an army."],
			["kA", "kC", "V0.7", "t"], ["That is more than a patrol. That is a reputation.", "They will think twice about this gate now. Here. The watch does not pay much, but it pays."]],
	],
	"worker_a": [
		["Lost Tools", ["I left my tools out in {wild} when the {foeA} came. A year's wages, lying in the dirt.", "They are near the middle of it, where the ground levels. Fetch them for me? I would go myself, but I have seen what is out there."],
			["v0.5", "kA", "t"], ["Every one of them. Even the good hammer. You have no idea what that hammer means to me. Well. Now you do."]],
		["Building Season", ["With my tools back I can finally mend the roof before the weather turns. If I had anything to mend it with.", "Sticks and gravel, as much as you can carry. I know it is dull work. Most work is."],
			["hS", "hG", "t"], ["That will do the roof and half the wall besides. Dull work, well done. The best kind."]],
		["Something for the Winter", ["The roof is sound. Now I need something to sell, or we eat the walls.", "{mat} fetches a price in {town}. And the {foeB} have been at my stores: I would count it a kindness if there were fewer."],
			["kB", "hM", "t"], ["That is a winter's worth. More.", "I came to {town} with nothing but those tools. Looks as though I will be staying. Here, this was my father's. I never had the arm for it."]],
	],
	"worker_b": [
		["Vermin", ["You would think the walls would keep them out. They do not. {foeA} in the stores, {foeB} in the yard.", "I am not asking for a war. Just fewer of them."],
			["kA", "kB", "t"], ["Quiet. Listen to that. Nothing chewing. I had forgotten what that sounded like."]],
		["The Long Haul", ["There is a load waiting out in {far} that nobody will go and fetch. I would, but someone has to mind the work here.", "See that the way is clear, then stand where the load was left so I know it is still there."],
			["kC", "V0.6", "t"], ["Still there, and the way clear. I will send the cart at first light. You have saved me a month."]],
		["Hazard Pay", ["They say something big has moved into {wild}. {elite}, the carters call it. Nobody will haul past it.", "I cannot pay what that is worth. I can pay what I have."],
			["v0.4", "E0.4", "hM", "t"], ["You actually did it.", "I told the others you would not come back. I am glad to be wrong; it does not happen often. Take it. All of it."]],
	],
	"elder": [
		["A Name on a Stone", ["When I was young I buried a friend out in {wild}. I can no longer walk that far.", "Stand at the place for me, at the far end. Clear off whatever has made a home there. Then come and tell me it is still standing."],
			["v0.8", "kA", "t"], ["Still there. And the name still on it?", "Good. That is all I wanted to know. That, and that someone else has now seen it."]],
		["What Is Owed", ["I have owed the smith for forty years. A small thing, but it has got no smaller.", "Take {mat} to the forge in my name. The debt was in kind, and I would like to die square."],
			["hM", "s", "t"], ["Paid? And what did the smith say?", "Ha. Forty years and the old thief still pretends not to remember. Thank you. That is one less thing to carry."]],
		["The Last Story", ["I have one story left that I have never told, because it is true. It happened out in {far}.", "Go there first. I want you to have stood where it happened before you hear it. Mind the {foeC}; they were there then too."],
			["kC", "V0.3", "t"], ["You stood there. Then you already know most of it.", "We were three. Two of us came back, and one of us told everyone a braver version. I am the other one. Keep this. It belonged to the third."]],
	],
	"pilgrim": [
		["First Stone", ["I walk from waystone to waystone. It is not a faith, exactly. More a habit that got out of hand.", "Touch the stone here in {town}, then walk out into {wild} as far as the middle. Tell me if the road feels different after."],
			["W", "v0.5", "t"], ["It does feel different, does it not? As though the road knows you now. Or perhaps that is only me."]],
		["The Road Between", ["Every stone I have touched was already old. Somebody set them, and somebody kept the roads between them clear.", "Nobody keeps this one clear any more. Would you? The {foeA} have made it theirs."],
			["kA", "v0.8", "t"], ["Clear all the way through. The old road-wardens would be pleased. I am pleased, and I never met them."]],
		["Every Road", ["I am too slow now to finish the walk I started. There are stones I will not reach.", "Carry {mat} out to the far side of {far} and leave it there for the next walker. That is how the custom goes."],
			["hM", "kB", "V0.5", "t"], ["Left where the next one will find it. Then the walk goes on without me, which is the whole idea.", "Here. A walker's gift to a walker. I have carried it a long way and you will carry it further."]],
	],
	"bard": [
		["First Verse", ["Every song about a hero starts with what they killed. Tedious, but the crowd insists.", "Go and do something worth a verse in {wild}. {foeA}, {foeB}, anything with teeth. I will handle the rhymes."],
			["kA", "kB", "t"], ["Perfect. I shall say there were twice as many and that it was raining. It is always raining in the first verse."]],
		["Second Verse", ["The second verse is the journey. Vistas. Longing. A sunset if you can manage one.", "Stand at the near end of {wild} and the far end of {far} and look at them properly, so that I do not have to."],
			["v0.2", "V0.8", "t"], ["You are a terrible poet and an excellent witness. I can work with that."]],
		["The Ending", ["Songs need an ending and mine does not have one. A monster, ideally. A named one.", "They speak of {elite}, out in {wild}. If you were to meet it, and it were to lose, I would have my last verse."],
			["v0.6", "E0.6", "t"], ["It is done? Then so is the song.", "I will sing it tonight. I will get your name wrong on purpose, so that you can stay anonymous. Take this. An audience once threw it at me, and it deserves better."]],
	],
	"youth": [
		["A Real Sword", ["I am making a sword. Well. A bow. Well, arrows. You have to start somewhere.", "I need sticks and gravel and I am not allowed past the gate. You are allowed past the gate."],
			["hS", "hG", "t"], ["These are perfect! Do not tell anyone. Especially not anyone who would tell my mother."]],
		["The Monster", ["There is a monster in {wild}. I saw it from the wall. It is as big as a house.", "Maybe a small house. Can you go and look? And fight the {foeA}, because they were there too."],
			["kA", "v0.6", "t"], ["It was not as big as a house?", "It was a bit big, though. I am going to say it was as big as a house."]],
		["The Chest Nobody Sees", ["I found a secret place in {far}. There is something there. I am not making it up this time.", "But {elite} lives there now. If you get rid of it, we can share what is inside. Mostly you can have it."],
			["V0.5", "X0.5", "t"], ["You found it! I told you it was real!", "You can keep what was in it. I only wanted to be right. I am going to be a knight, you know. I have decided."]],
	],
}

## Names for the beasts hunted in side quests.
const SIDE_ELITES := ["Old Mosshide", "Greedy Gullet", "Three-Scar", "The Gate-Watcher", "Cartbreaker", "Nightsoil", "The Quiet One", "Grandfather Tooth",
	"Wall-Tester", "The Uninvited", "Longshadow", "Mudlark", "The Second Helping", "Lantern-Thief", "Old Reliable", "The Neighbour"]

## Hand-written: the road from the meadow to Aurelle. Stage rows are [type, a, b, text] (see _stage).
const PROLOGUE := [
	["A Knight on the Old Road", "", ["You wake beside a dead fire in a green country, with a sword, a helm and no orders. A road runs east.", "Follow it. Someone will know what a knight is for."],
		[["visit", "meadow", 24, "Find the campfire in Greenhollow Meadow"], ["visit", "village", 13, "Follow the road east to Brindlewick"], ["talk", "folk_village_0", "", "Speak to the guard at Brindlewick's gate"]],
		["Hob: A knight! On this road! Nobody will believe me. Go and see Elder Maren, by the first house. She will want to look at you."]],
	["The Elder's Welcome", "folk_village_0", ["Hob: Elder Maren has been saying for years that a knight would come. Mostly we let her say it.", "She is by the first house. Mind your manners, and do whatever she asks. She usually asks about slimes."],
		[["talk", "elder", ["Elder Maren: Hob says there is a knight at the gate, and I say Hob has been at the cider, and here you are.", "She has to sit down. She makes it look as though she had meant to.", "Elder Maren: Thirty years I have told this village a knight would come up that road. You have made an honest woman of me. Speak to me again when you are ready to be useful."], "Speak to Elder Maren in Brindlewick"], ["quest", "slime_trouble", "", "Help Elder Maren with the slimes in the meadow"], ["talk", "folk_village_4", "", "Tell Old Corwin what you have done"]],
		["Old Corwin: Four slimes. In my day it was forty, and they were bigger. Still. It is a start, and you came back, which is the part that counts."]],
	["Four Legs Good", "folk_village_4", ["Old Corwin: A knight on foot is half a knight. Tobin at the stable has a mare nobody can ride.", "Win her over. Then ride west to the Stillwater and stand on the dock a while. A horse wants to know you will take it somewhere worth going."],
		[["quest", "steady_mount", "", "Earn the mare from Tobin at the stable"], ["visit", "lakeside", 22, "Ride to the dock at Stillwater Shore"], ["talk", "folk_village_4", "", "Return to Old Corwin"]],
		["Old Corwin: She let you ride her to the water and back. Then she is yours. Whistle with F when you want her."]],
	["Sticks and Stones", "folk_village_4", ["Old Corwin: Now. A sword is honest, but some things are best killed from a distance.", "You carry a bow. Press [{k:bow}] to draw it. Arrows are a stick and a piece of gravel; press [{k:craft}] to make five. Go into Whisperwood and practise on something."],
		[["have", "stick", 2, "Gather sticks"], ["have", "gravel", 2, "Gather gravel"], ["kill", "moss_slime", 5, "Defeat Moss Slimes in Whisperwood"], ["talk", "folk_village_4", "", "Return to Old Corwin"]],
		["Old Corwin: You kept your distance and you kept your arrows. Good. The forest is the easy part of the road east."]],
	["Smoke on the Moor", "folk_village_4", ["Old Corwin: East of the wood the rain never stops. There is a ramen stall on the moor road; the woman who keeps it hears everything.", "Eat. Listen. Help her if she asks. Then come and tell me what the road says."],
		[["visit", "rainmoor", 44, "Find the ramen stall on Rainmoor Road"], ["quest", "missing_broth", "", "Help Hana at the ramen stall"], ["talk", "folk_village_4", "", "Return to Old Corwin"]],
		["Old Corwin: Bandits on the moor and wisps over the road. And a sealed gate beyond it. Maren will want those embers. She has been waiting a long time to make that sigil."]],
	["Cold Fire", "elder", ["Elder Maren: You have been useful, and you have been patient. I will tell you why I waited for a knight.", "Twelve great beasts hold this kingdom. Nobody remembers it whole. The first step is a gate, and the gate wants a sigil."],
		[["quest", "wardens_road", "", "Open the gate at Emberfall for Elder Maren"], ["talk", "elder", "", "Return to Elder Maren"]],
		["Elder Maren: The gate is open. Then it has begun. Go east along the King's Road to Aurelle and find the Castellan. Tell him Maren sent a knight."]],
	["The Gate at Emberfall", "elder", ["Elder Maren: Beyond the gate the road belongs to bandits. It has for years.", "Clear enough of them that the guard dares to keep the gate open, then walk through it."],
		[["kill", "bandit", 6, "Defeat Bandits near Emberfall"], ["talk", "gate_guard_b", ["Gate Guard: Six of them? On your own? ...Right. Right. I am opening it.", "Do not tell the sergeant I said so, but I had stopped believing there was anything on the other side."], "Speak to the second guard at Emberfall Gate"], ["visit", "kings_road", 20, "Pass through the gate onto the King's Road"]],
		["The King's Road runs east, wide and broken. Somewhere along it is a city."]],
	["The Wider World", "gate_guard_b", ["Gate Guard: Aurelle is at the end of this road. Castellan Odric runs the garrison there; he has work for anyone who can hold a sword.", "Touch the waystones as you go. This is a long country."],
		[["visit", "aurelle", 20, "Reach Aurelle, the Crown City"], ["talk", "odric", "", "Present yourself to Castellan Odric"]],
		["Castellan Odric: Maren sent you. Then she was right, and I owe her a drink.", "Twelve beasts. Twelve places nobody goes. Every town between here and the bottom of the world has someone who will tell you about theirs. Start where you like. Start here, if you want work."]],
]

## Hand-written: after the twelfth beast falls.
const EPILOGUE := [
	["Twelve Bells", "odric", ["Castellan Odric: You came up the stair and I knew before I saw your face. My knees told me. Thirty years, all at once. I had to sit down on the landing and laugh.", "It is January, my lady. I had forgotten January. Go and tell the towns. They held on for thirty years without knowing what for; let them see who it was."],
		[["talk", "sigrun", ["Jarl Sigrun: I know. I woke and the roof was dripping on my face, and I lay there and let it.", "You have something for me. ...A hound's lead. Cut through. She let him go on purpose, so that he could run ahead and say she was coming home.", "Thirty years late, dog. Thirty years. I am not weeping. It is the thaw. Everything in this hall is dripping."], "Tell Jarl Sigrun in Hrimhold that the winter is over"],
			["talk", "isra", ["Sun-Speaker Isra: We had an evening. I stood on the Stone and watched the sun go down behind the dunes like a man lying down after work.", "I spoke to it, from habit. It did not answer. It is only the sun now. I find I prefer it.", "His circlet, from the chair of June. He set it down like a hat; he always did. I will keep it, and nobody will be crowned with it."], "Tell Sun-Speaker Isra in Tal Oasis"], ["talk", "odric", "", "Return to Castellan Odric"]],
		["Castellan Odric: Sigrun smiled? I will not repeat that; she would have me killed. Go on. There are towns below the ground as well, and I am told it has stopped being October down there."]],
	["The Deep Roads Home", "odric", ["Castellan Odric: Take the undercroft lift. Borik will pretend he never doubted you.", "And the Lorekeeper. Give her the ending for her book."],
		[["talk", "borik", ["Thane Borik: Twelve strokes at midnight and then nothing. I stood under the bell with my hand up, waiting for the thirteenth. The whole guild did.", "It did not come. We stood there like fools for a quarter of an hour. Then somebody laughed, and that was that.", "A brass washer, stamped a quarter past three. That is his mark, the old devil; he timed everything he ever mended. It goes in the new bell. I never doubted you, of course."], "Tell Thane Borik in Deepforge"],
			["talk", "ysolde", ["Lorekeeper Ysolde: The ending. No, do not write it; tell it to me, and I shall write it. Your hand is bound to be appalling.", "...A key. A chair from a nursery. He looked at her for one minute. Yes. That is how a thing like this ends: smaller than it began.", "I had a chapter called WHAT THE SERPENT ATE. It is now called WHOM GARRAN FED. There. Now it is a history and not a bestiary."], "Give Lorekeeper Ysolde the ending for her book"], ["talk", "kessa", "", "Tell Ashmother Kessa in Brimhold"]],
		["Ashmother Kessa: Then Brimhold can let a hearth go cold now and again without dying of it. You have no idea what a luxury that is."]],
	["The Last Lantern", "kessa", ["Ashmother Kessa: There is an old man at the bottom of the world who has not slept in years. Somebody should tell him he can.", "Take the stair. For once I think you might take it twice."],
		[["talk", "lamplighter", ["The Lamplighter: Sleep. They keep telling me I can sleep now. I have forgotten the way in.", "Do one thing for an old man first. Walk out on the black shore, past the last marker, and put out your light. All the way out. Stand there and count a hundred.", "If nothing looks back, then it is over, and I shall believe it."], "Tell the Lamplighter at the Last Lantern"], ["visit", "lightless_sea", 150, "Stand on the black shore without a light"], ["talk", "lamplighter", "", "Return to the Lamplighter"]],
		["The Lamplighter: You stood there in the dark and nothing looked back. Then it is only dark. I can live with dark.", "He hands you the chisel. This time you take it, and cut one name under his."]],
	["Above the Clouds", "lamplighter", ["The Lamplighter: Go up, now. All the way up. You have been down here long enough.", "There are people above the weather who have waited as long as I have."],
		[["talk", "aeris", ["Windwarden Aeris: There was frost on the rail this morning. Frost. The children were licking it.", "A hawking glove, and one jess. Hers. I have had a hawk on my fist since the storm broke; did they tell you? She came down out of a clear sky and simply sat.", "A bird only goes when it is sure of somewhere to come back to. Well. One of them came back."], "Tell Windwarden Aeris in Skyhaven"],
			["talk", "vael", ["Vael: I have closed the ledger. There is nothing left that wants counting. That is a strange thing for one of us to say.", "Her counting frame. Every bead pushed over to one side. So she had finished. In that chair, on that night, before any of it, she had already counted to the end, and she said yes anyway.", "I am going to move one bead back. Only one. For January."], "Tell Vael the Eclipse-Watcher at the Astral Court"], ["talk", "seren", "", "Give Herald Seren your answer to his letter"]],
		["Herald Seren: You read it. Then you know what he asked of us, and that we chose you for it. I am not asking forgiveness. I am telling you it was worth it."]],
	["The Road Runs West", "seren", ["Herald Seren: There is nothing left up here that needs a sword. That is the highest praise the Court has.", "Go home, knight. Wherever that turns out to be."],
		[["visit", "golden_vale", 100, "Walk the Golden Vale, where the maps are true again"], ["talk", "lune", ["Archivist Lune: Stop. Stand there. I want to look at you without the helm and write down what I see. I have been wrong about nearly everything else and I should like to get one thing right.", "...Nineteen. It has been thirty years for every one of us and you are nineteen. I am older than you are. That is the most absurd thing in the whole archive.", "I have written the Long Year down, from the bell to the key. I have put your name on it as a source. It seemed more honest than putting it in the title."], "Tell Archivist Lune in Aurelle"], ["visit", "kings_road", 20, "Take the King's Road west"]],
		["The road is whole. There are carts on it, and children, and nobody is counting how many come back."]],
	["Smoke on the Moor, Again", "lune", ["Archivist Lune: I have drawn the kingdom as it is now. It is the first honest map in thirty years. Take a copy west.", "And eat something. You look like a legend, which is to say, thin."],
		[["visit", "rainmoor", 44, "Stop at the ramen stall on Rainmoor Road"], ["visit", "whisperwood", 86, "Rest at the fire in Whisperwood"], ["visit", "village", 93, "Come home to Brindlewick's square"]],
		["The lanterns of Brindlewick are coming on. It is the prettiest hour, as someone once told you."]],
	["The Chair by the First House", "folk_village_4", ["Old Corwin: So. It is done, and you are who she always said you were, and I owe a dead woman an apology for thirty years of rolling my eyes.", "She came back, you know. The morning it turned. Rode in from the east on a borrowed horse, sat down in her chair by the first house, and watched the sun come up. She did not get out of it.", "She left you the fire. Go and look at it."],
		[["visit", "village", 23, "Stand by the empty chair at the first house in Brindlewick"], ["visit", "meadow", 24, "Return to the fire where you first woke"], ["talk", "folk_village_4", "", "Go back to Old Corwin"]],
		["Old Corwin: It was lit. I know. That was me. Somebody ought to; you never know who is on the road.", "She lit it every night for thirty years, in case a knight should need somewhere to wake up. I can manage it of an evening."]],
	["A Knight's Road", "folk_village_4", ["Old Corwin: There is no more work. I never thought I would say that to a knight. To a queen, I suppose. I shall go on saying knight; I am too old to learn.", "Sit at the square fire tonight. Let them look at you. Tomorrow the road will still be there, and for once it will go wherever you like, and you will remember having walked it."],
		[["visit", "village", 93, "Sit at the fire in Brindlewick's square"], ["talk", "folk_village_6", ["Fenn the Fiddler: Twelve verses, and for thirty years I only ever had the tune for six. Do you know why? Because the other six had not happened yet. That is my defence and I am keeping it.", "I had it wrong, besides. I thought it was a song about a knight who kills twelve beasts. It is a song about twelve people who would not let a child go, and the child who let them.", "Sit. I shall play it through. If I get your name wrong you may throw something."], "Hear the fiddler's song"], ["talk", "folk_village_4", "", "Say goodnight to Old Corwin"]],
		["Fenn plays the song through to the end. It has an ending now. He gets your name right, and makes it rhyme with something it should not.", "The year has turned. The road is open. Thank you for walking it."]],
]


# ------------------------------------------------------------------ generation

static func install(db: Node) -> void:
	var quests := {}
	_chain(db, quests, "prologue", "Prologue", PROLOGUE, "", {"flags": ["prologue_done"], "coins": 150, "gear": ["a2_0_chest"]}, 2)
	var n := 0
	for line_id: String in LINES:
		_line(db, quests, line_id, LINES[line_id], n)
		n += 1
	_sides(db, quests)
	var all_dead: Array[String] = []
	for line_id: String in LINES:
		all_dead.append("flag:boss_" + str(LINES[line_id].boss))
	_chain(db, quests, "epilogue", "The Thaw", EPILOGUE, "flag:year_turned", {"flags": ["epilogue_done"], "coins": 5000}, 13)
	db.QUESTS.merge(quests)
	for id: String in quests:
		var giver: String = quests[id].giver
		if db.NPCS.has(giver):
			if not db.NPCS[giver].has("quests"):
				db.NPCS[giver]["quests"] = []
			db.NPCS[giver].quests.append(id)


static func _foes(db: Node, kind: String) -> String:
	var n: String = db.ENEMIES[kind].get("name", kind.capitalize())
	if n.ends_with("y"):
		return n.trim_suffix("y") + "ies"
	return n + ("es" if n.ends_with("s") else "s")


static func _who(db: Node, npc: String) -> String:
	var def: Dictionary = db.NPCS[npc]
	return "%s in %s" % [def.name, db.area(def.schedule[0].area).title]


static func _width(db: Node, area: String) -> int:
	var w := 0
	for seg: Array in db.area(area).terrain:
		w += int(seg[0])
	return w


static func _at(db: Node, area: String, share: float) -> int:
	var w := _width(db, area)
	return clampi(int(w * share), 8, w - 8)


static func _visit(db: Node, area: String, x: int, label: String) -> Dictionary:
	return {"type": "visit", "area": area, "x": x, "text": "Reach %s (%s)" % [label, db.area(area).title]}


static func _kill(db: Node, kind: String, n: int) -> Dictionary:
	return {"type": "kill", "target": kind, "n": n, "text": "Defeat " + _foes(db, kind)}


static func _have(db: Node, item: String, n: int) -> Dictionary:
	return {"type": "have", "item": item, "n": n, "text": "Gather " + db.item_name(item)}


static func _talk(db: Node, npc: String, verb: String, say: Array) -> Dictionary:
	return {"type": "talk", "at": npc, "text": "%s %s" % [verb, _who(db, npc)], "say": say}


static func _hunt(db: Node, id: String, area: String, x: int, kind: String, elite: String) -> Dictionary:
	return {"type": "hunt", "area": area, "x": x, "kind": kind, "name": elite, "tag": "elite:" + id,
		"text": "Hunt down %s (%s)" % [elite, db.area(area).title]}


## A hand-written chain (prologue, epilogue). Rows: [title, giver, offer pages, stage rows, closing pages].
static func _chain(db: Node, quests: Dictionary, key: String, label: String, rows: Array, requires: String, final_reward: Dictionary, tier: int) -> void:
	for i in rows.size():
		var r: Array = rows[i]
		var id := "%s_%02d" % [key, i + 1]
		var stages := []
		for s: Array in r[3]:
			match s[0]:
				"visit":
					stages.append({"type": "visit", "area": s[1], "x": int(s[2]), "text": s[3]})
				"talk":
					stages.append({"type": "talk", "at": s[1], "text": s[3], "say": s[2] if s[2] is Array else []})
				"kill":
					stages.append({"type": "kill", "target": s[1], "n": int(s[2]), "text": s[3]})
				"have":
					stages.append({"type": "have", "item": s[1], "n": int(s[2]), "text": s[3]})
				"quest":
					stages.append({"type": "quest", "id": s[1], "text": s[3]})
		var last := i == rows.size() - 1
		quests[id] = {"title": r[0], "line": key, "line_title": label, "n": i + 1, "of": rows.size(), "giver": r[1], "offer": r[2],
			"stages": stages, "done": r[4], "side": false, "auto": r[1] == "",
			"requires": ("quest:%s_%02d:done" % [key, i]) if i > 0 else requires,
			"reward": final_reward if last else {"coins": 20 * tier + 10 * i}}


static func _boss_door(boss: String) -> Array:
	for area: String in World.SPECS:
		for d: Array in World.SPECS[area].get("doors", []):
			if d[6] == "boss" and World.SPECS[d[1]].arena == boss:
				return [area, int(d[0]), d[5]]
	return ["meadow", 20, ""]


static func _line(db: Node, quests: Dictionary, line_id: String, L: Dictionary, line_n: int) -> void:
	var cast: Array = L.cast
	var foes: Array = L.foes
	var mats: Array = L.mats
	var places: Array = L.places
	var tier := int(L.tier)
	var door := _boss_door(L.boss)
	var boss_name: String = World.BOSSES[L.boss].name
	var grants: Dictionary = L.get("grants", {})
	var total := 0
	for c in (L.chapters as Array).size():
		for q in 4:
			if _keeps(c, q):
				total += 1
	var number := 0
	for c in (L.chapters as Array).size():
		var ch: Array = L.chapters[c]
		var n1 := 6 + c
		var last_chapter: bool = c == (L.chapters as Array).size() - 1
		for q in 4:
			if not _keeps(c, q):
				continue
			number += 1
			var id := "%s_%02d" % [line_id, number]
			var giver: String = cast[0]
			var title: String = ch[0]
			var offer := []
			var stages := []
			var done := []
			var reward := {"coins": tier * (20 + 5 * c)}   # fewer quests, each worth more
			match q:
				0:  # scouting: the chapter opens
					var pl: Array = places[c % places.size()]
					var foe: String = foes[c % foes.size()]
					offer = [ch[1], "Begin at %s. See what is there, and thin out the %s while you are about it. Then tell %s what you found." % [pl[2], _foes(db, foe), db.NPCS[cast[5]].name]]
					stages = [_visit(db, pl[0], _at(db, pl[0], pl[1]), pl[2]), _kill(db, foe, n1),
						_talk(db, cast[5], "Report to", ["Seen it, did you? Then it is not just me. Tell %s. They will want it from someone who was there." % db.NPCS[cast[0]].name]),
						_talk(db, cast[0], "Return to", ["So it is as bad as that. Sit. There is more to do, and you had better hear all of it."])]
				1:  # supply
					giver = cast[1 + c % 2]
					var mat: String = mats[c % mats.size()]
					var foe2: String = foes[(c + 1) % foes.size()]
					var n2 := 4 + c / 2
					title = "%s: %s" % [ch[0], SUPPLY_PARTS[c]]
					offer = ["%s sent you? Then you know what is coming. Nobody fights on an empty forge or an empty shelf." % db.NPCS[cast[0]].name,
						"I need %s, and I need the %s kept off my suppliers while I work. Bring me both halves of that and I can do my part." % [db.item_name(mat), _foes(db, foe2)]]
					stages = [_kill(db, foe2, n1), _have(db, mat, n2),
						_talk(db, giver, "Bring it to", ["That is the quality. Leave it there. Go and tell %s it is in hand." % db.NPCS[cast[0]].name]),
						_talk(db, cast[0], "Tell", ["Good. One less thing I must do myself."])]
					reward["items"] = {"tonic": 1}
				2:  # purge
					giver = cast[3 + c % 2]
					var fa: String = foes[(c + 2) % foes.size()]
					var fb: String = foes[(c + 3) % foes.size()]
					var pl2: Array = places[(c + 3) % places.size()]
					title = "%s: %s" % [ch[0], PURGE_PARTS[c]]
					offer = ["I hold this post. I cannot go where the trouble is, and I have stopped pretending that does not gall me.",
						"Break the %s and the %s. Then stand at %s and make sure it took. I will know if you skip that part." % [_foes(db, fa), _foes(db, fb), pl2[2]]]
					stages = [_kill(db, fa, n1), _kill(db, fb, n1 - 2) if fb != fa else _kill(db, foes[c % foes.size()], n1 - 2),
						_visit(db, pl2[0], _at(db, pl2[0], pl2[1]), pl2[2]),
						_talk(db, giver, "Return to", ["Both? And you stood the ground after? Then the post held because of you. I will say so, to anyone who asks."])]
				3:  # the hunt that closes the chapter
					var pl3: Array = places[(c * 5 + 1) % places.size()]
					var hx := _at(db, pl3[0], pl3[1])
					if last_chapter:
						offer = [ch[1], "%s waits beyond the door. Everything you have done in this country was for this. Go, and come back." % boss_name]
						stages = [_visit(db, door[0], door[1], "the sealed door"), {"type": "kill", "target": L.boss, "n": 1, "text": "Defeat " + boss_name},
							_talk(db, cast[0], "Return to", [ch[2]])]
						done = ["%s is complete." % L.title]
						reward = {"coins": tier * 120, "flags": ["line_%s_done" % line_id]}
					elif c == (L.chapters as Array).size() - 2:  # the seal
						var elite: String = L.names[c]
						offer = [ch[1], "Bring me %s, as much as you can carry. And something has been set to guard the door: %s. It will have to go first." % [db.item_name(mats[0]), elite]]
						stages = [_hunt(db, id, door[0], maxi(8, door[1] - 14), L.elite, elite), _have(db, mats[0], 10 + tier),
							_talk(db, cast[0], "Bring it all to", [ch[2]])]
						reward["flags"] = [door[2]]
					else:
						var elite2: String = L.names[c]
						title = "%s: The Hunt for %s" % [ch[0], elite2]
						offer = ["One of them has a name now: %s. That is never a good sign. Things with names think they have rights." % elite2,
							"It keeps to %s. End it, and bring me word. I want this finished before the next thing starts." % pl3[2]]
						if not _keeps(c, 0):   # no scouting quest opened this chapter, so this one tells what it is about
							offer.push_front(ch[1])
						stages = [_visit(db, pl3[0], hx, pl3[2]), _hunt(db, id, pl3[0], hx, L.elite, elite2),
							_talk(db, cast[0], "Return to", [ch[2]])]
					if not last_chapter:
						reward["gear"] = ["a%d_%d_%s" % [tier - 1, (line_n + c / 4) % 8, GearDB.ARMOR_SLOTS[c % 4]]]
					if grants.has(c + 1):
						reward["flags"] = reward.get("flags", []) + grants[c + 1]
			quests[id] = {"title": title, "line": line_id, "line_title": L.title, "n": number, "of": total, "giver": giver, "offer": offer,
				"stages": stages, "done": done, "side": false, "reward": reward,
				"requires": ("quest:%s_%02d:done" % [line_id, number - 1]) if number > 1 else "flag:prologue_done"}


## Which of a chapter's four possible quests are told. Every chapter has its closing one (the hunt,
## the seal, the beast itself); every fourth opens with a scouting quest; and one supply run and
## one purge are kept in the middle of the line for a change of work. Nineteen quests in thirteen
## chapters, where there used to be fifty-two.
static func _keeps(c: int, q: int) -> bool:
	match q:
		3:
			return true
		0:
			return c % 4 == 0
		1:
			return c == 6
		2:
			return c == 10
	return false


static func _fill(text: String, v: Dictionary) -> String:
	for k: String in v:
		text = text.replace("{%s}" % k, v[k])
	return text


## The country around a town: its two neighbouring areas and what lives there.
static func _country(db: Node, town: String) -> Dictionary:
	var def: Dictionary = db.area(town)
	var wild: String = def.get("right", def.get("left", town))
	var far: String = def.get("left", def.get("right", town))
	var kinds: Array = []
	for area: String in [wild, far]:
		for t: Dictionary in db.area(area).get("things", []):
			if t.t == "enemy" and t.k not in kinds:
				kinds.append(t.k)
	if kinds.is_empty():
		kinds = ["slime"]
	var ground: Array = kinds.filter(func(k: String) -> bool: return not db.ENEMIES[k].get("flying", false))
	var drops: Array = db.ENEMIES[kinds[0]].get("drops", [["stick", 1.0]])
	return {"wild": wild, "far": far, "a": kinds[0], "b": kinds[1 % kinds.size()], "c": kinds[2 % kinds.size()],
		"elite": ground[0] if not ground.is_empty() else "slime", "mat": drops[0][0], "tier": int(def.get("tier", 1))}


static func _side_stages(db: Node, id: String, codes: Array, giver: String, town: String, C: Dictionary, n: int, elite: String, closing: Array) -> Array:
	var out := []
	for code: String in codes:
		var arg := code.substr(1)
		match code[0]:
			"v":
				var x := _at(db, C.wild, arg.to_float())
				out.append(_visit(db, C.wild, x, "the place %s spoke of" % db.NPCS[giver].name))
			"V":
				out.append(_visit(db, C.far, _at(db, C.far, arg.to_float()), "the place %s spoke of" % db.NPCS[giver].name))
			"k":
				out.append(_kill(db, C[arg.to_lower()], n))
			"h":
				var item: String = {"M": C.mat, "S": "stick", "G": "gravel"}[arg]
				out.append(_have(db, item, 4 if arg != "M" else 3 + n / 3))
			"E":
				out.append(_hunt(db, id, C.wild, _at(db, C.wild, arg.to_float()), C.elite, elite))
			"X":
				out.append(_hunt(db, id, C.far, _at(db, C.far, arg.to_float()), C.elite, elite))
			"W":
				out.append({"type": "way", "id": "way_" + town, "text": "Attune the waystone in %s" % db.area(town).title})
			"s":
				var smith := giver
				for npc: String in db.NPCS:
					var d: Dictionary = db.NPCS[npc]
					if "upgrade" in d.get("services", []) and d.schedule[0].area == town:
						smith = npc
				if town == "village":
					smith = "smith"
				out.append(_talk(db, smith, "Take it to", ["From %s? After all this time. Tell the old fool we are square. We always were." % db.NPCS[giver].name]))
			"t":
				out.append(_talk(db, giver, "Return to", closing))
	return out


static func _sides(db: Node, quests: Dictionary) -> void:
	var count := 0
	for town: String in Folk.TOWNS:
		var C := _country(db, town)
		var people: Array = Folk.TOWNS[town].people
		for i in people.size():
			var giver := "folk_%s_%d" % [town, i]
			var arc: Array = SIDE_ARCS[people[i][1]]
			for k in arc.size():
				var row: Array = arc[k]
				var id := "side_%s_%d_%d" % [town, i, k + 1]
				var elite: String = SIDE_ELITES[count % SIDE_ELITES.size()]
				var words := {"town": db.area(town).title, "wild": db.area(C.wild).title, "far": db.area(C.far).title,
					"foeA": _foes(db, C.a), "foeB": _foes(db, C.b), "foeC": _foes(db, C.c), "mat": db.item_name(C.mat), "elite": elite}
				var offer: Array = (row[1] as Array).map(func(t: String) -> String: return _fill(t, words))
				var closing: Array = (row[3] as Array).map(func(t: String) -> String: return _fill(t, words))
				var reward := {"coins": int(C.tier) * (15 + 10 * k)}
				if k == arc.size() - 1:
					reward["gear"] = ["a%d_%d_%s" % [int(C.tier) - 1, count % 8, GearDB.ARMOR_SLOTS[i % 4]]]
				quests[id] = {"title": row[0], "line": "", "line_title": db.NPCS[giver].name, "n": k + 1, "of": arc.size(), "giver": giver, "offer": offer,
					"stages": _side_stages(db, id, row[2], giver, town, C, 5 + 2 * k + int(C.tier) / 2, elite, closing), "done": [], "side": true,
					"reward": reward, "requires": ("quest:side_%s_%d_%d:done" % [town, i, k]) if k > 0 else ""}
				count += 1
	# the scouts: one each, about the country their beast has ruined
	for npc: String in db.NPCS:
		if not npc.begins_with("scout_"):
			continue
		var area: String = db.NPCS[npc].schedule[0].area
		var kinds: Array = []
		for t: Dictionary in db.area(area).get("things", []):
			if t.t == "enemy" and t.k not in kinds:
				kinds.append(t.k)
		var tier := int(db.area(area).get("tier", 1))
		var mat: String = db.ENEMIES[kinds[0]].drops[0][0]
		var id := "side_" + npc
		quests[id] = {"title": "Know Your Enemy", "line": "", "line_title": "Scout", "n": 1, "of": 1, "giver": npc, "side": true,
			"offer": ["I have sat at this fire long enough to know everything that walks past it. None of it is the thing behind that door, but all of it is in your way.",
				"Clear me some quiet. %s, %s, and bring me %s so I can pay for another month out here." % [_foes(db, kinds[0]), _foes(db, kinds[1 % kinds.size()]), db.item_name(mat)]],
			"stages": [_kill(db, kinds[0], 10 + tier), _kill(db, kinds[1 % kinds.size()], 8 + tier), _have(db, mat, 6),
				_talk(db, npc, "Return to", ["Quiet. I had forgotten. Sit a minute; I will tell you again what I know about the door, and you will listen this time."])],
			"done": [], "reward": {"coins": tier * 40, "items": {"tonic": 3}}, "requires": ""}
	# travellers on the road
	for row: Array in Folk.WAYSIDE:
		var npc: String = row[0]
		var area: String = row[3]
		var kinds: Array = []
		for t: Dictionary in db.area(area).get("things", []):
			if t.t == "enemy" and t.k not in kinds:
				kinds.append(t.k)
		if kinds.is_empty():
			kinds = ["slime"]
		var tier := int(db.area(area).get("tier", 1))
		quests["side_" + npc] = {"title": "A Favour on the Road", "line": "", "line_title": row[1], "n": 1, "of": 1, "giver": npc, "side": true,
			"offer": ["You have the look of someone who gets things done. I have the look of someone who needs things done. Convenient.",
				"The %s around here are thicker than they were. Thin them, and bring me sticks for the fire. I will make it worth the walk." % _foes(db, kinds[0])],
			"stages": [_kill(db, kinds[0], 6 + tier), _have(db, "stick", 4),
				_talk(db, npc, "Return to", ["Sticks and silence. You are a better travelling companion than most, and you were not even travelling with me."])],
			"done": [], "reward": {"coins": tier * 30, "items": {"herb_soup": 1}}, "requires": ""}
