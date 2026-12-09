extends Node
## Developer helpers, inactive in normal play.
##
## Automated smoke test (plays a scripted tour, checks the main systems, saves screenshots):
##   godot --path . -- --smoke=<output folder>
## Add --only=bow,gear,world,bosses,moving_attacks,waystones to run just those sections.
## In-game cheats when started with `-- --cheats`: F5 advance 2 hours, F6 give horse + coins.

const TEST_SLOT := 9

var _out := ""
var _only: PackedStringArray = []
var _fails := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_unhandled_key_input(false)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--smoke="):
			_out = a.trim_prefix("--smoke=")
			_smoke.call_deferred()
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=").split(",")
		elif a.begins_with("--story-out="):   # write the whole script to a file and leave (see StoryExport)
			var to := a.trim_prefix("--story-out=")
			(func() -> void:
				StoryExport.write(to)
				get_tree().quit()).call_deferred()
		elif a.begins_with("--make-save="):   # write a save part-way through the game and leave (see TestSaves)
			var spec := a.trim_prefix("--make-save=").split(":")
			(func() -> void:
				TestSaves.make(spec[0], int(spec[1]) if spec.size() > 1 else Game.SLOTS - 1)
				get_tree().quit()).call_deferred()
		elif a == "--cheats":
			set_process_unhandled_key_input(true)


var _cutscenes := false  ## off for the scripted playthrough, on only while it tests them
var _mortal := false  ## the combat tests switch the knight's protection off to see whether he gets hit


func _physics_process(_delta: float) -> void:
	# During the smoke test enemies wander at random; keep them from knocking the knight about so
	# every run measures the same thing.
	if _out != "":
		Game.cutscenes = _cutscenes
	if _out != "" and not _mortal:
		var p := get_tree().get_first_node_in_group(&"player") as Player
		if p != null:
			p.hurtbox.invincible = 1.0


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or not Game.playing:
		return
	if k.keycode == KEY_F5:
		Clock.hour += 2.0
	elif k.keycode == KEY_F6:
		Game.set_flag("has_horse")
		Game.add_coins(500)


## Waits in simulated time (physics frames), so a throttled or slow window cannot skew the test.
func _wait(seconds: float) -> void:
	for i in maxi(1, int(seconds * Engine.physics_ticks_per_second)):
		await get_tree().physics_frame


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(_out.path_join(shot_name + ".png"))


