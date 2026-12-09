class_name DialogueBox
extends Control
## Bottom text box with a typewriter reveal and a choice list. Driven by the Dialogue autoload.
## Whoever is speaking has their name on a brass plate hung on the box's top edge; a line that is
## nobody's voice has none.

const SPEED := 70.0  ## characters per second
const BOX := Rect2(30, 198, 420, 64)

var _who := ""
var _text := Label.new()
var _choice_panel := PanelContainer.new()
var _choice_box := VBoxContainer.new()
var _choices: Array = []
var _sel := 0
var _shown := 0.0
var _t := 0.0
var _plate: StyleBoxTexture
var _over := Control.new()   ## the trimmings are drawn on this, above the panels


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate = UiTheme.patch("nameplate", [9, 0, 9, 0], 0, 0, false)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", UiTheme.patch("panel_talk", [14, 14, 14, 14], 10, 3))
	panel.position = BOX.position
	panel.size = BOX.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(398, 40)
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	panel.add_child(_text)
	_choice_panel.add_theme_stylebox_override(&"panel", UiTheme.panel_small())
	_choice_box.add_theme_constant_override(&"separation", 2)
	_choice_panel.add_child(_choice_box)
	add_child(_choice_panel)
	_over.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_over.bind(_over))
	add_child(_over)
	Dialogue.line.connect(_on_line)


func _on_line(who: String, text: String, choices: Array) -> void:
	_who = who
	_text.text = text
	_text.visible_characters = 0
	# telling, which is nobody's voice, is set a little dimmer than speech
	_text.add_theme_color_override(&"font_color", UiTheme.CREAM if who != "" else Color("c2d9fa"))
	_shown = 0.0
	_choices = choices
	_sel = 0
	for c in _choice_box.get_children():
		c.queue_free()
	for i in choices.size():
		var l := Label.new()
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		var hover := func() -> void:
			_sel = i
			_refresh()
		var click := func(ev: InputEvent) -> void:
			var b := ev as InputEventMouseButton
			if b != null and b.pressed and b.button_index == MOUSE_BUTTON_LEFT:
				Dialogue.choose(i)
		l.mouse_entered.connect(hover)
		l.gui_input.connect(click)
		_choice_box.add_child(l)
	_choice_panel.visible = false
	_refresh()
	_over.queue_redraw()


func _done() -> bool:
	return _text.visible_characters < 0 or _text.visible_characters >= _text.text.length()


func _refresh() -> void:
	var labels := _choice_box.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	for i in labels.size():
		var l := labels[i] as Label
		l.text = "    " + str(_choices[i])
		l.add_theme_color_override(&"font_color", UiTheme.GOLD if i == _sel else UiTheme.CREAM)
	_choice_panel.reset_size()
	_choice_panel.position = Vector2(450.0 - _choice_panel.size.x, 192.0 - _choice_panel.size.y)
	_over.queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	if not _done():
		_shown += delta * SPEED
		_text.visible_characters = int(_shown)
	var done := _done()
	if done and not _choices.is_empty() and not _choice_panel.visible:
		_choice_panel.visible = true
		_refresh()
	_over.queue_redraw()


## The name plate, the "there is more" mark and the pointer beside the chosen answer, drawn on a
## layer above the panels.
func _draw_over(ci: Control) -> void:
	if _who != "":
		var w := UiTheme.width(_who) + 22.0
		var at := BOX.position + Vector2(10, -9)
		ci.draw_style_box(_plate, Rect2(at, Vector2(w, 16)))
		UiTheme.text(ci, at + Vector2(11, 11), _who, UiTheme.GOLD)
	if _done() and _choices.is_empty():
		ci.draw_texture(UiTheme.tex("more"), BOX.end - Vector2(20, 13.0 - roundf(absf(sin(_t * 4.0)) * 2.0)))
	if _choice_panel.visible and not _choices.is_empty():
		var labels := _choice_box.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
		if _sel < labels.size():
			var l := labels[_sel] as Label
			ci.draw_texture(UiTheme.tex("cursor"), (l.global_position - global_position + Vector2(2.0 + roundf(absf(sin(_t * 5.0))), 1)).round())


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var mb := event as InputEventMouseButton
	var click := mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed(&"ui_accept") or (click and (_choices.is_empty() or not _done())):
		get_viewport().set_input_as_handled()
		if not _done():
			_text.visible_characters = -1
		elif _choices.is_empty():
			Dialogue.advance()
		else:
			Dialogue.choose(_sel)
	elif not _choices.is_empty() and (event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"ui_down")):
		get_viewport().set_input_as_handled()
		_sel = posmod(_sel + (1 if event.is_action_pressed(&"ui_down") else -1), _choices.size())
		_refresh()
