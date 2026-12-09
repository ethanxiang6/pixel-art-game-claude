extends PlayerState
## Jumping and falling, with variable jump height and a little air control.

const AIR_ACCEL := 700.0


func update(delta: float) -> void:
	var dir := p.axis()
	p.face(dir)
	if dir != 0.0:
		var top := clampf(absf(p.velocity.x), Player.JOG, Player.SPRINT)
		p.velocity.x = move_toward(p.velocity.x, dir * top, AIR_ACCEL * delta)
	else:
		p.velocity.x = move_toward(p.velocity.x, 0.0, 300.0 * delta)
	var holding := Input.is_action_pressed(&"jump")
	if holding and Gear.relic("relic_wing") and p.stamina > 1.0 and p.velocity.y > -130.0:
		# The Sixth Wing: keep holding jump to fly, for as long as stamina lasts.
		p.velocity.y = move_toward(p.velocity.y, -130.0, 2400.0 * delta)
		p.stamina = maxf(0.0, p.stamina - Player.FLY_COST * delta)
		p.stamina_delay = 0.5
	elif p.velocity.y < -120.0 and not holding:
		p.velocity.y = -120.0
	p.gravity(delta)
	p.try_jump()  # coyote time
	p.move_and_slide()
	if p.is_on_floor():
		Art.fx(p.get_parent(), p.global_position + Vector2(0, -8), "dust")
		Audio.play("land", -9.0)
		machine.to(&"Ground")
		return
	if p.try_actions(false):
		return
	p.sprite.play("jump" if p.velocity.y < 0.0 else "fall")