func _send(action: StringName, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _tap(action: StringName, hold := 0.06, after := 0.25) -> void:
	_send(action, true)
	await _wait(hold)
	_send(action, false)
	await _wait(after)


func _check(label: String, ok: bool) -> void:
	print("  [%s] %s" % ["ok" if ok else "FAIL", label])
	if not ok:
		_fails += 1


func _pickups(main: Node) -> int:
	var n := 0
	for c in main.area.entities().get_children():
		if c is Pickup and not c.taken:
			n += 1
	return n


func _goto(main: Node, area_id: String, tile_x: int, hour := -1.0) -> void:
	if hour >= 0.0:
		Clock.hour = hour
	if main.area.id != area_id:
		Events.area_exit_requested.emit(area_id, "start")
		await _wait(0.2)
		while main.busy:
			await get_tree().process_frame
		print("    %s: %d fps" % [area_id, Engine.get_frames_per_second()])
	var p: Player = main.player
	p.global_position = Vector2(tile_x * 16 + 8, main.area.surface(tile_x) - 2)
	p.velocity = Vector2.ZERO
	p.cam.reset_smoothing()
	await _wait(0.6)


func _smoke() -> void:
	Settings.use_defaults()
	DirAccess.make_dir_recursive_absolute(_out)
	var main := get_tree().current_scene
	var ui: GameUI = main.ui
	Game.erase(TEST_SLOT)
	await _wait(1.0)
	await _shot("00_title")
	_check("title is showing", ui.mode == "title")
	main.start_game(TEST_SLOT)
	await _wait(1.6)
	var p: Player = main.player
	await _shot("01_meadow")
	_check("game started in the meadow", main.area.id == "meadow" and ui.mode == "")
	if not _only.is_empty():
		Game.add_coins(500)
		for section in _only:
			match section:
				"bow":
					await _test_bow(main, p)
				"gear":
					await _test_gear(main, p, ui)
				"world":
					await _test_world(main, p, ui)
				"bosses":
					await _test_bosses(main, p)
				"moving_attacks":
					await _test_moving_attacks(main, p)
				"waystones":
					await _test_waystones(main, p, ui)
				"folk":
					await _test_folk(main, p, ui)
				"quests":
					await _test_quests(main, p, ui)
				"enemies":
					await _test_enemies(main, p)
				"assets":
					await _test_assets(main)
				"skill":
					await _test_skill(main, p)
				"story":
					await _test_story(main, p, ui)
				"feel":
					await _test_feel(main, p, ui)
				"beasts":
					await _test_beasts(main, p, ui)
				"systems":
					await _test_systems(main, p, ui)
				"safety":
					await _test_safety(main, p, ui)
				"testsave":
					await _test_save(main, ui)
				"hard":
					await _test_hard(main, ui)
		Game.stop()
		Game.erase(TEST_SLOT)
		print("SMOKE DONE, failures: ", _fails)
		get_tree().quit(1 if _fails > 0 else 0)
		return

	print("movement")
	var x0 := p.global_position.x
	_send(&"move_right", true)
	await _wait(1.0)
	_check("walks right", p.global_position.x > x0 + 60.0)
	await _tap(&"jump", 0.3, 0.05)
	_check("jumps", not p.is_on_floor())
	await _wait(0.6)
	_send(&"move_right", false)
	await _tap(&"dodge", 0.05, 0.1)
	_check("tap shift dodges", p.fsm.is_in(&"Dodge"))
	await _shot("02_dodge")
	await _wait(0.6)
	# however long Shift is held, the press itself is the roll; held on, it becomes a sprint
	var stood := p.global_position
	p.stamina = p.max_stamina
	_send(&"move_right", true)
	_send(&"dodge", true)
	await _wait(0.08)
	var rolled_on_press := p.fsm.is_in(&"Dodge")
	await _wait(0.7)
	var sprint_speed := absf(p.velocity.x)
	_check("a long press of shift still rolls, then runs (%d px/s)" % sprint_speed, rolled_on_press and p.fsm.is_in(&"Ground") and sprint_speed > Player.JOG + 10.0)
	p.in_danger = false
	p._danger_t = 5.0
	p.stamina = 60.0
	p.stamina_delay = 5.0   # so that only the running itself could change it
	var before_run := p.stamina
	await _wait(0.8)
	_check("running with nothing hostile near costs nothing", p.stamina >= before_run - 0.01)
	_send(&"dodge", false)
	_send(&"move_right", false)
	await _wait(0.3)
	p.global_position = stood
	p.velocity = Vector2.ZERO
	p._danger_t = 0.0
	await _wait(0.2)
	# pressed in the air, it is kept for the landing
	p.stamina = p.max_stamina
	await _tap(&"jump", 0.05, 0.3)
	await _tap(&"dodge", 0.05, 0.0)
	var rolled_on_landing := false
	for i in 50:
		await get_tree().physics_frame
		rolled_on_landing = rolled_on_landing or p.fsm.is_in(&"Dodge")
	_check("shift pressed just before landing rolls on landing", rolled_on_landing)
	_check("stamina goes further: %d rolls or %d swings from full" % [int(p.max_stamina / Player.DODGE_COST), int(p.max_stamina / Player.ATTACK_COST)],
		p.max_stamina / Player.DODGE_COST >= 7.0 and p.max_stamina / Player.ATTACK_COST >= 12.0)
	p.stamina = 0.0
	p.stamina_delay = 1.0   # none coming back yet
	p.dodge_buffer = Player.DODGE_BUFFER
	await _wait(0.1)
	_check("with no wind at all the roll is refused, and the HUD is told", not p.fsm.is_in(&"Dodge") and p.no_wind > 0.0)
	p.stamina = p.max_stamina
	await _wait(0.5)
	await _tap(&"attack", 0.05, 0.25)
	_check("attacks", p.fsm.is_in(&"Attack"))
	await _shot("03_attack")
	await _wait(0.6)
	var mana := p.mana
	await _tap(&"cast", 0.05, 0.35)
	_check("casting spends mana", p.mana < mana)
	await _wait(0.4)

	print("steps and platforms")
	await _goto(main, "meadow", 31)
	_send(&"move_right", true)
	await _wait(1.0)
	_check("walks up a one-tile step without jumping", p.global_position.x > 34 * 16 + 10 and p.global_position.y < main.area.surface(31) - 8.0)
	_send(&"move_right", false)
	await _goto(main, "meadow", 17)
	var air_frames := 0
	_send(&"move_right", true)
	for i in 70:
		await get_tree().physics_frame
		if p.fsm.is_in(&"Air"):
			air_frames += 1
	_check("walks down a one-tile step without falling", air_frames == 0 and p.global_position.x > 20 * 16 + 10)
	_send(&"move_right", false)
	await _goto(main, "meadow", 85)
	_send(&"move_right", true)
	await _wait(1.3)
	_send(&"move_right", false)
	_check("a platform edge at head height does not block", p.global_position.x > 90 * 16)
	p.global_position = main.area.thing_pos({"plat": 0, "dx": 1}) + Vector2(0, -1)
	await _wait(0.4)
	_check("stands on a platform", p.is_on_floor() and absf(p.global_position.y - main.area.thing_pos({"plat": 0}).y) < 2.0)
	_send(&"move_down", true)
	await _tap(&"jump", 0.06, 0.5)
	_send(&"move_down", false)
	_check("S + W drops through a platform", p.global_position.y > main.area.thing_pos({"plat": 0}).y + 20.0)

	print("combat")
	await _goto(main, "meadow", 41)
	for i in 16:   # slimes hop about; keep at it until one is down
		if main.area.rt.dead.size() >= 1:
			break
		var slime: Enemy = null
		for n in main.area.entities().get_children():
			if n is Enemy and absf(n.global_position.x - p.global_position.x) < 160.0 and not n.health.is_dead():
				slime = n
		if slime == null:
			break
		p.stamina = p.max_stamina
		var beside := slime.global_position.x - 24.0
		p.global_position = Vector2(beside, main.area.surface(int(beside / 16.0)) - 1.0)
		p.face(1.0)
		if p.fsm.is_in(&"Ground"):
			p.fsm.to(&"Attack")
		await _wait(0.65)
	await _wait(1.2)
	await _shot("04_after_fight")
	_check("slime killed and remembered", main.area.rt.dead.size() >= 1)
	_check("loot was collected or dropped", int(Game.data.coins) > 0 or Inv.count("slime_gel") > 0 or _pickups(main) > 0)

	print("respawn timer")
	var dead_n: int = main.area.rt.dead.size()
	await _goto(main, "lakeside", 80)
	await _goto(main, "meadow", 20)
	_check("enemies stay dead on a quick return", main.area.rt.dead.size() == dead_n)
	var lying: int = _pickups(main)
	main.area.drop(p.global_position + Vector2(120, -20), "herb", 1)
	await _wait(0.8)
	await _goto(main, "lakeside", 80)
	await _goto(main, "meadow", 20)
	_check("dropped loot is still there on a quick return", _pickups(main) == lying + 1)
	await _goto(main, "lakeside", 80)
	Game.data.playtime += Game.RESPAWN_TIME + 1.0
	await _goto(main, "meadow", 20)
	_check("enemies return after five minutes away", main.area.rt.dead.is_empty())
	_check("old loot is gone after five minutes", _pickups(main) == 0)

	print("pack and quests")
	Game.data.inventory.fill(null)  # start from a known pack, whatever the fight dropped
	Inv.add("herb", 3); Inv.add("fish", 2); Inv.add("berry", 4); Inv.add("tonic", 1)
	Quests.start("slime_trouble")
	await _tap(&"menu")
	await _shot("05_pack")
	_check("pack opens and pauses", ui.mode == "menu" and get_tree().paused)
	p.health.damage(30)
	var hp := p.health.hp
	await _tap(&"ui_accept")
	_check("eating a herb heals", p.health.hp > hp and Inv.count("herb") == 2)
	await _tap(&"menu")
	_check("pack closes", ui.mode == "" and not get_tree().paused)

	print("campfire")
	await _goto(main, "meadow", 23)
	await _tap(&"interact")
	_check("campfire menu opens", ui.mode == "camp")
	await _shot("06_camp")
	await _tap(&"ui_down")
	await _tap(&"ui_accept")
	_check("cook menu opens", ui.mode == "cook")
	await _shot("07_cook")
	await _tap(&"ui_accept")
	_check("cooked a grilled perch", Inv.count("grilled_fish") == 1 and Inv.count("fish") == 1)
	await _tap(&"ui_cancel")
	await _tap(&"ui_up")
	await _tap(&"ui_accept", 0.06, 1.3)
	_check("rest heals, sets the camp and respawns enemies",
		p.health.hp == p.health.max_hp and Game.data.camp.get("id", "") == "meadow_camp" and main.area.rt.dead.is_empty())
	await _shot("08_rested")

	print("horse")
	Game.set_flag("has_horse")
	await _tap(&"mount")
	_check("mounts", p.fsm.is_in(&"Mounted"))
	x0 = p.global_position.x
	_send(&"move_right", true)
	await _wait(0.9)
	await _shot("09_riding")
	_send(&"move_right", false)
	_check("rides faster than a jog", p.global_position.x - x0 > 110.0)
	await _tap(&"mount")
	_check("dismounts", not p.fsm.is_in(&"Mounted"))

	print("dialogue and quests")
	await _goto(main, "village", 30, 12.0)
	await _shot("10_village_noon")
	Game.data.quests.clear()
	await _tap(&"interact", 0.06, 1.0)
	_check("talking opens dialogue", ui.mode == "dialogue")
	await _shot("11_dialogue")
	await _tap(&"ui_accept", 0.06, 0.2)  # finish typing page 1
	await _tap(&"ui_accept", 0.06, 0.2)  # next page
	await _tap(&"ui_accept", 0.06, 0.2)  # finish typing page 2
	await _tap(&"ui_accept", 0.06, 0.2)  # next page
	await _tap(&"ui_accept", 0.06, 0.5)  # finish typing page 3, choices appear
	await _shot("12_choice")
	await _tap(&"ui_accept", 0.06, 0.3)  # "I will clear them."
	_check("choice starts the quest", Quests.state("slime_trouble") == "active")
	await _tap(&"ui_accept", 0.06, 0.2)
	await _tap(&"ui_accept", 0.06, 0.3)
	_check("dialogue closes", ui.mode == "")
	for i in 4:
		Events.enemy_killed.emit("slime")
	_check("kill stage advances", Quests.stage("slime_trouble") == 1)

	print("shop and forge")
	Game.add_coins(300)
	Events.shop_requested.emit("merchant")
	await _wait(0.3)
	await _shot("13_shop")
	var tonics := Inv.count("tonic")
	await _tap(&"ui_accept")
	_check("buying a tonic", Inv.count("tonic") == tonics + 1)
	await _tap(&"ui_cancel")
	Inv.add("scrap", 4)
	Events.upgrade_requested.emit()
	await _wait(0.3)
	await _shot("14_forge")
	await _tap(&"ui_accept")
	_check("the forge improves the equipped weapon", int(Gear.equipped("weapon").lvl) == 1 and p.sword.damage == 15)
	await _tap(&"ui_cancel")

	print("map")
	await _tap(&"map")
	_check("M opens the map", ui.mode == "map" and get_tree().paused)
	await _shot("22_map")
	_check("visited areas are on the map, others are not", Game.discovered("meadow") and Game.discovered("village") and not Game.discovered("emberfall"))
	_check("only the stretches walked are filled in", Game.chunk_seen("village", 3) and not Game.chunk_seen("village", 15))
	await _tap(&"map")
	_check("M closes the map", ui.mode == "" and not get_tree().paused)
	Events.shop_requested.emit("merchant")
	await _wait(0.3)
	for i in 6:
		await _tap(&"ui_down", 0.05, 0.1)
	await _shot("23_shop_maps")
	await _tap(&"ui_accept")
	_check("a bought map charts the whole area", Game.map_full("whisperwood") and Game.chunk_seen("whisperwood", 20))
	await _tap(&"ui_cancel")
	await _tap(&"map")
	_send(&"ui_right", true)
	await _wait(1.2)
	_send(&"ui_right", false)
	await _shot("24_map_bought")
	await _tap(&"map")

	print("world tour")
	await _goto(main, "village", 93, 20.5)
	await _shot("15_village_night")
	await _goto(main, "whisperwood", 60, 10.0)
	await _shot("16_whisperwood")
	await _goto(main, "rainmoor", 45, 21.0)
	await _shot("17_rainmoor")
	await _goto(main, "emberfall", 92, 18.2)
	await _shot("18_emberfall")
	_check("gate blocks until the flag is set", not Game.flag("gate_open"))
	await _goto(main, "lakeside", 15, 6.4)
	p.global_position = main.area.thing_pos({"plat": 0, "dx": 2}) + Vector2(0, -2)
	await _wait(0.5)
	await _tap(&"interact", 0.06, 0.6)
	_check("fishing starts", p.fsm.is_in(&"Busy"))
	await _shot("19_fishing")
	await _tap(&"move_right", 0.06, 0.3)
	_check("moving stops fishing", p.fsm.is_in(&"Ground"))

	await _test_moving_attacks(main, p)
	await _test_waystones(main, p, ui)
	await _test_folk(main, p, ui)
	await _test_quests(main, p, ui)
	await _test_bow(main, p)
	await _test_gear(main, p, ui)
	await _test_world(main, p, ui)
	await _test_assets(main)
	await _test_enemies(main, p)
	await _test_skill(main, p)
	await _test_bosses(main, p)
	await _test_story(main, p, ui)
	await _test_feel(main, p, ui)
	await _test_beasts(main, p, ui)
	await _test_systems(main, p, ui)
	await _test_safety(main, p, ui)

	print("death and saving")
	await _goto(main, "meadow", 60)
	p.health.damage(9999)
	await _wait(0.8)
	await _shot("20_dead")
	await _wait(2.6)
	_check("respawns at the last campfire", main.area.id == "meadow" and p.health.hp == p.health.max_hp and p.fsm.is_in(&"Ground"))
	var coins := int(Game.data.coins)
	Events.quit_to_title.emit()
	await _wait(0.6)
	_check("back at the title with a save on disk", ui.mode == "title" and not Game.read_slot(TEST_SLOT).is_empty())
	main.start_game(TEST_SLOT)
	await _wait(1.6)
	_check("loading restores coins, upgrades, quests and the map",
		int(Game.data.coins) == coins and Quests.state("last_titan_04") == "done"
		and Game.data.gear.any(func(g: Dictionary) -> bool: return g.id == "w0_sword" and int(g.lvl) == 1) and Gear.relic("relic_wing")
		and Game.map_full("whisperwood") and Game.chunk_seen("village", 3))
	await _shot("21_loaded")
	await _test_save(main, ui)
	await _test_hard(main, ui)
	Game.stop()
	Game.erase(TEST_SLOT)
	print("SMOKE DONE, failures: ", _fails)
	get_tree().quit(1 if _fails > 0 else 0)


# ------------------------------------------------------------------ gear, wider world and bosses

func _test_bow(main: Node, p: Player) -> void:
	print("bow and arrows")
	await _goto(main, "meadow", 20)
	Game.data.arrows = 3
	await _tap(&"bow")
	_check("R draws the bow", p.bow_mode and p.sprite.sheet.ends_with("_bow"))
	await _tap(&"attack", 0.05, 0.05)
	_check("left click looses an arrow", p.fsm.is_in(&"Shoot"))
	await _wait(0.6)
	_check("the arrow is spent", int(Game.data.arrows) == 2)
	await _shot("30_bow")
	Game.data.arrows = 0
	await _tap(&"attack", 0.05, 0.2)
	_check("no arrows, no shot", not p.fsm.is_in(&"Shoot"))
	Inv.add("stick", 2); Inv.add("gravel", 2)
	await _tap(&"craft")
	_check("C crafts five arrows from a stick and gravel", int(Game.data.arrows) == 5 and Inv.count("stick") == 1)
	Game.data.arrows = Gear.arrow_cap()
	await _tap(&"craft")
	_check("the quiver holds 25", int(Game.data.arrows) == 25 and Inv.count("stick") == 1)
	# an arrow hits what it is aimed at and stops there
	var slime: Enemy = null
	for n in main.area.entities().get_children():
		if n is Enemy and not n.health.is_dead():
			slime = n
			break
	if slime != null:
		slime.stun(3.0)  # hold it still so the shot is a fair test of the arrow, not of the aim
		await _wait(0.5)
		var hp: int = slime.health.hp
		var arrow := Projectile.fire(main.area.entities(), slime.global_position + Vector2(-70, -6), Vector2(540, 0), 9, true, "arrow")
		await _wait(0.5)
		_check("an arrow wounds the enemy it hits and is gone", slime.health.hp < hp and not is_instance_valid(arrow))
	var far := Projectile.fire(main.area.entities(), p.global_position + Vector2(0, -200), Vector2(0, -540), 9, true, "arrow")
	far.life = 420.0 / 540.0
	await _wait(1.0)
	_check("an arrow that hits nothing vanishes at its range", not is_instance_valid(far))
	await _tap(&"bow")
	_check("R stows the bow", not p.bow_mode)


func _test_gear(_main: Node, p: Player, ui: GameUI) -> void:
	print("gear and set bonuses")
	_check("more than 100 armour sets exist", GearDB.sets.size() > 100)
	var bows := 0
	for id: String in GearDB.items:
		if GearDB.items[id].slot == "bow":
			bows += 1
	_check("about fifty bows exist", bows >= 48 and bows <= 56)
	var base_hp := p.health.max_hp
	for slot: String in GearDB.ARMOR_SLOTS:
		Gear.add("a0_0_" + slot, false)
		Gear.equip(Game.data.gear.size() - 1)
	_check("four pieces of one set grant its bonus", Gear.active_set() == "s0_0" and p.health.max_hp > base_hp + 10)
	var with_set := p.health.max_hp
	Gear.add("a1_1_helm", false)
	Gear.equip(Game.data.gear.size() - 1)
	_check("a piece from another set breaks the bonus", Gear.active_set() == "" and p.health.max_hp < with_set)
	Gear.add("seraph_crown", false)
	Gear.equip(Game.data.gear.size() - 1)
	_check("boss armour counts toward the set you wear", Gear.active_set() == "s0_0")
	_check("armour changes the knight's silhouette", p.sprite.sheet == "knight_0_sword")
	var steel: Color = (p.sprite.material as ShaderMaterial).get_shader_parameter("base")
	Gear.add("a4_6_chest", false)
	Gear.equip(Game.data.gear.size() - 1)
	_check("another archetype is another silhouette, another material other colours",
		p.sprite.sheet == "knight_6_sword" and (p.sprite.material as ShaderMaterial).get_shader_parameter("base") != steel)
	Gear.add("w2_axe", false)
	Gear.equip(Game.data.gear.size() - 1)
	_check("an axe is carried and swung as an axe", p.sprite.sheet == "knight_6_axe" and p.sprite.has_anim("attack2"))
	Gear.add("w2_spear", false)
	Gear.equip(Game.data.gear.size() - 1)
	_check("and a spear as a spear", p.sprite.sheet == "knight_6_spear")
	await _shot("31_knight_look")
	await _tap(&"gear")
	_check("G opens the gear screen", ui.mode == "gear")
	await _shot("31_gear")
	await _tap(&"gear")
	_check("G closes it", ui.mode == "")
	Gear.add("frostfang", false)
	Gear.equip(Game.data.gear.size() - 1)
	_check("Frostfang always chills", float(p.sword.effects.get("freeze", 0.0)) >= 1.0)


func _test_world(main: Node, p: Player, ui: GameUI) -> void:
	print("the wider world")
	var built := 0
	var shots := ["hrimhold", "aurelle", "verdant_ruins", "sunscar", "deepforge", "crystal_veins", "skyhaven", "astral_court", "brimhold", "last_lantern"]
	for id: String in World.SPECS:
		if World.SPECS[id].has("arena"):
			continue
		await _goto(main, id, 12)
		if main.area.id == id and main.area.w > 60:
			built += 1
		if id in shots:
			await _goto(main, id, int(main.area.w * 0.45))
			await _shot("4_%s" % id)
	_check("every generated area loads (%d)" % built, built == World.SPECS.size() - World.BOSSES.size())
	# a sealed stair between layers
	Game.data.flags.erase("stair_open")
	await _goto(main, "golden_vale", 150)
	await _tap(&"interact", 0.06, 0.6)
	_check("a sealed stair stays shut", main.area.id == "golden_vale")
	await _tap(&"ui_accept", 0.06, 0.2)
	await _tap(&"ui_accept", 0.06, 0.4)
	Game.set_flag("stair_open")
	await _tap(&"interact", 0.06, 0.3)
	while main.busy:
		await get_tree().process_frame
	_check("an opened stair climbs to the Skylands", main.area.id == "cloud_stair")
	await _goto(main, "deepforge", 40)
	await _tap(&"map")
	await _shot("33_map_layers")
	await _tap(&"map")


func _test_bosses(main: Node, p: Player) -> void:
	print("bosses")
	var arenas := {}
	for id: String in World.SPECS:
		if World.SPECS[id].has("arena"):
			arenas[World.SPECS[id].arena] = id
	_check("the twelve and the thirteenth all have arenas", arenas.size() == 13 and World.BOSSES.size() == 13)
	var fought := 0
	var animated := 0
	var own_sets := 0
	var ran := 0
	var shared_moves := 0
	var seen_moves := {}
	for kind: String in World.BOSSES:
		await _goto(main, arenas[kind], 40)
		var boss: Boss = null
		for n in main.area.entities().get_children():
			if n is Boss:
				boss = n
		if boss == null:
			continue
		var x0 := boss.position.x
		await _wait(4.5)  # let it wake and run a pattern or two
		await _shot("5_%s" % kind)
		for i in 40:  # every boss should reposition within a few more seconds
			if absf(boss.position.x - x0) > 6.0:
				break
			await _wait(0.2)
		if (absf(boss.position.x - x0) > 6.0 or float(boss._anim.speed) <= 0.0) and boss._layers.size() >= 3:
			animated += 1
		await _wait(1.3)
		await _shot("5_%s_b" % kind)
		# every move in its own set, one after another
		var mine: Array = boss.moves.list() + boss.moves.rage()
		for m: String in mine:
			if m in seen_moves:
				shared_moves += 1
			seen_moves[m] = true
			boss._queue.clear()
			var length: float = boss.moves.call(m)
			if length > 0.3:
				ran += 1
			await _wait(1.1)
			if m == mine[mine.size() - 1] or m == mine[1]:
				await _shot("5_%s_%s" % [kind, m])
		if boss.moves.list().size() >= 4 and boss.moves.rage().size() >= 1:
			own_sets += 1
		var ok := boss.active and boss.health.hp > 0
		boss.health.damage(boss.health.max_hp)
		await _wait(0.4)
		if Dialogue.active:
			Dialogue._finish()
			await _wait(0.1)
		var def: Dictionary = World.BOSSES[kind]
		if ok and Game.flag("boss_" + kind) and (not def.has("relic") or Gear.relic(def.relic)):
			fought += 1
	_check("every boss wakes, fights and pays out (%d)" % fought, fought == 13)
	_check("every boss is a layered rig that moves about its arena (%d)" % animated, animated == 13)
	_check("every boss has its own set of at least five moves (%d)" % own_sets, own_sets == 13)
	_check("no move is shared between bosses (%d moves)" % seen_moves.size(), shared_moves == 0 and seen_moves.size() >= 60)
	_check("every move runs (%d)" % ran, ran == seen_moves.size())
	_check("a dead boss takes its attacks with it", get_tree().get_nodes_in_group(&"hazards").filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).is_empty())
	_check("boss gear is owned afterwards", Game.data.gear.any(func(g: Dictionary) -> bool: return g.id == "titanbreaker") and Gear.relic("relic_wing"))
	# the Sixth Wing
	await _goto(main, "meadow", 20)
	var y0 := p.global_position.y
	_send(&"jump", true)
	await _wait(1.2)
	_check("the Sixth Wing flies", p.global_position.y < y0 - 110.0)
	_send(&"jump", false)
	await _wait(1.5)
	await _tap(&"ability1")
	_check("the Last Bell rings and goes on cooldown", p.bell_ready > 30.0)
	await _tap(&"ability2")
	_check("the Heart of the Sun answers once a day", int(Game.data.sun_day) == int(Game.data.day))


