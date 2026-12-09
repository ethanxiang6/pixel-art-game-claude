class_name EndCard
extends Control
## The last page, shown once the road has been walked to its end: the game's name, and what the
## walking of it came to. It closes on a key and the game goes on behind it.

const HOLD := 1.6   ## seconds before it can be closed, so a held key does not skip it

var _t := 0.0
var _rows: Array = []


func _ready() -> void:
	size = GameUI.VIEW
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	Settings.device_changed.connect(queue_redraw)


func open() -> void:
	_t = 0.0
	var secs := int(Game.now())
	var reads := Story.reads_found()
	@warning_ignore("integer_division")
	_rows = [
		["On the road", "%d:%02d" % [secs / 3600, (secs / 60) % 60]],
		["Keepers released", "%d of %d" % [Game.released(), Story.TWELVE.size()]],
		["Stories finished", "%d of %d" % [Quests.done_ids().size(), DB.QUESTS.size()]],
		["Things found and read", "%d of %d" % [reads.x, reads.y]],
		["Fires woken at", str(int(Game.data.get("deaths", 0)))],
	]
	queue_redraw()


func done() -> bool:
	return _t >= HOLD


func _process(delta: float) -> void:
	if visible:
		_t += delta
		queue_redraw()


func _draw() -> void:
	var a := clampf(_t / 0.8, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.09, a * 0.96))
	var logo := UiTheme.tex("logo")
	if logo != null:
		draw_texture(logo, Vector2(roundf(240.0 - logo.get_width() * 0.5), 22.0), Color(1, 1, 1, a))
	var end := "The End"
	UiTheme.dtext(self, "head", Vector2(roundf(240.0 - UiTheme.dwidth("head", end) * 0.5), 106), end, Color(UiTheme.GOLD, a))
	UiTheme.rule(self, Rect2(150, 114, 180, 2))
	# what it came to, one line at a time
	var y := 136.0
	for i in _rows.size():
		var ra := clampf((_t - 0.6 - i * 0.18) / 0.4, 0.0, 1.0)
		UiTheme.text(self, Vector2(150, y), _rows[i][0], Color(UiTheme.DIM, ra))
		var v: String = _rows[i][1]
		UiTheme.text(self, Vector2(330.0 - UiTheme.width(v), y), v, Color(UiTheme.CREAM, ra))
		y += 14.0
	var last := "The road is still there. It goes anywhere you like."
	var la := clampf((_t - HOLD) / 0.5, 0.0, 1.0)
	UiTheme.text(self, Vector2(roundf(240.0 - UiTheme.width(last) * 0.5), 222), last, Color(UiTheme.CREAM, la))
	if done():
		var hint := "E walk on"
		var hw := UiTheme.hints(self, Vector2.ZERO, hint, UiTheme.DIM, true).x
		UiTheme.hints(self, Vector2(roundf(240.0 - hw * 0.5), 244), hint)
