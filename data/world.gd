class_name World
## The wider world: six stacked layers of areas, their enemies, hub towns, quest chains, shops and bosses.
##
## Layers (map rows): -2 the Empyrean, -1 the Skylands, 0 the surface, 1 the Hollow (underground),
## 2 Cinderdeep (underworld), 3 the Abyss. Each layer is one continuous chain of areas walked edge to
## edge; layers are joined by stairs and shafts ("doors"), and boss arenas sit behind sealed doors.
## Terrain for these areas is generated from the specs below by AreaGen.

## door: [tile x, target area, this door id, target door id, label, required flag, map direction]
const SPECS := {
	# ---------------------------------------------------------------- surface, west
	"rime_fields": {"title": "Rime Fields", "region": "snow", "w": 190, "tier": 5, "right": "hrimhold",
		"enemies": [["frost_raider", 3], ["frost_wisp", 2], ["frost_slime", 3]], "res": ["herb"],
		"doors": [[10, "frostmaw", "rime_boss", "arena_out", "Enter the frozen keep", "seal_white_death", "boss"]],
		"things": [{"t": "read", "id": "hart_cairn", "prop": "hart_cairn", "x": 112, "back": true, "label": "Look", "tip": 64}]},
	"hrimhold": {"title": "Hrimhold", "region": "snow", "w": 110, "tier": 5, "hub": true, "left": "rime_fields", "right": "pinewatch",
		"things": [{"t": "read", "id": "wall_of_names", "prop": "name_wall", "x": 31, "back": true, "label": "Read", "tip": 66}]},
	"pinewatch": {"title": "Pinewatch Trail", "region": "snow", "w": 150, "tier": 4, "left": "hrimhold", "right": "lakeside",
		"enemies": [["snow_hunter", 2], ["frost_slime", 3]], "res": ["herb", "berry"]},
	# ---------------------------------------------------------------- surface, east
	"kings_road": {"title": "The King's Road", "region": "autumn", "w": 180, "tier": 4, "left": "emberfall", "right": "aurelle",
		"enemies": [["road_bandit", 3], ["road_hunter", 2], ["wisp", 1]], "res": ["berry", "herb"],
		"doors": [[96, "calendar_ring", "ring_up", "ring_down", "Climb the hill path", "prologue_done", "side",
				"A path goes up into the hills from here. You have somewhere to be first."],
			[150, "road_of_fires", "fires_in", "fires_west", "Take the overgrown road south", "fires_open", "side",
				"An old road goes south from here, under brambles as thick as your arm. Nobody has cut them back in years, and nobody on the King's Road seems to want to say why."]]},
	"aurelle": {"title": "Aurelle, the Crown City", "region": "meadow", "w": 150, "tier": 4, "hub": true, "keep": true, "left": "kings_road", "right": "golden_vale",
		"doors": [[128, "deepforge", "aurelle_down", "deepforge_up", "Take the undercroft lift down", "", "down"],
			[12, "road_of_fires", "postern_in", "fires_east", "Go out by the postern", "postern_open", "side",
				"A small iron door in the city wall, barred on this side. The bar has rusted into its brackets. Somebody oils the hinges, all the same."],
			[140, "princess_garden", "nursery_out", "garden_in", "Open the nursery door", "nursery_open", "side",
				"The door of the nursery wing. Locked. There are thirty years of dust on the handle and none at all on the step, as if somebody stood here often and never went in."],
			[118, "undercroft_hours", "under_in", "under_out", "Go down under the city", "undercroft_open", "side",
				"A door under the keep, banded with iron, barred from this side. A guardsman's stool stands in front of it. The stool is worn. The floor in front of the stool is worn."],
			[70, "hall_of_months", "hall_in", "hall_out", "Go down to the Keepers' Hall", "hall_open", "side",
				"A stair down from the keep to a pair of doors with the twelve months carved on them. Locked. January is nearly worn away with touching."]],
		"things": [{"t": "read", "id": "kings_daybook", "x": 90, "label": "Enter the King's study", "tip": 60, "when": "flag:king_lives"},
			{"t": "read", "id": "keep_gate", "x": 80, "label": "Look up", "tip": 70}]},
	"golden_vale": {"title": "The Golden Vale", "region": "meadow", "w": 210, "tier": 5, "left": "aurelle", "right": "verdant_ruins",
		"enemies": [["road_hunter", 2], ["moss_slime", 3], ["jungle_bat", 2]], "res": ["herb", "berry", "shroom"],
		"doors": [[150, "cloud_stair", "vale_up", "stair_down", "Climb the endless stair", "stair_open", "up"]]},
	"verdant_ruins": {"title": "The Verdant Ruins", "region": "jungle", "w": 200, "tier": 6, "left": "golden_vale", "right": "tal_oasis",
		"enemies": [["vine_slime", 3], ["jungle_hunter", 2], ["jungle_bat", 2]], "res": ["shroom", "herb"],
		"doors": [[150, "heartwood", "ruins_boss", "arena_out", "Enter the Heartwood", "seal_rootmother", "boss"]],
		"things": [{"t": "read", "id": "gardeners_stone", "prop": "gardeners_stone", "x": 84, "back": true, "label": "Read", "tip": 56}]},
	"tal_oasis": {"title": "Tal Oasis", "region": "desert", "w": 110, "tier": 7, "hub": true, "left": "verdant_ruins", "right": "sunscar",
		"things": [{"t": "read", "id": "coronation_stone", "prop": "tal_stone", "x": 31, "back": true, "label": "Look", "tip": 44}]},
	"sunscar": {"title": "The Sunscar", "region": "desert", "w": 210, "tier": 7, "left": "tal_oasis", "right": "cinder_march",
		"enemies": [["sand_raider", 3], ["sand_slime", 2], ["sun_wisp", 2]], "res": ["herb"],
		"doors": [[170, "sun_temple", "sunscar_boss", "arena_out", "Enter the Temple of the Sun", "seal_sun_tyrant", "boss"]],
		"things": [{"t": "read", "id": "physic_case", "prop": "physic_case", "x": 66, "back": true, "label": "Open", "tip": 40}]},
	"cinder_march": {"title": "The Cinder March", "region": "ash", "w": 190, "tier": 7, "left": "sunscar",
		"enemies": [["ash_raider", 3], ["ash_wisp", 3]], "res": [],
		"doors": [[176, "fallen_bastion", "march_boss", "arena_out", "Enter the Fallen Bastion", "seal_last_titan", "boss"]]},
	# ---------------------------------------------------------------- the Hollow (underground)
	"rootways": {"title": "The Rootways", "region": "cave", "w": 170, "tier": 5, "row": 1, "right": "glowcap_grotto",
		"enemies": [["cave_slime", 3], ["cave_bat", 3]], "res": ["shroom"],
		"doors": [[8, "whisperwood", "rootways_up", "whisperwood_down", "Climb back to Whisperwood", "", "up"]]},
	"glowcap_grotto": {"title": "Glowcap Grotto", "region": "cave", "w": 190, "tier": 6, "row": 1, "left": "rootways", "right": "deepforge",
		"enemies": [["skeleton", 3], ["cave_bat", 2], ["cave_slime", 2]], "res": ["shroom"],
		"doors": [[96, "sunken_belfry", "grotto_boss", "arena_out", "Descend to the Sunken Belfry", "seal_bell_keeper", "boss"]]},
	"deepforge": {"title": "Deepforge Hold", "region": "cave", "w": 120, "tier": 8, "row": 1, "hub": true, "left": "glowcap_grotto", "right": "crystal_veins",
		"things": [{"t": "read", "id": "bell_mould", "prop": "bell_mould", "x": 32, "back": true, "label": "Read", "tip": 70}],
		"doors": [[12, "aurelle", "deepforge_up", "aurelle_down", "Ride the lift up to Aurelle", "", "up"]]},
	"crystal_veins": {"title": "The Crystal Veins", "region": "deep", "w": 200, "tier": 8, "row": 1, "left": "deepforge", "right": "verdigris_deep",
		"enemies": [["crystal_slime", 3], ["glow_wisp", 2], ["deep_hunter", 2], ["skeleton", 1]], "res": [],
		"doors": [[150, "ashfall", "veins_down", "ashfall_up", "Descend the burning shaft", "cinder_open", "down"]]},
	"verdigris_deep": {"title": "Verdigris Deep", "region": "jungle", "w": 190, "tier": 9, "row": 1, "left": "crystal_veins",
		"enemies": [["jungle_hunter", 3], ["crystal_slime", 3], ["vine_slime", 2]], "res": ["shroom"],
		"doors": [[176, "the_coil", "deep_boss", "arena_out", "Enter the Coil", "seal_world_eater", "boss"]]},
	# ---------------------------------------------------------------- the Skylands
	"cloud_stair": {"title": "The Endless Stair", "region": "sky", "w": 160, "tier": 9, "row": -1, "right": "skyhaven",
		"enemies": [["harpy", 3], ["gale_wisp", 2]], "res": ["herb"],
		"doors": [[8, "golden_vale", "stair_down", "vale_up", "Descend to the Golden Vale", "", "down"]]},
	"skyhaven": {"title": "Skyhaven", "region": "sky", "w": 110, "tier": 9, "row": -1, "hub": true, "left": "cloud_stair", "right": "gale_isles",
		"things": [{"t": "read", "id": "mews", "prop": "hawk_perch", "x": 31, "back": true, "label": "Look", "tip": 72}]},
	"gale_isles": {"title": "The Gale Isles", "region": "sky", "w": 200, "tier": 9, "row": -1, "left": "skyhaven", "right": "stormspire",
		"enemies": [["sky_hunter", 2], ["harpy", 3], ["gale_wisp", 2]], "res": ["berry"]},
	"stormspire": {"title": "Stormspire", "region": "sky", "w": 190, "tier": 10, "row": -1, "left": "gale_isles",
		"enemies": [["sky_sentinel", 3], ["gale_wisp", 2], ["sky_hunter", 2]], "res": [],
		"doors": [[170, "empyrean_gate", "spire_up", "gate_down", "Ascend through the storm", "empyrean_open", "up"],
			[90, "storm_eyrie", "spire_boss", "arena_out", "Climb to the Storm Eyrie", "seal_storm_herald", "boss"]]},
	# ---------------------------------------------------------------- the Empyrean
	"empyrean_gate": {"title": "The Empyrean Gate", "region": "heaven", "w": 160, "tier": 11, "row": -2, "right": "astral_court",
		"enemies": [["light_wisp", 3], ["seraph_guard", 2]], "res": [],
		"doors": [[8, "stormspire", "gate_down", "spire_up", "Descend to Stormspire", "", "down"]]},
	"astral_court": {"title": "The Astral Court", "region": "heaven", "w": 110, "tier": 12, "row": -2, "hub": true, "left": "empyrean_gate", "right": "halo_fields",
		"things": [{"t": "read", "id": "hymn_board", "prop": "hymn_board", "x": 31, "back": true, "label": "Read", "tip": 74}]},
	"halo_fields": {"title": "The Halo Fields", "region": "heaven", "w": 200, "tier": 12, "row": -2, "left": "astral_court", "right": "eclipse_reach",
		"enemies": [["seraph_guard", 3], ["choir_hunter", 2], ["light_wisp", 2]], "res": [],
		"doors": [[150, "broken_sanctum", "halo_boss", "arena_out", "Enter the Broken Sanctum", "seal_fallen_seraph", "boss"]]},
	"eclipse_reach": {"title": "Eclipse Reach", "region": "abyss", "w": 180, "tier": 12, "row": -2, "left": "halo_fields",
		"enemies": [["void_wisp", 2], ["seraph_guard", 2], ["void_bat", 2]], "res": [],
		"doors": [[164, "eclipse_dais", "reach_boss", "arena_out", "Step onto the Eclipse Dais", "seal_thousand_handed", "boss"]]},
	# ---------------------------------------------------------------- Cinderdeep (underworld)
	"ashfall": {"title": "Ashfall", "region": "ash", "w": 180, "tier": 10, "row": 2, "right": "obsidian_road",
		"enemies": [["lava_slime", 3], ["imp", 3]], "res": [],
		"doors": [[8, "crystal_veins", "ashfall_up", "veins_down", "Climb the shaft to the Crystal Veins", "", "up"]]},
	"obsidian_road": {"title": "The Obsidian Road", "region": "ash", "w": 200, "tier": 11, "row": 2, "left": "ashfall", "right": "brimhold",
		"enemies": [["cinder_knight", 3], ["ember_wisp", 2], ["imp", 2]], "res": [],
		"doors": [[120, "wyrm_cathedral", "road_boss", "arena_out", "Enter the Wyrm's Cathedral", "seal_crimson_wyrm", "boss"]],
		"things": [{"t": "read", "id": "kings_camp", "prop": "kings_camp", "x": 78, "back": true, "label": "Look", "tip": 60}]},
	"brimhold": {"title": "Brimhold", "region": "ash", "w": 120, "tier": 11, "row": 2, "hub": true, "left": "obsidian_road", "right": "magma_shelf",
		"things": [{"t": "read", "id": "the_bill", "x": 56, "label": "Read the bill over the forge", "tip": 64}]},
	"magma_shelf": {"title": "The Magma Shelf", "region": "ash", "w": 200, "tier": 11, "row": 2, "left": "brimhold",
		"enemies": [["lava_slime", 3], ["ember_wisp", 3], ["cinder_knight", 2]], "res": [],
		"doors": [[110, "maws_crucible", "shelf_boss", "arena_out", "Approach the Mountain Maw", "seal_mountain_maw", "boss"],
			[184, "abyss_descent", "shelf_down", "descent_up", "Descend into the Abyss", "abyss_open", "down"]]},
	# ---------------------------------------------------------------- the Abyss
	"abyss_descent": {"title": "The Long Descent", "region": "abyss", "w": 170, "tier": 12, "row": 3, "right": "last_lantern",
		"enemies": [["void_slime", 3], ["void_bat", 3]], "res": [],
		"doors": [[8, "magma_shelf", "descent_up", "shelf_down", "Climb back to the Magma Shelf", "", "up"]]},
	"last_lantern": {"title": "The Last Lantern", "region": "abyss", "w": 100, "tier": 13, "row": 3, "hub": true, "left": "abyss_descent", "right": "chained_span",
		"things": [{"t": "read", "id": "lantern_post", "x": 29, "label": "Read the post", "tip": 60}]},
	"chained_span": {"title": "The Chained Span", "region": "abyss", "w": 200, "tier": 13, "row": 3, "left": "last_lantern", "right": "lightless_sea",
		"enemies": [["shade", 3], ["void_wisp", 2], ["void_slime", 2]], "res": []},
	"lightless_sea": {"title": "The Lightless Sea", "region": "abyss", "w": 190, "tier": 13, "row": 3, "left": "chained_span",
		"enemies": [["shade", 3], ["void_wisp", 3], ["void_bat", 2]], "res": [],
		"doors": [[174, "eye_pit", "sea_boss", "arena_out", "Stand before the Pit", "seal_abyssal_eye", "boss"]]},
	# ---------------------------------------------------------------- boss arenas
	# ---------------------------------------------------------------- the Long Year (data/story.gd, docs/STORY.md)
	# Reached by side doors, so they sit off the map: places the kingdom forgot.
	# flat: level ground. quiet: no chests, platforms or loose resources. things: placed by hand.
	"calendar_ring": {"title": "The Twelve Stones", "region": "moor", "w": 94, "tier": 4, "flat": true, "quiet": true,
		"doors": [[6, "kings_road", "ring_down", "ring_up", "Go back down to the road", "", "side"]],
		"things": [{"t": "calstone", "k": "abyssal_eye", "x": 16}, {"t": "calstone", "k": "crimson_wyrm", "x": 21}, {"t": "calstone", "k": "storm_herald", "x": 26},
			{"t": "calstone", "k": "rootmother", "x": 31}, {"t": "calstone", "k": "world_eater", "x": 36}, {"t": "calstone", "k": "sun_tyrant", "x": 41},
			{"t": "read", "id": "socket", "prop": "year_socket", "x": 47, "label": "Look", "tip": 40},
			{"t": "read", "id": "lunes_notebook", "x": 11, "label": "Read the notebook", "tip": 40, "when": "flag:stone_one"},
			{"t": "read", "id": "kings_stone", "prop": "first_stone", "x": 86, "label": "Read", "when": "flag:year_turned"},
			{"t": "calstone", "k": "mountain_maw", "x": 53}, {"t": "calstone", "k": "last_titan", "x": 58}, {"t": "calstone", "k": "thousand_handed", "x": 63},
			{"t": "calstone", "k": "bell_keeper", "x": 68}, {"t": "calstone", "k": "white_death", "x": 73}, {"t": "calstone", "k": "fallen_seraph", "x": 78}]},
	"road_of_fires": {"title": "The Road of Fires", "region": "autumn", "w": 262, "tier": 6, "flat": true, "quiet": true,
		"enemies": [["road_hunter", 2], ["wisp", 3]],
		"doors": [[4, "kings_road", "fires_west", "fires_in", "Back to the King's Road", "", "side"],
			[254, "aurelle", "fires_east", "postern_in", "Knock at the postern of Aurelle", "postern_open", "side"]],
		"things": [{"t": "prop", "name": "tam_hut", "x": 24, "back": true}, {"t": "graves", "x": 9, "x0": 9, "x1": 244},
			{"t": "read", "id": "newest_stone", "x": 8, "label": "Read", "tip": 36}, {"t": "read", "id": "tam_tally", "x": 29, "label": "Look"},
			{"t": "read", "id": "stone_year_two", "x": 196, "label": "Read", "tip": 36}, {"t": "read", "id": "stone_named", "x": 88, "label": "Read", "tip": 36},
			{"t": "read", "id": "lit_pit", "prop": "warm_fire", "x": 130, "light": true, "label": "Look", "tip": 40, "when": "past:year_07:2"},
			{"t": "read", "id": "first_stone", "prop": "first_stone", "x": 247, "label": "Read"}]},
	"princess_garden": {"title": "The Princess's Garden", "region": "meadow", "w": 72, "tier": 4, "flat": true, "quiet": true, "safe": true,
		"doors": [[6, "aurelle", "garden_in", "nursery_out", "Go back into the city", "", "side"]],
		"things": [{"t": "prop", "name": "pear_tree", "x": 46, "back": true},
			{"t": "read", "id": "nursery_window", "x": 12, "label": "Look in"}, {"t": "read", "id": "hound_place", "x": 17, "label": "Look"}, {"t": "read", "id": "toy_horse", "prop": "toy_horse", "x": 22, "label": "Look", "tip": 40},
			{"t": "read", "id": "bench", "prop": "garden_bench", "x": 33, "label": "Look", "tip": 46}, {"t": "read", "id": "pear_bark", "x": 50, "label": "Look"},
			{"t": "read", "id": "garden_wall", "x": 64, "label": "Look"}]},
	"hall_of_months": {"title": "The Keepers' Hall", "region": "deep", "w": 104, "tier": 4, "flat": true, "quiet": true, "safe": true,
		"doors": [[5, "aurelle", "hall_out", "hall_in", "Go back up into the keep", "", "side"]],
		"things": [
			{"t": "read", "id": "seat_abyssal_eye", "prop": "keeper_seat", "x": 16, "label": "Look", "tip": 72}, {"t": "prop", "name": "seat_candle", "x": 18, "light": true, "back": true, "when": "flag:boss_abyssal_eye"}, {"t": "read", "id": "seat_crimson_wyrm", "prop": "keeper_seat", "x": 22, "label": "Look", "tip": 72},
			{"t": "prop", "name": "seat_candle", "x": 24, "light": true, "back": true, "when": "flag:boss_crimson_wyrm"}, {"t": "read", "id": "seat_storm_herald", "prop": "keeper_seat", "x": 28, "label": "Look", "tip": 72}, {"t": "prop", "name": "seat_candle", "x": 30, "light": true, "back": true, "when": "flag:boss_storm_herald"},
			{"t": "read", "id": "seat_rootmother", "prop": "keeper_seat", "x": 34, "label": "Look", "tip": 72}, {"t": "prop", "name": "seat_candle", "x": 36, "light": true, "back": true, "when": "flag:boss_rootmother"}, {"t": "read", "id": "seat_world_eater", "prop": "keeper_seat", "x": 40, "label": "Look", "tip": 72},
			{"t": "prop", "name": "seat_candle", "x": 42, "light": true, "back": true, "when": "flag:boss_world_eater"}, {"t": "read", "id": "seat_sun_tyrant", "prop": "keeper_seat", "x": 46, "label": "Look", "tip": 72}, {"t": "prop", "name": "seat_candle", "x": 48, "light": true, "back": true, "when": "flag:boss_sun_tyrant"},
			{"t": "read", "id": "seat_mountain_maw", "prop": "keeper_seat", "x": 52, "label": "Look", "tip": 72}, {"t": "prop", "name": "seat_candle", "x": 54, "light": true, "back": true, "when": "flag:boss_mountain_maw"}, {"t": "read", "id": "seat_last_titan", "prop": "keeper_seat", "x": 58, "label": "Look", "tip": 72},
			{"t": "prop", "name": "seat_candle", "x": 60, "light": true, "back": true, "when": "flag:boss_last_titan"}, {"t": "read", "id": "seat_thousand_handed", "prop": "keeper_seat", "x": 64, "label": "Look", "tip": 72}, {"t": "prop", "name": "seat_candle", "x": 66, "light": true, "back": true, "when": "flag:boss_thousand_handed"},
			{"t": "read", "id": "seat_bell_keeper", "prop": "keeper_seat", "x": 70, "label": "Look", "tip": 72}, {"t": "prop", "name": "seat_candle", "x": 72, "light": true, "back": true, "when": "flag:boss_bell_keeper"}, {"t": "read", "id": "seat_white_death", "prop": "keeper_seat", "x": 76, "label": "Look", "tip": 72},
			{"t": "prop", "name": "seat_candle", "x": 78, "light": true, "back": true, "when": "flag:boss_white_death"}, {"t": "read", "id": "seat_fallen_seraph", "prop": "keeper_seat", "x": 82, "label": "Look", "tip": 72}, {"t": "prop", "name": "seat_candle", "x": 84, "light": true, "back": true, "when": "flag:boss_fallen_seraph"},
			{"t": "read", "id": "seat_king", "prop": "kings_seat", "x": 92, "label": "Look", "tip": 86}, {"t": "read", "id": "numers_desk", "prop": "numers_desk", "x": 10, "label": "Read", "tip": 50}]},
	"undercroft_hours": {"title": "The King's Undercroft", "region": "deep", "w": 220, "tier": 13, "quiet": true,
		"enemies": [["tick", 4], ["hour_moth", 3], ["skeleton", 3], ["shade", 2]],
		"doors": [[6, "aurelle", "under_out", "under_in", "Climb back up to the city", "", "side"],
			[208, "hollow_throne", "throne_door", "arena_out", "Open the last door", "", "boss"]],
		"things": [{"t": "read", "id": "clock_1", "prop": "stopped_clock0", "x": 20, "back": true, "label": "Listen", "tip": 70}, {"t": "prop", "name": "pendulum", "x": 44, "back": true},
			{"t": "read", "id": "clock_2", "prop": "stopped_clock1", "x": 70, "back": true, "label": "Listen", "tip": 70}, {"t": "read", "id": "clock_3", "prop": "stopped_clock0", "x": 98, "back": true, "label": "Listen", "tip": 70},
			{"t": "read", "id": "hourglass", "prop": "hourglass", "x": 124, "back": true, "label": "Look", "tip": 70}, {"t": "read", "id": "clock_4", "prop": "stopped_clock1", "x": 150, "back": true, "label": "Listen", "tip": 70},
			{"t": "read", "id": "clock_5", "prop": "stopped_clock0", "x": 178, "back": true, "label": "Listen", "tip": 70}, {"t": "prop", "name": "pendulum", "x": 190, "back": true},
			{"t": "read", "id": "supper_tray", "prop": "supper_tray", "x": 201, "label": "Look", "tip": 36}]},
	"hollow_throne": {"title": "The Hollow Throne", "region": "deep", "tier": 14, "arena": "hollow_king", "back": ["undercroft_hours", "throne_door"],
		"things": [{"t": "read", "id": "year_clock", "prop": "year_clock", "x": 52, "back": true, "label": "Look", "tip": 90, "light": true, "when": "flag:year_turned"},
			{"t": "read", "id": "nursery_chair", "prop": "nursery_chair", "x": 44, "label": "Look", "tip": 60, "when": "flag:year_turned"}]},
	"frostmaw": {"title": "The Frozen Keep", "region": "snow", "tier": 5, "arena": "white_death", "back": ["rime_fields", "rime_boss"]},
	"sun_temple": {"title": "Temple of the Sun", "region": "desert", "tier": 7, "arena": "sun_tyrant", "back": ["sunscar", "sunscar_boss"]},
	"fallen_bastion": {"title": "The Fallen Bastion", "region": "ash", "tier": 7, "arena": "last_titan", "back": ["cinder_march", "march_boss"]},
	"sunken_belfry": {"title": "The Sunken Belfry", "region": "cave", "tier": 8, "arena": "bell_keeper", "back": ["glowcap_grotto", "grotto_boss"]},
	"the_coil": {"title": "The Coil", "region": "jungle", "tier": 9, "arena": "world_eater", "back": ["verdigris_deep", "deep_boss"]},
	"eclipse_dais": {"title": "The Eclipse Dais", "region": "abyss", "tier": 10, "arena": "thousand_handed", "back": ["eclipse_reach", "reach_boss"]},
	"wyrm_cathedral": {"title": "The Wyrm's Cathedral", "region": "ash", "tier": 11, "arena": "crimson_wyrm", "back": ["obsidian_road", "road_boss"]},
	"maws_crucible": {"title": "The Maw's Crucible", "region": "ash", "tier": 11, "arena": "mountain_maw", "back": ["magma_shelf", "shelf_boss"]},
	"broken_sanctum": {"title": "The Broken Sanctum", "region": "heaven", "tier": 12, "arena": "fallen_seraph", "back": ["halo_fields", "halo_boss"]},
	"eye_pit": {"title": "The Pit", "region": "abyss", "tier": 13, "arena": "abyssal_eye", "back": ["lightless_sea", "sea_boss"]},
	"heartwood": {"title": "The Heartwood", "region": "jungle", "tier": 6, "arena": "rootmother", "back": ["verdant_ruins", "ruins_boss"]},
	"storm_eyrie": {"title": "The Storm Eyrie", "region": "sky", "tier": 10, "arena": "storm_herald", "back": ["stormspire", "spire_boss"]},
}