func _test_moving_attacks(main: Node, p: Player) -> void:
	print("moving while attacking")
	await _goto(main, "village", 60)
	for action: StringName in [&"attack", &"cast"]:
		var x0 := p.global_position.x
		_send(&"move_right", true)
		await _wait(0.1)
		x0 = p.global_position.x
		await _tap(action, 0.05, 0.08)
		var state := p.fsm.current_name
		await _wait(0.2)
		var still_acting := p.fsm.current_name == state and state in [&"Attack", &"Cast"]
		_send(&"move_right", false)
		print("    state %s then %s, moved %.0f px" % [state, p.fsm.current_name, p.global_position.x - x0])
		_check("keeps walking through a %s" % action, still_acting and p.global_position.x - x0 > 14.0)
		await _wait(0.6)
	_send(&"move_right", true)
	await _tap(&"attack", 0.05, 0.05)
	await _tap(&"jump", 0.1, 0.1)
	_check("can jump in the middle of a swing", not p.is_on_floor())
	_send(&"move_right", false)
	await _wait(0.8)


func _test_waystones(main: Node, p: Player, ui: GameUI) -> void:
	print("waystones")
	Game.data.ways.clear()
	await _tap(&"map")
	_check("no waystone is on the map before it is attuned", ui.world_map._ways.is_empty())
	await _tap(&"map")
	await _goto(main, "village", int(DB.ways()["way_village"].x))
	var beside: String = p.focused.prompt if p.focused != null else "nothing"
	await _tap(&"interact", 0.06, 0.4)
	_check("attuning unlocks the waystone (mode '%s', beside: %s)" % [ui.mode, beside], Game.way_unlocked("way_village") and ui.mode == "")
	await _shot("60_waystone")
	await _goto(main, "meadow", int(DB.ways()["way_meadow"].x))
	await _tap(&"interact", 0.06, 0.4)
	_check("a second one is attuned", Game.way_unlocked("way_meadow"))
	await _tap(&"map")
	_check("both are on the map now, and nothing else", ui.world_map._ways.size() == 2)
	await _tap(&"next_way")
	await _tap(&"next_way")
	await _shot("61_map_waystones")
	var want: String = ui.world_map.selected_way().get("id", "")
	await _tap(&"ui_accept", 0.06, 0.2)
	while main.busy:
		await get_tree().process_frame
	var spot: Dictionary = DB.ways()[want]
	_check("E on the map travels to the picked waystone", main.area.id == spot.area and absf(p.global_position.x - (spot.x * 16 + 8)) < 40.0 and ui.mode == "")
	await _wait(0.4)
	await _tap(&"interact", 0.06, 0.4)
	_check("using an attuned waystone opens the map with another one picked", ui.mode == "map" and ui.world_map.selected_way().get("id", want) != want)
	await _tap(&"map")
	_check("every town has a waystone", World.HUBS.keys().all(func(h: String) -> bool: return DB.ways().has("way_" + h)))


func _npcs(main: Node) -> Array:
	var out := []
	for n in main.area.entities().get_children():
		if n is Npc and n.present:
			out.append(n)
	return out


func _test_folk(main: Node, p: Player, ui: GameUI) -> void:
	print("townsfolk")
	var thin := []
	for town: String in Folk.TOWNS:
		await _goto(main, town, 20, 12.5)
		if _npcs(main).size() < 9:
			thin.append("%s:%d" % [town, _npcs(main).size()])
		if town in ["village", "aurelle", "tal_oasis", "last_lantern"]:
			await _goto(main, town, int(main.area.w * 0.45), 12.5)
			await _shot("7_%s_noon" % town)
	_check("every town is busy at noon %s" % str(thin), thin.is_empty())
	await _goto(main, "aurelle", 20, 12.5)
	var noon := _npcs(main).size()
	var walker: Npc = null
	for n: Npc in _npcs(main):
		if n.stroll > 0.0 and n.def.has("lines"):
			walker = n
	var x0 := walker.global_position.x
	var moved := false
	for i in 60:
		await _wait(0.25)
		if absf(walker.global_position.x - x0) > 10.0:
			moved = true
			break
	_check("townsfolk stroll about", moved)
	p.global_position = walker.global_position + Vector2(-14, 0)
	p.face(1.0)
	await _wait(0.4)
	await _tap(&"interact", 0.06, 0.8)
	_check("they have something to say", ui.mode == "dialogue")
	await _shot("70_folk_talk")
	await _dismiss(ui)
	await _goto(main, "village", 20, 12.5)  # leave and come back at night: the schedule is read on arrival
	await _goto(main, "aurelle", 80, 2.0)
	_check("most of them go home at night (%d by day, %d at night)" % [noon, _npcs(main).size()], _npcs(main).size() < noon - 3)
	await _goto(main, "village", 20, 12.5)
	await _goto(main, "aurelle", 78, 20.0)
	await _shot("71_aurelle_evening")
	var scouts := 0
	for id: String in DB.NPCS:
		if id.begins_with("scout_"):
			scouts += 1
	_check("a scout waits outside every boss gate", scouts == 12)
	await _goto(main, "rime_fields", 6, 12.0)
	_check("the scout is at his fire", _npcs(main).size() == 1)


## Talks a conversation through to its end, declining anything offered.
func _dismiss(ui: GameUI) -> void:
	for i in 14:
		if ui.mode != "dialogue":
			return
		await _tap(&"ui_down", 0.05, 0.1)
		await _tap(&"ui_accept", 0.06, 0.25)


## Talks a conversation through to its end, taking the first choice whenever one is offered.
func _agree(ui: GameUI) -> void:
	for i in 14:
		if ui.mode != "dialogue":
			return
		await _tap(&"ui_accept", 0.06, 0.25)


## Goes to an NPC and starts talking to them directly, whoever else is standing nearby.
func _stand_by(main: Node, p: Player, npc_id: String) -> void:
	var def: Dictionary = DB.NPCS[npc_id]
	await _goto(main, def.schedule[0].area, int(def.schedule[0].x) - 1)
	for n in main.area.entities().get_children():
		if n is Npc and n.npc_id == npc_id:
			p.global_position = n.global_position + Vector2(-14, 0)
			p.face(1.0)
			await _wait(0.3)
			n._talk(p)
	await _wait(0.8)


func _test_quests(main: Node, p: Player, ui: GameUI) -> void:
	print("questlines")
	var per_line := {}
	var sides := 0
	var long_enough := true
	for id: String in DB.QUESTS:
		var q: Dictionary = DB.QUESTS[id]
		if q.get("side", false):
			sides += 1
		elif q.get("line", "") in Questlines.LINES:
			per_line[q.line] = int(per_line.get(q.line, 0)) + 1
		if q.has("offer") and (q.stages.size() < 2 or (q.offer as Array).is_empty()):
			long_enough = false
	_check("twelve questlines of about nineteen quests each %s" % str(per_line.values().slice(0, 3)), per_line.size() == 12 and per_line.values().all(func(n: int) -> bool: return n >= 15 and n <= 22))
	_check("more than two hundred side quests (%d)" % sides, sides > 200)
	_check("every quest has a story and several stages", long_enough)
	_check("a prologue and an epilogue exist", DB.LINE_QUESTS["prologue"].size() == 8 and DB.LINE_QUESTS["epilogue"].size() == 8)
	_check("each line ends at its own boss", Questlines.LINES.keys().all(func(l: String) -> bool:
		return DB.QUESTS[DB.LINE_QUESTS[l][-1]].stages.any(func(st: Dictionary) -> bool: return st.get("target", "") == Questlines.LINES[l].boss)))
	# every place and person a quest points at must exist
	var broken := []
	for id: String in DB.QUESTS:
		for st: Dictionary in DB.QUESTS[id].stages:
			if st.has("area") and (not DB.has_area(st.area) or int(st.x) < 1):
				broken.append(id)
			if st.type == "talk" and st.has("at") and not DB.NPCS.has(st.at):
				broken.append(id)
			if st.type == "kill" and not (DB.ENEMIES.has(st.target) or World.BOSSES.has(st.target)):
				broken.append(id)
			if st.type == "read" and not Story.READS.has(st.id):
				broken.append("%s read %s" % [id, st.id])
			if st.type == "have" and DB.item(st.item).is_empty():
				broken.append(id)
		if DB.QUESTS[id].get("giver", "") != "" and DB.QUESTS[id].has("offer") and not DB.NPCS.has(DB.QUESTS[id].giver):
			broken.append(id)
	_check("no quest points at something that does not exist %s" % str(broken.slice(0, 4)), broken.is_empty())

	# the prologue starts by itself; lines stay shut until it is done
	Game.data.quests.clear()
	Game.data.flags.erase("prologue_done")
	Quests.start("prologue_01")
	await _goto(main, "meadow", 24)
	await _wait(1.0)
	_check("a visit stage completes by standing there", Quests.stage("prologue_01") >= 1)
	_check("the questlines are locked before the prologue", not Quests.available("last_titan_01"))
	for id: String in DB.LINE_QUESTS["prologue"]:
		Quests.complete(id)
	for id: String in ["slime_trouble", "steady_mount", "missing_broth", "wardens_road"]:
		Quests.complete(id)
	_check("finishing the prologue opens them", Game.flag("prologue_done") and Quests.available("last_titan_01"))

	# a line quest end to end: offer, visit, kill, two reports
	await _stand_by(main, p, "odric")
	_check("the line's leader offers its first quest", ui.mode == "dialogue")
	await _shot("80_quest_offer")
	await _agree(ui)
	_check("accepting starts it", Quests.state("last_titan_01") == "active")
	var first: Dictionary = Quests.current("last_titan_01")
	await _goto(main, first.area, int(first.x))
	await _shot("81_quest_marker")
	await _wait(1.0)
	_check("standing at the pennant advances it", Quests.stage("last_titan_01") == 1)
	var st: Dictionary = Quests.current("last_titan_01")
	for i in int(st.n):
		Events.enemy_killed.emit(st.target)
	_check("kills are counted", Quests.stage("last_titan_01") == 2)
	await _stand_by(main, p, Quests.current("last_titan_01").at)
	await _agree(ui)
	await _stand_by(main, p, "odric")
	await _agree(ui)
	_check("reporting back completes it", Quests.state("last_titan_01") == "done")
	_check("the next quest in the line follows, and not all of them come from the leader", Quests.available("last_titan_02")
		and DB.LINE_QUESTS["last_titan"].any(func(q: String) -> bool: return DB.QUESTS[q].giver != "odric"))

	# a hunt: the named beast appears where the quest says, and killing it counts
	Quests.start("last_titan_02")
	Quests.advance("last_titan_02")
	var hunt: Dictionary = Quests.current("last_titan_02")
	await _goto(main, hunt.area, int(hunt.x) - 6)
	await _wait(0.6)
	var beast: Enemy = null
	for n in main.area.entities().get_children():
		if n is Enemy and n.tag == hunt.tag:
			beast = n
	_check("a hunt spawns its named beast", beast != null and beast.elite_name == hunt.name)
	await _shot("82_elite")
	if beast != null:
		beast.health.damage(beast.health.max_hp)
	await _wait(0.5)
	_check("killing it advances the hunt", Quests.stage("last_titan_02") == 2)

	# gear rewards, layer keys and seals come from the lines
	var owned: int = Game.data.gear.size()
	Quests.complete("last_titan_02")
	_check("chapter-ending quests pay in armour", Game.data.gear.size() == owned + 1)
	var green: Array = DB.LINE_QUESTS["rootmother"]
	var opened_at := -1
	for k in green.size() - 1:
		Quests.complete(green[k])
		if opened_at < 0 and Game.flag("stair_open"):
			opened_at = k
	_check("the Endless Stair opens partway through the Green Hunger (quest %d of %d)" % [opened_at + 1, green.size()], opened_at > 2 and opened_at < green.size() - 3)
	var titan: Array = DB.LINE_QUESTS["last_titan"]
	for k in range(2, titan.size() - 1):
		Quests.complete(titan[k])
	_check("the seal breaks at the end of chapter twelve", Game.flag("seal_last_titan") and Quests.available(titan[-1]))

	# a side story from a townsperson
	await _goto(main, "village", 20, 12.5)
	await _stand_by(main, p, "folk_aurelle_2")
	await _agree(ui)
	_check("townsfolk give side quests", Quests.state("side_aurelle_2_1") == "active")
	Quests.complete("side_aurelle_2_1")
	_check("and they chain", Quests.available("side_aurelle_2_2"))

	await _tap(&"journal")
	_check("J opens the journal", ui.mode == "journal")
	await _shot("83_journal")
	for i in 4:
		await _tap(&"ui_down", 0.05, 0.1)
	await _shot("84_journal_line")
	await _tap(&"journal")
	_check("J closes it", ui.mode == "")
	_check("the epilogue waits for all twelve", not Quests.available("epilogue_01"))


