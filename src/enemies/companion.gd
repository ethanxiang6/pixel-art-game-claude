class_name Companion
extends Node2D
## A beast that was beaten nearly down and then fed instead of finished. It follows the knight
## from place to place, goes for whatever goes for him, and cannot be hurt. One at a time; it is
## kept in the save as Game.data.pet.

const TAME_AT := 0.35         ## an enemy can be tamed at or under this much of its health
const FOOD := "berry"
const REACH := 150.0          ## how far from the knight it will go after something
const BITE_EVERY := 0.9

var kind := "slime"
var area: GameArea
var player: Player
var _sprite := SheetSprite.new()
var _flying := false
var _bite := 0.0
var _t := 0.0
var _damage := 6


## Whether an enemy can be made a companion at all: beasts, not people or named things.
static func can_tame(e: Enemy) -> bool:
	return e.tag == "" and e.stats.get("ai", "") in ["hop", "swoop"] and not e.health.is_dead() \
			and e.health.hp * 100 <= e.health.max_hp * int(TAME_AT * 100.0) and Inv.count(FOOD) > 0


## Feeds an enemy and takes it on: it leaves the fight and a companion stands where it was.
static func tame(e: Enemy) -> void:
	Inv.remove(FOOD, 1)
	Game.data["pet"] = e.kind
	Audio.play("tame", -4.0, 0.0)
	Events.toast.emit("%s eats from your hand. It will follow you now." % (e.stats.get("name", e.kind.capitalize())))
	var at := e.global_position
	if e.area != null:
		e.area.mark_dead(e.key)
		var p: Player = e.area.player
		e.queue_free()
		ensure(e.area, p, at)


## Puts the saved companion (if there is one) into an area beside the knight.
static func ensure(in_area: GameArea, p: Player, at := Vector2.INF) -> void:
	if in_area == null or p == null:
		return
	for n in in_area.entities().get_children():
		if n is Companion:
			n.queue_free()
	var pet: String = Game.data.get("pet", "")
	if pet == "" or not DB.ENEMIES.has(pet):
		return
	var c := Companion.new()
	c.kind = pet
	c.area = in_area
	c.player = p
	c.position = at if at != Vector2.INF else p.global_position + Vector2(-24, 0)
	in_area.entities().add_child.call_deferred(c)


static func dismiss() -> void:
	Game.data["pet"] = ""
	for n in (Engine.get_main_loop() as SceneTree).get_nodes_in_group(&"companions"):
		n.queue_free()


func _ready() -> void:
	add_to_group(&"companions")
	var st: Dictionary = DB.ENEMIES[kind]
	_flying = st.get("ai", "") == "swoop"
	_damage = 5 + int(st.get("dmg", 8))
	_sprite.sheet = st.sheet
	add_child(_sprite)
	z_index = 4
	# a brass tag, so it is never taken for a wild one
	var tag := Sprite2D.new()
	tag.texture = UiTheme.tex("pip_on")
	tag.position = Vector2(0, -float(st.size[1]) - 10.0)
	add_child(tag)


func _process(delta: float) -> void:
	if not is_instance_valid(player) or area == null:
		return
	_t += delta
	_bite = maxf(0.0, _bite - delta)
	# what is it going for: the nearest thing hostile that is close to the knight, else the knight's heel
	var foe: Enemy = null
	var best := REACH
	for e in get_tree().get_nodes_in_group(&"enemies"):
		var en := e as Enemy
		if en != null and not en.health.is_dead():
			var d := en.global_position.distance_to(player.global_position)
			if d < best:
				best = d
				foe = en
	var goal := player.global_position + Vector2(-26.0 * player.facing, 0)
	if foe != null:
		goal = foe.global_position
	var dx := goal.x - position.x
	var speed := 150.0 if absf(dx) > 120.0 else 96.0
	var moving := absf(dx) > 10.0
	if moving:
		position.x += signf(dx) * minf(absf(dx), speed * delta)
		_sprite.flip_h = dx < 0.0
	if _flying:
		var want := (goal.y if foe != null else player.global_position.y - 44.0) + sin(_t * 3.0) * 6.0
		position.y = lerpf(position.y, want, 1.0 - exp(-4.0 * delta))
	else:
		position.y = area.surface(int(position.x / GameArea.T))
	if position.distance_to(player.global_position) > 520.0:   # left behind: it catches up
		position = player.global_position + Vector2(-24, 0)
	if foe != null and absf(foe.global_position.x - position.x) < 20.0 and absf(foe.global_position.y - position.y) < 44.0 and _bite <= 0.0:
		_bite = BITE_EVERY
		_sprite.play("attack", true)
		foe.health.damage(_damage)
		foe._bar.ping()
		Art.flash(foe.sprite)
		Art.number(foe.get_parent(), foe.global_position + Vector2(0, -foe.size.y - 6.0), str(_damage), Color("b4dbdd"))
		Audio.play("hit", -9.0, 0.12)
	elif _sprite.anim != "attack" or not _sprite.playing:
		_sprite.play("run" if moving else "idle")
