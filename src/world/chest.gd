class_name Chest
extends Node2D
## Opens once per save file (Game.once).

var key := ""
var loot := {}
var secret := false  ## only the All-Seeing Palm reveals it
var _sprite: SheetSprite
var _it: Interactable


func _ready() -> void:
	_sprite = SheetSprite.new()
	_sprite.sheet = "chest"
	add_child(_sprite)
	_it = Interactable.make(self, "Open", Vector2(30, 26))
	_it.prompt_offset = Vector2(0, -28)
	_it.interacted.connect(_open)
	if Game.once(key):
		_sprite.play("open")
		_it.enabled = false
	elif secret:
		_reveal()
		Events.gear_changed.connect(_reveal)


func _reveal() -> void:
	var seen := Gear.relic("relic_palm")
	visible = seen
	_it.enabled = seen and not Game.once(key)


func _open(_p: Player) -> void:
	Game.mark_once(key)
	_sprite.play("open")
	_it.enabled = false
	Art.fx(get_parent(), position + Vector2(0, -14), "spark", Color(1.0, 0.9, 0.5))
	var got: Array[String] = []
	if loot.has("coins"):
		Game.add_coins(int(loot.coins))
		got.append("%d coins" % int(loot.coins))
	for item: String in loot.get("items", {}):
		Inv.add(item, int(loot.items[item]))
		got.append("%s x%d" % [DB.item_name(item), int(loot.items[item])])
	for gear_id: String in loot.get("gear", []):
		Gear.add(gear_id, false)
		got.append(DB.item_name(gear_id))
	Events.toast.emit("Found " + ", ".join(got))
	Game.save()