func _test_enemies(main: Node, p: Player) -> void:
	print("enemies")
	var sheets := {}
	var complete := true
	var shots := {}
	for id: String in DB.ENEMIES:
		var st: Dictionary = DB.ENEMIES[id]
		var meta: Dictionary = SheetMeta.SHEETS.get(st.sheet, {})
		sheets[meta.get("path", id)] = true
		for a: String in ["idle", "run", "attack", "hurt", "death"]:
			if not (meta.get("anims", {}) as Dictionary).has(a):
				complete = false
		if st.get("tint", "") != "":
			complete = false
		if st.has("shot") and World.ENEMY_ROWS.any(func(r: Array) -> bool: return r[0] == id):
			shots[st.shot.anim] = int(shots.get(st.shot.anim, 0)) + 1
	_check("every enemy has a sheet of its own (%d)" % sheets.size(), sheets.size() == DB.ENEMIES.size() and DB.ENEMIES.size() >= 40)
	_check("each has a full set of animations and none is a recolour", complete)
	_check("no two of the wider world's shooters fire the same thing", shots.values().all(func(n: int) -> bool: return n == 1))
	await _goto(main, "meadow", 30)
	var ids: Array = DB.ENEMIES.keys()
	var fought := 0
	for batch in range(0, ids.size(), 8):
		var spawned: Array[Enemy] = []
		for i in mini(8, ids.size() - batch):
			var e: Enemy = GameArea.ENEMY_SCENE.instantiate()
			e.kind = ids[batch + i]
			e.area = main.area
			e.position = p.global_position + Vector2(-210.0 + i * 60.0, -100.0 if DB.ENEMIES[e.kind].get("flying", false) else -30.0)
			main.area.entities().add_child(e)
			spawned.append(e)
		await _wait(0.5)
		for e in spawned:
			e.stun(0.8)
		await _shot("9_enemies_%d" % (batch / 8))
		await _wait(3.2)
		await _shot("9_enemies_%d_b" % (batch / 8))
		for e in spawned:
			if is_instance_valid(e) and not e.health.is_dead():
				fought += 1
				e.health.damage(e.health.max_hp)
		await _wait(1.2)
	_check("every enemy spawns, fights and dies (%d)" % fought, fought == ids.size())


func _test_assets(main: Node) -> void:
	print("towns and people")
	var looks := {}
	var missing := 0
	var tinted := 0
	for id: String in DB.NPCS:
		var sheet_name: String = DB.NPCS[id].sheet
		looks[sheet_name] = int(looks.get(sheet_name, 0)) + 1
		if not SheetMeta.SHEETS.has(sheet_name):
			missing += 1
		if DB.NPCS[id].get("tint", "") != "":
			tinted += 1
	_check("every person has a sprite, and none is a tinted copy", missing == 0 and tinted == 0)
	_check("people share about fifty looks (%d for %d people)" % [looks.size(), DB.NPCS.size()], looks.size() >= 40 and looks.size() <= 52)
	_check("smiths and merchants are recognisable everywhere", World.HUBS.keys().all(func(hub: String) -> bool:
		return (World.HUBS[hub] as Array).all(func(row: Array) -> bool:
			return row[5] not in ["smith", "merchant"] or row[2] == "folk_" + str(row[5]))))
	var people_sheets := 0
	for sheet_name: String in SheetMeta.SHEETS:
		if (SheetMeta.SHEETS[sheet_name].path as String).contains("/people/"):
			people_sheets += 1
	_check("about fifty people sheets exist (%d + Brindlewick's 9)" % people_sheets, people_sheets + 9 <= 52)
	var styled := 0
	for town: String in World.HUBS:
		var all_there := true
		for prop: String in ["house0", "house1", "house2", "stall0", "stall1", "forge", "lantern"]:
			if Art.prop(prop, World.SPECS[town].region, town) == Art.prop(prop):
				all_there = false
		if Art.prop("keep", "", town) == null:
			all_there = false
		if all_there:
			styled += 1
	_check("every town builds in its own style (%d)" % styled, styled == World.HUBS.size())
	var doors := {}
	for region: String in DB.REGIONS:
		doors[Art.prop("archway", region)] = true
	_check("every region has its own kind of doorway (%d)" % doors.size(), doors.size() == DB.REGIONS.size())
	var ruins := {}
	for boss: String in World.BOSSES:
		ruins[Art.prop("arena_" + boss)] = true
	_check("every arena has its own ruin", ruins.size() == World.BOSSES.size() and not ruins.has(null))
	for town: String in ["hrimhold", "tal_oasis", "deepforge", "skyhaven", "astral_court", "brimhold", "last_lantern", "aurelle"]:
		await _goto(main, town, int(World.SPECS[town].w) / 2 - 6)
		await _wait(0.4)
		await _shot("95_town_%s" % town)


func _spawn(main: Node, p: Player, kind: String, dx: float) -> Enemy:
	var e: Enemy = GameArea.ENEMY_SCENE.instantiate()
	e.kind = kind
	e.area = main.area
	e.position = p.global_position + Vector2(dx, -2.0)
	main.area.entities().add_child(e)
	return e


## One honest swing at whatever is in front of the knight, started the way a click starts it.
func _swing_at(p: Player, target: Node2D) -> void:
	p.face(target.global_position.x - p.global_position.x)
	if p.fsm.is_in(&"Ground") and p.spend(Player.ATTACK_COST):
		p.fsm.to(&"Attack")


func _test_skill(main: Node, p: Player) -> void:
	print("fighting takes skill")
	await _goto(main, "aurelle", 30)
	for slot: String in ["weapon", "helm", "chest", "gloves", "boots"]:
		Gear.unequip(slot)
	await _wait(0.2)

	# 0. the knight himself: quick, and nothing pressed is lost
	p.stamina = p.max_stamina
	p.combo_keep = 0.0
	p.attack_buffer = Player.BUFFER
	await _wait(0.05)
	var swing_from := Time.get_ticks_msec()
	var chained := [0]
	var seen := {"combos": []}
	var watch := func(_from: StringName, to: StringName) -> void:
		if to == &"Attack":
			seen.combos.append((p.fsm.current as Node).get("combo"))
	p.fsm.changed.connect(watch)
	_check("a click starts a swing at once", p.fsm.is_in(&"Attack"))
	var frames := 0
	while p.fsm.is_in(&"Attack") and frames < 120:
		await get_tree().physics_frame
		frames += 1
	_check("a swing is over in about a third of a second (%d frames)" % frames, frames <= 26)
	await _wait(0.6)
	# three presses in a row, each made during the swing before
	p.stamina = p.max_stamina
	seen.combos.clear()
	p.attack_buffer = Player.BUFFER
	for i in 3:
		await _wait(0.12)
		p.attack_buffer = Player.BUFFER
	var finisher: int = 0
	for i in 60:
		if p.fsm.is_in(&"Attack") and int((p.fsm.current as Node).get("combo")) == 2:
			finisher = maxi(finisher, p.sword.damage)
		await get_tree().physics_frame
	_check("presses made mid-swing chain into a three-swing combo %s" % str(seen.combos), seen.combos.slice(0, 3) == [0, 1, 2])
	_check("the third swing is the heavy one (%d against %d)" % [finisher, p._atk], finisher > p._atk)
	await _wait(0.5)
	# a tap of Shift cancels a swing into a roll, and an attack pressed in the roll comes out of it
	p.stamina = p.max_stamina
	p.attack_buffer = Player.BUFFER
	await _wait(0.26)
	var mid_swing := p.fsm.is_in(&"Attack")
	p.dodge_buffer = Player.BUFFER
	await _wait(0.05)
	_check("a roll cancels a swing's recovery", mid_swing and p.fsm.is_in(&"Dodge"))
	p.attack_buffer = Player.BUFFER
	var out_of_roll := false
	for i in 40:
		await get_tree().physics_frame
		if p.fsm.is_in(&"Attack"):
			out_of_roll = true
			break
		p.attack_buffer = maxf(p.attack_buffer, 0.05)
	_check("an attack pressed during the roll comes out as it ends", out_of_roll)
	p.fsm.changed.disconnect(watch)
	chained.clear()
	_check("the test took real time, not a stall", Time.get_ticks_msec() - swing_from < 20000)
	await _wait(0.8)
	p.stamina = p.max_stamina

	# 1. standing still and swinging without pause at a bandit
	var foe := _spawn(main, p, "bandit", 34.0)
	foe.health.setup(4000)
	var count := {"staggers": 0, "swings": 0}
	foe.fsm.changed.connect(func(_from: StringName, to: StringName) -> void:
		if to == &"Hurt":
			count.staggers += 1
		elif to == &"Melee":
			count.swings += 1)
	await _wait(0.4)
	_mortal = true
	p.hurtbox.invincible = 0.0
	p.health.setup(100000)
	var hp0: int = p.health.hp
	var hits0: int = foe.health.hp
	var winded_blows := 0   # swings he had no wind for: weak, and staggering nothing
	for i in 60:
		_swing_at(p, foe)
		p.global_position.x = foe.global_position.x - 30.0 * signf(foe.global_position.x - p.global_position.x + 0.01)
		var caught := false
		for f in 6:
			await get_tree().physics_frame
			# out of wind: either the blow under way is a weak one, or the swing was refused outright
			caught = caught or (p.fsm.is_in(&"Attack") and p.winded and p.sword.poise == 0.0 and p.sword.damage < p._atk) or p.no_wind > 0.0
		if caught:
			winded_blows += 1
	var blows := (hits0 - foe.health.hp)
	_check("spamming attacks at a bandit gets the knight hit (%d health lost in six seconds)" % [(hp0 - p.health.hp)], p.health.hp < hp0)
	_check("and the bandit is not locked down: it swung %d times and was staggered %d" % [count.swings, count.staggers], count.swings >= 2 and count.staggers <= count.swings + 2)
	_check("swinging without pause leaves him winded: weak blows, or none at all (%d checks caught him at it)" % winded_blows, winded_blows > 0 and blows > 0)
	await _shot("96_spam")
	_mortal = false
	p.health.setup(p.health.max_hp)
	foe.queue_free()
	await _wait(1.2)

	# 2. an opening pays: a blow landed while it recovers does half again as much, and staggers
	p.stamina = p.max_stamina
	foe = _spawn(main, p, "bandit", 30.0)
	foe.health.setup(4000)
	foe.stun(1.2)   # hold it where it stands for the measurement
	await _wait(0.2)
	foe._steady = 0.0
	var before: int = foe.health.hp
	_swing_at(p, foe)
	await _wait(0.6)
	var plain := before - foe.health.hp
	await _wait(1.2)
	foe.open = 2.0
	foe._steady = 0.0
	p.stamina = p.max_stamina
	before = foe.health.hp
	_swing_at(p, foe)
	await _wait(0.6)
	var punished := before - foe.health.hp
	_check("a blow into an opening does half again as much (%d against %d)" % [punished, plain], plain > 0 and punished >= roundi(plain * 1.4))
	foe.queue_free()
	await _wait(0.3)

	# 3. a guard turns a blow from the front and answers it
	p.stamina = p.max_stamina
	foe = _spawn(main, p, "skeleton", 34.0)
	foe.health.setup(4000)
	foe.cooldown = 5.0
	await _wait(0.7)
	before = foe.health.hp
	var guarded := foe.guarding()
	_swing_at(p, foe)
	await _wait(0.35)
	var turned := before - foe.health.hp
	_check("a guard turns a frontal blow (%d through, %d unguarded) and answers" % [turned, plain],
		guarded and turned > 0 and turned <= maxi(1, plain / 3) and (foe.riposte or foe.fsm.is_in(&"Melee")))
	await _shot("96_guard")
	foe.queue_free()
	await _wait(0.6)

	# 4. rolling clean through a blow earns a counter
	p.stamina = 40.0
	p.fsm.to(&"Dodge")
	p._on_evaded(null)
	_check("a clean dodge gives wind back and readies a counter", p.counter > 0.0 and p.stamina > 60.0)
	await _wait(0.5)
	p.winded = false
	p.fsm.to(&"Attack")
	_check("the counter lands harder and breaks guards", p.sword.damage > p._atk and p.sword.poise > 2.0 and p.counter == 0.0)
	await _wait(0.7)

	# 5. a slime does more than bump into you
	foe = _spawn(main, p, "slime", 70.0)
	var pounced := [false]
	foe.fsm.changed.connect(func(_from: StringName, to: StringName) -> void:
		if to == &"Pounce":
			pounced[0] = true)
	for i in 30:
		if pounced[0]:
			break
		await _wait(0.1)
	await _wait(0.5)
	_check("a hopper gathers itself and pounces, and nothing stops it in the air", pounced[0] and (foe.armored or foe.open > 0.0 or foe.fsm.is_in(&"Chase")))
	await _shot("96_pounce")
	foe.queue_free()

	# 6. only two press the attack at once
	var pack: Array[Enemy] = []
	for i in 4:
		pack.append(_spawn(main, p, "bandit", 40.0 + i * 14.0))
	var most := 0
	for i in 40:
		most = maxi(most, pack.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and e.attacking).size())
		await _wait(0.1)
	_check("a pack takes turns: never more than two attack at once (%d)" % most, most >= 1 and most <= Enemy.TURNS)
	for e in pack:
		e.queue_free()
	await _wait(0.3)

	# 7. bosses choose, guard themselves while attacking, and turn on someone standing under them
	Game.data.flags.erase("boss_white_death")
	await _goto(main, "frostmaw", 40)
	var boss: Boss = null
	for n in main.area.entities().get_children():
		if n is Boss:
			boss = n
	for i in 40:
		if boss.active:
			break
		await _wait(0.2)
	boss._queue.clear()
	boss._lunging = false
	boss._move_end = boss._clock + 5.0
	var mid: float = boss.damage_scale()
	boss._move_end = 0.0
	var after: float = boss.damage_scale()
	_check("a boss shrugs off blows mid-move and is hurt properly in the pause after", mid < 1.0 and after > 1.0 and boss.spent())
	p.global_position.x = boss.global_position.x - 60.0
	var near_picks := 0
	var far_picks := 0
	for i in 40:
		boss._last = ""
		if boss.choose() in boss.moves.near():
			near_picks += 1
	boss._pressed = true
	var answer: String = boss.choose()
	boss._pressed = false
	p.global_position.x = boss.global_position.x - 420.0
	for i in 40:
		boss._last = ""
		if boss.choose() in boss.moves.far():
			far_picks += 1
	_check("it picks its moves by where you stand (%d of 40 close, %d of 40 far)" % [near_picks, far_picks], near_picks >= 24 and far_picks >= 24)
	_check("crowded, it answers with something for close quarters", answer in boss.moves.near())
	boss._worked = {"icicles": 2}
	var favoured := 0
	for i in 60:
		boss._last = ""
		if boss.choose() == "icicles":
			favoured += 1
	_check("it comes back to what has worked on you (%d of 60)" % favoured, favoured >= 22)
	var hp_boss: int = boss.health.hp
	boss._clock += 20.0
	boss._move_end = 0.0
	boss._queue.clear()
	boss._break = boss.health.max_hp * 0.2
	boss.hurtbox.last = null
	boss._on_hit(10, p.global_position, 0.0)
	_check("enough hurt in one pause staggers it", boss.staggered() and boss.health.hp < hp_boss)
	await _shot("96_boss_spent")


