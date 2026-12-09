extends PlayerState
## A forward roll with invulnerability for most of its length. Quick out and quick back to his
## feet: an attack pressed during the roll comes out the moment it ends.

const TIME := 0.3
const SPEED := 240.0
const IFRAMES := 0.24
const SHEET_TIME := 0.375  ## how long the roll animation runs at its own pace

var dir := 1.0
var _ghost_t := 0.0


func enter(_prev: StringName, _data: Dictionary) -> void:
	dir = p.axis() if p.axis() != 0.0 else float(p.facing)
	p.face(dir)
	p.sprite.speed = SHEET_TIME / TIME
	p.sprite.play("roll", true)
	p.hurtbox.invincible = maxf(p.hurtbox.invincible, IFRAMES)
	Art.fx(p.get_parent(), p.global_position + Vector2(0, -8), "dust")
	Audio.play("roll", -6.0)


func update(delta: float) -> void:
	p.velocity.x = dir * SPEED * (1.0 if machine.time < TIME * 0.75 else 0.5)
	_ghost_t -= delta
	if _ghost_t <= 0.0:   # the roll leaves a trail of where he was
		_ghost_t = 0.05
		Art.ghost(p.sprite, p, Color(0.7, 0.85, 1.0, 0.4))
	p.gravity(delta)
	p.slide(dir)
	if machine.time >= TIME:
		p.ground_or_air()


func exit() -> void:
	p.sprite.speed = 1.0
