extends PlayerState
## Riding the mare: fast, slower to turn, no attacks. Any hit throws the rider (see Player._on_hit).

const ACCEL := 420.0
const JUMP_POWER := 0.9

var seat := Vector2.ZERO


func enter(_prev: StringName, _data: Dictionary) -> void:
	var s: Array = p.horse.info("seat")
	# The rider's hip (not his feet) has to land on the saddle.
	seat = Vector2(float(s[0]), float(s[1]) + float(p.sprite.info("hip")))
	p.horse.visible = true
	p.horse.play("idle", true)
	p.sprite.play("ride", true)
	p.sprite_base = Vector2(seat.x * p.facing, seat.y)
	Art.fx(p.get_parent(), p.global_position + Vector2(0, -8), "dust")


func update(delta: float) -> void:
	var dir := p.axis()
	p.face(dir)
	p.move_h(dir, Player.RIDE, delta, ACCEL)
	p.gravity(delta)
	if p.try_jump(JUMP_POWER):
		p.move_and_slide()
	else:
		p.slide(dir)
	var moving := absf(p.velocity.x) > 14.0
	p.horse.speed = clampf(absf(p.velocity.x) / Player.RIDE, 0.5, 1.0)
	p.horse.play("run" if moving else "idle")
	var bob: Array = p.horse.info("bob")
	p.sprite_base.y = seat.y + (float(bob[p.horse.frame_i % bob.size()]) + 2.0 if moving else 0.0)
	if p.pressed(&"mount") or p.pressed(&"interact"):
		p.ground_or_air()


func exit() -> void:
	p.horse.visible = false
	p.horse.speed = 1.0
	p.sprite_base = Vector2.ZERO
