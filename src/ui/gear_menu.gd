class_name GearMenu
extends Control
## The [G] gear screen: equipped slots on the left, the pieces you own for the chosen slot on the
## right, and your totals, active set bonus and relics underneath.

var slots := MenuList.new()
var owned := MenuList.new()
var _info := Label.new()
var _slot := "weapon"


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var row := HBoxContainer.new()
	row.position = Vector2(8, 4)
	add_child(row)
	slots.list.custom_minimum_size.x = 192
	owned.list.custom_minimum_size.x = 224
	owned.max_rows = 7
	row.add_child(slots)
	row.add_child(owned)
	slots.list.item_selected.connect(_on_slot_selected)
	slots.list.focus_neighbor_right = slots.list.get_path_to(owned.list)
	owned.list.focus_neighbor_left = owned.list.get_path_to(slots.list)
	var panel := PanelContainer.new()
	panel.position = Vector2(8, 198)
	panel.size = Vector2(464, 66)
	add_child(panel)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(444, 48)
	panel.add_child(_info)
	Events.gear_changed.connect(refresh)


func open() -> void:
	refresh()
	slots.focus()


func refresh() -> void:
	if not is_visible_in_tree() or not Game.playing:
		return
	var entries := []
	for slot: String in GearDB.SLOTS:
		var inst := Gear.equipped(slot)
		var text := "%s: %s" % [GearDB.SLOT_LABEL[slot], Gear.label(inst) if not inst.is_empty() else "-"]
		entries.append({"text": text, "call": owned.focus, "icon": Art.icon(Gear.item(inst).get("icon", "g_" + ("sword" if slot == "weapon" else slot))),
			"tint": Color(Gear.item(inst).tint) if not inst.is_empty() else Color(1, 1, 1, 0.25)})
	slots.show_entries("Equipped", entries, "E choose   A/D switch list   [%s] close" % Settings.label(&"gear"))
	_fill_owned()
	var s := Gear.stats()
	var lines: Array[String] = [
		"Attack %d   Bow %d   Defence %d   Health +%d   Arrows %d/%d" % [roundi(s.atk), roundi(s.bow), roundi(s.def), roundi(s.hp), int(Game.data.arrows), Gear.arrow_cap()],
		("Set: %s  -  %s" % [s.set, s.set_text]) if s.set != "" else "Set: none. Wear four pieces of one set for its bonus; boss armour fits any set.",
	]
	var relics: Array[String] = []
	for id: String in GearDB.RELICS:
		if Gear.relic(id):
			relics.append(GearDB.RELICS[id][0])
	lines.append("Relics: " + (", ".join(relics) if not relics.is_empty() else "none"))
	lines.append("R draws or stows the bow.  C makes 5 arrows from 1 stick and 1 gravel.")
	_info.text = "\n".join(lines)


func _on_slot_selected(i: int) -> void:
	_slot = GearDB.SLOTS[i]
	_fill_owned()


func _stat_text(d: Dictionary, inst: Dictionary) -> String:
	var m := 1.0 + 0.1 * int(inst.get("lvl", 0))
	match d.slot:
		"weapon":
			return "atk %d" % roundi(float(d.atk) * m)
		"bow":
			return "dmg %d" % roundi(float(d.atk) * m)
	return "def %d" % roundi(float(d.get("def", 0)) * m)


func _fill_owned() -> void:
	var entries := []
	if not Gear.equipped(_slot).is_empty():
		entries.append({"text": "(unequip)", "call": Gear.unequip.bind(_slot)})
	var gear: Array = Game.data.gear
	for i in gear.size():
		var d := Gear.item(gear[i])
		if d.get("slot", "") != _slot:
			continue
		entries.append({"text": "%s  %s" % [Gear.label(gear[i]), _stat_text(d, gear[i])], "call": Gear.equip.bind(i),
			"icon": Art.icon(d.icon), "tint": Color(d.tint)})
	owned.show_entries(GearDB.SLOT_LABEL[_slot], entries, "" if not entries.is_empty() else "Nothing else for this slot.")
