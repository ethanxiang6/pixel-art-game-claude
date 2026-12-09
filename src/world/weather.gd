class_name Weather
extends Node2D
## Screen-space weather. Each region has a fixed kind: "rain", "motes", "leaves" or "" for clear.

const VIEW := Vector2(960, 540)

var kind := "-"
var _particles: CPUParticles2D
var _flash: ColorRect
var _next_bolt := 0.0
var region := ""             ## the country this weather is over
var _flies: CPUParticles2D   ## fireflies: out on a fair night where things grow


func set_kind(k: String) -> void:
	if k == kind:
		return
	kind = k
	if _particles:
		_particles.queue_free()
		_particles = null
	if _flash == null:
		_flash = ColorRect.new()
		_flash.size = VIEW
		_flash.color = Color(0.8, 0.9, 1.0, 0.0)
		_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_flash)
	if k == "":
		return
	var p := CPUParticles2D.new()
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.gravity = Vector2.ZERO
	match k:
		"rain":
			p.texture = Art.tex("p_rain.png")
			p.amount = 620
			p.lifetime = 1.3
			p.position = Vector2(VIEW.x * 0.5 + 40.0, -12.0)
			p.emission_rect_extents = Vector2(VIEW.x * 0.6, 2.0)
			p.direction = Vector2(-0.18, 1.0)
			p.spread = 2.0
			p.initial_velocity_min = 380.0
			p.initial_velocity_max = 460.0
			p.particle_flag_align_y = true
			p.color = Color(0.8, 0.9, 1.0, 0.7)
			_next_bolt = randf_range(5.0, 12.0)
		"motes":
			p.texture = Art.tex("p_mote.png")
			p.amount = 110
			p.lifetime = 7.0
			p.position = VIEW * 0.5
			p.emission_rect_extents = VIEW * 0.5
			p.spread = 180.0
			p.initial_velocity_min = 3.0
			p.initial_velocity_max = 11.0
			p.color_ramp = _fade(Color(0.95, 1.0, 0.6))
		"snow":
			p.texture = Art.tex("p_snow.png")
			p.amount = 280
			p.lifetime = 9.0
			p.position = Vector2(VIEW.x * 0.5 + 60.0, -8.0)
			p.emission_rect_extents = Vector2(VIEW.x * 0.65, 2.0)
			p.direction = Vector2(-0.25, 1.0)
			p.spread = 14.0
			p.initial_velocity_min = 40.0
			p.initial_velocity_max = 80.0
			p.color = Color(1, 1, 1, 0.85)
		"embers":
			p.texture = Art.tex("p_snow.png")
			p.amount = 90
			p.lifetime = 7.0
			p.position = Vector2(VIEW.x * 0.5, VIEW.y + 8.0)
			p.emission_rect_extents = Vector2(VIEW.x * 0.55, 2.0)
			p.direction = Vector2(0.15, -1.0)
			p.spread = 16.0
			p.initial_velocity_min = 24.0
			p.initial_velocity_max = 70.0
			p.color_ramp = _fade(Color(1.0, 0.55, 0.2))
		"dust":
			p.texture = Art.tex("p_mote.png")
			p.amount = 70
			p.lifetime = 6.0
			p.position = VIEW * 0.5
			p.emission_rect_extents = VIEW * 0.5
			p.direction = Vector2(-1.0, 0.1)
			p.spread = 12.0
			p.initial_velocity_min = 30.0
			p.initial_velocity_max = 70.0
			p.color_ramp = _fade(Color(1.0, 0.9, 0.65))
		"leaves":
			p.texture = Art.tex("p_leaf.png")
			p.amount = 60
			p.lifetime = 10.0
			p.position = Vector2(VIEW.x * 0.5 + 60.0, -8.0)
			p.emission_rect_extents = Vector2(VIEW.x * 0.6, 2.0)
			p.direction = Vector2(-0.5, 1.0)
			p.spread = 18.0
			p.initial_velocity_min = 34.0
			p.initial_velocity_max = 60.0
			p.angular_velocity_min = -160.0
			p.angular_velocity_max = 160.0
			var g := Gradient.new()
			g.set_color(0, Color("e76541"))
			g.set_color(1, Color("f5af51"))
			p.color_initial_ramp = g
	p.preprocess = p.lifetime
	add_child(p)
	_particles = p


func _fade(c: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(c, 0.0))
	g.set_color(1, Color(c, 0.0))
	g.add_point(0.3, Color(c, 0.9))
	g.add_point(0.7, Color(c, 0.9))
	return g


func _process(delta: float) -> void:
	_night_life()
	if kind != "rain":
		return
	_next_bolt -= delta
	if _next_bolt <= 0.0:
		_next_bolt = randf_range(7.0, 18.0)
		_flash.color.a = 0.45
		create_tween().tween_property(_flash, "color:a", 0.0, 0.35)


## Fireflies come out after dark in the green countries when it is not raining or snowing.
func _night_life() -> void:
	var hour := fmod(float(Game.data.get("hour", 12.0)), 24.0)
	var out := Game.playing and (hour >= 20.0 or hour < 4.5) and region in ["meadow", "wood", "autumn", "jungle"] and kind in ["", "motes", "leaves"]
	if out and _flies == null:
		var p := CPUParticles2D.new()
		p.texture = Art.tex("p_mote.png")
		p.amount = 34
		p.lifetime = 6.0
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.position = Vector2(VIEW.x * 0.5, VIEW.y * 0.62)
		p.emission_rect_extents = Vector2(VIEW.x * 0.5, VIEW.y * 0.3)
		p.gravity = Vector2.ZERO
		p.spread = 180.0
		p.initial_velocity_min = 4.0
		p.initial_velocity_max = 16.0
		p.scale_amount_min = 1.6
		p.scale_amount_max = 2.6
		p.color_ramp = _fade(Color(0.85, 1.0, 0.45))
		p.preprocess = 3.0
		add_child(p)
		_flies = p
	if _flies != null:
		_flies.emitting = out
