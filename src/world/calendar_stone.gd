class_name CalendarStone
extends Node2D
## One of the twelve standing stones of the Twelve Stones. It is dark while the beast that holds
## its month lives, and lit for good once that Keeper is released. Reading it says which month it
## is and, once Archivist Lune has worked out the script, whose name is cut under it.

var boss := ""
var _sprite := SheetSprite.new()
var _light: PointLight2D


func _ready() -> void:
	_sprite.sheet = "calstone"
	add_child(_sprite)
	var it := Interactable.make(self, "Read", Vector2(30, 60))
	it.prompt_offset = Vector2(0, -92)
	it.interacted.connect(_read)
	Events.flag_changed.connect(_on_flag)
	_refresh()


func lit() -> bool:
	return Game.flag("boss_" + boss)


func _refresh() -> void:
	_sprite.play("lit" if lit() else "dark", true)
	if lit() and _light == null:
		_light = Art.light(Color("fede5e"), 0.7, 0.8, 0.5)
		_light.position = Vector2(0, -60)
		add_child(_light)


func _on_flag(_f: String) -> void:
	_refresh()


func _read(_p: Player) -> void:
	var k: Array = Story.KEEPERS[boss]
	var who: String = k[1] if Game.flag("names_read") else "a name in a script you cannot read"
	if lit():
		Dialogue.say("%s. Under it, %s, who kept %s. The stone is warm, and the month has moved on." % [k[0], who, k[2]])
	else:
		Dialogue.say("%s. Under it, %s, and a date. The stone is cold. Something is still holding this month where it stood." % [k[0], who])
