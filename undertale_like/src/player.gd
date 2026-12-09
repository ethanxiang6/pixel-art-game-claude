class_name Player
extends CharacterBody2D
## Top-down, strictly 4-directional movement. Z / Enter talks to whatever is in front.

const SPEED := 60.0
const REACH := 10.0  ## how far past the feet-centre the interaction ray extends

var frozen := false  ## set by the world while a dialogue is open
var facing := Vector2.DOWN

var _horizontal_wins := false  ## which axis continues when two directions are held

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _ray: RayCast2D = $InteractRay


func _ready() -> void:
	_sprite.texture = AssetGenerator.get_texture("player")
	_ray.target_position = facing * REACH


func _physics_process(_delta: float) -> void:
	var dir := Vector2.ZERO if frozen else _read_direction()
	velocity = dir * SPEED
	if dir != Vector2.ZERO:
		facing = dir
		_ray.target_position = dir * REACH
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if frozen or not event.is_action_pressed("interact"):
		return
	_ray.force_raycast_update()
	var target := _ray.get_collider()
	if target != null and target.has_method("interact"):
		get_viewport().set_input_as_handled()
		target.interact()


## One axis at a time: if two directions are held, keep going the way we already were.
func _read_direction() -> Vector2:
	var h := signf(Input.get_axis("move_left", "move_right"))
	var v := signf(Input.get_axis("move_up", "move_down"))
	if h != 0.0 and v != 0.0:
		if _horizontal_wins:
			v = 0.0
		else:
			h = 0.0
	elif h != 0.0:
		_horizontal_wins = true
	elif v != 0.0:
		_horizontal_wins = false
	return Vector2(h, v)
