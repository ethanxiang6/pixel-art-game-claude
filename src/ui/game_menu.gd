class_name GameMenu
extends Control
## The Tab screen: inventory grid on the left, quest log on the right.
## E / click uses an item, Q / right-click assigns it to the quick slot.

const COLS := 8
const CELL := 22

var _sel := 0
var _grid := Control.new()
var _coins := Label.new()
var _name := Label.new()
var _detail := Label.new()
var _keys := MenuList.Hints.new()
var _quests := RichTextLabel.new()
var _arrows := Label.new()


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var left := PanelContainer.new()
	left.position = Vector2(10, 14)
	left.size = Vector2(COLS * CELL + 20, 242)
	add_child(left)
	var lv := VBoxContainer.new()
	left.add_child(lv)
	# the head: "Pack", and what is in the purse
	var head := HBoxContainer.new()
	lv.add_child(head)
	head.add_child(UiTheme.heading("Pack"))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(gap)
	var coin := TextureRect.new()
	coin.texture = Art.icon("coin")
	coin.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	coin.custom_minimum_size = Vector2(16, 12)
	head.add_child(coin)
	_coins.add_theme_color_override(&"font_color", UiTheme.GOLD)
	head.add_child(_coins)
	lv.add_child(UiRule.new())
	_grid.custom_minimum_size = Vector2(COLS * CELL, (Game.INV_SIZE / COLS) * CELL)
	_grid.draw.connect(_draw_grid)
	_grid.gui_input.connect(_grid_input)
	lv.add_child(_grid)
	lv.add_child(UiRule.new(false))
	_name.add_theme_color_override(&"font_color", UiTheme.GOLD)
	lv.add_child(_name)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.custom_minimum_size = Vector2(COLS * CELL, 38)
	_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	lv.add_child(_detail)
	_arrows.add_theme_color_override(&"font_color", UiTheme.DIM)
	lv.add_child(_arrows)
	lv.add_child(_keys)
	var right := PanelContainer.new()
	right.position = Vector2(212, 14)
	right.size = Vector2(258, 242)
	add_child(right)
	var rv := VBoxContainer.new()
	right.add_child(rv)
	var qh := UiTheme.heading("Quests")
	qh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(qh)
	rv.add_child(UiRule.new())
	_quests.bbcode_enabled = true
	_quests.fit_content = true
	_quests.scroll_active = false
	_quests.custom_minimum_size.x = 238
	_quests.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quests.add_theme_color_override(&"default_color", UiTheme.CREAM)
	rv.add_child(_quests)
	Events.inventory_changed.connect(refresh)
	Events.quest_changed.connect(func(_id: String) -> void: refresh())


func refresh() -> void:
	if not is_visible_in_tree() or not Game.playing:
		return
	_coins.text = str(int(Game.data.coins))
	var s: Variant = Inv.slots()[_sel]
	var keys := "[%s] craft 5 arrows   [%s] gear" % [Settings.label(&"craft"), Settings.label(&"gear")] + char(10) + "[%s] map   [%s] journal   [%s] close" % [Settings.label(&"map"), Settings.label(&"journal"), Settings.label(&"menu")]
	if s == null:
		_name.text = " "
		_detail.text = ""
	else:
		var def := DB.item(s.id)
		_name.text = "%s  x%d" % [def.name, int(s.n)]
		_detail.text = def.get("desc", "")
		if Inv.usable(s.id):
			keys = "E use   [%s] quick slot" % Settings.label(&"quick") + char(10) + keys
	if Inv.aside_total() > 0:
		keys = "Kept aside: %d. Make room and they come back." % Inv.aside_total() + char(10) + keys
	_keys.text = keys
	_arrows.text = "Arrows %d/%d" % [int(Game.data.arrows), Gear.arrow_cap()]
	var q: Array[String] = []
	var active := Quests.active_ids()
	if Quests.tracked in active:  # the one last worked on comes first
		active.erase(Quests.tracked)
		active.push_front(Quests.tracked)
	for id: String in active.slice(0, 6):
		q.append("[color=#fede5e]%s[/color]\n   [color=#c2d9fa]%s[/color]" % [DB.QUESTS[id].title, Quests.stage_text(id)])
	if active.size() > 6:
		q.append("[color=#7893a3]... and %d more[/color]" % (active.size() - 6))
	if active.is_empty():
		q.append("[color=#7893a3]Nothing under way.[/color]")
	q.append("")
	q.append("[color=#7893a3]Told: %d of %d      [J] the journal has every story[/color]" % [Quests.done_ids().size(), DB.QUESTS.size()])
	_quests.text = "
".join(q)
	_grid.queue_redraw()


func _cell_rect(i: int) -> Rect2:
	@warning_ignore("integer_division")
	return Rect2((i % COLS) * CELL + 1, (i / COLS) * CELL + 1, CELL - 2, CELL - 2)


func _draw_grid() -> void:
	var slots := Inv.slots()
	var slot_tex := UiTheme.tex("slot")
	for i in slots.size():
		var r := _cell_rect(i)
		_grid.draw_texture(slot_tex, r.position)
		var s: Variant = slots[i]
		if s == null:
			continue
		_grid.draw_texture(Art.item_icon(s.id), r.position + Vector2(2, 2), Art.item_tint(s.id))
		if int(s.n) > 1:
			var txt := str(int(s.n))
			UiTheme.text(_grid, r.position + Vector2(19.0 - UiTheme.width(txt), 19), txt)
		if s.id == Game.data.quick:   # a brass corner on the one set to the quick slot
			_grid.draw_colored_polygon(PackedVector2Array([r.position + Vector2(1, 1), r.position + Vector2(7, 1), r.position + Vector2(1, 7)]), UiTheme.GOLD)
			_grid.draw_line(r.position + Vector2(7, 1), r.position + Vector2(1, 7), UiTheme.INK, 1.0)
	_grid.draw_texture(UiTheme.tex("slot_sel"), _cell_rect(_sel).position - Vector2(2, 2))


func _use() -> void:
	var s: Variant = Inv.slots()[_sel]
	if s != null and Inv.usable(s.id):
		if Inv.cooling > 0.0:
			Events.toast.emit("Too soon after the last one")
		Inv.use(s.id)
	refresh()


func _set_quick() -> void:
	var s: Variant = Inv.slots()[_sel]
	if s != null and Inv.usable(s.id):
		Game.data.quick = s.id
		Events.toast.emit("Quick item: " + DB.item_name(s.id))
	refresh()


func _grid_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouse
	if mouse == null:
		return
	var c := Vector2i(mouse.position / float(CELL))
	var i := c.y * COLS + c.x
	if c.x < 0 or c.x >= COLS or i < 0 or i >= Game.INV_SIZE:
		return
	if i != _sel:
		_sel = i
		refresh()
	var click := event as InputEventMouseButton
	if click != null and click.pressed:
		if click.button_index == MOUSE_BUTTON_LEFT:
			_use()
		elif click.button_index == MOUSE_BUTTON_RIGHT:
			_set_quick()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var step := 0
	if event.is_action_pressed(&"ui_left", true):
		step = -1
	elif event.is_action_pressed(&"ui_right", true):
		step = 1
	elif event.is_action_pressed(&"ui_up", true):
		step = -COLS
	elif event.is_action_pressed(&"ui_down", true):
		step = COLS
	if step != 0:
		_sel = posmod(_sel + step, Game.INV_SIZE)
		refresh()
	elif event.is_action_pressed(&"ui_accept"):
		_use()
	elif event.is_action_pressed(&"quick"):
		_set_quick()
	else:
		return
	get_viewport().set_input_as_handled()
