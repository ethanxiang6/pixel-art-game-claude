class_name CutscenePlayer
extends Control
## Plays one of the story's cutscenes (data/cutscenes.gd): a painted still drifting slowly behind a
## band of text that writes itself out a line at a time. Any confirm key or a click moves on;
## holding Esc skips the whole thing.

signal finished(id: String)

const TYPE_SPEED := 46.0     ## characters a second
const SKIP_HOLD := 0.7
const PAGE := Vector2(480, 170)

var id := ""
var _shots: Array = []
var _shot := 0
var _line := 0
var _chars := 0.0
var _skip := 0.0
var _t := 0.0
var _fade := 1.0            ## the panel fading up at the start of each shot
var _view := Control.new()
var _image := TextureRect.new()
var _text := Label.new()
var _hint := Label.new()
var _title := Label.new()


func _ready() -> void:
	position = Vector2.ZERO
	size = GameUI.VIEW
	mouse_filter = MOUSE_FILTER_IGNORE
	var black := ColorRect.new()
	black.color = Color("031a39").darkened(0.6)
	black.position = Vector2.ZERO
	black.size = GameUI.VIEW
	black.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(black)
	_view.position = Vector2(0, 22)
	_view.size = PAGE
	_view.clip_contents = true
	_view.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_view)
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_SCALE
	_image.size = Vector2(480, 200)   # the panels are 960x400, drawn at screen density
	_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_image.mouse_filter = MOUSE_FILTER_IGNORE
	_view.add_child(_image)
	_title.position = Vector2(0, 4)
	_title.size = Vector2(480, 14)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_override(&"font", UiTheme.display("head"))
	_title.add_theme_font_size_override(&"font_size", UiTheme.dsize("head"))
	_title.add_theme_color_override(&"font_color", UiTheme.GOLD)
	add_child(_title)
	var trim := Control.new()   # brass rules above and below the picture, and the keys at the foot
	trim.position = Vector2.ZERO
	trim.size = GameUI.VIEW
	trim.mouse_filter = MOUSE_FILTER_IGNORE
	trim.draw.connect(func() -> void:
		for y: float in [20.0, 192.0]:
			trim.draw_rect(Rect2(0, y, 480, 1), UiTheme.BRASS_DARK)
			trim.draw_rect(Rect2(0, y + 1.0, 480, 1), UiTheme.BRASS)
			trim.draw_rect(Rect2(0, y + 2.0, 480, 1), UiTheme.INK)
			trim.draw_texture(UiTheme.tex("diamond"), Vector2(236, y - 3.0))
		var hint := "E next   Esc hold to skip"
		var hw := UiTheme.hints(trim, Vector2.ZERO, hint, UiTheme.DIM, true).x
		UiTheme.hints(trim, Vector2(472.0 - hw, 254), hint))
	add_child(trim)
	Settings.device_changed.connect(trim.queue_redraw)
	_text.position = Vector2(34, 204)
	_text.size = Vector2(412, 54)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	add_child(_text)
	_hint.position = Vector2(20, 256)
	_hint.size = Vector2(124, 10)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hint.add_theme_color_override(&"font_color", Color(1, 1, 1, 0.45))
	add_child(_hint)
	visible = false


func play(scene_id: String) -> void:
	id = scene_id
	_shots = Cutscenes.SCENES.get(scene_id, [])
	_title.text = Cutscenes.TITLES.get(scene_id, "")
	Audio.story()
	_skip = 0.0
	visible = true
	if _shots.is_empty():
		_end()
		return
	_show(0)


func _show(i: int) -> void:
	_shot = i
	_line = 0
	_chars = 0.0
	_t = 0.0
	_fade = 0.0
	_image.texture = Art.tex("scenes/%s.png" % _shots[i][0])
	_image.position = Vector2.ZERO
	_refresh()


func _refresh() -> void:
	var lines: Array = _shots[_shot][1]
	_text.text = lines[_line]
	_text.visible_characters = int(_chars)


## A confirm press: finish writing the line, or go on to the next line, shot, or the end.
func advance() -> void:
	if not visible:
		return
	var lines: Array = _shots[_shot][1]
	if int(_chars) < (lines[_line] as String).length():
		_chars = 9999.0
		_text.visible_characters = -1
		return
	if _line + 1 < lines.size():
		_line += 1
		_chars = 0.0
		_refresh()
	elif _shot + 1 < _shots.size():
		_show(_shot + 1)
	else:
		_end()


func _end() -> void:
	visible = false
	finished.emit(id)


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	_fade = minf(1.0, _fade + delta * 1.6)
	_image.modulate = Color(_fade, _fade, _fade)
	# the page drifts: thirty pixels of it are below the frame at the start
	_image.position.y = -minf(30.0, _t * 2.2)
	_chars += delta * TYPE_SPEED
	_text.visible_characters = int(_chars) if int(_chars) < _text.text.length() else -1
	if Input.is_action_pressed(&"ui_cancel"):
		_skip += delta
		if _skip >= SKIP_HOLD:
			_end()
			return
	else:
		_skip = 0.0
	_hint.text = "skipping..." if _skip > 0.1 else ""
