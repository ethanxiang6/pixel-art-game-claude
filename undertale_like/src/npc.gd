class_name Npc
extends StaticBody2D
## Anything solid the player can talk to. Edit `lines` per instance in the inspector.

signal dialogue_requested(lines: PackedStringArray)

@export var texture_id := "npc"
@export var lines := PackedStringArray(["..."])


func _ready() -> void:
	$Sprite2D.texture = AssetGenerator.get_texture(texture_id)


## Called by the player's interaction ray.
func interact() -> void:
	dialogue_requested.emit(lines)
