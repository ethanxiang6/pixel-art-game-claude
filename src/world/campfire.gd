class_name Campfire
extends Node2D
## Rest point: heals, respawns enemies, saves, and lets you cook. The menu lives in the UI.

var camp_id := ""


func _ready() -> void:
	var s := SheetSprite.new()
	s.sheet = "campfire"
	s.play("lit")
	add_child(s)
	var l := Art.light(Color(1.0, 0.52, 0.2), 1.2, 0.85, 0.35)
	l.position = Vector2(0, -12)
	add_child(l)
	var it := Interactable.make(self, "Rest", Vector2(38, 30))
	it.prompt_offset = Vector2(0, -30)
	it.interacted.connect(func(_p: Player) -> void: Events.campfire_used.emit(self))
