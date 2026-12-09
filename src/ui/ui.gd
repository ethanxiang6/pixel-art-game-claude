class_name GameUI
extends CanvasLayer
## Owns every screen: title, HUD, dialogue, pack/quests, campfire, cooking, shop, upgrades, pause.
## Exactly one `mode` is open at a time; any mode except the title pauses the world.

signal start_requested(slot: int)

## The UI is laid out in a 480x270 space and the whole layer is scaled up to the 960x540 screen.
const VIEW := Vector2(480, 270)
const SCALE := 2.0
const LIST_MODES := ["title", "pause", "camp", "cook", "shop", "upgrade", "memories", "controls", "settings", "keys"]

var mode := ""
var locked := false  ## set by main.gd during fades so no menu can open

var hud := Hud.new()
var dialogue := DialogueBox.new()
var menu := GameMenu.new()
var world_map := WorldMap.new()
var gear_menu := GearMenu.new()
var journal := Journal.new()
var list := MenuList.new()
var list2 := MenuList.new()
var _root := Control.new()
var _row := HBoxContainer.new()
var _fade := ColorRect.new()
var title_screen := TitleScreen.new()
var _camp_id := ""
var _shop := ""
var _confirm_erase := -1
var _rebinding := &""   ## the action waiting for its new key, on the Keys page
var cutscene := CutscenePlayer.new()
var end_card := EndCard.new()
var _cuts: Array[String] = []   ## cutscenes waiting for the screen to be free


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	scale = Vector2(SCALE, SCALE)
	_root.size = VIEW
	_root.theme = UiTheme.make()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.add_child(hud)
	title_screen.list = list
	_root.add_child(title_screen)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_row)
	_row.add_child(list)
	_row.add_child(list2)
	_root.add_child(menu)
	_root.add_child(world_map)
	_root.add_child(gear_menu)
	_root.add_child(journal)
	_root.add_child(dialogue)
	_root.add_child(cutscene)
	_root.add_child(end_card)
	cutscene.finished.connect(_on_cutscene_finished)
	Events.cutscene_requested.connect(_on_cutscene_requested)
	Events.area_entered.connect(_on_area_cut)
	_fade.color = Color(0.04, 0.04, 0.08, 0.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_fade)
	list.list.focus_neighbor_right = list.list.get_path_to(list2.list)
	list2.list.focus_neighbor_left = list2.list.get_path_to(list.list)
	Dialogue.line.connect(func(_w: String, _t: String, _c: Array) -> void: _set_mode("dialogue"))
	Dialogue.ended.connect(func() -> void: _set_mode(""))
	Events.campfire_used.connect(_on_campfire)
	Events.shop_requested.connect(_open_shop)
	Events.upgrade_requested.connect(func() -> void: _open("upgrade"))
	Events.waystone_used.connect(_on_waystone)
	_set_mode("")


func _notification(what: int) -> void:
	# Clicked away in the middle of a fight: the game waits, paused, for the player to come back.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and Game.playing and Game.cutscenes and mode == "" and not locked:
		_open("pause")


## Returns a signal to await: `await ui.fade(1.0, 0.3)`.
func fade(alpha: float, time: float) -> Signal:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", alpha, time)
	return tw.finished


func show_title() -> void:
	_confirm_erase = -1
	_open("title")


func show_game() -> void:
	_set_mode("")


# ------------------------------------------------------------------ modes

func _set_mode(m: String) -> void:
	var was := mode
	mode = m
	get_tree().paused = m != "" and m != "title"
	hud.visible = Game.playing and m not in ["title", "menu", "map", "gear", "journal", "cutscene", "shop", "cook", "upgrade", "memories", "controls", "settings", "keys", "end"]
	end_card.visible = m == "end"
	journal.visible = m == "journal"
	if m == "journal":
		journal.open()
	gear_menu.visible = m == "gear"
	if m == "gear":
		gear_menu.open()
	title_screen.visible = m == "title"
	if m == "title":
		title_screen.refresh()
	_row.visible = m in LIST_MODES
	list2.visible = m == "shop"
	menu.visible = m == "menu"
	world_map.visible = m == "map"
	if m == "map":
		world_map.open()
	dialogue.visible = m == "dialogue"
	hud.talking = m == "dialogue"
	if m != "cutscene":
		cutscene.visible = false
	if _row.visible:
		list.reset_size()   # a list is as tall as what is in it now, not what was in it last
		list2.reset_size()
		_row.reset_size()
		# on the title page the list only keeps the choice; TitleScreen draws it, so it is kept off the page
		_row.position = Vector2(-2000, -2000) if m == "title" else Vector2((VIEW.x - _row.size.x) * 0.5, maxf(20.0, (VIEW.y - _row.size.y) * 0.5)).round()
		list.focus()
	if m == "menu":
		menu.refresh()
	if m == "" and was != "" and was != "title":
		Events.ui_closed.emit()
	if m == "":
		_next_cutscene.call_deferred()


