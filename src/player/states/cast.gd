extends PlayerState
## Fires a mana bolt toward the mouse cursor.

const WINDUP := 0.16
const TOTAL := 0.32
const SHEET_TIME := 0.44   ## how long the cast animation runs at its own pace
const BOLT_SPEED := 240.0

var fired := false


func enter(_prev: StringName, _data: Dictionary) -> void:
	fired = false
	p.mana -= Player.CAST_COST
	p.sprite.speed = SHEET_TIME / TOTAL
	p.sprite.play("cast", true)
	Events.stats_changed.emit()


func update(delta: float) -> void:
	if machine.time >= WINDUP and not fired:
		fired = true
		var from := p.cast_origin()
		var dir := (p.aim_point() - from).normalized()
		Audio.play("spell", -5.0)
		if dir == Vector2.ZERO or signf(dir.x) != float(p.facing):
			dir = Vector2(p.facing, 0)
		Projectile.fire(p.get_parent(), from, dir * BOLT_SPEED, p.spell_damage, true, "bolt")
	if p.try_dodge():
		if not fired:   # the spell was never made: he keeps what it would have cost
			p.mana = minf(p.max_mana, p.mana + Player.CAST_COST)
		return
	p.action_move(delta)
	if machine.time >= TOTAL:
		p.ground_or_air()


func exit() -> void:
	p.sprite.speed = 1.0
