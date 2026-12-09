class_name BossZone
extends Node2D
## A telegraphed danger zone: flashes as a warning for `warn` seconds, then hurts for `active` seconds.
## Used for slams, sweeps, beams and pillars. With `from_player` it becomes the Heart of the Sun's beam.

var rect := Rect2()
var warn := 0.8
var active := 0.25
var color := Color(1.0, 0.4, 0.3)
var _t := 0.0
var _box: Hitbox


static func spawn(parent: Node, area_rect: Rect2, warn_time: float, active_time: float, dmg: int, tint: Color,
		effects := {}, from_player := false, stun := 0.0) -> BossZone:
	var z := BossZone.new()
	z.rect = area_rect
	z.warn = warn_time
	z.active = active_time
	z.color = tint
	z.z_index = 30
	z._box = Hitbox.new()
	z._box.collision_layer = 0
	z._box.collision_mask = Hitbox.PLAYER_TARGETS if from_player else Hitbox.ENEMY_TARGETS
	z._box.damage = dmg
	z._box.knockback = 200.0
	z._box.effects = effects
	z._box.stun = stun
	var shape := RectangleShape2D.new()
	shape.size = area_rect.size
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = area_rect.get_center()
	z._box.add_child(cs)
	z.add_child(z._box)
	parent.add_child.call_deferred(z)
	return z


func _physics_process(delta: float) -> void:
	_t += delta
	if _t >= warn and _t < warn + active:
		_box.active = true
	elif _t >= warn + active:
		_box.active = false
		if _t >= warn + active + 0.25:
			queue_free()
	queue_redraw()


func _draw() -> void:
	if _t < warn:
		var pulse := 0.12 + 0.14 * absf(sin(_t * 12.0)) + 0.2 * (_t / warn)
		draw_rect(rect, Color(color, pulse))
		draw_rect(rect, Color(color, 0.9), false, 1.0)
	elif _t < warn + active:
		draw_rect(rect, Color(color.lightened(0.5), 0.95))
		draw_rect(rect.grow(-3.0), Color(1, 1, 1, 0.9))
	else:
		draw_rect(rect, Color(color, 0.5 * (1.0 - (_t - warn - active) / 0.25)))
