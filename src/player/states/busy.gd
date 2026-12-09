extends PlayerState
## Standing still while talking, fishing or resting. Left via Player.set_busy(false).


func enter(_prev: StringName, _data: Dictionary) -> void:
	p.sprite.play("idle")


func update(delta: float) -> void:
	p.velocity.x = move_toward(p.velocity.x, 0.0, Player.FRICTION * delta)
	p.gravity(delta)
	p.move_and_slide()