## Every enemy is its own creature with its own sheet (assets/sprites/enemies/<id>.png), drawn in
## tools/art/creatures.py. Rows: id, kind, tier, element, material dropped, and what sets it apart.
## kind picks the starting stats from ENEMY_BASE; the last column overrides them:
##   hop: {v: jump speed, k: forward push, wait: [min, max] between hops, grip: how fast it stops}
##   swing: {windup, active, total, reach, lunge, combo: blows in a row, frame: the attack frame the blow lands on}
##   poise: blows it shrugs off before one staggers it (2 for fighters, 1 for the rest); guard: frontal blows it turns aside
##   pounce (hoppers): {vy: leap, vx: fixed slide speed, grip: how a slide stops, windup}
##   shot: {anim (in the "eshot" sheet), speed, windup, frame, n, spread, homing, kb, life}
##   style (flyers that dive at you): "chase", "weave" or "dive"
##   hp_k / dmg_k scale health and damage; blink: teleports instead of hopping; trail: leaves fire where it lands.
const ENEMY_ROWS := [
	# the north
	["frost_slime", "hop", 5, "freeze", "frost_shard", {"pounce": {"vy": 20.0, "vx": 310.0, "grip": 260.0}, "size": [20, 14], "hop": {"v": 30.0, "k": 3.6, "wait": [0.9, 1.4], "grip": 150.0}}],
	["frost_raider", "melee", 5, "freeze", "frost_shard", {"poise": 3.0, "hp_k": 1.3, "dmg_k": 1.25, "speed": 50.0, "swing": {"windup": 0.55, "active": 0.16, "total": 1.15, "reach": 34.0, "lunge": 50.0}}],
	["snow_hunter", "ranged", 4, "", "frost_shard", {"range": 170.0, "shot": {"anim": "javelin", "speed": 250.0, "windup": 0.4, "frame": 2}}],
	["frost_wisp", "caster", 5, "freeze", "frost_shard", {"size": [16, 16], "shot": {"anim": "ice_shard", "speed": 200.0, "windup": 0.5}}],
	# the roads
	["road_bandit", "melee", 4, "", "scrap", {"poise": 1.0, "hp_k": 0.8, "speed": 74.0, "swing": {"combo": 2, "windup": 0.22, "active": 0.12, "total": 0.6, "reach": 26.0, "lunge": 95.0, "frame": 1}}],
	["road_hunter", "ranged", 4, "", "scrap", {"range": 220.0, "shot": {"anim": "quarrel", "speed": 320.0, "windup": 0.7, "frame": 3}}],
	# the jungle
	["vine_slime", "hop", 6, "poison", "vine_heart", {"pounce": {"vy": 270.0}, "size": [18, 16], "hop": {"v": 280.0, "k": 2.0, "wait": [0.8, 1.2]}}],
	["jungle_hunter", "ranged", 6, "poison", "vine_heart", {"range": 150.0, "shot": {"anim": "dart", "speed": 210.0, "windup": 0.35, "frame": 2}}],
	["jungle_bat", "swoop", 6, "", "vine_heart", {"size": [18, 12], "style": "weave"}],
	# the desert
	["sand_raider", "melee", 7, "", "sun_glass", {"poise": 2.0, "swing": {"combo": 2, "windup": 0.25, "active": 0.5, "total": 1.0, "reach": 32.0, "lunge": 80.0, "frame": 1}}],
	["sand_slime", "hop", 7, "", "sun_glass", {"pounce": {"vy": 130.0, "windup": 0.3}, "size": [24, 9], "hop": {"v": 60.0, "k": 1.5, "wait": [0.25, 0.45]}}],
	["sun_wisp", "caster", 7, "burn", "sun_glass", {"size": [16, 16], "shot": {"anim": "sun_spark", "speed": 140.0, "windup": 0.5, "n": 3, "spread": 18.0}}],
	# the burnt lands
	["ash_raider", "melee", 7, "burn", "cinder_coal", {"poise": 3.0, "dmg_k": 1.3, "speed": 48.0, "swing": {"windup": 0.6, "active": 0.16, "total": 1.25, "reach": 32.0, "lunge": 40.0}}],
	["ash_wisp", "caster", 7, "burn", "cinder_coal", {"size": [18, 18], "shot": {"anim": "smoke", "speed": 70.0, "windup": 0.5, "homing": 0.9, "life": 5.0}}],
	# under the earth
	["cave_slime", "hop", 5, "", "deep_ore", {"pounce": {"vy": 330.0, "windup": 0.55}, "size": [12, 18], "dmg_k": 1.3, "hop": {"v": 240.0, "k": 1.6, "wait": [1.2, 1.7]}}],
	["cave_bat", "swoop", 5, "", "deep_ore", {"speed": 94.0}],
	["skeleton", "melee", 6, "", "deep_ore", {"poise": 1.0, "guard": 2.0, "hp_k": 0.8, "swing": {"windup": 0.35, "active": 0.16, "total": 0.85, "reach": 30.0, "lunge": 60.0}}],
	["deep_hunter", "ranged", 7, "", "deep_ore", {"hp_k": 1.3, "speed": 38.0, "range": 150.0, "shot": {"anim": "pick", "speed": 200.0, "windup": 0.34, "frame": 2}}],
	["crystal_slime", "hop", 8, "shock", "crystal_shard", {"poise": 2.0, "pounce": {"vy": 170.0, "windup": 0.5}, "size": [22, 14], "hp_k": 1.5, "hop": {"v": 150.0, "k": 1.6, "wait": [0.9, 1.3]}}],
	["glow_wisp", "caster", 8, "shock", "crystal_shard", {"shot": {"anim": "shock_orb", "speed": 100.0, "windup": 0.45, "homing": 1.2, "life": 4.0}}],
	# the sky
	["gale_wisp", "caster", 9, "shock", "sky_feather", {"size": [14, 22], "dmg_k": 0.6, "shot": {"anim": "gust", "speed": 230.0, "windup": 0.4, "kb": 320.0}}],
	["sky_sentinel", "melee", 10, "shock", "sky_feather", {"guard": 2.0, "swing": {"windup": 0.5, "active": 0.14, "total": 1.0, "reach": 48.0, "lunge": 110.0}}],
	["sky_hunter", "ranged", 9, "", "sky_feather", {"range": 210.0, "shot": {"anim": "sky_arrow", "speed": 290.0, "windup": 0.5, "frame": 3}}],
	["harpy", "swoop", 9, "", "sky_feather", {"size": [22, 22], "hp_k": 1.6, "style": "dive"}],
	# the underworld
	["lava_slime", "hop", 10, "burn", "brimstone", {"size": [18, 13], "trail": "lava_drip"}],
	["cinder_knight", "melee", 11, "burn", "brimstone", {"poise": 4.0, "hp_k": 1.5, "dmg_k": 1.3, "speed": 44.0, "swing": {"windup": 0.62, "active": 0.2, "total": 1.3, "reach": 46.0, "lunge": 60.0, "frame": 3}}],
	["ember_wisp", "caster", 10, "burn", "brimstone", {"size": [16, 18], "shot": {"anim": "fire_skull", "speed": 150.0, "windup": 0.45, "n": 2, "spread": 14.0}}],
	["imp", "swoop", 10, "burn", "brimstone", {"size": [16, 20], "style": "weave", "speed": 86.0}],
	# heaven
	["seraph_guard", "melee", 12, "holy", "halo_shard", {"poise": 3.0, "guard": 3.0, "hp_k": 1.3, "swing": {"combo": 2, "windup": 0.5, "active": 0.16, "total": 1.1, "reach": 50.0, "lunge": 70.0}}],
	["light_wisp", "caster", 11, "holy", "halo_shard", {"size": [18, 14], "shot": {"anim": "light_bolt", "speed": 330.0, "windup": 0.7, "frame": 2}}],
	["choir_hunter", "ranged", 12, "holy", "halo_shard", {"range": 200.0, "speed": 34.0, "shot": {"anim": "note", "speed": 120.0, "windup": 0.4, "frame": 2, "homing": 1.0, "life": 4.0}}],
	# the abyss
	["void_slime", "hop", 12, "void", "void_dust", {"size": [24, 11], "blink": true, "hop": {"wait": [1.1, 1.6]}}],
	["shade", "melee", 13, "void", "void_dust", {"poise": 1.0, "invisible": true, "speed": 66.0, "swing": {"combo": 2, "windup": 0.38, "active": 0.14, "total": 0.9, "reach": 30.0, "lunge": 130.0}}],
	["void_wisp", "caster", 13, "void", "void_dust", {"size": [16, 16], "shot": {"anim": "void_tear", "speed": 110.0, "windup": 0.5, "homing": 1.5, "life": 4.5}}],
	["void_bat", "swoop", 12, "void", "void_dust", {"size": [24, 10], "style": "weave", "speed": 70.0}],
	# under Aurelle, where time has pooled
	["tick", "hop", 13, "", "void_dust", {"name": "Ratchet", "size": [16, 14], "dmg_k": 1.2, "pounce": {"vy": 300.0, "windup": 0.35}, "hop": {"v": 200.0, "k": 1.4, "wait": [0.6, 0.6]}}],
	["hour_moth", "swoop", 13, "", "void_dust", {"name": "Page Moth", "size": [22, 12], "style": "weave", "speed": 78.0}],
]
const ENEMY_BASE := {
	"hop": {"hp": 26, "dmg": 8, "speed": 42.0, "sight": 130.0, "size": [16, 12], "ai": "hop"},
	"melee": {"hp": 60, "dmg": 16, "speed": 58.0, "sight": 180.0, "size": [12, 48], "ai": "melee", "contact": false},
	"ranged": {"hp": 36, "dmg": 11, "speed": 46.0, "sight": 240.0, "size": [12, 48], "ai": "ranged", "contact": false, "range": 180.0,
		"shot": {"anim": "arrow", "speed": 230.0, "windup": 0.5}},
	"caster": {"hp": 22, "dmg": 10, "speed": 38.0, "sight": 220.0, "size": [14, 14], "ai": "ranged", "flying": true, "range": 150.0,
		"shot": {"anim": "ball", "speed": 125.0, "windup": 0.45}},
	"swoop": {"hp": 18, "dmg": 9, "speed": 78.0, "sight": 210.0, "size": [16, 12], "ai": "swoop", "flying": true},
}

