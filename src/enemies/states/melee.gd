extends EnemyState
## A committed attack: a wind-up you can read, a short active window, then a recovery in which the
## enemy is wide open. It tracks you for most of the wind-up and then the blow goes where it was
## aimed, so stepping out of reach or rolling through it both work; standing and swinging does not,
## because nothing interrupts it once it has begun. Timings, reach, lunge and how many blows come in
## a row are the enemy's "swing" stats. A riposte (after turning a blow aside) is the same, faster.

var windup := 0.42
var active := 0.16
var recover := 0.4
var lunge := 60.0
var swings := 1
var fast := false
var _t0 := 0.0
var _opened := false


func enter(_prev: StringName, data: Dictionary) -> void:
	var swing: Dictionary = e.stats.get("swing", {})
	fast = data.get("fast", false)
	swings = int(swing.get("combo", 1))
	recover = maxf(0.25, float(swing.get("total", 0.95)) - float(swing.get("windup", 0.42)) - float(swing.get("active", 0.16)))
	lunge = swing.get("lunge", 60.0)
	e.attacking = true
	e.riposte = false
	_begin(0.55 if fast else 1.0)


func _begin(pace: float) -> void:
	var swing: Dictionary = e.stats.get("swing", {})
	windup = float(swing.get("windup", 0.42)) * pace
	if pace >= 1.0 and int(e.stats.get("tier", 1)) >= 6:
		windup += randf_range(0.0, 0.16)  # the practised ones hold a blow a beat, to catch an early roll
	active = swing.get("active", 0.16)
	_t0 = machine.time
	_opened = false
	e.armored = true
	e.sprite.play("attack", true)
	e.sprite.speed = maxf(0.3, e.sprite.time_of("attack", int(swing.get("frame", 2))) / windup)


func update(delta: float) -> void:
	var t := machine.time - _t0
	var p := e.player()
	if t < windup * 0.7 and p != null:
		e.face(p.global_position.x - e.global_position.x)
	e.weapon.active = t >= windup and t < windup + active
	if t >= windup + active and not _opened:
		_opened = true
		e.armored = false
		if swings > 1 and p != null and absf(p.global_position.x - e.global_position.x) < e.reach() * 1.6:
			swings -= 1
			_begin(0.6)
			return
		e.open = recover + 0.2
	e.velocity.x = move_toward(e.velocity.x, e.facing * lunge if e.weapon.active else 0.0, 900.0 * delta)
	e.gravity(delta)
	e.move_and_slide()
	if t >= windup + active + recover:
		machine.to(&"Chase")


func exit() -> void:
	e.weapon.active = false
	e.armored = false
	e.attacking = false
	e.sprite.speed = 1.0
	e.cooldown = randf_range(0.9, 1.5)