func _test_story(main: Node, p: Player, ui: GameUI) -> void:
	print("the Long Year")
	# ---- the data hangs together
	var year: Array = DB.LINE_QUESTS.get("year", [])
	_check("the storyline is one questline in four acts (%d quests)" % year.size(), year.size() == Story.QUESTS.size() and year.size() >= 17)
	var cures: Array = DB.LINE_QUESTS.get("cures", [])
	_check("and beside it the year of trying (%d quests)" % cures.size(), cures.size() == Story.CURES.size() and cures.size() >= 6)
	var broken := []
	for id: String in year + cures:
		var q: Dictionary = DB.QUESTS[id]
		if q.giver != "" and not DB.NPCS.has(q.giver):
			broken.append(id + " giver")
		for st: Dictionary in q.stages:
			if st.has("area") and (not DB.has_area(st.area) or int(st.x) < 1 or int(st.x) >= Questlines._width(DB, st.area)):
				broken.append("%s visit %s" % [id, st.area])
			if st.type == "talk" and not DB.NPCS.has(st.at):
				broken.append("%s talk %s" % [id, st.at])
			if st.type == "have" and DB.item(st.item).is_empty():
				broken.append(id + " item")
			if st.type == "kill" and not (DB.ENEMIES.has(st.target) or World.BOSSES.has(st.target)):
				broken.append(id + " kill")
		if q.reward.has("cut") and not Cutscenes.SCENES.has(q.reward.cut):
			broken.append(id + " cutscene")
	_check("every story quest points at people and places that exist %s" % str(broken.slice(0, 4)), broken.is_empty())
	var missing := []
	for id: String in Cutscenes.SCENES:
		for shot: Array in Cutscenes.SCENES[id]:
			if Art.tex("scenes/%s.png" % shot[0]) == null or (shot[1] as Array).is_empty():
				missing.append(shot[0])
		if not Cutscenes.TITLES.has(id):
			missing.append(id + " title")
	for f: String in Cutscenes.ON_FLAG:
		if not Cutscenes.SCENES.has(Cutscenes.ON_FLAG[f]):
			missing.append(f)
	for a: String in Story.AREA_CUTS:
		if not Cutscenes.SCENES.has(Story.AREA_CUTS[a][0]) or not DB.has_area(a):
			missing.append(a)
	_check("every cutscene has its pictures and its words (%d cutscenes) %s" % [Cutscenes.SCENES.size(), str(missing.slice(0, 4))], missing.is_empty() and Cutscenes.SCENES.size() >= 25)
	var unread := []
	var placed := {}
	for area_id: String in World.SPECS:
		for t: Dictionary in World.SPECS[area_id].get("things", []):
			if t.t == "read":
				placed[t.id] = true
				if not Story.READS.has(t.id) or (t.has("prop") and Art.prop(t.prop) == null):
					unread.append(t.id)
	_check("everything that can be read has words (%d things) %s" % [Story.READS.size(), str(unread.slice(0, 4))], unread.is_empty() and Story.READS.size() >= 20
		and Story.READS.values().all(func(rows: Array) -> bool: return (rows[-1] as Array)[0] == "" and not ((rows[-1] as Array)[1] as Array).is_empty()))
	var hubs_ok := true
	for hub: String in ["hrimhold", "tal_oasis", "deepforge", "skyhaven", "astral_court", "brimhold", "last_lantern", "aurelle"]:
		hubs_ok = hubs_ok and (World.SPECS[hub].get("things", []) as Array).any(func(t: Dictionary) -> bool: return t.t == "read")
	_check("every great town has one thing that remembers its Keeper", hubs_ok)
	var too_long := 0
	for id: String in Story.READS:
		for row: Array in Story.READS[id]:
			for page: String in row[1]:
				for part: String in Dialogue.fit(page):
					if part.length() > Dialogue.PAGE:
						too_long += 1
	var long_page := "One. " + "Word after word after word, and then another. ".repeat(12)
	var parts := Dialogue.fit(long_page)
	_check("a long page is told over several, none longer than the box (%d parts)" % parts.size(), too_long == 0 and parts.size() >= 3
		and parts.all(func(x: String) -> bool: return x.length() <= Dialogue.PAGE and x.ends_with(".")) and Dialogue.fit("Short.") == ["Short."])
	var left_ok := true
	for k: String in Story.TWELVE:
		left_ok = left_ok and Story.READS.has("left_" + k)
		for area_id: String in World.SPECS:
			if World.SPECS[area_id].get("arena", "") == k:
				left_ok = left_ok and (DB.area(area_id).things as Array).any(func(t: Dictionary) -> bool: return t.t == "read" and t.id == "left_" + k)
	_check("every Keeper leaves something where it fell", left_ok)
	_check("the fire it all starts at can be looked at", (DB.area("meadow").things as Array).any(func(t: Dictionary) -> bool: return t.t == "read" and t.id == "first_fire") and Story.READS.has("first_fire"))
	var widest := 0.0
	var widest_name := ""
	for kind: String in World.BOSSES:
		var w := UiTheme.dwidth("title", World.BOSSES[kind].name)
		if w > widest:
			widest = w
			widest_name = World.BOSSES[kind].name
	_check("no great beast's name is wider than its bar (the widest is %s, %d px)" % [widest_name, widest], widest <= 226.0)
	_check("each Keeper has a last thing to say, and a thing it says when hurt", Story.TWELVE.all(func(k: String) -> bool: return (Story.KEEPERS[k] as Array).size() == 5)
		and Story.rage_words("white_death").contains("hart") and Story.rage_words("hollow_king") == "")
	_check("there is a memory for every one of the twelve", Story.TWELVE.all(func(b: String) -> bool:
		return Cutscenes.ON_FLAG.has("boss_" + b) and Story.KEEPERS.has(b) and World.BOSSES.has(b)))

	# ---- a clean slate for the walk through it
	for b: String in World.BOSSES:
		Game.data.flags.erase("boss_" + b)
	for f: String in ["fires_open", "held_once", "hall_open", "year_turned", "maren_east", "nursery_open", "postern_open", "undercroft_open", "names_read", "stone_one", "king_lives", "epilogue_done"]:
		Game.data.flags.erase(f)
	for id: String in Game.data.flags.keys():
		if (id as String).begins_with("cut_"):
			Game.data.flags.erase(id)
	for id: String in year + cures + ["vigil_01"]:
		Game.data.quests.erase(id)
	Game.data.flags.erase("vigil_done")
	for id: String in Story.READS:
		Game.data.flags.erase("read_" + id)
	Game.data.flags.erase("daybook_read")
	Game.set_flag("prologue_done")

	# ---- a cutscene plays, line by line, and hands the game back
	_cutscenes = true
	Game.cutscenes = true
	await _goto(main, "calendar_ring", 40)
	await _wait(1.6)
	_check("walking into the Twelve Stones starts its cutscene", ui.mode == "cutscene" and ui.cutscene.id == "the_ring")
	await _shot("97_cutscene_ring")
	var presses := 0
	while ui.mode == "cutscene" and presses < 40:
		ui.cutscene.advance()
		presses += 1
		await _wait(0.08)
	_check("it is read through a line at a time and then lets go (%d presses)" % presses, ui.mode == "" and presses >= 4 and Game.flag("cut_the_ring"))
	ui.play_cutscene("memory_december", true)
	await _wait(0.4)
	await _shot("97_cutscene_memory")
	_check("a memory can be watched", ui.mode == "cutscene")
	ui.cutscene._end()
	await _wait(0.2)
	_cutscenes = false
	Game.cutscenes = false
	await _tap(&"pause")
	_check("the pause menu opens", ui.mode == "pause")
	ui._open("memories")
	await _wait(0.2)
	await _shot("97_memories")
	_check("what has been seen can be watched again", ui.mode == "memories" and ui.list.list.item_count >= 4)
	var known := Story.recap()
	_check("and the story so far can be read back (%d things known)" % known.size(), known.size() >= 2 and (known[0] as String).contains("fire"))
	ui._set_mode("")
	await _wait(0.2)

	# ---- the Twelve Stones answers to the twelve
	var stones: Array = main.area.entities().get_children().filter(func(n: Node) -> bool: return n is CalendarStone)
	_check("twelve standing stones, all dark", stones.size() == 12 and stones.all(func(st: CalendarStone) -> bool: return not st.lit()))
	_check("the first act is offered, the second is not", Quests.available("year_01") and not Quests.available("year_05"))
	_check("the journal can say what a later act is waiting for", (Story.waiting("year_05")[0] as String).contains("4 of the twelve")
		and (Story.waiting("cures_01")[0] as String).contains("Names Under the Stones") and Story.waiting("year_01").is_empty())
	Quests.complete("year_01")
	Quests.complete("year_02")
	Quests.start("year_03")
	_check("a stage that waits on a Keeper waits", Quests.stage("year_03") == 0)
	Game.set_flag("boss_white_death")
	await _wait(0.8)
	_check("releasing one moves it on, and lights a stone", Quests.stage("year_03") == 1 and stones.filter(func(st: CalendarStone) -> bool: return st.lit()).size() == 1)
	_check("its cutscene is the month it held", Game.flag("cut_memory_november"))
	await _goto(main, "hrimhold", 28)
	await _wait(0.5)
	await _shot("97_wall_of_names")
	Story.read("wall_of_names")
	await _wait(0.2)
	_check("Hrimhold's wall has a new line on it", Dialogue.active and Game.flag("read_wall_of_names"))
	Dialogue._finish()
	await _wait(0.1)
	var said: Array = Story.town_lines("folk_hrimhold_0", ["a", "b", "c"])
	_check("Hrimhold talks about the snow stopping", said.size() == 5 and (said[0] as String).contains("snowing") and Story.town_lines("folk_tal_oasis_0", ["a"]) == ["a"]
		and Story.town_lines("elder", ["a"]) == ["a"])
	var towns_ok := true
	for town: String in Story.TOWN_AFTER:
		towns_ok = towns_ok and DB.NPCS.has("folk_%s_0" % town)
	_check("every town that has more to say exists", towns_ok and Story.TOWN_AFTER.size() == 9)
	var leaders_ok := true
	for who: String in Story.LEADERS_AFTER:
		leaders_ok = leaders_ok and DB.NPCS.has(who)
	_check("so do the people who lead them (%d)" % Story.LEADERS_AFTER.size(), leaders_ok and (Story.town_lines("sigrun", ["x"])[0] as String).contains("snowing")
		and Story.town_lines("scout_white_death", ["x"]) == Story.SCOUT_AFTER and Story.town_lines("scout_sun_tyrant", ["x"]) == ["x"])
	Game.data["deaths"] = 0
	main._on_died()
	await _wait(2.6)
	for i in 30:
		if not main.busy:
			break
		await _wait(0.2)
	_check("dying puts up another stone, and somebody has lit a fire", int(Game.data.get("deaths", 0)) == 1 and Story.waking() != "")
	await _goto(main, "calendar_ring", 40)
	await _wait(0.4)
	stones = main.area.entities().get_children().filter(func(n: Node) -> bool: return n is CalendarStone)
	await _shot("97_ring_one_lit")
	Quests.complete("year_03")
	for b: String in ["rootmother", "last_titan", "sun_tyrant"]:
		Game.set_flag("boss_" + b)
	Quests.complete("year_04")
	_check("Lune has been up the hill, and left her notes", Dialogue.check("flag:stone_one") and (Story.READS["lunes_notebook"] as Array).size() == 5)
	_check("three names read: the beasts have their names back", Game.flag("names_read") and Story.last_words("white_death", "").begins_with("Fenna") and Game.flag("cut_the_household"))
	_check("four released opens the second act", Game.released() == 4 and Quests.available("year_05"))

	# ---- the Year of Trying
	_check("once the names are read, the accounts can be followed", Quests.available("cures_01") and not Quests.available("cures_02"))
	Quests.complete("cures_01")
	Quests.start("cures_02")
	await _goto(main, "rime_fields", 108)
	await _wait(0.6)
	await _shot("97_hart_cairn")
	_check("a quest can wait on something being found", Quests.stage("cures_02") == 0)
	Story.read("hart_cairn")
	await _wait(0.3)
	var reading := Dialogue.active
	Dialogue._finish()
	await _wait(1.0)
	_check("and moves on when it has been read", reading and Quests.stage("cures_02") == 1)
	for n in range(2, 6):
		Quests.complete("cures_%02d" % n)
	_check("his daybook waits until it is known he is alive", not Quests.available("cures_06"))

	# ---- the Road of Fires, and the postern
	await _goto(main, "road_of_fires", 30)
	await _wait(0.5)
	await _shot("97_road_of_fires")
	var spots: Array = main.area.entities().get_children().filter(func(n: Node) -> bool: return n.get_child_count() == 1 and n.get_child(0) is Interactable)
	_check("there are things to read along the Road of Fires (%d)" % spots.size(), spots.size() >= 4)
	Story.read("stone_year_two")
	await _wait(0.3)
	await _shot("97_reading")
	_check("reading one tells you what it says, and is remembered", Dialogue.active and Game.flag("read_stone_year_two") and Story.reads_found().x >= 1)
	Dialogue._finish()
	await _wait(0.1)
	Dialogue.say_pages(Story.CURES[1][2] + ["Somewhere a clock does not strike."], "Archivist Lune")
	await _wait(0.2)
	await _tap(&"ui_accept", 0.06, 0.4)
	await _shot("97_long_page")
	var told: Array = Dialogue._pages()
	_check("the longest things people say still fit the box", ui.mode == "dialogue" and told.all(func(x: String) -> bool: return x.length() <= Dialogue.PAGE))
	_check("the speaker's name is over the box, not in it; and telling is nobody's voice",
		not (told[0] as String).begins_with("Archivist") and Dialogue._spoken[0] and not Dialogue._spoken[-1] and told[-1] == "Somewhere a clock does not strike.")
	Dialogue._finish()
	await _wait(0.1)
	Dialogue.say_pages(["Archivist Lune keeps a ledger nobody else may touch.", "It is the date on the stones."], "Archivist Lune")
	await _wait(0.2)
	_check("a page that tells about someone is not put in their mouth", not Dialogue._spoken[0] and Dialogue._spoken[1])
	Dialogue._finish()
	await _wait(0.1)
	_check("Tam says what he always says, until he has more to say", (Story.town_lines("tam", ["x"])[0] as String) == "x")
	_check("the Fire-Counter keeps the road", main.area.entities().get_children().any(func(n: Node) -> bool: return n is Npc and n.npc_id == "tam"))
	_check("the road south is under brambles until Corwin speaks of it", not Game.flag("fires_open"))
	Quests.start("year_05")
	_check("then it can be taken", Game.flag("fires_open"))
	Quests.complete("year_05")
	Quests.complete("year_06")
	Quests.start("year_07")
	Game.data.quests["year_07"].stage = 1
	await _goto(main, "road_of_fires", 122)
	await _wait(0.4)
	var fire_tex := Art.prop("warm_fire")
	var lit := func() -> bool:
		return main.area.entities().get_children().any(func(n: Node) -> bool: return n is Sprite2D and (n as Sprite2D).texture == fire_tex)
	var before: bool = lit.call()
	p.global_position.x = 126 * GameArea.T
	await _wait(1.2)
	await _shot("97_fire_laid")
	_check("the fire she lays is there the moment she lays it", Quests.stage("year_07") == 2 and not before and lit.call())
	for n in range(7, 9):
		Quests.complete("year_%02d" % n)
	_check("the second act ends with the postern open and the King's secret out", Game.flag("postern_open") and Game.flag("king_lives") and Game.flag("cut_postern"))
	_check("the third act waits for eight", not Quests.available("year_09"))
	_check("now the Castellan will hand over the study", Quests.available("cures_06"))
	Quests.complete("cures_06")
	_check("the daybook is read, and both its pages of the storybook seen", Game.flag("daybook_read") and Game.flag("cut_held_morning") and Game.flag("cut_daybook"))
	Game.data.flags.erase("daybook_read")
	for b: String in ["bell_keeper", "world_eater", "storm_herald", "thousand_handed"]:
		Game.set_flag("boss_" + b)
	_check("and opens at eight", Quests.available("year_09"))

	# ---- the garden: Maren comes east
	Quests.start("year_09")
	_check("taking the nursery key opens the nursery and sends Maren east", Game.flag("nursery_open") and Game.flag("maren_east"))
	await _goto(main, "princess_garden", 30)
	await _wait(0.6)
	await _shot("97_garden")
	Story.read("hound_place")
	await _wait(0.2)
	_check("the hound has gone north from under the window", Dialogue.active and (Dialogue._pages()[0] as String).contains("empty"))
	Dialogue._finish()
	await _wait(0.1)
	_check("she is under the pear tree", main.area.entities().get_children().any(func(n: Node) -> bool: return n is Npc and n.npc_id == "maren_garden" and n.present))
	await _goto(main, "village", 20)
	await _wait(0.4)
	_check("and not in Brindlewick", not main.area.entities().get_children().any(func(n: Node) -> bool: return n is Npc and n.npc_id == "elder" and n.present))
	for n in range(9, 12):
		Quests.complete("year_%02d" % n)
	_check("the Keepers' Hall is shut until Numer's account has been heard", not Game.flag("hall_open"))
	Quests.start("year_12")
	_check("then the Castellan gives up his third key", Game.flag("hall_open"))
	await _goto(main, "hall_of_months", 40)
	await _wait(0.6)
	await _shot("97_hall_of_months")
	var seats: Array = main.area.entities().get_children().filter(func(n: Node) -> bool: return n.get_child_count() == 1 and n.get_child(0) is Interactable)
	_check("twelve chairs, the King's, and Numer's place (%d)" % seats.size(), seats.size() >= 14)
	var slips := true
	for k: String in Story.TWELVE:
		slips = slips and Story.READS.has("seat_" + k)
	_check("every Keeper's answer is at their place", slips)
	for n in range(12, 15):
		Quests.complete("year_%02d" % n)
	_check("the third act tells the night itself", Game.flag("cut_thirteenth_stroke"))
	_check("the warden has a message for whoever lights the fire", Quests.available("vigil_01"))
	Quests.complete("vigil_01")
	_check("and after it he has one mark that is not a tally", Game.flag("vigil_done") and (Story.town_lines("tam", ["x"])[0] as String).contains("nurse"))

	# ---- the last act
	_check("the door under the city stays shut until all twelve are released", not Quests.available("year_15") and not Game.flag("undercroft_open"))
	for b: String in ["crimson_wyrm", "mountain_maw", "fallen_seraph", "abyssal_eye"]:
		Game.set_flag("boss_" + b)
	_check("twelve released", Game.released() == 12 and Quests.available("year_15"))
	# a Keeper, hurt, remembers it had a voice
	Game.data.flags.erase("boss_storm_herald")
	await _goto(main, "storm_eyrie", 30)
	await _wait(0.6)
	var herald: Boss = null
	for n in main.area.entities().get_children():
		if n is Boss:
			herald = n
	for i in 40:
		if herald != null and herald.active:
			break
		await _wait(0.2)
	herald.health.damage(int(herald.health.max_hp * 0.55))
	herald._on_hit(1, p.global_position, 0.0)
	await _wait(0.9)
	await _shot("97_keeper_speaks")
	_check("at half its strength a Keeper says something, in a person's voice", herald.phase == 2 and herald._said != null and is_instance_valid(herald._said))
	Game.set_flag("boss_storm_herald")
	await _goto(main, "aurelle", 20)
	await _wait(0.3)
	await _goto(main, "frostmaw", 44)
	await _wait(0.6)
	await _shot("97_what_fenna_left")
	_check("where the White Death fell there is a horn, and no beast",
		main.area.entities().get_children().filter(func(n: Node) -> bool: return n is Boss).is_empty()
		and main.area.entities().get_children().any(func(n: Node) -> bool: return n.get_child_count() == 1 and n.get_child(0) is Interactable))
	_check("a released month moves on: it has stopped snowing in the north", Story.weather("snow", "snow") == "" and Story.weather("cave", "motes") == "motes")
	Quests.complete("year_15")
	Quests.complete("year_16")
	_check("the last quest begins by itself", Game.flag("undercroft_open") and Quests.state("year_17") == "active")
	await _goto(main, "undercroft_hours", 30)
	await _wait(0.5)
	await _shot("97_undercroft")
	await _goto(main, "hollow_throne", 30)
	await _wait(0.6)
	var king: Boss = null
	for n in main.area.entities().get_children():
		if n is Boss:
			king = n
	_check("the Hollow King is in his chair", king != null and king.kind == "hollow_king")
	for i in 40:
		if king.active:
			break
		await _wait(0.2)
	await _wait(2.0)
	await _shot("97_hollow_king")
	king.speak("It is not midnight yet.")
	await _wait(0.6)
	await _shot("97_king_speaks")
	_check("he talks, to nobody", king._said != null)
	_check("a Keeper's last words carry its name once the names are read", Story.last_words("white_death", "").begins_with("Fenna") and Story.last_words("hollow_king", "x") == "x")
	_check("he does not get up", absf(king.position.x - king._home.x) < 1.0 and king.active)
	king.health.damage(king.health.max_hp)
	await _wait(0.8)
	_check("when the frost breaks the key is offered", Game.flag("boss_hollow_king") and Quests.state("year_17") == "done" and Dialogue.active and ui.mode == "dialogue")
	await _shot("97_the_choice")
	_check("the epilogue has not begun", not Quests.available("epilogue_01"))
	Dialogue.advance()
	await _wait(0.2)
	Dialogue.advance()
	await _wait(0.2)
	Dialogue.choose(0)
	for i in 40:
		if main.area != null and main.area.id == "aurelle" and not main.busy:
			break
		await _wait(0.2)
	await _wait(0.6)
	_check("turning the key turns the year and brings her up into Aurelle", Game.flag("year_turned") and main.area.id == "aurelle" and Game.flag("cut_year_turns"))
	_check("the first morning: the epilogue opens", Quests.available("epilogue_01") and Game.flag("cut_first_morning"))
	_check("and she has her name", (Story.recap()[-1] as String).contains("Ysmay"))
	await _goto(main, "hollow_throne", 40)
	await _wait(0.6)
	await _shot("97_after_room")
	_check("the last room has a clock going in it, and a chair, and nobody",
		main.area.entities().get_children().filter(func(n: Node) -> bool: return n is Boss).is_empty() and not Dialogue.active)
	Story.read("year_clock")
	await _wait(0.2)
	_check("the Year-Clock can be looked at", Dialogue.active)
	Dialogue._finish()
	await _wait(0.1)
	_check("Tam has stopped counting", (Story.town_lines("tam", ["x"])[0] as String).contains("dawn"))
	await _goto(main, "calendar_ring", 84)
	await _wait(0.5)
	await _shot("97_kings_stone")
	Story.read("kings_stone")
	await _wait(0.2)
	_check("there is a thirteenth stone in the Ring", Dialogue.active and Game.flag("read_kings_stone"))
	Dialogue._finish()
	await _wait(0.1)
	await _goto(main, "village", 20)
	await _wait(0.4)
	_check("Maren is not there to come home to", not main.area.entities().get_children().any(func(n: Node) -> bool: return n is Npc and (n.npc_id == "elder" or n.npc_id == "maren_garden") and n.present))
	# ---- the books it is all kept in
	for id: String in Cutscenes.TITLES:
		Game.data.flags["cut_" + id] = true
	await _tap(&"pause")
	ui._open("memories")
	await _wait(0.3)
	await _shot("98_memories_all")
	_check("every page of the storybook is on the Memories list (%d)" % Cutscenes.TITLES.size(), ui.list.list.item_count == Cutscenes.TITLES.size() + 2 and Cutscenes.TITLES.size() == Cutscenes.SCENES.size())
	ui._set_mode("")
	await _wait(0.2)
	ui._set_mode("journal")
	await _wait(0.4)
	await _shot("98_journal")
	_check("the journal opens on the story", ui.mode == "journal")
	ui._set_mode("")
	await _wait(0.2)
	ui._set_mode("map")
	await _wait(0.4)
	await _shot("98_map")
	ui._set_mode("")
	await _wait(0.2)


