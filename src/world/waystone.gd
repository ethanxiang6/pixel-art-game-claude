class_name Waystone
extends Node2D
## A fast travel point. It does nothing until you walk up and attune it; from then on it appears on
## the map, and you can travel to it from the map or from any other waystone.

var way_id := ""
var _sprite: SheetSprite
var _light: PointLight2D
var _it: Interactable


func _ready() -> void:
	_sprite = SheetSprite.new()
	_sprite.sheet = "waystone"
	add_child(_sprite)
	_light = Art.light(Color(0.45, 0.85, 1.0), 0.9, 0.8, 0.5)
	_light.position = Vector2(0, -30)
	add_child(_light)
	_it = Interactable.make(self, "Attune", Vector2(34, 56))
	_it.prompt_offset = Vector2(0, -62)
	_it.interacted.connect(_use)
	_refresh()


func _refresh() -> void:
	var on := Game.way_unlocked(way_id)
	_sprite.play("on" if on else "off")
	_light.visible = on
	_it.prompt = "Travel" if on else "Attune"


func _use(_p: Player) -> void:
	if not Game.way_unlocked(way_id):
		Game.unlock_way(way_id)
		_refresh()
		Art.fx(get_parent(), position + Vector2(0, -30), "spark", Color(0.5, 0.9, 1.0))
		Events.toast.emit("Waystone attuned: %s. It is on your map now." % DB.ways()[way_id].title)
	else:
		Events.waystone_used.emit(way_id)
