extends PlayerState
## Knocked back and briefly staggered.

var time := 0.22


func enter(_prev: StringName, data: Dictionary) -> void:
	var dir: float = data.get("dir", -float(p.facing))
	if dir == 0.0:
		dir = -float(p.facing)
	p.velocity = Vector2(dir * float(data.get("kb", 130.0)), -130.0)
	time = data.get("time", 0.22)
	p.sprite.play("hurt", true)


func update(delta: float) -> void:
	p.velocity.x = move_toward(p.velocity.x, 0.0, 420.0 * delta)
	p.gravity(delta)
	p.move_and_slide()
	if machine.time >= time:
		p.ground_or_air()