func _test_feel(main: Node, p: Player, ui: GameUI) -> void:
	print("feel")
	await _goto(main, "meadow", 30)
	await _wait(0.3)
	# a number rises off whatever is struck, and is gone again
	var ents: Node = main.area.entities()
	var before := ents.get_child_count()
	Art.number(ents, p.global_position + Vector2(0, -60), "12")
	_check("a blow shows what it did", ents.get_child_count() == before + 1)
	await _wait(1.0)
	_check("and the number does not linger", ents.get_child_count() <= before)
	# the world holds its breath, and lets it go
	Combat.hitstop(get_tree(), 0.05)
	var held := Engine.time_scale < 1.0
	for i in 30:
		await get_tree().process_frame
		if Engine.time_scale >= 1.0:
			break
	_check("a landed blow stops the world for an instant, and only an instant", held and is_equal_approx(Engine.time_scale, 1.0))
	var stuck := 0
	for k in 12:   # again and again, overlapping and not: it must always let go
		Combat.hitstop(get_tree(), 0.02 + 0.01 * (k % 4))
		if k % 3 == 0:
			Combat.hitstop(get_tree(), 0.05)
		var t0 := Time.get_ticks_msec()
		while Engine.time_scale < 1.0 and Time.get_ticks_msec() - t0 < 400:
			await get_tree().process_frame
		if Engine.time_scale < 1.0:
			stuck += 1
			Engine.time_scale = 1.0
	_check("however often it happens, the world is always let go", stuck == 0)
	# an enemy that has been hurt shows how hurt
	var foe: Enemy = null
	for n in ents.get_children():
		if n is Enemy and not n.health.is_dead():
			foe = n
	if foe != null:
		foe._bar.ping()
		await _wait(0.1)
		_check("a struck enemy shows its health for a while", foe._bar.visible)
		for i in 240:
			await get_tree().physics_frame
			if not foe._bar.visible:
				break
		_check("and then stops showing it", not foe._bar.visible)
	# the roll leaves a trail
	await _goto(main, "village", 40)   # level ground, so the trail can be seen
	await _wait(0.3)
	p.stamina = p.max_stamina
	var trail := func() -> int:
		return p.get_parent().get_children().filter(func(n: Node) -> bool: return n is Sprite2D and not (n is SheetSprite) and (n as Sprite2D).texture == p.sprite.texture).size()
	var kids: int = trail.call()
	p.face(1.0)
	p.dodge_buffer = Player.DODGE_BUFFER
	await _wait(0.16)
	await _shot("99_roll_trail")
	_check("a roll leaves afterimages (%d)" % (trail.call() - kids), p.fsm.is_in(&"Dodge") and trail.call() > kids)
	await _wait(0.6)
	_check("which fade away", trail.call() == kids)
	# the camera leads him at a run
	_send(&"move_right", true)
	_send(&"dodge", true)
	await _wait(1.6)
	_check("the camera looks a little ahead of a run (%d px)" % int(p.cam.position.x), p.cam.position.x > 12.0)
	_send(&"dodge", false)
	_send(&"move_right", false)
	await _wait(0.4)
	# low health reddens the screen; falling darkens it
	var keep := p.health.hp
	p.health.hp = maxi(1, int(p.health.max_hp * 0.15))
	await _wait(0.3)
	await _shot("99_low_health")
	p.health.hp = keep
	ui.hud._fallen = true
	await _wait(1.2)
	await _shot("99_fallen")
	_check("falling darkens the screen", ui.hud._fall_a > 0.9)
	ui.hud._fallen = false
	await _wait(0.8)
	# the keys, from the pause menu
	await _tap(&"pause")
	ui._open("controls")
	await _wait(0.3)
	await _shot("99_controls")
	_check("the pause menu has a page of the keys", ui.mode == "controls")
	ui._back()
	await _wait(0.1)
	_check("and it leads back to the pause menu", ui.mode == "pause")
	ui._set_mode("")
	await _wait(0.2)
	# saving says so
	Game.save()
	await _wait(0.1)
	_check("saving leaves a mark at the foot of the screen", ui.hud._saved_t > 0.0)
	# fireflies after dark
	await _goto(main, "meadow", 30)
	Game.data.hour = 22.0
	await _wait(0.4)
	await _shot("99_fireflies")
	_check("fireflies come out at night in green country", main.weather._flies != null and main.weather._flies.emitting)
	Game.data.hour = 12.0
	await _wait(0.2)
	_check("and go in by day", not main.weather._flies.emitting)