## Materials and arrow parts. Icons are pale shapes tinted with "tint".
const ITEMS := {
	"stick": {"name": "Stick", "desc": "Found under trees. One stick and one gravel make five arrows.", "icon": "g_stick", "tint": "a87755", "price": 2},
	"gravel": {"name": "Gravel", "desc": "Found on riverbeds. One stick and one gravel make five arrows.", "icon": "g_gravel", "tint": "b5abc0", "price": 2},
	"frost_shard": {"name": "Frost Shard", "icon": "g_gem", "tint": "9ac9e5", "price": 14},
	"vine_heart": {"name": "Vine Heart", "icon": "g_heart", "tint": "48a97f", "price": 16},
	"sun_glass": {"name": "Sun Glass", "icon": "g_gem", "tint": "fede5e", "price": 18},
	"cinder_coal": {"name": "Cinder Coal", "icon": "g_ore", "tint": "c1523c", "price": 18},
	"deep_ore": {"name": "Deep Ore", "icon": "g_ore", "tint": "6e7980", "price": 16},
	"crystal_shard": {"name": "Crystal Shard", "icon": "g_gem", "tint": "c7a3d9", "price": 22},
	"sky_feather": {"name": "Sky Feather", "icon": "g_feather", "tint": "d6dfeb", "price": 24},
	"brimstone": {"name": "Brimstone", "icon": "g_ore", "tint": "e76541", "price": 28},
	"halo_shard": {"name": "Halo Shard", "icon": "g_gem", "tint": "f5e7c3", "price": 32},
	"void_dust": {"name": "Void Dust", "icon": "g_dust", "tint": "6d63c6", "price": 36},
}

