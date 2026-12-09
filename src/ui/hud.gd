class_name Hud
extends Control
## What is on screen while you play: the knight's medallion and three bars, coins and the hour,
## the quest being followed, the quick item and arrows, toasts, the name of a place as you come
## into it, the key to press at whatever you are standing by, and a great beast's bar.

const HP := Color("b63a49")
const STAMINA := Color("68d081")
const MANA := Color("418dc1")
const TRAIL := Color("fbf7ee")

var _toasts := VBoxContainer.new()
var _focus: Interactable
var _boss: Boss
var _title := ""
var _title_a := 0.0      ## how much of the place name is showing
var _hp_trail := 1.0     ## where health was a moment ago, catching up: the white of a wound
var _boss_trail := 1.0
var _t := 0.0
var _plaque: StyleBoxTexture
var _toast_box: StyleBoxTexture
var talking := false     ## a conversation has the foot of the screen: the belt stays out of its way
var _fallen := false     ## he is down: the screen darkens until he wakes
var _fall_a := 0.0
var _boss_in := 0.0      ## a great beast's bar slides down into place as the fight begins
var _saved_t := 0.0
var _tip := ""           ## the hint on screen, if any
var _tip_t := 0.0
var _tip_wait := 2.0     ## time until the next one may be looked for
var _played := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plaque = UiTheme.patch("plaque", [5, 5, 5, 5], 0, 0, false)
	_toast_box = UiTheme.patch("plaque", [5, 5, 5, 5], 0, 0, false)
	_toast_box.content_margin_left = 7
	_toast_box.content_margin_right = 6
	_toast_box.content_margin_top = 1
	_toast_box.content_margin_bottom = 2
	_toasts.position = Vector2(6, 40)
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.add_theme_constant_override(&"separation", 2)
	add_child(_toasts)
	Events.toast.connect(_on_toast)
	Events.area_entered.connect(_on_area)
	Events.focus_changed.connect(func(t: Node) -> void: _focus = t as Interactable)
	Events.boss_started.connect(func(b: Node) -> void:
		_boss = b as Boss
		_boss_trail = 1.0
		_boss_in = 0.0)
	Events.player_died.connect(func() -> void: _fallen = true)
	Events.area_entered.connect(func(_i: String, _n: String) -> void: _fallen = false)
	Events.saved.connect(func() -> void: _saved_t = 1.8)


func _process(delta: float) -> void:
	_t += delta
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if p != null:
		var now := float(p.health.hp) / maxf(1.0, p.health.max_hp)
		_hp_trail = now if now > _hp_trail else move_toward(_hp_trail, now, delta * 0.45)
	_toasts.position.y = 48.0 if _boss_up() else 40.0   # clear of a great beast's bar
	_fall_a = move_toward(_fall_a, 1.0 if _fallen else 0.0, delta * (1.1 if _fallen else 2.0))
	_boss_in = move_toward(_boss_in, 1.0 if _boss_up() else 0.0, delta * 2.2)
	_saved_t = maxf(0.0, _saved_t - delta)
	_tip_t = maxf(0.0, _tip_t - delta) if p != null else 0.0   # a hint does not outlive the game it was given in
	_tip_wait -= delta
	if p != null and visible and _tip_t <= 0.0 and _tip_wait <= 0.0:
		_played += 0.5
		_tip_wait = 0.5
		_tip_check(p)
	if is_instance_valid(_boss) and not _boss.dead:
		var bnow := float(_boss.health.hp) / maxf(1.0, _boss.health.max_hp)
		_boss_trail = bnow if bnow > _boss_trail else move_toward(_boss_trail, bnow, delta * 0.3)
	queue_redraw()


# ------------------------------------------------------------------ pieces

