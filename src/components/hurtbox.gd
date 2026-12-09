class_name Hurtbox
extends Area2D
## Receives hits from Hitboxes. Lives on the "player_hurtbox" (8) or "enemy_hurtbox" (16) layer.

signal hit(damage: int, from: Vector2, knockback: float)
## A blow arrived while this could not be hurt: the owner rolled through it, or was still reeling.
signal evaded(box: Hitbox)

var invincible := 0.0  ## seconds of remaining invulnerability
var last: Hitbox       ## the box that landed the most recent hit, for its effects


func _physics_process(delta: float) -> void:
	invincible = maxf(0.0, invincible - delta)


func receive(box: Hitbox) -> bool:
	if invincible > 0.0:
		evaded.emit(box)
		return false
	last = box
	hit.emit(box.damage, box.global_position, box.knockback)
	return true


func disable() -> void:
	set_deferred(&"monitorable", false)
