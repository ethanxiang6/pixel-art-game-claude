class_name Health
extends Node

signal changed(hp: int, max_hp: int)
signal died

@export var max_hp := 100
var hp := 100


func _ready() -> void:
	hp = max_hp


func setup(maximum: int, current := -1) -> void:
	max_hp = maximum
	hp = maximum if current < 0 else clampi(current, 1, maximum)
	changed.emit(hp, max_hp)


func is_dead() -> bool:
	return hp <= 0


func damage(n: int) -> void:
	if hp <= 0:
		return
	hp = maxi(0, hp - n)
	changed.emit(hp, max_hp)
	if hp == 0:
		died.emit()


func heal(n: int) -> void:
	if hp <= 0 or n <= 0:
		return
	hp = mini(max_hp, hp + n)
	changed.emit(hp, max_hp)