func _test_beasts(main: Node, p: Player, ui: GameUI) -> void:
	print("herding and taming")
	Game.data["pet"] = ""
	Game.data["herd_day"] = -1
	await _goto(main, "meadow", 132)
	await _wait(0.5)
	var fold: SheepFold = null
	for n in main.area.entities().get_children():
		if n is SheepFold:
			fold = n
	_check("Tobin's fold is in the meadow, with three strays out of it", fold != null and fold.flock.size() == 3 and fold.penned() == 0)
	await _shot("99_sheep")
	# a sheep walks away from the knight: stand west of it and it goes east, toward the fold
	var nearest: Sheep = fold.flock[2]
	var x_before := nearest.position.x
	p.global_position = Vector2(nearest.position.x - 40.0, nearest.position.y - 1.0)
	await _wait(1.0)
	_check("a sheep walks away from whoever comes up behind it (%d px)" % int(nearest.position.x - x_before), nearest.position.x > x_before + 20.0)
	# walk the three of them home
	for s: Sheep in fold.flock:
		for i in 1800:   # the farthest has some ten seconds' walk at a sheep's pace
			if s.penned:
				break
			p.global_position = Vector2(s.position.x - 34.0, s.position.y - 1.0)
			await get_tree().physics_frame
	await _wait(0.3)
	await _shot("99_fold")
	_check("all three can be walked into the fold", fold.penned() == 3)
	var coins := int(Game.data.coins)
	fold._count(p)
	await _wait(0.2)
	_check("counting them pays, once", int(Game.data.coins) == coins + SheepFold.REWARD and Dialogue.active)
	Dialogue._finish()
	await _wait(0.1)
	fold._count(p)
	await _wait(0.2)
	_check("and not twice in a day", int(Game.data.coins) == coins + SheepFold.REWARD)
	Dialogue._finish()
	await _wait(0.1)
	# taming: a beast beaten nearly down, and a berry
	var foe := _spawn(main, p, "slime", 40.0)
	await _wait(0.3)
	Inv.add("berry", 2)
	_check("a fresh beast will not be tamed", not Companion.can_tame(foe))
	foe.health.hp = maxi(1, int(foe.health.max_hp * 0.3))
	await _wait(0.2)
	_check("one nearly beaten will, if there is a berry for it", Companion.can_tame(foe) and foe._tame.enabled)
	var berries := Inv.count("berry")
	Companion.tame(foe)
	await _wait(0.4)
	var pets := get_tree().get_nodes_in_group(&"companions")
	_check("feeding it makes a companion of it", pets.size() == 1 and Game.data.pet == "slime" and Inv.count("berry") == berries - 1)
	await _shot("99_companion")
	# it goes for what goes for the knight
	var bandit := _spawn(main, p, "bandit", 60.0)
	var near := func() -> int:   # the health of everything hostile near the knight: it goes for the nearest, whichever that is
		var total := 0
		for e in get_tree().get_nodes_in_group(&"enemies"):
			if is_instance_valid(e) and (e as Enemy).global_position.distance_to(p.global_position) < 220.0:
				total += (e as Enemy).health.hp
		return total
	await _wait(0.2)
	var hp0: int = near.call()
	var bitten := false
	for i in 420:
		await get_tree().physics_frame
		if near.call() < hp0:
			bitten = true
			break
	_check("a companion goes for the knight's enemies", bitten)
	bandit.queue_free()
	await _goto(main, "village", 40)
	await _wait(0.5)
	_check("and comes along from place to place", get_tree().get_nodes_in_group(&"companions").size() == 1)
	Companion.dismiss()
	await _wait(0.2)
	_check("until it is sent home", get_tree().get_nodes_in_group(&"companions").is_empty() and Game.data.pet == "")


func _test_systems(main: Node, p: Player, ui: GameUI) -> void:
	print("settings, sound, controller")
	# ---- settings: nothing here touches the player's own file
	_check("the scripted run uses the settings the game ships with", not Settings.persist and int(Settings.value("difficulty")) == 1)
	Settings.set_value("music", 0.5)
	var bus := AudioServer.get_bus_index("Music")
	_check("music has its own volume", bus >= 0 and absf(AudioServer.get_bus_volume_db(bus) - linear_to_db(0.5)) < 0.1)
	Settings.set_value("music", 0.0)
	_check("and can be turned off", AudioServer.is_bus_mute(bus))
	Settings.set_value("music", 0.7)
	Settings.set_value("difficulty", 0)
	_check("Gentle: he is hit less hard and hits harder", Settings.take_scale() < 1.0 and Settings.deal_scale() > 1.0)
	Settings.set_value("difficulty", 2)
	_check("Hard: the reverse", Settings.take_scale() > 1.0 and Settings.deal_scale() < 1.0)
	Settings.set_value("difficulty", 1)
	# ---- keys
	_check("jump is on W", Settings.key_of(&"jump") == KEY_W and Settings.label(&"jump") == "W")
	Settings.rebind(&"jump", KEY_SPACE)
	_check("a key can be moved", Settings.key_of(&"jump") == KEY_SPACE and Settings.label(&"jump") == "Space")
	var space := InputEventKey.new()
	space.physical_keycode = KEY_SPACE
	space.pressed = true
	_check("and the new key is the one that works", space.is_action_pressed(&"jump"))
	Settings.reset_keys()
	_check("and moved back", Settings.key_of(&"jump") == KEY_W)
	# ---- a controller
	var has_pad := func(action: StringName) -> bool:
		return InputMap.action_get_events(action).any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton or e is InputEventJoypadMotion)
	var unbound := []
	for action: StringName in [&"move_left", &"move_right", &"jump", &"dodge", &"attack", &"cast", &"interact", &"quick", &"bow", &"menu", &"map", &"gear", &"journal", &"pause", &"mount", &"craft"]:
		if not has_pad.call(action):
			unbound.append(action)
	_check("everything the knight does is on a controller too %s" % str(unbound), unbound.is_empty())
	Settings.pad = true
	_check("with one in hand the prompts name its buttons", Settings.label(&"jump") == "A" and Settings.label(&"interact") == "Y")
	p.face(1.0)
	_check("and he aims the way he faces, not at the mouse", p.aim_point().x > p.global_position.x + 100.0)
	p.face(-1.0)
	_check("either way", p.aim_point().x < p.global_position.x - 100.0)
	Settings.pad = false
	# ---- the run key: no roll first
	await _goto(main, "village", 30)
	await _wait(0.3)
	p.stamina = p.max_stamina
	var rolled := false
	_send(&"move_right", true)
	_send(&"sprint", true)
	for i in 50:
		await get_tree().physics_frame
		rolled = rolled or p.fsm.is_in(&"Dodge")
	_check("the run key runs without rolling first (%d px/s)" % int(absf(p.velocity.x)), not rolled and absf(p.velocity.x) > Player.JOG + 10.0)
	_send(&"sprint", false)
	_send(&"move_right", false)
	await _wait(0.3)
	# ---- sound
	var missing := []
	for sound: String in ["swing", "swing_heavy", "hit", "hit_heavy", "guard", "hurt", "roll", "jump", "land", "coin", "pickup", "ui_move", "ui_pick", "ui_back", "ui_open",
			"talk", "page", "quest", "quest_new", "bow", "spell", "enemy_die", "roar", "boss_die", "fall", "rest", "chime", "evade", "deny", "tame", "bleat"]:
		if not ResourceLoader.exists(Audio.SFX % sound):
			missing.append(sound)
	for track: String in ["title", "meadow", "town", "wilds", "deep", "sky", "ash", "boss", "story"]:
		if not ResourceLoader.exists(Audio.MUSIC % track):
			missing.append(track)
	for region: String in DB.REGIONS:
		if not Audio.REGION_MUSIC.has(region):
			missing.append("region " + region)
	_check("every sound and every country's music exists %s" % str(missing), missing.is_empty())
	_check("a town has the town's music", Audio._track == "town")
	await _goto(main, "meadow", 30)
	await _wait(0.3)
	_check("and the meadow its own", Audio._track == "meadow")
	# ---- the Settings and Keys pages
	await _tap(&"pause")
	ui._open("settings")
	await _wait(0.3)
	await _shot("99_settings")
	_check("the pause menu has a Settings page", ui.mode == "settings" and ui.list.list.item_count == 9)
	ui._open("keys")
	await _wait(0.3)
	await _shot("99_keys")
	_check("and a Keys page with every action on it", ui.mode == "keys" and ui.list.list.item_count == Settings.REBINDABLE.size() + 2)
	ui._back()
	ui._back()
	ui._set_mode("")
	await _wait(0.2)
	# ---- hints, and the map
	_check("the first hint has been given", Game.flag("tip_move"))
	Settings.set_value("tips", false)
	Game.data.flags.erase("tip_fight")
	p.in_danger = true
	p._danger_t = 3.0
	ui.hud._tip_t = 0.0
	ui.hud._tip_wait = 0.0
	await _wait(0.8)
	_check("hints can be turned off", not Game.flag("tip_fight"))
	Settings.set_value("tips", true)
	p._danger_t = 0.0
	var apart := true
	for id: String in WorldMap.APART:
		apart = apart and ui.world_map._layout.has(id) and int(ui.world_map._layout[id].row) == WorldMap.APART_ROW
	_check("the story's places have a leaf of the map", apart)


