extends EnemyState
## Staggered: knocked back and unable to act. This only happens when a blow empties the enemy's
## poise, breaks its guard, or catches it in an opening; afterwards it cannot happen again for a
## moment, so a stagger is a chance to land one more blow, not the start of a lock.

var time := 0.28


func enter(_prev: StringName, data: Dictionary) -> void:
	var dir: float = data.get("dir", 0.0)
	time = data.get("time", 0.28)
	e.velocity = Vector2(dir * float(data.get("kb", 120.0)), 0.0 if e.flying else -110.0)
	e.sprite.speed = 1.0
	e.sprite.play("hurt", true)


func update(delta: float) -> void:
	e.velocity.x = move_toward(e.velocity.x, 0.0, 380.0 * delta)
	e.gravity(delta)
	e.move_and_slide()
	if machine.time >= time:
		machine.to(&"Chase")
