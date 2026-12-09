class_name Pickup
extends Area2D
## Loot on the ground: pops out, settles, drifts to a nearby player and vanishes after
## Game.RESPAWN_TIME whether or not the player is still in the area.

const MAGNET := 60.0

var item := "coin"
var amount := 1
var born := 0.0
var taken := false
var area: GameArea
var _vel := Vector2.ZERO
var _resting := false


static func spawn(in_area: GameArea, parent: Node, pos: Vector2, item_id: String, n: int, born_at: float, pop: bool) -> Pickup:
	var p := Pickup.new()
	p.area = in_area
	p.item = item_id
	p.amount = n
	p.born = born_at
	p.position = pos
	p._resting = not pop
	if pop:
		p._vel = Vector2(randf_range(-55.0, 55.0), randf_range(-190.0, -120.0))
	parent.add_child.call_deferred(p)  # may be called from a physics callback
	return p


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	z_index = 6
	var circle := CircleShape2D.new()
	circle.radius = 7.0
	var shape := CollisionShape2D.new()
	shape.shape = circle
	shape.position = Vector2(0, -6)
	add_child(shape)
	var s := Sprite2D.new()
	s.texture = Art.icon("coin") if item == "coin" else Art.item_icon(item)
	if item != "coin":
		s.modulate = Art.item_tint(item)
	s.position = Vector2(0, -8)
	add_child(s)
	body_entered.connect(_collect)


func _physics_process(delta: float) -> void:
	if taken:
		return
	if Game.now() - born > Game.RESPAWN_TIME:
		taken = true
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.5)
		tw.tween_callback(queue_free)
		return
	var pl := area.player if area != null else null
	if pl != null and _resting and position.distance_to(pl.global_position + Vector2(0, -20)) < MAGNET:
		position = position.move_toward(pl.global_position + Vector2(0, -16), 150.0 * delta)
		return
	if _resting:
		return
	_vel.y += 600.0 * delta
	position += _vel * delta
	if _vel.y > 0.0 and area != null and area.solid_at(position + Vector2(0, 1)):
		position.y = floorf(position.y / GameArea.T) * GameArea.T
		_resting = true


func _collect(body: Node2D) -> void:
	if taken or body is not Player or (not _resting and _vel.y < 0.0):
		return
	taken = true
	Audio.play("coin" if item == "coin" else "pickup", -8.0)
	if item == "coin":
		Game.add_coins(amount)
		Art.number(get_parent(), position + Vector2(0, -14), "+%d" % amount, Color("fede5e"))
	elif DB.is_gear(item):
		Gear.add(item)
	else:
		Inv.add(item, amount)
		Events.toast.emit("%s x%d" % [DB.item_name(item), amount])
	queue_free()
