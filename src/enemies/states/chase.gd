extends EnemyState
## What an enemy does about the knight from moment to moment: closing, holding off until it is its
## turn, stepping out of a swing, bracing behind a guard, keeping a firing distance, or circling
## overhead between passes. It hands over to Melee, Pounce or Shoot when it commits.


func update(delta: float) -> void:
	var p := e.player()
	if p == null or (p.global_position - e.global_position).length() > float(e.stats.sight) * 1.6:
		machine.to(&"Patrol")
		return
	var d := p.global_position - e.global_position
	var ai: String = e.stats.ai
	if ai == "swoop":
		_swoop(p, d)
		return
	if e.flying:
		_hover(p, d)
		return
	e.face(d.x)
	var dir := signf(d.x) if d.x != 0.0 else float(e.facing)
	match ai:
		"ranged":
			_ranged(d, dir, delta)
		"melee":
			_melee(p, d, dir, delta)
		_:
			_hop(d, dir, delta)
	if machine.current != self:
		return
	e.gravity(delta)
	e.move_and_slide()


func exit() -> void:
	e.stance(false)


# ------------------------------------------------------------------ on foot, with a weapon

func _melee(p: Player, d: Vector2, dir: float, delta: float) -> void:
	var reach := e.reach()
	var dist := absf(d.x)
	var level := absf(d.y) < 34.0
	var grounded := e.is_on_floor()
	if e.riposte:
		# it has just turned a blow aside: the answer comes at once, and quickly
		if level and dist < reach + 16.0 and grounded:
			machine.to(&"Melee", {"fast": true})
			return
		e.riposte = false
	var ready := e.cooldown <= 0.0 and grounded and e.may_attack()
	if ready and level and dist < reach:
		machine.to(&"Melee")
		return
	# A sword swinging in front of it is not something to walk into: the sharper ones hop back out
	# of reach and come again when it has passed. Those with a guard stand and take it instead.
	if p.fsm.is_in(&"Attack") and dist < reach + 26.0 and e.evade_cd <= 0.0 and e.guard_max <= 0.0 and grounded:
		e.evade_cd = 1.8
		if randf() < e.wits() and not e.ledge_ahead(-int(dir)):
			e.velocity = Vector2(-dir * 190.0, -110.0)
			return
	# Close in when it is its turn; otherwise wait a step outside sword reach.
	var hold := reach - 12.0 if ready else reach + 26.0
	if dist > hold + 6.0 and not (grounded and e.ledge_ahead()):
		e.stance(false)
		e.walk(dir, 1.0, delta)
	elif dist < hold - 16.0 and not ready and not e.ledge_ahead(-int(dir)):
		e.stance(false)
		e.velocity.x = move_toward(e.velocity.x, -dir * e.speed * 0.7, 500.0 * delta)  # backing off, eyes on you
		e.sprite.play("run")
	elif e.guard > 0.0 and dist < reach + 60.0:
		e.velocity.x = move_toward(e.velocity.x, 0.0, 600.0 * delta)
		e.stance(true)
	else:
		e.stance(false)
		e.walk(0.0, 1.0, delta)


# ------------------------------------------------------------------ hoppers

func _hop(d: Vector2, dir: float, delta: float) -> void:
	if e.cooldown <= 0.0 and e.is_on_floor() and absf(d.x) < 100.0 and absf(d.y) < 50.0 and e.may_attack():
		machine.to(&"Pounce")
		return
	e.walk(dir, 1.0, delta)


# ------------------------------------------------------------------ on foot, with something to shoot

func _ranged(d: Vector2, dir: float, delta: float) -> void:
	var rng: float = e.stats.range
	var dist := absf(d.x)
	var grounded := e.is_on_floor()
	if dist < 60.0 and e.evade_cd <= 0.0 and grounded and not e.ledge_ahead(-int(dir)):
		# you have got close: it springs back and shoots from the hip
		e.evade_cd = 2.4
		e.cooldown = minf(e.cooldown, 0.3)
		e.velocity = Vector2(-dir * 230.0, -170.0)
		return
	if e.cooldown <= 0.0 and grounded and dist <= rng:
		machine.to(&"Shoot", {"snap": dist < rng * 0.4})
		return
	if dist > rng:
		e.walk(dir if not e.ledge_ahead() else 0.0, 1.0, delta)
	elif dist < rng * 0.45 and not e.ledge_ahead(-int(dir)):
		e.velocity.x = move_toward(e.velocity.x, -dir * e.speed, 500.0 * delta)  # backs away, still facing you
		e.sprite.play("run")
	else:
		e.walk(0.0, 1.0, delta)


# ------------------------------------------------------------------ in the air

## Casters hang up and to one side, out of a sword's reach, and slip away if you jump at them.
func _hover(p: Player, d: Vector2) -> void:
	e.face(d.x)
	if d.length() < 64.0 and e.evade_cd <= 0.0:
		e.evade_cd = 2.0
		e.velocity = Vector2(-signf(d.x) * 230.0, -170.0)
	var want := p.global_position + Vector2(-signf(d.x) * 90.0, -70.0)
	e.velocity = e.velocity.lerp((want - e.global_position).limit_length(1.0) * e.speed * 1.6, 0.06)
	e.move_and_slide()
	if e.cooldown <= 0.0 and d.length() < float(e.stats.range) * 1.3:
		machine.to(&"Shoot")


## Divers make a pass and climb away again, so one is never simply sitting on your sword.
## How they come in depends on the creature; contact does the damage.
func _swoop(p: Player, d: Vector2) -> void:
	e.face(d.x)
	var chest := p.global_position + Vector2(0, -24)
	var style := String(e.stats.get("style", "chase"))
	if e.cooldown > 0.0:
		var perch := p.global_position + Vector2(-signf(d.x) * (80.0 if style == "dive" else 110.0), -120.0 if style == "dive" else -90.0)
		e.velocity = e.velocity.lerp((perch - e.global_position).limit_length(1.0) * e.speed * 1.3, 0.06)
		e.sprite.play("run")
		e.move_and_slide()
		return
	var away := 1.2
	match style:
		"dive":
			e.velocity = e.velocity.lerp((chest - e.global_position).normalized() * e.speed * 2.6, 0.12)
			e.sprite.play("attack")
			away = 2.2
		"weave":
			var aim := (chest + Vector2(0, sin(machine.time * 4.5) * 52.0) - e.global_position).normalized()
			e.velocity = e.velocity.lerp(aim * e.speed * 1.3, 0.08)
			e.sprite.play("run")
			away = 1.4
		_:
			e.velocity = e.velocity.lerp((chest - e.global_position).normalized() * e.speed * 1.5, 0.08)
			e.sprite.play("run")
	if e.global_position.distance_to(chest) < 20.0 or (style == "dive" and e.global_position.y > chest.y + 6.0):
		e.cooldown = away
	e.move_and_slide()