## hub -> [[npc id, name, sheet, tile x, tint, role], ...]. Roles: giver, giver2, smith, merchant.
const HUBS := {
	"aurelle": [["odric", "Castellan Odric", "folk_aurelle_guard", 50, "", "giver"], ["lune", "Archivist Lune", "folk_aurelle_elder", 92, "", "giver2"],
		["hale", "Forgemaster Hale", "folk_smith", 66, "", "smith"], ["venn", "Quartermaster Venn", "folk_merchant", 108, "", "merchant"]],
	"hrimhold": [["sigrun", "Jarl Sigrun", "folk_hrimhold_woman", 40, "", "giver"], ["ulf", "Ulf Ironbrow", "folk_smith", 58, "", "smith"],
		["marta", "Marta the Furrier", "folk_merchant", 72, "", "merchant"]],
	"tal_oasis": [["isra", "Sun-Speaker Isra", "folk_tal_oasis_elder", 40, "", "giver"], ["dakar", "Dakar of the Anvil", "folk_smith", 58, "", "smith"],
		["nima", "Nima the Trader", "folk_merchant", 72, "", "merchant"]],
	"deepforge": [["borik", "Thane Borik", "folk_deepforge_guard", 44, "", "giver"], ["ysolde", "Lorekeeper Ysolde", "folk_deepforge_woman", 88, "", "giver2"],
		["grum", "Grum Hammerhand", "folk_smith", 60, "", "smith"], ["petra", "Petra Deepvein", "folk_merchant", 74, "", "merchant"]],
	"skyhaven": [["aeris", "Windwarden Aeris", "folk_skyhaven_woman", 40, "", "giver"], ["corvin", "Corvin Skyforge", "folk_smith", 58, "", "smith"],
		["lira", "Lira of the Docks", "folk_merchant", 72, "", "merchant"]],
	"astral_court": [["vael", "Vael the Eclipse-Watcher", "folk_astral_court_elder", 88, "", "giver2"], ["seren", "Herald Seren", "folk_astral_court_guard", 40, "", "giver"], ["auriel", "Auriel the Maker", "folk_smith", 58, "", "smith"],
		["thessaly", "Thessaly", "folk_merchant", 72, "", "merchant"]],
	"brimhold": [["kessa", "Ashmother Kessa", "folk_brimhold_elder", 44, "", "giver"], ["garrick", "Old Garrick", "folk_brimhold_man", 88, "", "giver2"],
		["vorn", "Vorn Cinderfist", "folk_smith", 60, "", "smith"], ["sable", "Sable", "folk_merchant", 74, "", "merchant"]],
	"last_lantern": [["lamplighter", "The Lamplighter", "folk_last_lantern_elder", 36, "", "giver"], ["nyx", "Nyx", "folk_smith", 54, "", "smith"],
		["wick", "Wick", "folk_merchant", 68, "", "merchant"]],
}

