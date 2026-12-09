extends EnemyState
## A hopper's real attack. It gathers itself (the tell), then throws itself at where you are
## standing: nothing stops it in the air, and it hits harder than a brush against it does. When it
## lands it is spent and open. How it leaps is the enemy's "pounce" stats: most go up and over,
## some slide along the floor, some drop from high.

const SPENT := 0.6

var windup := 0.4
var leapt := false
var landed_at := -1.0
var slide := 0.0


func enter(_prev: StringName, _data: Dictionary) -> void:
	var po: Dictionary = e.stats.get("pounce", {})
	windup = po.get("windup", 0.4)
	slide = po.get("grip", 0.0)
	leapt = false
	landed_at = -1.0
	e.attacking = true
	e.armored = true
	e.sprite.play("attack", true)
	e.sprite.speed = maxf(0.3, e.sprite.time_of("attack", 2) / windup)


func update(delta: float) -> void:
	var p := e.player()
	if not leapt:
		e.velocity.x = move_toward(e.velocity.x, 0.0, 900.0 * delta)
		if p != null:
			e.face(p.global_position.x - e.global_position.x)
		if machine.time >= windup:
			leapt = true
			var po: Dictionary = e.stats.get("pounce", {})
			var vy: float = po.get("vy", 230.0)
			var dx := p.global_position.x - e.global_position.x if p != null else e.facing * 60.0
			var air := maxf(0.2, 2.0 * vy / Enemy.GRAVITY)
			var vx := signf(dx) * float(po.vx) if po.has("vx") else clampf(dx / air, -300.0, 300.0)
			e.velocity = Vector2(vx, -vy)
			e.contact.damage = roundi(e.contact_base * 1.3)
			e.sprite.play("run", true)
			e.sprite.speed = 1.0
	elif landed_at < 0.0:
		var down := e.is_on_floor() and machine.time > windup + 0.12
		if slide > 0.0:
			e.velocity.x = move_toward(e.velocity.x, 0.0, slide * delta)
			down = down and (absf(e.velocity.x) < 30.0 or e.is_on_wall())
		if down or machine.time > windup + 1.6:
			landed_at = machine.time
			e.armored = false
			e.open = SPENT + 0.2
			e.contact.damage = e.contact_base
			e.velocity.x = 0.0
			e.sprite.play("idle")
			e._touch_down()
	else:
		e.velocity.x = move_toward(e.velocity.x, 0.0, 900.0 * delta)
		if machine.time - landed_at >= SPENT:
			machine.to(&"Chase")
			return
	e.gravity(delta)
	e.move_and_slide()


func exit() -> void:
	e.armored = false
	e.attacking = false
	e.contact.damage = e.contact_base
	e.sprite.speed = 1.0
	e.cooldown = randf_range(1.2, 1.9)
