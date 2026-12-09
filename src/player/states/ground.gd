extends PlayerState
## Idle, jog and sprint. Shift rolls as it goes down; held on, it is a sprint. Running costs
## stamina only while something hostile is near: the road between fights is free.

const SPRINT_DRAIN := 7.0

var _dust_t := 0.0


func update(delta: float) -> void:
	var dir := p.axis()
	if p.try_dodge():
		return
	var sprint := p.sprinting and dir != 0.0 and p.stamina > 0.0
	if sprint and absf(p.velocity.x) > Player.JOG + 10.0:   # heels kick up dust at a run
		_dust_t -= delta
		if _dust_t <= 0.0:
			_dust_t = 0.26
			Art.fx(p.get_parent(), p.global_position + Vector2(-dir * 8.0, -8.0), "dust", Color(1, 1, 1, 0.55))
	if sprint and p.in_danger:
		p.stamina = maxf(0.0, p.stamina - SPRINT_DRAIN * delta)
		p.stamina_delay = maxf(p.stamina_delay, 0.25)
	p.face(dir)
	p.move_h(dir, Player.SPRINT if sprint else Player.JOG, delta)
	p.gravity(delta)
	var jumped := p.try_jump()
	if jumped:
		p.move_and_slide()
	else:
		p.slide(dir)
	if jumped or not p.is_on_floor():
		machine.to(&"Air")
		return
	if p.try_actions(true):
		return
	if absf(p.velocity.x) > 10.0:
		p.sprite.speed = 1.3 if sprint else 1.0
		p.sprite.play("run")
	else:
		p.sprite.speed = 1.0
		p.sprite.play("idle")


func exit() -> void:
	p.sprite.speed = 1.0