## difficulty comes from the references; tier sets how far into the game the fight sits.
const BOSSES := {
	"white_death": {"name": "The White Death", "tier": 5, "difficulty": 7.2, "size": [440, 300], "weak": [-70, -170, 140, 170], "hover": 0,
		"patterns": ["charge", "rain", "wave", "sweep"], "shot": "shard", "color": "9ac9e5", "element": "freeze", "gear": ["frostfang", "whitefang_grips"]},
	"last_titan": {"name": "The Last Titan", "tier": 7, "difficulty": 8.9, "size": [440, 340], "weak": [-60, -130, 120, 130], "hover": 0,
		"patterns": ["slam", "rain", "sweep", "volley"], "shot": "rock", "color": "c1c8b1", "element": "", "gear": ["titanbreaker", "titan_gauntlets"]},
	"sun_tyrant": {"name": "The Sun Tyrant", "tier": 7, "difficulty": 8.3, "size": [420, 340], "weak": [-50, -150, 100, 150], "hover": 0,
		"patterns": ["beam", "pillars", "wave", "sweep"], "shot": "ball", "color": "fede5e", "element": "burn", "gear": ["tyrant_crown"], "relic": "relic_sun"},
	"bell_keeper": {"name": "The Bell Keeper", "tier": 8, "difficulty": 7.9, "size": [420, 330], "weak": [-62, -124, 124, 110], "hover": 0,
		"patterns": ["ring", "slam", "rain", "sweep"], "shot": "rock", "color": "f5af51", "element": "", "gear": ["tollkeeper_greaves"], "relic": "relic_bell"},
	"world_eater": {"name": "The World Eater", "tier": 9, "difficulty": 10.5, "size": [480, 330], "weak": [-80, -150, 160, 150], "hover": 0,
		"patterns": ["charge", "volley", "slam", "rain", "wave"], "shot": "ball", "color": "addb70", "element": "poison", "gear": ["worldscale"]},
	"thousand_handed": {"name": "The Many-Handed", "tier": 10, "difficulty": 9.1, "size": [420, 340], "weak": [-40, -250, 80, 220], "hover": 14,
		"patterns": ["homing", "volley", "pillars", "summon"], "shot": "ball", "color": "c7a3d9", "element": "void", "adds": "void_bat", "gear": ["eclipse_veil"], "relic": "relic_palm"},
	"crimson_wyrm": {"name": "The Crimson Wyrm", "tier": 11, "difficulty": 8.7, "size": [480, 320], "weak": [-70, -130, 140, 130], "hover": 0,
		"patterns": ["wave", "volley", "sweep", "charge"], "shot": "ball", "color": "f89646", "element": "burn", "gear": ["wyrmscale_grips"], "relic": "relic_wyrm"},
	"mountain_maw": {"name": "The Mountain Maw", "tier": 11, "difficulty": 9.6, "size": [520, 330], "weak": [-110, -180, 220, 150], "hover": 0,
		"patterns": ["rain", "wave", "pillars", "volley"], "shot": "rock", "color": "f89646", "element": "burn", "gear": ["magma_treads"], "relic": "relic_mountain"},
	"fallen_seraph": {"name": "The Fallen Seraph", "tier": 12, "difficulty": 9.3, "size": [460, 330], "sprite": "seraph", "weak": [-40, -240, 80, 220], "hover": 22,
		"patterns": ["sweep", "volley", "charge", "pillars", "rain"], "shot": "shard", "color": "f06376", "element": "", "gear": ["seraph_crown"], "relic": "relic_wing"},
	# The two below have no reference painting: they fill the months the references skipped.
	"rootmother": {"name": "The Rootmother", "tier": 6, "difficulty": 7.6, "size": [560, 440], "weak": [-70, -330, 140, 250], "hover": 0,
		"patterns": ["slam", "rain", "summon", "sweep", "wave"], "shot": "rock", "color": "68d081", "element": "", "adds": "vine_slime",
		"gear": ["heartwood_cuirass"], "relic": "relic_root"},
	"storm_herald": {"name": "The Storm Herald", "tier": 10, "difficulty": 8.5, "size": [640, 400], "weak": [-60, -260, 120, 200], "hover": 34,
		"patterns": ["pillars", "homing", "volley", "charge", "beam"], "shot": "shard", "color": "c2d9fa", "element": "",
		"gear": ["skysplitter", "herald_plume"], "relic": "relic_gale"},
	# The thirteenth: the King, under the city. Not one of the twelve; see data/story.gd.
	"hollow_king": {"name": "The Hollow King", "tier": 14, "difficulty": 10.0, "size": [560, 420], "weak": [-50, -250, 100, 210], "hover": 0,
		"color": "c2d9fa", "element": "", "gear": [], "end_text": "The frost breaks."},
	"abyssal_eye": {"name": "The Abyssal Eye", "tier": 13, "difficulty": 9.8, "size": [460, 330], "weak": [-90, -280, 180, 120], "hover": 30,
		"patterns": ["beam", "pillars", "homing", "slam", "summon"], "shot": "ball", "color": "6d63c6", "element": "void", "adds": "shade", "gear": ["abyss_striders"], "relic": "relic_eye"},
}


