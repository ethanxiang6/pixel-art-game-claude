class_name Hitbox
extends Area2D
## Deals damage to Hurtboxes it overlaps while `active`. Its collision mask picks the target team.

signal landed(hurtbox: Hurtbox)

const PLAYER_TARGETS := 16  ## mask for hitboxes owned by the player
const ENEMY_TARGETS := 8    ## mask for hitboxes owned by enemies

@export var damage := 10
@export var knockback := 130.0
## Continuous boxes (body contact) keep hitting; one-shot boxes hit each target once per activation.
@export var continuous := false

## Status effects this hit may apply: {"burn": chance, "freeze": chance, ...}. See Combat.
var effects := {}
var crit := 0.0      ## chance in percent of a critical hit (+50% damage)
var leech := 0.0     ## health restored to the attacker on a critical hit
var elem_pct := 0.0  ## bonus damage in percent when an effect triggers
var stun := 0.0      ## seconds the victim is held (the Bell Keeper's toll)
var poise := 1.0     ## how hard the blow staggers: an enemy loses its footing when its poise runs out

var active := false:
	set(v):
		if v == active:
			return
		active = v
		_hit.clear()
		set_deferred(&"monitoring", v)

var _hit := {}


func _ready() -> void:
	monitoring = active
	area_entered.connect(_try)


func _physics_process(_delta: float) -> void:
	if active and continuous and monitoring:
		for a in get_overlapping_areas():
			_try(a)


func _try(a: Area2D) -> void:
	if not active or a is not Hurtbox or (not continuous and _hit.has(a)):
		return
	if (a as Hurtbox).receive(self):
		_hit[a] = true
		landed.emit(a)