## A bar in a brass-capped trough: the fill has a light along its top and a shade along its foot,
## and anything just lost lingers behind it in white for a moment.
func _bar(frame: String, at: Vector2, width: float, frac: float, color: Color, trail := -1.0, ticks := 0.0) -> void:
	var t := UiTheme.tex(frame)
	var cap := 4.0 if frame == "bar" else 3.0
	UiTheme.frame3(self, t, at, width + cap * 2.0, cap)
	var h := t.get_height() - 4.0
	var inner := at + Vector2(cap, 2)
	if trail > frac:
		draw_rect(Rect2(inner, Vector2(roundf(width * clampf(trail, 0.0, 1.0)), h)), Color(TRAIL, 0.85))
	var fill := roundf(width * clampf(frac, 0.0, 1.0))
	if fill > 0.0:
		draw_rect(Rect2(inner, Vector2(fill, h)), color)
		draw_rect(Rect2(inner, Vector2(fill, 1)), color.lightened(0.45))
		if h > 3.0:
			draw_rect(Rect2(inner + Vector2(0, 1), Vector2(fill, 1)), color.lightened(0.2))
			draw_rect(Rect2(inner + Vector2(0, h - 2), Vector2(fill, 2)), color.darkened(0.25))
		else:
			draw_rect(Rect2(inner + Vector2(0, h - 1), Vector2(fill, 1)), color.darkened(0.25))
		draw_rect(Rect2(inner + Vector2(fill - 1, 0), Vector2(1, h)), color.lightened(0.6))   # the leading edge
	if ticks > 0.0:
		var x := ticks
		while x < width - 1.0:
			draw_rect(Rect2(inner + Vector2(roundf(x), 0), Vector2(1, h)), Color(UiTheme.INK, 0.45))
			x += ticks


func _plate(rect: Rect2) -> void:
	draw_style_box(_plaque, rect)


func _draw() -> void:
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if p == null:
		return
	var font := UiTheme.font()
	_draw_danger(p)
	_draw_vitals(p)
	_draw_purse(p, font)
	if not talking:
		_draw_belt(p)
	_draw_prompt()
	_draw_place()
	if _boss_up():
		draw_set_transform(Vector2(0, roundf((1.0 - ease(_boss_in, 0.3)) * -48.0)))
		_draw_boss_bar()
		draw_set_transform(Vector2.ZERO)
	_draw_saved()
	_draw_tip()
	_draw_fallen()


func _draw_vitals(p: Player) -> void:
	var hp := float(p.health.hp) / maxf(1.0, p.health.max_hp)
	# while a great beast's name is up, none of the three bars may run under it
	var room := 104.0
	if _boss_up():
		room = clampf(240.0 - UiTheme.dwidth("title", _boss.def.name) * 0.5 - 6.0 - 29.0 - 8.0, 48.0, 104.0)
	var hw := minf(clampf(p.health.max_hp * 0.6, 56.0, 104.0), room)
	var low := hp < 0.3 and hp > 0.0
	var col := HP.lightened(0.25 * (0.5 + 0.5 * sin(_t * 9.0))) if low else HP
	_bar("bar", Vector2(29, 7), hw, hp, col, _hp_trail, hw / maxf(1.0, p.health.max_hp / 25.0))
	var sw := minf(clampf(p.max_stamina * 0.6, 30.0, 100.0), room)
	_bar("bar_s", Vector2(29, 19), sw, p.stamina / p.max_stamina, STAMINA)
	if p.no_wind > 0.0:   # he wanted to do something and had no wind for it
		draw_rect(Rect2(32, 21, sw, 3), Color(UiTheme.RED, minf(1.0, p.no_wind * 2.2) * (0.5 + 0.5 * sin(_t * 30.0))))
	_bar("bar_s", Vector2(29, 26), minf(clampf(p.max_mana * 0.9, 30.0, 100.0), room), p.mana / p.max_mana, MANA)
	draw_texture(UiTheme.tex("emblem"), Vector2(3, 3))
	if low:   # the ring of the medallion beats red when there is not much left
		draw_arc(Vector2(18, 18), 14.0, 0.0, TAU, 24, Color(UiTheme.RED, 0.35 + 0.35 * sin(_t * 9.0)), 1.0)


