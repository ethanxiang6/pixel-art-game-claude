class_name Gate
extends StaticBody2D
## A sealed gate that opens for good once a flag is set.

var flag := ""
var _sprite: SheetSprite
var _shape: CollisionShape2D
var _it: Interactable


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	z_index = -1
	_sprite = SheetSprite.new()
	_sprite.sheet = "gate"
	add_child(_sprite)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(20, 128)
	_shape = CollisionShape2D.new()
	_shape.shape = rect
	_shape.position = Vector2(0, -64)
	add_child(_shape)
	_it = Interactable.make(self, "Examine", Vector2(70, 40))
	_it.interacted.connect(func(_p: Player) -> void: Dialogue.start("gate"))
	Events.flag_changed.connect(_on_flag)
	_refresh()


func _on_flag(f: String) -> void:
	if f == flag:
		_refresh()


func _refresh() -> void:
	var open := Game.flag(flag)
	_sprite.play("open" if open else "closed")
	_shape.set_deferred(&"disabled", open)
	_it.enabled = not open
