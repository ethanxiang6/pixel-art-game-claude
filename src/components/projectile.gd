class_name Projectile
extends Hitbox
## A flying Hitbox: spell bolts, arrows, enemy shots and boss debris. Flies dead straight (no gravity),
## pops on the first hit or on solid ground, and vanishes when its `life` runs out.

var velocity := Vector2.ZERO
var life := 3.0
var homing := 0.0     ## turn rate in radians per second toward the player; 0 flies straight
var ghost := false    ## passes through terrain (boss attacks that fall from the sky)
var _sprite: SheetSprite


static func fire(parent: Node, pos: Vector2, vel: Vector2, dmg: int, from_player: bool, anim: String, tint := Color.WHITE) -> Projectile:
	var p := Projectile.new()
	var circle := CircleShape2D.new()
	circle.radius = 4.0
	var shape := CollisionShape2D.new()
	shape.shape = circle
	p.add_child(shape)
	p._sprite = SheetSprite.new()
	p._sprite.sheet = "eshot" if (SheetMeta.SHEETS["eshot"].anims as Dictionary).has(anim) else "proj"
	p._sprite.play(anim, true)
	p._sprite.modulate = tint
	p.add_child(p._sprite)
	p.collision_layer = 0
	p.collision_mask = (PLAYER_TARGETS if from_player else ENEMY_TARGETS) | 1
	p.damage = dmg
	p.knockback = 90.0
	p.velocity = vel
	p.rotation = vel.angle()
	p.position = pos
	p.z_index = 15
	p.active = true
	parent.add_child.call_deferred(p)
	return p


func _ready() -> void:
	super()
	body_entered.connect(_on_body)
	landed.connect(func(_h: Hurtbox) -> void: _pop())


func _on_body(_b: Node) -> void:
	if not ghost:
		_pop()


func _physics_process(delta: float) -> void:
	super(delta)
	if homing > 0.0:
		var p := get_tree().get_first_node_in_group(&"player") as Player
		if p != null:
			var want := (p.global_position + Vector2(0, -26) - global_position).angle()
			velocity = Vector2.from_angle(rotate_toward(velocity.angle(), want, homing * delta)) * velocity.length()
			rotation = velocity.angle()
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _pop() -> void:
	Art.fx(get_parent(), position, "spark", _sprite.modulate.lerp(Color.WHITE, 0.4))
	queue_free()
