class_name TitleScreen
extends Control
## The title page: the game's name in gold over the meadow at dusk, three saves laid out as bound
## leaves, and the keys along the foot. The choosing itself is still done by the menu list (which
## is kept out of sight); this draws what is chosen and passes clicks on to it.

const CARD_W := 264.0
const CARD_H := 31.0
const CARD_X := 108.0
const CARD_Y := 100.0
const CARD_STEP := 35.0
const NUMERALS := ["I", "II", "III", "IV", "V"]

var list: MenuList            ## the list that holds the entries and the selection
var erase := -1               ## the slot waiting to be erased, if any
var _t := 0.0
var _card: StyleBoxTexture
var _card_sel: StyleBoxTexture
var _slots: Array = []        ## what is in each save, read when the page opens


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_card = UiTheme.patch("card", [8, 8, 8, 8], 0, 2, false)
	_card_sel = UiTheme.patch("card_sel", [8, 8, 8, 8], 0, 2, false)


## Reads the saves again (after one is started, erased, or the page is opened).
func refresh() -> void:
	_slots = []
	for i in Game.SLOTS:
		_slots.append(Game.read_slot(i))
	queue_redraw()


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_t += delta
		queue_redraw()


func _rect(i: int) -> Rect2:
	if i < Game.SLOTS:
		return Rect2(CARD_X, CARD_Y + i * CARD_STEP, CARD_W, CARD_H)
	return Rect2(240.0 - 44.0, CARD_Y + Game.SLOTS * CARD_STEP + 2.0, 88, 19)   # Quit


func _draw() -> void:
	# dusk gathered at the head and the foot of the page, so the name and the keys read
	for k in 12:
		draw_rect(Rect2(0, k * 7.0, 480, 7), Color(0.01, 0.05, 0.13, 0.62 * (1.0 - k / 12.0)))
		draw_rect(Rect2(0, 270.0 - (k + 1) * 5.0, 480, 5), Color(0.01, 0.05, 0.13, 0.7 * (1.0 - k / 12.0)))
	# a few sparks going up from the fire
	for k in 14:
		var u := fmod(_t * (0.05 + (k % 5) * 0.012) + k * 0.173, 1.0)
		var x := 120.0 + fmod(k * 97.0, 240.0) + sin(_t * 0.7 + k) * 6.0
		draw_rect(Rect2(roundf(x), roundf(250.0 - u * 190.0), 1, 1), Color(1.0, 0.87, 0.37, (1.0 - u) * 0.7))
	var logo := UiTheme.tex("logo")
	if logo != null:
		draw_texture(logo, Vector2(roundf(240.0 - logo.get_width() * 0.5), 18.0 + roundf(sin(_t * 0.8) * 1.0)))
	var sel := list.selected() if list != null else 0
	for i in Game.SLOTS:
		_draw_save(i, i == sel)
	# quit
	var q := _rect(Game.SLOTS)
	draw_style_box(_card_sel if sel == Game.SLOTS else _card, q)
	var qw := UiTheme.dwidth("head", "Quit")
	UiTheme.dtext(self, "head", Vector2(roundf(q.position.x + (q.size.x - qw) * 0.5), q.position.y + 13), "Quit", UiTheme.GOLD if sel == Game.SLOTS else UiTheme.CREAM)
	# the pointer
	var r := _rect(sel)
	draw_texture(UiTheme.tex("cursor"), Vector2(r.position.x - 12.0 + roundf(absf(sin(_t * 4.0)) * 2.0), roundf(r.position.y + r.size.y * 0.5) - 4.0))
	# keys
	var hint := "W/S choose   E start   X erase a save"
	var hw := UiTheme.hints(self, Vector2.ZERO, hint, UiTheme.DIM, true).x
	UiTheme.hints(self, Vector2(roundf(240.0 - hw * 0.5), 252), hint, Color("c2d9fa"))


func _draw_save(i: int, chosen: bool) -> void:
	var r := _rect(i)
	draw_style_box(_card_sel if chosen else _card, r)
	var d: Dictionary = _slots[i] if i < _slots.size() else {}
	var dim := 1.0 if chosen else 0.72
	# its number, in capitals, in a well at the left
	var num: String = NUMERALS[i]
	var nw := UiTheme.dwidth("title", num)
	draw_string(UiTheme.display("title"), Vector2(roundf(r.position.x + 20.0 - nw * 0.5), r.position.y + 22), num, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.dsize("title"), Color(1, 1, 1, dim))
	draw_rect(Rect2(r.position.x + 39, r.position.y + 6, 1, r.size.y - 12), Color(UiTheme.BRASS, 0.55))
	draw_rect(Rect2(r.position.x + 40, r.position.y + 6, 1, r.size.y - 12), Color(UiTheme.INK, 0.6))
	var x := r.position.x + 48.0
	if i == erase:
		UiTheme.text(self, Vector2(x, r.position.y + 19), "Press X again to erase this save", UiTheme.RED)
		return
	if d.is_empty():
		UiTheme.text(self, Vector2(x, r.position.y + 19), "Begin a new journey", Color(UiTheme.CREAM, dim))
		return
	var flags: Dictionary = d.get("flags", {})
	var who := "Ysmay" if flags.get("year_turned", false) else "A knight"
	var where: String = DB.area(d.get("area", Game.START_AREA)).get("title", "?")
	UiTheme.text(self, Vector2(x, r.position.y + 13), who, Color(UiTheme.GOLD, dim))
	UiTheme.text(self, Vector2(x + UiTheme.width(who) + 8.0, r.position.y + 13), where, Color(UiTheme.CREAM, dim))
	# twelve pips: the months that have moved on in this save
	for k in Story.TWELVE.size():
		var on: bool = flags.get("boss_" + Story.TWELVE[k], false)
		draw_texture(UiTheme.tex("pip_on" if on else "pip_off"), Vector2(x + k * 8.0, r.position.y + 18), Color(1, 1, 1, dim))
	var secs := int(d.get("playtime", 0.0))
	@warning_ignore("integer_division")
	var time := "%d:%02d" % [secs / 3600, (secs / 60) % 60]
	UiTheme.text(self, Vector2(r.end.x - 10.0 - UiTheme.width(time), r.position.y + 25), time, Color(UiTheme.DIM, dim))
	var day := "Day %d" % int(d.get("day", 1))
	UiTheme.text(self, Vector2(r.end.x - 10.0 - UiTheme.width(day), r.position.y + 13), day, Color(UiTheme.DIM, dim))


func _gui_input(event: InputEvent) -> void:
	if list == null:
		return
	var m := event as InputEventMouse
	if m == null:
		return
	for i in Game.SLOTS + 1:
		if _rect(i).has_point(m.position):
			if list.selected() != i:
				list.list.select(i)
			var b := event as InputEventMouseButton
			if b != null and b.pressed and b.button_index == MOUSE_BUTTON_LEFT:
				list._pick(i)
			accept_event()
			return
