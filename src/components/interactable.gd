class_name Interactable
extends Area2D
## Something the player can focus and press [E] on. Lives on the "interactable" layer (32).

signal interacted(player: Player)

var prompt := "Interact"
var rank := 0  ## higher wins when several are in reach (NPCs with quest business)
var prompt_offset := Vector2(0, -44)
var enabled := true:
	set(v):
		enabled = v
		set_deferred(&"monitorable", v)


static func make(parent: Node, prompt_text: String, size: Vector2, offset := Vector2.ZERO) -> Interactable:
	var i := Interactable.new()
	i.prompt = prompt_text
	i.collision_layer = 32
	i.collision_mask = 0
	i.monitoring = false
	var rect := RectangleShape2D.new()
	rect.size = size
	var shape := CollisionShape2D.new()
	shape.shape = rect
	shape.position = offset + Vector2(0, -size.y * 0.5)
	i.add_child(shape)
	parent.add_child(i)
	return i


func interact(player: Player) -> void:
	if enabled:
		interacted.emit(player)
