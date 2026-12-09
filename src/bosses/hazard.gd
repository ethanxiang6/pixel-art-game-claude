class_name Hazard
extends Hitbox
## One piece of a boss attack: something drawn that can hurt. It waits out a warning (`warn`), is
## dangerous for `live` seconds, then fades. In between it may fly, fall, bounce, home in, sweep round
## like a searchlight or grow out of the ground. The bosses' move sets (src/bosses/moves) build every
## attack out of these, each with its own art from assets/sprites/bossfx.

const FADE := 0.22

var warn := 0.0
var live := 0.3
var vel := Vector2.ZERO
var grav := 0.0
var turn := 0.0            ## homing: radians per second toward the player
var spin := 0.0            ## the art's own rotation speed
var face_vel := false      ## the art points along its heading
var floor_y := INF         ## lands when it reaches this height
var bounce := 0.0          ## upward speed kept on landing; 0 ends it there
var on_land := Callable()  ## called with the landing position
var on_live := Callable()  ## called once when the warning ends
var trail := Callable()    ## called with its position every `trail_step` pixels travelled
var trail_step := 60.0
var reach := INF           ## dies after travelling this far
var rise := false          ## the art grows out of the ground when it turns live
var sweep := Vector2.ZERO  ## rotates from x to y (radians) while live
var tele := ""             ## warning style: ground, column, line, mark, ring
var color := Color.WHITE
var box := Rect2()         ## the dangerous rectangle, in local space
var art: Node2D
var scroll := Vector2.ZERO ## tiled art slides by this many pixels a second
var pops := false          ## gone on its first hit, like an arrow
var mark_x := NAN          ## where a lobbed thing will come down, if not straight below

var _t := 0.0
var _started := false
var _moved := 0.0
var _since_trail := 0.0


static func make(parent: Node, at: Vector2, rect: Rect2, dmg: int, tint: Color) -> Hazard:
	var h := Hazard.new()
	h.position = at
	h.box = rect
	h.damage = dmg
	h.color = tint
	h.knockback = 170.0
	h.collision_layer = 0
	h.collision_mask = ENEMY_TARGETS
	h.z_index = 30
	h.add_to_group(&"hazards")
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = rect.get_center()
	h.add_child(cs)
	parent.add_child.call_deferred(h)
	return h


## An animated sprite from a bossfx sheet.
func sprite(sheet_name: String, offset_by := Vector2.ZERO, flip := false) -> Hazard:
	var s := SheetSprite.new()
	s.sheet = "fx_" + sheet_name
	s.position = offset_by
	s.flip_h = flip
	if flip:
		s.offset.x = -(float(s.info("fw", 0)) - float(s.info("ox", 0)))
	art = s
	add_child(s)
	return self


## A seamless strip stretched over `rect` (beams, pillars of light).
func tile(tile_name: String, rect: Rect2) -> Hazard:
	var s := Sprite2D.new()
	s.texture = Art.tex("bossfx/tile_%s.png" % tile_name)
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(Vector2.ZERO, rect.size)
	s.position = rect.position
	art = s
	add_child(s)
	return self


func _ready() -> void:
	super()
	if sweep != Vector2.ZERO:
		rotation = sweep.x
	if pops:
		landed.connect(_on_landed)
	if art != null:
		art.visible = warn <= 0.0
	if warn <= 0.0:
		_begin()