func _draw_purse(_p: Player, font: Font) -> void:
	var fs := UiTheme.FONT_SIZE
	# coins
	var coins := str(int(Game.data.coins))
	var cw := font.get_string_size(coins, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r := Rect2(474.0 - cw - 24.0, 4, cw + 24.0, 16)
	_plate(r)
	draw_texture(Art.icon("coin"), r.position + Vector2(2, 0))
	UiTheme.text(self, Vector2(474.0 - cw - 4.0, 16), coins, UiTheme.GOLD)
	# the day and the hour, with the sun or the moon beside it
	var clock := "Day %d  %s" % [int(Game.data.day), Clock.text()]
	var tw := font.get_string_size(clock, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r2 := Rect2(474.0 - tw - 22.0, 22, tw + 22.0, 15)
	_plate(r2)
	var hour := fmod(float(Game.data.hour), 24.0)
	draw_texture(UiTheme.tex("sun" if hour >= 6.0 and hour < 19.0 else "moon"), r2.position + Vector2(4, 2))
	UiTheme.text(self, Vector2(474.0 - tw - 4.0, 33), clock, UiTheme.CREAM)
	# the quest last worked on, in two quiet lines under the clock (not while a great beast is up)
	var tq := Quests.tracked
	if tq != "" and Quests.state(tq) == "active" and not _boss_up():
		var lines: Array[String] = [DB.QUESTS[tq].title, Quests.stage_text(tq)]
		var widest := 0.0
		for i in 2:
			lines[i] = lines[i] if lines[i].length() <= 46 else lines[i].substr(0, 44) + ".."
			widest = maxf(widest, font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		_plate(Rect2(474.0 - widest - 21.0, 39, widest + 21.0, 29))
		draw_texture(UiTheme.tex("quest_mark"), Vector2(474.0 - widest - 16.0, 43))
		for i in 2:
			var lw := font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			UiTheme.text(self, Vector2(470.0 - lw, 51.0 + i * 12.0), lines[i], UiTheme.GOLD if i == 0 else UiTheme.CREAM)


func _draw_belt(p: Player) -> void:
	# quick item
	var at := Vector2(6, 245)
	draw_texture(UiTheme.tex("slot"), at)
	var quick: String = Game.data.quick
	if quick != "":
		var n := Inv.count(quick)
		draw_texture(Art.item_icon(quick), at + Vector2(2, 2), Art.item_tint(quick) if n > 0 else Color(1, 1, 1, 0.3))
		if Inv.cooling > 0.0:   # not yet: the slot is shaded, and clears from the top down
			var left := roundf(18.0 * Inv.cooling / Inv.COOLDOWN)
			draw_rect(Rect2(at + Vector2(2, 20.0 - left), Vector2(18, left)), Color(UiTheme.INK, 0.72))
		var txt := str(n)
		UiTheme.text(self, at + Vector2(19.0 - UiTheme.width(txt), 19), txt, UiTheme.CREAM if n > 0 else UiTheme.DIM)
	UiTheme.key(self, at + Vector2(-3, -6), Settings.label(&"quick"))
	# arrows: lit while the bow is drawn
	if not Gear.equipped("bow").is_empty():
		var a2 := Vector2(34, 245)
		draw_texture(UiTheme.tex("slot"), a2)
		if p.bow_mode:
			draw_texture(UiTheme.tex("slot_sel"), a2 - Vector2(2, 2))
		draw_texture(Art.icon("g_arrow"), a2 + Vector2(2, 2), UiTheme.GOLD if p.bow_mode else Color(1, 1, 1, 0.55))
		var arrows := "%d/%d" % [int(Game.data.arrows), Gear.arrow_cap()]
		UiTheme.text(self, a2 + Vector2(24, 14), arrows, UiTheme.CREAM if p.bow_mode else UiTheme.DIM)
		UiTheme.key(self, a2 + Vector2(-3, -6), Settings.label(&"bow"), 1.0 if p.bow_mode else 0.75)


func _draw_prompt() -> void:
	if talking or not (is_instance_valid(_focus) and _focus.enabled):
		return
	var label := _focus.prompt
	var cap := Settings.label(&"interact")
	var kw := maxf(13.0, UiTheme.width(cap) + 7.0)
	var w := UiTheme.width(label) + kw + 11.0
	var at: Vector2 = get_viewport().get_canvas_transform() * (_focus.global_position + _focus.prompt_offset) / GameUI.SCALE
	var pos := (at - Vector2(w * 0.5, 15.0 + sin(_t * 3.0) * 1.2)).round()
	_plate(Rect2(pos + Vector2(8, 0), Vector2(w - 8.0, 15)))
	UiTheme.key(self, pos + Vector2(0, 1), cap)
	UiTheme.text(self, pos + Vector2(kw + 5.0, 11), label, UiTheme.GOLD)


func _draw_place() -> void:
	if _title_a <= 0.01 or _title == "":
		return
	var w := UiTheme.dwidth("title", _title)
	var x := roundf(240.0 - w * 0.5)
	var c := Color(1, 1, 1, _title_a)
	# a band of dusk behind the name, so it reads over any sky
	var y := 104.0   # a third of the way down: under the toasts and the quest, over the land
	for k in 6:
		draw_rect(Rect2(x - 74.0 + k * 8.0, y + k * 2.0, w + 148.0 - k * 16.0, 30.0 - k * 4.0), Color(0.012, 0.1, 0.22, 0.08 * _title_a))
	draw_string(UiTheme.display("title"), Vector2(x, y + 21.0), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.dsize("title"), c)
	var fl := UiTheme.tex("flourish")
	draw_texture(fl, Vector2(x - 70.0, y + 10.0), c)
	draw_texture_rect(fl, Rect2(x + w + 70.0, y + 10.0, -64, 9), false, c)


func _boss_up() -> bool:
	return is_instance_valid(_boss) and _boss.active and not _boss.dead


func _draw_boss_bar() -> void:
	var name_w := UiTheme.dwidth("title", _boss.def.name)
	draw_string(UiTheme.display("title"), Vector2(roundf(240.0 - name_w * 0.5), 19), _boss.def.name, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.dsize("title"))
	var w := 216.0
	var at := Vector2(240.0 - w * 0.5, 24)
	var frac := float(_boss.health.hp) / maxf(1.0, _boss.health.max_hp)
	UiTheme.frame3(self, UiTheme.tex("boss_bar"), at, w, 26)
	var inner := Rect2(at + Vector2(24, 5), Vector2(w - 48.0, 7))
	var color := HP.lerp(Color(_boss.def.color), 0.3)   # blood-red, leaning toward the beast's own colour
	if _boss_trail > frac:
		draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * _boss_trail), 7)), Color(TRAIL, 0.85))
	var fill := roundf(inner.size.x * clampf(frac, 0.0, 1.0))
	if fill > 0.0:
		draw_rect(Rect2(inner.position, Vector2(fill, 7)), color)
		draw_rect(Rect2(inner.position, Vector2(fill, 1)), color.lightened(0.5))
		draw_rect(Rect2(inner.position + Vector2(0, 1), Vector2(fill, 1)), color.lightened(0.2))
		draw_rect(Rect2(inner.position + Vector2(0, 5), Vector2(fill, 2)), color.darkened(0.3))
		draw_rect(Rect2(inner.position + Vector2(fill - 1, 0), Vector2(1, 7)), color.lightened(0.6))
	if _boss.phase == 1:   # the mark at half, where it turns
		draw_texture(UiTheme.tex("boss_mark"), Vector2(roundf(inner.position.x + inner.size.x * 0.5) - 2.0, at.y + 2.0))


