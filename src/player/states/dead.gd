extends PlayerState
## Falls over and waits; main.gd handles the respawn at the last campfire.


func enter(_prev: StringName, _data: Dictionary) -> void:
	p.sprite.play("death", true)
	p.velocity.x = 0.0
	Events.player_died.emit()


func update(delta: float) -> void:
	p.velocity.x = move_toward(p.velocity.x, 0.0, 600.0 * delta)
	p.gravity(delta)
	p.move_and_slide()