func _begin() -> void:
	_started = true
	active = true
	if art != null:
		art.visible = true
		if rise:
			art.scale.y = 0.05
			create_tween().tween_property(art, "scale:y", 1.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if art is SheetSprite:
			(art as SheetSprite).play("a", true)
	if on_live.is_valid():
		on_live.call()


func _physics_process(delta: float) -> void:
	super(delta)
	_t += delta
	if not _started:
		if _t >= warn:
			_begin()
		queue_redraw()
		return
	var age := _t - warn
	if age >= live:
		if active:
			active = false
			if art != null and rise:
				create_tween().tween_property(art, "scale:y", 0.0, FADE)
		if art != null and not rise:
			art.modulate.a = clampf(1.0 - (age - live) / FADE, 0.0, 1.0)
		if age >= live + FADE:
			queue_free()
		return
	if sweep != Vector2.ZERO:
		rotation = lerpf(sweep.x, sweep.y, smoothstep(0.0, 1.0, age / live))
	if turn > 0.0:
		var p := get_tree().get_first_node_in_group(&"player") as Player
		if p != null:
			var want := (p.global_position + Vector2(0, -26) - global_position).angle()
			vel = Vector2.from_angle(rotate_toward(vel.angle(), want, turn * delta)) * vel.length()
	vel.y += grav * delta
	var step := vel * delta
	position += step
	_moved += step.length()
	_since_trail += step.length()
	if trail.is_valid() and _since_trail >= trail_step:
		_since_trail = 0.0
		trail.call(position)
	if art != null:
		if spin != 0.0:
			art.rotation += spin * delta
		elif face_vel and vel != Vector2.ZERO:
			art.rotation = vel.angle()
		if scroll != Vector2.ZERO and art is Sprite2D and (art as Sprite2D).region_enabled and art is not SheetSprite:
			(art as Sprite2D).region_rect.position += scroll * delta
	if position.y >= floor_y and vel.y > 0.0:
		position.y = floor_y
		if on_land.is_valid():
			on_land.call(position)
		if bounce > 0.0:
			vel.y = -bounce
		else:
			_end()
			return
	if _moved >= reach:
		_end()
	if tele != "":
		queue_redraw()


func _on_landed(_h: Hurtbox) -> void:
	_end()


## Stops hurting now and fades out.
func _end() -> void:
	live = minf(live, _t - warn)
	vel = Vector2.ZERO
	grav = 0.0


func _draw() -> void:
	var c := color
	if not _started:
		var k := _t / maxf(0.01, warn)
		var pulse := 0.35 + 0.35 * absf(sin(_t * 14.0)) + 0.3 * k
		match tele:
			"ground":
				# the floor splitting where something is about to come up: a seam of light, with
				# cracks that lengthen as the moment nears
				var y := box.end.y
				draw_line(Vector2(box.position.x, y - 1.0), Vector2(box.end.x, y - 1.0), Color(c, pulse), 2.0)
				var n := maxi(2, int(box.size.x / 14.0))
				for i in n + 1:
					var x := box.position.x + box.size.x * i / n
					draw_line(Vector2(x, y - 2.0), Vector2(x + sin(i * 2.4) * 3.0, y - 3.0 - 9.0 * k), Color(c, pulse * 0.8), 1.0)
			"burst":
				# the thing standing here is about to throw off whatever is under it: a bright bar
				# the width of the blow, posts climbing at its ends, the floor's dust lifting
				var y := box.end.y
				var hot := Color(1.0, 0.8, 0.32)
				draw_rect(Rect2(box.position.x, y - 5.0, box.size.x, 5.0), Color(hot, 0.45 + 0.55 * pulse))
				draw_rect(Rect2(box.position.x, y - 6.0, box.size.x, 1.0), Color(1, 1, 1, 0.5 + 0.5 * k))
				var post := 8.0 + 40.0 * k
				for x: float in [box.position.x, box.end.x]:
					draw_rect(Rect2(x - 2.0, y - post, 4.0, post), Color(hot, 0.45 + 0.55 * pulse))
				for i in int(box.size.x / 20.0):
					var up := fmod(_t * 170.0 + i * 37.0, 64.0)
					draw_rect(Rect2(box.position.x + 10.0 + i * 20.0, y - 6.0 - up, 2.0, 5.0), Color(hot, 0.75 * (1.0 - up / 64.0)))
			"strike":
				# something is coming down here: a mark on the floor that tightens, and motes falling to it
				var at := Vector2(box.get_center().x, box.end.y - 1.0)
				var half := box.size.x * (0.9 - 0.4 * k)
				draw_line(at + Vector2(-half, 0), at + Vector2(half, 0), Color(c, pulse), 2.0)
				draw_line(at + Vector2(-half, 0), at + Vector2(-half, -5), Color(c, pulse), 1.0)
				draw_line(at + Vector2(half, 0), at + Vector2(half, -5), Color(c, pulse), 1.0)
				for i in 4:
					var fall := fmod(_t * 220.0 + i * 55.0, 200.0)
					draw_rect(Rect2(at.x + sin(i * 1.9) * half * 0.6, at.y - 200.0 + fall, 1.0, 5.0), Color(c, 0.5 * (fall / 200.0)))
			"thread":
				# a thread of light along the line something is about to travel: it says how high
				var y := box.get_center().y
				draw_line(Vector2(box.position.x, y), Vector2(box.end.x, y), Color(c, 0.2 + 0.5 * k), 1.0)
				var bead := box.position.x + fmod(_t * 900.0, maxf(1.0, box.size.x))
				draw_rect(Rect2(bead - 7.0, y - 1.0, 14.0, 2.0), Color(1, 1, 1, 0.8 * pulse))
			"charge":
				# light gathering at the point it will be loosed from
				var r := 3.0 + 9.0 * k
				draw_circle(Vector2.ZERO, r * 1.8, Color(c, 0.18 * pulse))
				draw_circle(Vector2.ZERO, r, Color(c, 0.5 * pulse))
				draw_circle(Vector2.ZERO, r * 0.45, Color(1, 1, 1, 0.9 * pulse))
				for i in 6:
					var a := i * TAU / 6.0 + _t * 3.0
					var from := Vector2.from_angle(a) * (r + 16.0 * (1.0 - fmod(_t * 2.0 + i * 0.17, 1.0)))
					draw_line(from, from * 0.8, Color(c, 0.6), 1.0)
	elif tele == "mark" and floor_y < INF and active:
		# where a falling thing will land
		var at := Vector2(0.0 if is_nan(mark_x) else mark_x - position.x, floor_y - position.y - 2.0)
		var w := 6.0 + box.size.x * 0.5
		var a := 0.5 + 0.4 * absf(sin(_t * 12.0))
		draw_line(at + Vector2(-w, 0), at + Vector2(w, 0), Color(c, a), 2.0)
		draw_line(at + Vector2(-w, 0), at + Vector2(-w, -4), Color(c, a), 1.0)
		draw_line(at + Vector2(w, 0), at + Vector2(w, -4), Color(c, a), 1.0)
