class_name Sheep
extends Node2D
## One of a flock that has strayed. It grazes until the knight comes close, and then walks away
## from him: so it is driven by standing on the far side of where it should go. Once inside its
## fold it stays there.

const FLEE_RANGE := 84.0
const WALK := 46.0
const TROT := 78.0

var area: GameArea
var fold: SheepFold
var penned := false
var _sprite := SheetSprite.new()
var _drift := 0.0     ## which way it is ambling when left alone
var _drift_t := 0.0
var _bleat := 0.0


func _ready() -> void:
	z_index = 2
	_sprite.sheet = "sheep"
	add_child(_sprite)
	_drift_t = randf_range(0.5, 3.0)
	_settle()


func _settle() -> void:
	if area != null:
		position.y = area.surface(int(position.x / GameArea.T))


func _process(delta: float) -> void:
	if area == null:
		return
	var p := area.player
	var vx := 0.0
	_bleat = maxf(0.0, _bleat - delta)
	_drift_t -= delta
	if _drift_t <= 0.0:
		_drift_t = randf_range(1.5, 4.0)
		_drift = [-1.0, 0.0, 0.0, 1.0].pick_random()
	if penned:
		vx = _drift * 10.0
		if position.x < fold.x0 + 12.0:
			vx = 12.0
		elif position.x > fold.x1 - 12.0:
			vx = -12.0
	elif p != null and absf(p.global_position.x - position.x) < FLEE_RANGE and absf(p.global_position.y - position.y) < 70.0:
		var away := signf(position.x - p.global_position.x)
		if away == 0.0:
			away = 1.0
		vx = away * (TROT if absf(p.velocity.x) > Player.JOG + 10.0 else WALK)
		if _bleat <= 0.0:
			_bleat = randf_range(2.5, 5.0)
			Audio.play("bleat", -12.0, 0.15)
	else:
		vx = _drift * 8.0
	position.x = clampf(position.x + vx * delta, fold.range_x0, fold.range_x1)
	_settle()
	if absf(vx) > 20.0:
		_sprite.play("run")
	else:
		_sprite.play("idle")
	if vx != 0.0:
		_sprite.flip_h = vx < 0.0
	if not penned and position.x > fold.x0 and position.x < fold.x1:
		penned = true
		Audio.play("pickup", -8.0)
		fold.count_in()
