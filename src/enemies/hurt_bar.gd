class_name HurtBar
extends Node2D
## A small health bar over an enemy, shown for a few seconds after it has been struck.

const W := 22.0
const SHOW := 3.0

var enemy: Enemy
var _t := 0.0
var _trail := 1.0


func _ready() -> void:
	z_index = 30
	visible = false


## Called when the enemy is hit.
func ping() -> void:
	if not visible:
		_trail = 1.0
	_t = SHOW
	visible = true
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	_t -= delta
	var frac := float(enemy.health.hp) / maxf(1.0, enemy.health.max_hp)
	_trail = maxf(frac, move_toward(_trail, frac, delta * 0.8))
	if _t <= 0.0 or enemy.health.is_dead():
		visible = false
	modulate.a = clampf(_t * 2.0, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	var frac := float(enemy.health.hp) / maxf(1.0, enemy.health.max_hp)
	var at := Vector2(-W * 0.5, -enemy.size.y - 9.0)
	draw_rect(Rect2(at - Vector2.ONE, Vector2(W + 2.0, 5)), UiTheme.INK)
	draw_rect(Rect2(at, Vector2(W, 3)), Color("13304b"))
	draw_rect(Rect2(at, Vector2(roundf(W * _trail), 3)), Color("fbf7ee"))
	var fill := roundf(W * frac)
	if fill > 0.0:
		draw_rect(Rect2(at, Vector2(fill, 3)), Color("b63a49"))
		draw_rect(Rect2(at, Vector2(fill, 1)), Color("f06376"))
