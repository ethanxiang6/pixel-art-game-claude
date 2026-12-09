extends EnemyState
## Plays the death animation, drops loot and fades out.


func enter(_prev: StringName, _data: Dictionary) -> void:
	e.contact.active = false
	e.weapon.active = false
	e.hurtbox.disable()
	e.collision_layer = 0
	e.sprite.play("death", true)
	e.die()
	var tw := e.create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(e, "modulate:a", 0.0, 0.4)
	tw.tween_callback(e.queue_free)


func update(delta: float) -> void:
	e.velocity.x = move_toward(e.velocity.x, 0.0, 500.0 * delta)
	e.gravity(delta)
	if not e.flying:
		e.move_and_slide()