# ------------------------------------------------------------------ cutscenes

## Queues a cutscene. It plays once per save unless `again` (the journal's replay) is set, and
## waits its turn if a conversation or a menu has the screen.
func play_cutscene(id: String, again := false) -> void:
	if not Cutscenes.SCENES.has(id) or (Game.flag("cut_" + id) and not again) or id in _cuts:
		return
	if not Game.cutscenes:
		Game.data.flags["cut_" + id] = true   # the scripted playthrough: mark it seen and move on
		Events.cutscene_finished.emit.call_deferred(id)
		return
	_cuts.append(id)
	_next_cutscene()


func _on_cutscene_requested(id: String, delay: float) -> void:
	if delay <= 0.0 or not Game.cutscenes:
		play_cutscene(id)
		return
	await get_tree().create_timer(delay, true).timeout
	play_cutscene(id)


func _on_area_cut(area_id: String, _title: String) -> void:
	if Story.AREA_CUTS.has(area_id) and Dialogue.check(Story.AREA_CUTS[area_id][1]):
		_on_cutscene_requested(Story.AREA_CUTS[area_id][0], 0.9)


func _recap() -> void:
	_set_mode("")
	Dialogue.say_pages(Story.recap())


func _rewatch(id: String) -> void:
	_set_mode("")
	play_cutscene(id, true)


func _next_cutscene() -> void:
	if mode != "" or _cuts.is_empty() or not Game.playing or locked:
		return
	var id: String = _cuts.pop_front()
	_set_mode("cutscene")
	cutscene.play(id)


func _on_cutscene_finished(id: String) -> void:
	Game.data.flags["cut_" + id] = true
	_set_mode("")
	Events.cutscene_finished.emit(id)
	if id == "the_road":
		show_end()


## The last page: what the road came to. The game goes on behind it.
func show_end() -> void:
	end_card.open()
	_set_mode("end")


func _open(m: String) -> void:
	mode = m
	list.list.deselect_all()  # a newly opened screen starts on its first entry
	list2.list.deselect_all()
	_fill()
	_set_mode(m)


func _back() -> void:
	match mode:
		"cook":
			_open("camp")
		"memories", "controls", "settings":
			_open("pause")
		"keys":
			_open("settings")
		"title", "dialogue", "cutscene", "end":
			pass
		_:
			_set_mode("")


