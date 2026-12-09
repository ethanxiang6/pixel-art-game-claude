class_name DialogueBox
extends CanvasLayer
## Undertale-style box: black fill, white border, one character at a time.
## Z / Enter finishes the current line instantly, or advances once it is fully shown.

signal started
signal finished

const CHAR_DELAY := 0.035
const SLOW_CHARS := ".!?"   ## these pause 6x longer
const MEDIUM_CHARS := ",;:" ## these pause 3x longer
const PREFIX := "* "

var active := false

var _lines := PackedStringArray()
var _index := 0
var _timer := 0.0
var _typing := false

@onready var _text: Label = $Box/Text
@onready var _arrow: Polygon2D = $Box/Arrow
@onready var _blip: AudioStreamPlayer = $Blip


func _ready() -> void:
	_text.add_theme_font_override("font", AssetGenerator.get_font())
	_text.add_theme_font_size_override("font_size", PixelFont.SIZE)
	_text.add_theme_color_override("font_color", Color.WHITE)
	_blip.stream = AssetGenerator.get_blip()
	hide()


func start(lines: PackedStringArray) -> void:
	if active or lines.is_empty():
		return
	_lines = lines
	_index = 0
	active = true
	show()
	started.emit()
	_show_line()


func _process(delta: float) -> void:
	if not active:
		return
	if _typing:
		_timer -= delta
		while _typing and _timer <= 0.0:
			_reveal_next()
	else:
		_arrow.visible = int(Time.get_ticks_msec() / 400.0) % 2 == 0


## _input runs before the player's _unhandled_input, so the press that closes a
## dialogue can never also start a new one.
func _input(event: InputEvent) -> void:
	if not active or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	if _typing:
		_text.visible_characters = -1
		_typing = false
		_arrow.show()
	else:
		_next_line()


func _show_line() -> void:
	_text.text = PREFIX + _lines[_index]
	_text.visible_characters = 0
	_timer = 0.0
	_typing = true
	_arrow.hide()


func _reveal_next() -> void:
	_text.visible_characters += 1
	var shown := _text.visible_characters
	var ch := _text.text[shown - 1]
	if ch != " ":
		_blip.play()
	_timer += CHAR_DELAY * _pause_factor(ch)
	if shown >= _text.text.length():
		_typing = false
		_text.visible_characters = -1


func _pause_factor(ch: String) -> float:
	if ch in SLOW_CHARS:
		return 6.0
	if ch in MEDIUM_CHARS:
		return 3.0
	return 1.0


func _next_line() -> void:
	_index += 1
	if _index < _lines.size():
		_show_line()
		return
	active = false
	hide()
	finished.emit()
