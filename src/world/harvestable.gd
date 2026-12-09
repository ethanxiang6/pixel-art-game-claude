class_name Harvestable
extends Node2D
## A plant you can pick. Regrows on the same rules as enemies (rest, or five minutes away).

const KINDS := {
	"herb": {"sheet": "herb", "item": "herb", "n": [1, 2]},
	"berry": {"sheet": "berry", "item": "berry", "n": [2, 3]},
	"shroom": {"sheet": "shroom", "item": "mushroom", "n": [1, 2]},
	"stick": {"sheet": "stick", "item": "stick", "n": [1, 2]},
	"gravel": {"sheet": "gravel", "item": "gravel", "n": [1, 2]},
}

var kind := "herb"
var key := ""
var area: GameArea
var _sprite: SheetSprite
var _it: Interactable


func _ready() -> void:
	var k: Dictionary = KINDS[kind]
	_sprite = SheetSprite.new()
	_sprite.sheet = k.sheet
	add_child(_sprite)
	_it = Interactable.make(self, "Gather", Vector2(22, 24))
	_it.prompt_offset = Vector2(0, -26)
	_it.interacted.connect(_gather)
	if area != null and area.rt.dead.has(key):
		_sprite.play("empty")
		_it.enabled = false


func _gather(_p: Player) -> void:
	var k: Dictionary = KINDS[kind]
	var n := randi_range(int(k.n[0]), int(k.n[1]))
	Inv.add(k.item, n)
	Events.toast.emit("%s x%d" % [DB.item_name(k.item), n])
	_sprite.play("empty")
	_it.enabled = false
	if area != null:
		area.mark_dead(key)
