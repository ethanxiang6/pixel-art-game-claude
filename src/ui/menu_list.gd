class_name MenuList
extends PanelContainer
## A titled list of choices used by every menu. Navigate with W/S or the arrows, pick with E/Enter
## or a click. Each entry is {"text", "icon" (optional), "disabled" (optional), "call": Callable}.

## The foot of a list: what the keys do, drawn as keycaps.
class Hints extends Control:
	var text := "":
		set(v):
			text = v
			custom_minimum_size = UiTheme.hints(self, Vector2.ZERO, v, UiTheme.DIM, true) + Vector2(0, 5)
			queue_redraw()

	func _ready() -> void:
		Settings.device_changed.connect(func() -> void: text = text)   # measured and drawn again

	func _draw() -> void:
		UiTheme.rule(self, Rect2(0, 0, size.x, 2), false)
		UiTheme.hints(self, Vector2(0, 5), text)


## The head of a list: its name in display capitals over a rule.
class Head extends Control:
	var text := "":
		set(v):
			text = v
			custom_minimum_size = Vector2(UiTheme.dwidth("head", v) + 8.0, 21)
			queue_redraw()

	func _draw() -> void:
		var w := UiTheme.dwidth("head", text)
		UiTheme.dtext(self, "head", Vector2(roundf((size.x - w) * 0.5), 10), text, UiTheme.GOLD)
		UiTheme.rule(self, Rect2(0, 15, size.x, 2))


var title := Head.new()
var list := ItemList.new()
var hint := Hints.new()
var entries: Array = []
var max_rows := 9  ## longer lists scroll instead of growing


func _init() -> void:
	var v := VBoxContainer.new()
	add_child(v)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(title)
	list.auto_height = true
	list.allow_reselect = true
	list.fixed_icon_size = Vector2i(16, 16)
	list.custom_minimum_size.x = 190
	list.item_clicked.connect(_on_clicked)
	list.item_selected.connect(func(_i: int) -> void: Audio.play("ui_move", -10.0, 0.02))
	v.add_child(list)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(hint)


func show_entries(title_text: String, new_entries: Array, hint_text := "") -> void:
	var keep := selected()
	entries = new_entries
	title.text = title_text
	title.visible = title_text != ""
	hint.text = hint_text
	hint.visible = hint_text != ""
	list.clear()
	for e: Dictionary in entries:
		var i := list.add_item(e.text, e.get("icon", null))
		list.set_item_disabled(i, e.get("disabled", false))
		list.set_item_icon_modulate(i, e.get("tint", Color.WHITE))
	list.auto_height = entries.size() <= max_rows
	list.custom_minimum_size.y = 0.0 if list.auto_height else max_rows * 20.0
	if entries.is_empty():
		return
	var pick := clampi(keep, 0, entries.size() - 1)
	if list.is_item_disabled(pick):
		for i in entries.size():
			if not list.is_item_disabled(i):
				pick = i
				break
	if not list.is_item_disabled(pick):
		list.select(pick)


func selected() -> int:
	var s := list.get_selected_items()
	return s[0] if s.size() > 0 else -1


func focus() -> void:
	list.grab_focus()


func _on_clicked(i: int, _pos: Vector2, button: int) -> void:
	if button == MOUSE_BUTTON_LEFT:
		_pick(i)


func _pick(i: int) -> void:
	if i < 0 or i >= entries.size() or entries[i].get("disabled", false):
		return
	var c: Callable = entries[i].get("call", Callable())
	if c.is_valid():
		Audio.play("ui_pick", -8.0, 0.02)
		c.call()


func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and list.has_focus() and event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_pick(selected())