func _test_safety(main: Node, p: Player, ui: GameUI) -> void:
	print("saves, the pack, the floor, the last page")
	await _goto(main, "meadow", 30)
	await _wait(0.3)
	# ---- a save is a whole file or it is the one before
	var path := Game.slot_path(TEST_SLOT)
	var purse := int(Game.data.coins)
	Game.data.coins = 111
	Game.save()
	Game.data.coins = 222
	Game.save()
	_check("a save leaves no half-written file behind", FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".tmp"))
	_check("and keeps the one before it as a spare", int(Game.read_slot(TEST_SLOT).coins) == 222 and FileAccess.file_exists(path + ".bak"))
	var broken := FileAccess.open(path, FileAccess.WRITE)
	broken.store_string("{\"area\": \"mead")   # what a power cut would leave
	broken.close()
	var spare := Game.read_slot(TEST_SLOT)
	_check("a broken save falls back to the spare", not spare.is_empty() and int(spare.coins) == 111)
	Game.save()
	_check("and the next save is whole again", int(Game.read_slot(TEST_SLOT).coins) == 222)
	Game.data.coins = purse
	_check("closing the window is not left to the engine", not get_tree().auto_accept_quit)
	# ---- a full pack loses nothing
	var kept: Array = Game.data.inventory.duplicate(true)
	var kept_aside: Dictionary = Inv.aside().duplicate(true)
	Inv.aside().clear()
	for i in Game.INV_SIZE:
		Game.data.inventory[i] = {"id": "stick", "n": Inv.STACK}
	Inv.add("herb", 3)
	_check("what will not fit in a full pack is kept aside", Inv.aside_total() == 3 and Inv.count("herb") == 3)
	_check("it cannot be eaten from there", not Inv.usable("stick") and Inv.count("herb") - int(Inv.aside().get("herb", 0)) == 0)
	Inv.remove("stick", Inv.STACK)
	var back := false
	for slot: Variant in Inv.slots():
		back = back or (slot != null and slot.id == "herb" and int(slot.n) == 3)
	_check("and comes back when there is room", back and Inv.aside_total() == 0)
	Inv.add("herb", 200)
	Inv.remove("herb", 150)
	_check("a thing kept aside can still be handed over (%d left)" % Inv.count("herb"), Inv.count("herb") == 53 and Inv.aside_total() == 0)
	Game.data.inventory = kept
	Game.data.aside = kept_aside
	Events.inventory_changed.emit()
	# ---- nobody falls out of the world
	var stood := p.global_position
	p.global_position.y = p.area.bottom() + 400.0
	await _wait(0.3)
	_check("under the world, he is put back where he stood", p.global_position.distance_to(stood) < 40.0)
	p.global_position.y = p.area.bottom() + 400.0
	await _wait(0.3)
	_check("and a second time, at the way in", p.global_position.y < p.area.bottom())
	await _goto(main, "meadow", 30)
	# ---- a controller's hints
	_check("menu hints can name a controller's buttons", UiTheme.for_pad("W/S choose   E start   Esc back") == "[Stick] choose   [A] start   [B] back")
	_check("and leave plain words alone", UiTheme.for_pad("12 coins   E buy") == "12 coins   [A] buy")
	var x := InputEventJoypadButton.new()
	x.button_index = JOY_BUTTON_X
	x.pressed = true
	_check("a save can be erased from a controller", ui._erase_pressed(x))
	_check("a line that names a key names the one it is on now", Dialogue.keyed("Press [{k:bow}] to draw it; [{k:craft}] makes five.") == "Press [R] to draw it; [C] makes five.")
	Settings.pad = true
	_check("or the button, with a controller in hand", Dialogue.keyed("Whistle with [{k:mount}].") == "Whistle with [LT].")
	Settings.pad = false
	var loose := []
	for id: String in DB.NPCS:
		for line: Variant in DB.NPCS[id].get("lines", []):
			if line is String and line.contains("{k:") and Dialogue.keyed(line).contains("{k:"):
				loose.append(id)
	_check("no such line is left unfilled %s" % str(loose), loose.is_empty())
	# ---- the last page
	ui.show_end()
	await _wait(EndCard.HOLD + 0.9)
	await _shot("99_end")
	_check("the road ends on a last page", ui.mode == "end" and ui.end_card.visible and ui.end_card.done())
	await _tap(&"interact")
	_check("which closes, and the game goes on", ui.mode == "")
	# ---- the fights climb toward the end
	var blows := func(id: String) -> float:   # swings to kill, in the gear that fight's country sells
		return float(World.boss_stats(id).hp) / (10.0 + 4.0 * float(World.BOSSES[id].tier))
	var hits := func(id: String) -> float:    # its blows he can take
		var t := float(World.BOSSES[id].tier)
		return (104.0 + 3.0 * t) / (float(World.boss_stats(id).dmg) * 100.0 / (106.0 + 5.0 * t))
	var early: float = blows.call("white_death")
	var mid: float = blows.call("fallen_seraph")
	var king: float = blows.call("hollow_king")
	_check("the early fights get none of the late ones' extra (%.0f blows)" % early, World.boss_late(5.0) == 0.0 and World.boss_late(9.0) == 0.0 and World.boss_stats("bell_keeper").pace == 1.0)
	_check("the late ones take more cutting through (%.0f, then %.0f)" % [mid, king], mid > early * 1.15 and king > mid * 1.08)
	_check("and he can stand fewer of their blows (%.1f, %.1f, %.1f)" % [hits.call("white_death"), hits.call("fallen_seraph"), hits.call("hollow_king")],
		hits.call("fallen_seraph") < hits.call("white_death") - 0.5 and hits.call("hollow_king") < hits.call("fallen_seraph") and hits.call("hollow_king") > 2.0)
	_check("and they give less breath between moves", World.boss_stats("hollow_king").pace < 0.85 and World.boss_stats("crimson_wyrm").pace < 1.0 and World.boss_stats("hollow_king").chain > 0.55)
	_check("the game has its own name", ProjectSettings.get_setting("application/config/name") == "A Knight's Road" and ResourceLoader.exists("res://icon.png"))


## A save made part-way through the game (TestSaves) is one the game can load and play on from.
func _test_save(main: Node, ui: GameUI) -> void:
	print("a save part-way through")
	# ---- a save part-way through: the first Keeper's door
	if ui.mode != "title":
		Events.quit_to_title.emit()
		await _wait(0.6)
	_check("a save somebody is playing is never written over", not TestSaves.make("first_boss", TEST_SLOT) and not Game.read_slot(TEST_SLOT).has(TestSaves.MARK))
	Game.erase(TEST_SLOT)
	_check("a save can be made at the first Keeper's door", TestSaves.make("first_boss", TEST_SLOT))
	main.start_game(TEST_SLOT)
	await _wait(1.8)
	var p: Player = main.player
	await _shot("99_first_boss_save")
	var door_x := float(World.SPECS["rime_fields"].doors[0][0]) * GameArea.T
	_check("it opens at the fire by the sealed door, which is open", main.area.id == "rime_fields" and absf(p.global_position.x - door_x) < 12.0 * GameArea.T
		and Game.flag("seal_white_death") and Quests.state("white_death_19") == "active" and Quests.state("white_death_18") == "done")
	_check("in that country's steel, with the road behind him charted", int(GearDB.items[Gear.equipped("weapon").id].tier) == 5 and not Gear.active_set().is_empty()
		and Game.map_full("hrimhold") and Game.way_unlocked("way_meadow") and Game.flag("has_horse") and Game.released() == 0)
	_check("with nothing of the ending given away", not Game.flag("cut_first_morning") and not Game.flag("year_turned") and Game.flag("cut_dead_fire"))
	await _goto(main, "frostmaw", 40)
	await _wait(0.5)
	var keeper := get_tree().get_first_node_in_group(&"bosses") as Boss
	_check("and the White Death is waiting behind it", keeper != null and keeper.kind == "white_death" and not keeper.dead)
	# ---- and one at the last door of all
	Events.quit_to_title.emit()
	await _wait(0.6)
	_check("a save can be made outside the last door", TestSaves.make("final_boss", TEST_SLOT))
	main.start_game(TEST_SLOT)
	await _wait(1.8)
	p = main.player
	await _shot("99_final_boss_save")
	var last_x := float(World.SPECS["undercroft_hours"].doors[1][0]) * GameArea.T
	_check("it opens at the fire by the last door (%d px off)" % int(absf(p.global_position.x - last_x)), main.area.id == "undercroft_hours" and absf(p.global_position.x - last_x) < 12.0 * GameArea.T)
	_check("all twelve released, every story told but the last", Game.released() == 12 and Quests.state("year_16") == "done" and Quests.state("year_17") == "active"
		and Quests.active_ids().size() == 1 and Game.flag("undercroft_open"))
	_check("the King not yet met, the ending not yet seen", not Game.flag("boss_hollow_king") and not Game.flag("cut_hollow_king") and not Game.flag("cut_the_key")
		and not Game.flag("year_turned") and not Game.flag("held_once"))
	_check("in the last steel, forged all the way, with what the Keepers left", int(Gear.equipped("weapon").lvl) == GearDB.MAX_LEVEL and Gear.equipped("weapon").id == "w12_sword"
		and Game.data.relics.size() == 9 and Game.upgrade("focus") == 5)
	await _goto(main, "hollow_throne", 20)
	await _wait(0.5)
	var king := get_tree().get_first_node_in_group(&"bosses") as Boss
	_check("and the Hollow King is behind it", king != null and king.kind == "hollow_king" and not king.dead)


## The first Keeper, fought the lazy way: the knight a player would bring (the test save's own),
## standing under it and swinging without a pause. That used to win. It must now be how to lose.
func _test_hard(main: Node, ui: GameUI) -> void:
	print("a Keeper is not to be stood under")
	if ui.mode != "title":
		Events.quit_to_title.emit()
		await _wait(0.6)
	Game.erase(TEST_SLOT)
	TestSaves.make("first_boss", TEST_SLOT)
	main.start_game(TEST_SLOT)
	await _wait(1.8)
	var p: Player = main.player
	await _goto(main, "frostmaw", 30)
	await _wait(0.4)
	var boss := get_tree().get_first_node_in_group(&"bosses") as Boss
	var real_hp: int = p.health.max_hp
	var st := World.boss_stats("white_death")
	_check("the White Death has far more to cut through and hits far harder (%d health, %d a blow)" % [st.hp, st.dmg], st.hp >= 2800 and st.dmg >= 40)
	var taken: float = float(st.dmg) * 100.0 / (100.0 + p.defence)
	_check("a plain blow from it takes a fifth of him or more (%d of %d)" % [roundi(taken), real_hp], taken >= real_hp * 0.2 and taken < real_hp * 0.4)
	# ---- stand under it and mash
	_mortal = true
	p.hurtbox.invincible = 0.0
	p.health.setup(1000000)
	var hp0: int = p.health.hp
	var boss0: int = boss.health.hp
	var thrown := 0
	var ready_was := boss._throw_ready
	var died_at := -1.0
	var t := 0.0
	p.global_position.x = boss.global_position.x - boss._reach + 14.0
	await _wait(0.3)
	while t < 45.0 and not boss.dead:
		var side := signf(p.global_position.x - boss.global_position.x + 0.01)
		if absf(p.global_position.x - boss.global_position.x) > boss._reach - 6.0 and p.fsm.is_in(&"Ground"):
			p.global_position.x = boss.global_position.x + side * (boss._reach - 14.0)   # walks straight back in
		_swing_at(p, boss)
		await _wait(0.1)
		t += 0.1
		if boss._throw_ready != ready_was:
			ready_was = boss._throw_ready
			thrown += 1
		if died_at < 0.0 and hp0 - p.health.hp >= real_hp:
			died_at = t
	var hurt := float(hp0 - p.health.hp) / real_hp
	var cut := float(boss0 - boss.health.hp) / boss0
	await _shot("99_hard_mash")
	print("    mashing under it for %.0f s: took %.1f lives' worth, cut %.0f%% of it, thrown off %d times, dead at %.1f s" % [t, hurt, cut * 100.0, thrown, died_at])
	_check("standing under it and mashing gets him thrown off, again and again (%d times)" % thrown, thrown >= 4)
	_check("and killed, long before it is (dead at %.0f s with %.0f%% of it cut)" % [died_at, cut * 100.0], died_at > 0.0 and died_at < 30.0 and not boss.dead and cut < 0.75)
	# ---- the throw itself can be read and rolled (with everything else it does stopped)
	boss._queue.clear()
	boss._rest_until = boss._clock + 1000.0
	boss._move_end = boss._clock + 1000.0
	await _wait(0.2)
	for h in get_tree().get_nodes_in_group(&"hazards"):
		h.queue_free()
	await _wait(1.2)
	p.health.setup(1000000)
	p.global_position.x = boss.global_position.x - boss._reach - 120.0
	boss._crowd = 0.0
	boss._throw_ready = boss._clock + 1000.0   # nothing of its own while this is looked at
	boss._stagger_until = 0.0
	boss._lunging = false
	p.global_position.x = boss.global_position.x - boss._reach + 14.0   # where a swordsman stands
	boss._crowd = 0.0
	boss._throw_ready = 0.0
	var before: int = p.health.hp
	var did := boss.throw_off()
	await _wait(0.2)   # he sees it, a fifth of a second late, and rolls away
	p.hurtbox.invincible = 0.0
	p.face(-1.0)
	p.fsm.to(&"Dodge")
	await _wait(0.1)
	await _shot("99_hard_throw")
	await _wait(0.6)
	_check("the throw has a warning long enough to roll clear of", did and p.health.hp == before)
	# and one who stays is hit and flung
	p.health.setup(1000000)
	p.global_position.x = boss.global_position.x - boss._reach + 14.0
	boss._crowd = 0.0
	boss._throw_ready = 0.0
	before = p.health.hp
	var stood := p.global_position.x
	boss.throw_off()
	p.hurtbox.invincible = 0.0
	await _wait(1.0)
	_check("one who stays is hit and flung clear (%d px)" % int(stood - p.global_position.x), p.health.hp < before and stood - p.global_position.x > 40.0)
	# ---- food and tonics are one at a time
	p.health.setup(real_hp, 1)
	Inv.cooling = 0.0
	Inv.add("tonic", 3)
	var first := Inv.use("tonic")
	var second := Inv.use("tonic")
	_check("one tonic at a time: the next has to wait", first and not second and Inv.cooling > 0.0)
	Inv.cooling = 0.0
	_mortal = false