static func enemies() -> Dictionary:
	var out := {}
	for row: Array in ENEMY_ROWS:
		var t := int(row[2])
		var e: Dictionary = (ENEMY_BASE[row[1]] as Dictionary).duplicate(true)
		var own: Dictionary = row[5] if row.size() > 5 else {}
		e.merge(own, true)
		e.sheet = row[0]
		e.tier = t
		e.name = (row[0] as String).capitalize()
		e.hp = roundi(float(e.hp) * (1.0 + 0.5 * (t - 1)) * float(own.get("hp_k", 1.0)))
		e.dmg = roundi(float(e.dmg) * (1.0 + 0.3 * (t - 1)) * float(own.get("dmg_k", 1.0)))
		e.coins = [2 * t, 4 * t + 2]
		e.element = row[3]
		e.drops = [[row[4], 0.35]]
		out[row[0]] = e
	return out


static func npcs() -> Dictionary:
	var out := {}
	for hub: String in HUBS:
		for row: Array in HUBS[hub]:
			var def := {"name": row[1], "sheet": row[2], "tint": row[4], "schedule": [{"h": [0, 24], "area": hub, "x": int(row[3])}],
				"quests": [], "services": [], "greet": "Well met, traveller."}
			match row[5]:
				"smith":
					def.services = ["upgrade"]
					def.greet = "Good steel wants a good hand. Let me see what you carry."
				"merchant":
					def.services = ["shop:" + hub]
					def.greet = "Arms, armour and the odd map. Coin first."
				_:
					def.greet = "There is nothing more I need of you. Go well."
			out[row[0]] = def
	return out