# ------------------------------------------------------------------ toasts and place names

func _on_toast(text: String) -> void:
	var l := UiTheme.shadowed(text)
	l.add_theme_stylebox_override(&"normal", _toast_box)
	if text.length() > 44:   # a long one wraps rather than running under the quest on the right
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(240, 0)
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	l.modulate.a = 0.0
	_toasts.add_child(l)
	while _toasts.get_child_count() > 5:  # never more than five lines, however fast they arrive
		var old := _toasts.get_child(0)
		_toasts.remove_child(old)
		old.queue_free()
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.15)
	tw.tween_interval(3.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)


func _on_area(_id: String, title: String) -> void:
	_title = title
	var tw := create_tween()
	tw.tween_property(self, "_title_a", 1.0, 0.5)
	tw.tween_interval(2.0)
	tw.tween_property(self, "_title_a", 0.0, 0.8)


## With little health left the edges of the screen redden and beat.
func _draw_danger(p: Player) -> void:
	var hp := float(p.health.hp) / maxf(1.0, p.health.max_hp)
	if hp >= 0.3 or hp <= 0.0:
		return
	var a := (0.2 + 0.1 * sin(_t * 6.0)) * (1.0 - hp / 0.3 * 0.5)
	for k in 9:
		var c := Color(0.71, 0.13, 0.2, a * (1.0 - k / 9.0))
		draw_rect(Rect2(0, k * 4.0, 480, 4), c)
		draw_rect(Rect2(0, 266.0 - k * 4.0, 480, 4), c)
		draw_rect(Rect2(k * 5.0, 0, 5, 270), c)
		draw_rect(Rect2(475.0 - k * 5.0, 0, 5, 270), c)


## A small mark at the foot of the screen when the game has been saved.
func _draw_saved() -> void:
	if _saved_t <= 0.0 or talking:
		return
	var a := clampf(_saved_t * 2.0, 0.0, 1.0)
	var w := UiTheme.width("Saved")
	draw_texture(UiTheme.tex("diamond"), Vector2(462.0 - w - 12.0, 256), Color(1, 1, 1, a))
	draw_string(UiTheme.font(), Vector2(463.0 - w, 265), "Saved", HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE, Color(UiTheme.INK, a))
	draw_string(UiTheme.font(), Vector2(462.0 - w, 264), "Saved", HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE, Color(UiTheme.CREAM, a * 0.9))