func _input(event: InputEvent) -> void:
	if locked:
		return
	if _rebinding != &"":   # the Keys page is waiting for a key
		var key := event as InputEventKey
		if key != null and key.pressed and not key.echo:
			get_viewport().set_input_as_handled()
			if key.physical_keycode != KEY_ESCAPE:
				Settings.rebind(_rebinding, key.physical_keycode)
			_rebinding = &""
			_fill()
		return
	if mode == "":
		if not Game.playing:
			return
		if event.is_action_pressed(&"menu"):
			_set_mode("menu")
		elif event.is_action_pressed(&"map"):
			_set_mode("map")
		elif event.is_action_pressed(&"gear"):
			_set_mode("gear")
		elif event.is_action_pressed(&"journal"):
			_set_mode("journal")
		elif event.is_action_pressed(&"pause"):
			_open("pause")
		else:
			return
		get_viewport().set_input_as_handled()
	elif mode == "cutscene":
		if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack"):
			cutscene.advance()
		get_viewport().set_input_as_handled()
	elif mode == "end":
		if end_card.done() and (event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact")):
			Audio.play("ui_pick", -9.0)
			_set_mode("")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_cancel") or (not (event is InputEventJoypadButton) and ((mode == "menu" and event.is_action_pressed(&"menu")) \
			or (mode == "map" and event.is_action_pressed(&"map")) or (mode == "gear" and event.is_action_pressed(&"gear")) \
			or (mode == "journal" and event.is_action_pressed(&"journal")))):   # on a controller the d-pad opened it and steers it; B closes it
		get_viewport().set_input_as_handled()
		Audio.play("ui_back", -9.0)
		_back()
	elif mode == "map" and event.is_action_pressed(&"next_way"):
		get_viewport().set_input_as_handled()
		world_map.cycle(1)
	elif mode == "map" and event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_fast_travel()
	elif mode == "title" and _erase_pressed(event):
		_erase_slot(list.selected())
	elif mode == "shop" and event.is_action_pressed(&"menu"):
		get_viewport().set_input_as_handled()
		(list2 if list.list.has_focus() else list).focus()


## X or Delete on the keyboard, X on a controller.
func _erase_pressed(event: InputEvent) -> bool:
	var k := event as InputEventKey
	if k != null:
		return k.pressed and not k.echo and k.physical_keycode in [KEY_X, KEY_DELETE]
	var b := event as InputEventJoypadButton
	return b != null and b.pressed and b.button_index == JOY_BUTTON_X


# ------------------------------------------------------------------ list screens

func _entry(text: String, fn: Callable, icon: Texture2D = null, disabled := false, tint := Color.WHITE) -> Dictionary:
	return {"text": text, "call": fn, "icon": icon, "disabled": disabled, "tint": tint}


func _fill() -> void:
	# wide enough for what each list has to say
	list.list.custom_minimum_size.x = {"cook": 300, "upgrade": 310, "camp": 230, "memories": 230, "pause": 170, "controls": 250, "settings": 230, "keys": 230}.get(mode, 190)
	match mode:
		"title":
			var e: Array = []
			for i in Game.SLOTS:
				var d := Game.read_slot(i)
				var text := "Slot %d   New journey" % (i + 1)
				if not d.is_empty():
					var secs := int(d.get("playtime", 0.0))
					@warning_ignore("integer_division")
					# who it is on that road, as far as that save knows; and how many months have moved on
					var flags: Dictionary = d.get("flags", {})
					var freed := 0
					for k: String in Story.TWELVE:
						if flags.get("boss_" + k, false):
							freed += 1
					text = "Slot %d   %s   %s   %d/12   %d:%02d" % [i + 1, "Ysmay" if flags.get("year_turned", false) else "A knight",
						DB.area(d.get("area", Game.START_AREA)).get("title", "?"), freed, secs / 3600, (secs / 60) % 60]
				if i == _confirm_erase:
					text = "Slot %d   Press X again to erase" % (i + 1)
				e.append(_entry(text, func() -> void: start_requested.emit(i)))
			e.append(_entry("Quit", func() -> void: get_tree().quit()))
			list.show_entries("", e, "")
			title_screen.erase = _confirm_erase
			title_screen.refresh()
		"pause":
			list.show_entries("Paused", [
				_entry("Resume", func() -> void: _set_mode("")),
				_entry("Memories", func() -> void: _open("memories")),
				_entry("Settings", func() -> void: _open("settings")),
				_entry("Controls", func() -> void: _open("controls")),
				_entry("Save and quit to title", func() -> void: Events.quit_to_title.emit()),
				_entry("Quit game", _quit_game),
			], "Autosaves when you change
areas and when you rest.")
		"controls":
			var k := func(action: StringName) -> String: return "[%s]" % Settings.label(action)
			list.show_entries("Controls", [_entry("Back", func() -> void: _open("pause"))], "\n".join(PackedStringArray([
				"%s %s move   %s jump" % [k.call(&"move_left"), k.call(&"move_right"), k.call(&"jump")],
				"%s roll, hold on to run   %s run" % [k.call(&"dodge"), k.call(&"sprint")],
				"%s sword   %s spell   %s use or talk" % [k.call(&"attack"), k.call(&"cast"), k.call(&"interact")],
				"%s bow   %s make arrows   %s quick item" % [k.call(&"bow"), k.call(&"craft"), k.call(&"quick")],
				"%s horse   %s bell   %s sun" % [k.call(&"mount"), k.call(&"ability1"), k.call(&"ability2")],
				"%s pack   %s gear   %s map   %s journal" % [k.call(&"menu"), k.call(&"gear"), k.call(&"map"), k.call(&"journal")],
				"%s pause or back" % k.call(&"pause")])))
		"settings":
			var pct := func(key: String) -> String: return "%d%%" % roundi(float(Settings.value(key)) * 100.0)
			var onoff := func(key: String) -> String: return "On" if Settings.value(key) else "Off"
			var step := func(key: String) -> void:
				var v := float(Settings.value(key)) + 0.1
				Settings.set_value(key, 0.0 if v > 1.001 else snappedf(v, 0.1))
				_fill()
			var flip := func(key: String) -> void:
				Settings.set_value(key, not Settings.value(key))
				_fill()
			var harder := func() -> void:
				Settings.set_value("difficulty", (int(Settings.value("difficulty")) + 1) % 3)
				_fill()
			list.show_entries("Settings", [
				_entry("Fullscreen   %s" % onoff.call("fullscreen"), flip.bind("fullscreen")),
				_entry("Music   %s" % pct.call("music"), step.bind("music")),
				_entry("Sound   %s" % pct.call("sound"), step.bind("sound")),
				_entry("Difficulty   %s" % Settings.DIFFICULTY[int(Settings.value("difficulty"))], harder),
				_entry("Damage numbers   %s" % onoff.call("numbers"), flip.bind("numbers")),
				_entry("Screen shake   %s" % onoff.call("shake"), flip.bind("shake")),
				_entry("Hints   %s" % onoff.call("tips"), flip.bind("tips")),
				_entry("Keys", func() -> void: _open("keys")),
				_entry("Back", func() -> void: _open("pause")),
			], "W/S choose   E change   Esc back\nGentle: you take less and hit harder. Hard: the reverse.")
		"keys":
			var rows: Array = []
			for row: Array in Settings.REBINDABLE:
				var action: StringName = row[0]
				var shown := "press a key..." if _rebinding == action else Settings.key_name(Settings.key_of(action))
				rows.append(_entry("%s   %s" % [row[1], shown], func() -> void:
					_rebinding = action
					_fill()))
			rows.append(_entry("Reset to the usual keys", func() -> void:
				Settings.reset_keys()
				_fill()))
			rows.append(_entry("Back", func() -> void: _open("settings")))
			list.show_entries("Keys", rows, "E change   Esc back" if _rebinding == &"" else "Press the new key   Esc keeps the old one")
		"memories":
			# every cutscene this save has seen, in the order the story tells them
			var seen: Array = [_entry("What you know so far", _recap)]
			for id: String in Cutscenes.TITLES:
				if Game.flag("cut_" + id):
					seen.append(_entry(Cutscenes.TITLES[id], _rewatch.bind(id)))
			seen.append(_entry("Back", func() -> void: _open("pause")))
			var found := Story.reads_found()
			list.show_entries("Memories", seen, "%s
Things found along the way: %d of %d." % ["What has come back to you so far." if seen.size() > 2 else "Nothing yet.", found.x, found.y])
		"camp":
			list.show_entries("Campfire", [
				_entry("Rest   (heal, save, enemies return)", _rest),
				_entry("Cook", func() -> void: _open("cook")),
				_entry("Send your companion home", func() -> void:
					Companion.dismiss()
					Events.toast.emit("It goes, looking back twice.")
					_fill(), null, str(Game.data.get("pet", "")) == ""),
				_entry("Leave", func() -> void: _set_mode("")),
			], "W/S choose   E pick   Esc leave")
		"cook":
			var e: Array = []
			for result: String in DB.RECIPES:
				var needs: Dictionary = DB.RECIPES[result]
				var parts: Array[String] = []
				for id: String in needs:
					parts.append("%s %d/%d" % [DB.item_name(id), Inv.count(id), int(needs[id])])
				var cook := func() -> void:
					Inv.remove_all(needs)
					Inv.add(result, 1)
					Events.toast.emit("Cooked " + DB.item_name(result))
					_fill()
				e.append(_entry("%s   (%s)" % [DB.item_name(result), ", ".join(parts)], cook, Art.item_icon(result), not Inv.has_all(needs)))
			e.append(_entry("Back", func() -> void: _open("camp")))
			list.show_entries("Cook", e, "W/S choose   E cook   Esc back")
		"shop":
			var shop: Dictionary = DB.SHOPS[_shop]
			var coins := int(Game.data.coins)
			var buy: Array = []
			for id: String in shop.stock:
				var def := DB.item(id)
				var price := int(def.price)
				var area_map: String = def.get("map", "")
				if area_map != "" and Game.map_full(area_map):
					buy.append(_entry("%s   (charted)" % def.name, Callable(), Art.item_icon(id), true, Art.item_tint(id)))
					continue
				var purchase := func() -> void:
					Game.add_coins(-price)
					if area_map != "":
						Game.reveal_area(area_map)
						Events.toast.emit("%s charted. Press %s to read it." % [DB.area(area_map).title, Settings.label(&"map")])
					elif DB.is_gear(id):
						Gear.add(id)
					else:
						Inv.add(id, 1)
					_fill()
				buy.append(_entry("%s   %dc" % [def.name, price], purchase, Art.item_icon(id), coins < price, Art.item_tint(id)))
			buy.append(_entry("Leave", func() -> void: _set_mode("")))
			list.show_entries(shop.title, buy, "%d coins   E buy   A/D switch list" % coins)
			var sell: Array = []
			var seen := {}
			for s: Variant in Inv.slots():
				if s == null or seen.has(s.id) or not DB.item(s.id).has("price"):
					continue
				seen[s.id] = true
				var id: String = s.id
				@warning_ignore("integer_division")
				var price := maxi(1, int(DB.item(id).price) / 2)
				var sale := func() -> void:
					Inv.remove(id, 1)
					Game.add_coins(price)
					_fill()
				sell.append(_entry("%s x%d   %dc" % [DB.item_name(id), Inv.count(id), price], sale, Art.item_icon(id), false, Art.item_tint(id)))
			list2.show_entries("Sell", sell, "" if not sell.is_empty() else "Nothing to sell.")
		"upgrade":
			var e: Array = []
			var coins := int(Game.data.coins)
			# every equipped piece can be improved five times, +10% to its stats each time
			for slot: String in GearDB.SLOTS:
				var inst := Gear.equipped(slot)
				if inst.is_empty():
					continue
				var d := Gear.item(inst)
				var lvl := int(inst.lvl)
				if lvl >= GearDB.MAX_LEVEL:
					e.append(_entry("%s   (max)" % Gear.label(inst), Callable(), Art.icon(d.icon), true, Color(d.tint)))
					continue
				var cost := Gear.upgrade_cost(inst)
				var ok := coins >= int(cost.coins) and Inv.has_all(cost.mats)
				var improve := func() -> void:
					Game.add_coins(-int(cost.coins))
					Inv.remove_all(cost.mats)
					inst.lvl = lvl + 1
					Events.gear_changed.emit()
					Events.toast.emit("%s improved" % Gear.label(inst))
					_fill()
				e.append(_entry("%s > +%d   %dc, Scrap %d/%d" % [Gear.label(inst), lvl + 1, int(cost.coins), Inv.count("scrap"), int(cost.mats.scrap)],
					improve, Art.icon(d.icon), not ok, Color(d.tint)))
			for id: String in DB.UPGRADES:
				var u: Dictionary = DB.UPGRADES[id]
				var lvl := Game.upgrade(id)
				if lvl >= int(u.max):
					e.append(_entry("%s Lv%d   (max)" % [u.name, lvl], Callable(), Art.icon(u.icon), true))
					continue
				var cost := DB.upgrade_cost(id, lvl)
				var parts: Array[String] = ["%dc" % int(cost.coins)]
				for m: String in cost.mats:
					parts.append("%s %d/%d" % [DB.item_name(m), Inv.count(m), int(cost.mats[m])])
				var ok := coins >= int(cost.coins) and Inv.has_all(cost.mats)
				var train := func() -> void:
					Game.add_coins(-int(cost.coins))
					Inv.remove_all(cost.mats)
					Game.data.upgrades[id] = lvl + 1
					Events.upgrades_changed.emit()
					Events.toast.emit("%s improved: %s" % [u.name, u.desc])
					_fill()
				e.append(_entry("%s Lv%d > %d   %s" % [u.name, lvl, lvl + 1, ", ".join(parts)], train, Art.icon(u.icon), not ok))
			e.append(_entry("Leave", func() -> void: _set_mode("")))
			list.show_entries("The Forge", e, "%d coins   E improve   Esc leave" % coins + "\nEach level adds 10% to a piece.\nIron Scrap drops from armed enemies.")
	if _row.visible:
		_row.reset_size()
		_row.position.x = roundf((VIEW.x - _row.size.x) * 0.5)


## Using an attuned waystone opens the map with another waystone already picked.
func _on_waystone(way_id: String) -> void:
	_set_mode("map")
	world_map.cycle(1, way_id)


## Travels to the waystone picked on the map. Works from anywhere except inside a boss arena.
func _fast_travel() -> void:
	var way := world_map.selected_way()
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if way.is_empty() or p == null or p.area == null or p.health.is_dead():
		return
	if p.area.def.get("arena", false):
		Events.toast.emit("No waystone answers from in here")
		return
	_set_mode("")
	Events.toast.emit("The waystone carries you to %s" % way.title)
	Events.area_exit_requested.emit(way.area, "way:" + str(way.id))


func _quit_game() -> void:
	Game.stop()
	get_tree().quit()


func _rest() -> void:
	_set_mode("")
	Events.rest_requested.emit(_camp_id)


func _on_campfire(camp: Node) -> void:
	_camp_id = (camp as Campfire).camp_id
	_open("camp")


func _open_shop(shop_id: String) -> void:
	_shop = shop_id
	_open("shop")


func _erase_slot(i: int) -> void:
	if i < 0 or i >= Game.SLOTS or Game.read_slot(i).is_empty():
		return
	if _confirm_erase == i:
		Game.erase(i)
		_confirm_erase = -1
	else:
		_confirm_erase = i
	_fill()