static func _plural(n: String) -> String:
	return n + ("es" if n.ends_with("s") else "s")


## Each hub sells its tier's weapons and bows, three of its armour sets, and maps of its neighbours.
static func shops() -> Dictionary:
	var out := {}
	var n := 0
	for hub: String in HUBS:
		var t := int(SPECS[hub].tier)
		var stock := ["stick", "gravel", "tonic", "mana_tonic"]
		for kind: String in GearDB.WEAPONS:
			stock.append("w%d_%s" % [t - 1, kind])
		for kind: String in GearDB.BOWS:
			stock.append("b%d_%s" % [t - 1, kind])
		for k in 3:
			for slot: String in GearDB.ARMOR_SLOTS:
				stock.append("a%d_%d_%s" % [t - 1, (n * 3 + k) % 8, slot])
		out[hub] = {"title": SPECS[hub].title, "stock": stock}
		n += 1
	return out


## The knight's gear grows as fast as the plain figures below, so on those alone every fight would
## take the same number of blows from the first Keeper to the King. Past LATE_FROM the fights climb:
## more to cut through, harder blows, and less breath between one move and the next.
const LATE_FROM := 9.0    ## the tier of the last fight that is not made harder: the World Eater, already the worst of the middle
const LATE_TO := 14.0     ## the tier of the hardest: the Hollow King
const LATE_HP := 0.35     ## how much more health the hardest has
const LATE_DMG := 0.15    ## how much harder it hits
## Every Keeper, first to last. Fought by hand, the first of them went down to somebody standing
## under it and swinging; these are what it took to make that a fight.
const BOSS_HP := 2.5      ## health, against the plain figure below
const BOSS_HIT := 1.7     ## and the weight of a blow
const LATE_PACE := 0.2    ## how much shorter its pauses are
const LATE_CHAIN := 0.15  ## how much likelier it is, enraged, to go straight into another move


## 0 for every fight up to LATE_FROM, rising evenly to 1 at LATE_TO.
static func boss_late(tier: float) -> float:
	return clampf((tier - LATE_FROM) / (LATE_TO - LATE_FROM), 0.0, 1.0)


static func boss_stats(id: String) -> Dictionary:
	var b: Dictionary = BOSSES[id]
	var d := float(b.difficulty)
	var t := float(b.tier)
	var late := boss_late(t)
	return {
		"hp": roundi((500.0 + 120.0 * d) * (0.5 + t / 13.0) * BOSS_HP * (1.0 + LATE_HP * late)),
		"dmg": roundi((10.0 + 2.2 * d) * (0.6 + t / 13.0) * BOSS_HIT * (1.0 + LATE_DMG * late)),
		"pace": 1.0 - LATE_PACE * late, "chain": 0.45 + LATE_CHAIN * late,
	}
