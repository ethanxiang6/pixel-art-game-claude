extends EnemyState
## Winds up and looses: one shot, or a spread, by the enemy's "shot" stats. It aims where you are
## going, not where you are, so walking in a straight line is no defence; and unlike a swing, the
## wind-up can be broken, so getting in close and hitting first is the answer to an archer. A snap
## shot (taken when you have crowded it) comes sooner.

var fired := false
var windup := 0.5


func enter(_prev: StringName, data: Dictionary) -> void:
	fired = false
	var shot: Dictionary = e.stats.shot
	windup = float(shot.windup) * (0.6 if data.get("snap", false) else 1.0)
	e.sprite.play("attack", true)
	e.sprite.speed = maxf(0.3, e.sprite.time_of("attack", int(shot.get("frame", 2))) / windup)


func update(delta: float) -> void:
	var shot: Dictionary = e.stats.shot
	if e.flying:
		e.velocity = e.velocity.lerp(Vector2.ZERO, 0.1)
	else:
		e.velocity.x = move_toward(e.velocity.x, 0.0, 600.0 * delta)
		e.gravity(delta)
	e.move_and_slide()
	var p := e.player()
	if p != null and not fired:
		e.face(p.global_position.x - e.global_position.x)
	if machine.time >= windup and not fired:
		fired = true
		if p != null:
			var from := e.global_position + (Vector2.ZERO if e.flying else Vector2(e.facing * 12.0, -32.0))
			var chest := p.global_position + Vector2(0, -26)
			# lead the target: further for the sharper ones, never for shots that steer themselves
			var lead := 0.0 if shot.has("homing") else clampf(0.3 + 0.05 * float(e.stats.get("tier", 1)), 0.3, 0.85)
			var flight := from.distance_to(chest) / float(shot.speed)
			var aim := (chest + Vector2(p.velocity.x * flight * lead, 0.0) - from).angle()
			var n := int(shot.get("n", 1))
			for i in n:
				var a := aim + (i - (n - 1) * 0.5) * deg_to_rad(float(shot.get("spread", 0.0)))
				var pr := Projectile.fire(e.get_parent(), from, Vector2.from_angle(a) * float(shot.speed), e.weapon.damage, false, shot.anim)
				pr.homing = shot.get("homing", 0.0)
				pr.knockback = shot.get("kb", 90.0)
				pr.life = shot.get("life", 3.0)
				pr.effects = e.weapon.effects
	if machine.time >= maxf(e.sprite.duration("attack") / e.sprite.speed, windup + 0.2):
		machine.to(&"Chase")


func exit() -> void:
	e.sprite.speed = 1.0
	e.cooldown = randf_range(1.4, 2.0)
