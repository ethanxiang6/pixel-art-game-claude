extends EnemyState
## Wanders near its spawn point until the player comes into view.

const ROAM := 48.0

var dir := 1.0
var wait := 0.0


func enter(_prev: StringName, _data: Dictionary) -> void:
	dir = 1.0 if randf() < 0.5 else -1.0
	wait = randf_range(0.2, 1.0)


func update(delta: float) -> void:
	var p := e.player()
	if p != null and e.sees(p):
		machine.to(&"Chase")
		return
	var off := e.global_position.x - e.home.x
	if e.flying:
		if absf(off) > ROAM:
			dir = -signf(off)
		e.face(dir)
		var bob := sin(machine.time * 2.0) * 12.0 + (e.home.y - e.global_position.y) * 2.0
		e.velocity = e.velocity.lerp(Vector2(dir * e.speed * 0.4, bob), 0.08)
		e.move_and_slide()
		return
	if wait > 0.0:
		wait -= delta
		e.walk(0.0, 0.5, delta)
	else:
		var turn := (absf(off) > ROAM and signf(off) == dir) or e.is_on_wall() or (e.is_on_floor() and e.ledge_ahead())
		if turn:
			dir = -dir
			wait = randf_range(0.6, 1.8)
		e.face(dir)
		e.walk(dir, 0.5, delta)
	e.gravity(delta)
	e.move_and_slide()
