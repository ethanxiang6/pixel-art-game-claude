extends PlayerState
## Looses one arrow toward the mouse cursor. Arrows fly dead straight and vanish at the bow's range.

const RELEASE_FRAME := 0.5  ## seconds into the draw animation, at normal speed, when the arrow leaves
const RECOVER := 0.16

var fired := false
var draw := 0.4


func enter(_prev: StringName, _data: Dictionary) -> void:
	fired = false
	draw = Gear.stats().bow_draw
	p.sprite.speed = RELEASE_FRAME / draw
	p.sprite.play("attack", true)


func update(delta: float) -> void:
	if machine.time >= draw and not fired:
		fired = true
		var st := Gear.stats()
		var from := p.global_position + Vector2(10.0 * p.facing, -34.0)
		var dir := (p.aim_point() - from).normalized()
		Audio.play("bow", -4.0)
		if dir == Vector2.ZERO:
			dir = Vector2(p.facing, 0)
		Game.data.arrows = maxi(0, int(Game.data.arrows) - 1)
		var arrow := Projectile.fire(p.get_parent(), from, dir * Gear.ARROW_SPEED, roundi(st.bow), true, "arrow")
		arrow.life = float(st.bow_range) / Gear.ARROW_SPEED
		Combat.arm(arrow, st, st.bow_proc)
		Events.stats_changed.emit()
	if p.try_dodge():   # before the arrow is loosed too: he lets the draw go
		return
	p.action_move(delta)
	if machine.time >= draw + RECOVER:
		p.ground_or_air()


func exit() -> void:
	p.sprite.speed = 1.0