## He is down. The screen goes to dusk until somebody has lit a fire.
func _draw_fallen() -> void:
	if _fall_a <= 0.01:
		return
	draw_rect(Rect2(0, 0, 480, 270), Color(0.01, 0.04, 0.1, 0.74 * _fall_a))
	var s := "You fall"
	var w := UiTheme.dwidth("title", s)
	var c := Color(1, 1, 1, _fall_a)
	draw_string(UiTheme.display("title"), Vector2(roundf(240.0 - w * 0.5), 128), s, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.dsize("title"), c)
	var fl := UiTheme.tex("flourish")
	draw_texture(fl, Vector2(roundf(240.0 - w * 0.5) - 70.0, 117), c)
	draw_texture_rect(fl, Rect2(roundf(240.0 + w * 0.5) + 70.0, 117, -64, 9), false, c)
	var under := "The road stops here, for tonight."
	draw_string(UiTheme.font(), Vector2(roundf(240.0 - UiTheme.width(under) * 0.5), 148), under, HORIZONTAL_ALIGNMENT_LEFT, -1, UiTheme.FONT_SIZE, Color(0.76, 0.85, 0.98, _fall_a))


# ------------------------------------------------------------------ hints

## Each of these is shown once per save, the first time it is true: [id, when, what it says].
func _tips(p: Player) -> Array:
	var k := func(action: StringName) -> String: return "[%s]" % Settings.label(action)
	var hp := float(p.health.hp) / maxf(1.0, p.health.max_hp)
	return [
		["move", _played > 1.0, "%s %s walk   %s jump   %s use what is in front of you" % [k.call(&"move_left"), k.call(&"move_right"), k.call(&"jump"), k.call(&"interact")]],
		["fight", p.in_danger, "%s strike   %s roll through a blow\nEvery swing and roll costs breath: the green bar." % [k.call(&"attack"), k.call(&"dodge")]],
		["winded", p.no_wind > 0.0, "Out of breath. Stop for a moment and it comes back."],
		["fire", _beside() is Campfire, "Resting at a fire heals you and saves the game.\nEverything you have killed comes back."],
		["waystone", _beside() is Waystone, "Attune a waystone and you can travel to it from the map.   %s map" % k.call(&"map")],
		["pack", _has_usable(), "%s opens your pack. Set a quick item there, then %s uses it." % [k.call(&"menu"), k.call(&"quick")]],
		["bow", not Gear.equipped("bow").is_empty() and _played > 30.0, "%s draws the bow; then %s shoots where you aim.   %s makes arrows" % [k.call(&"bow"), k.call(&"attack"), k.call(&"craft")]],
		["journal", Quests.active_ids().size() >= 2, "%s journal: every story, and where to go next" % k.call(&"journal")],
		["low", hp > 0.0 and hp < 0.3, "Low on health. Eat something from your pack, or rest at a fire."],
		["boss", _boss_up(), "A great beast shrugs off blows while it attacks, and feels them just after.\nWait for the opening. Stand under it too long and it throws you off."],
		["tame", _beside() is Enemy, "A beast this near beaten will eat from your hand. Feed it and it follows you."],
		["herd", _beside() is SheepFold, "Sheep walk away from you. Go round behind one to send it home."],
		["run", _played > 45.0, "%s runs. Running costs nothing unless something hostile is near." % k.call(&"sprint")],
	]


## What he is standing by: the thing the interact prompt belongs to.
func _beside() -> Node:
	return _focus.get_parent() if is_instance_valid(_focus) else null


func _has_usable() -> bool:
	for s: Variant in Inv.slots():
		if s != null and Inv.usable(s.id):
			return true
	return false


func _tip_check(p: Player) -> void:
	if not Settings.value("tips") or talking or _fallen:
		return
	for row: Array in _tips(p):
		if row[1] and not Game.flag("tip_" + str(row[0])):
			Game.data.flags["tip_" + str(row[0])] = true
			_tip = row[2]
			_tip_t = 7.0
			_tip_wait = 9.0
			Audio.play("ui_open", -12.0)
			return


func _draw_tip() -> void:
	if _tip_t <= 0.0 or talking:
		return
	var a := clampf(_tip_t * 2.0, 0.0, 1.0) * clampf((7.0 - _tip_t) * 4.0, 0.0, 1.0)
	var size := UiTheme.hints(self, Vector2.ZERO, _tip, UiTheme.CREAM, true)
	var at := Vector2(roundf(240.0 - size.x * 0.5), 222.0 - size.y)
	draw_set_transform(Vector2(0, roundf((1.0 - a) * 6.0)))
	_plate(Rect2(at - Vector2(8, 5), size + Vector2(16, 10)))
	UiTheme.hints(self, at, _tip, Color(UiTheme.CREAM, a))
	draw_set_transform(Vector2.ZERO)
