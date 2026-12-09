class_name Enemy
extends CharacterBody2D
## Data-driven enemy. `kind` picks a row of DB.ENEMIES; the States child holds the AI states
## (Patrol, Chase, Melee, Pounce, Shoot, Hurt, Dead) and the stats decide which of them get used.
##
## Fighting one is not a matter of hitting it first and often:
## - Poise. A blow only staggers when it empties the enemy's poise, and after a stagger the enemy
##   cannot be staggered again for a moment. Blows still wound; they just do not interrupt.
## - Commitment. Once an attack has started it is armoured: it will land unless you are elsewhere.
## - Openings. After its own attack an enemy is open for a moment: it takes half again as much and
##   staggers at a touch. That is when to strike.
## - Guard. Some turn aside whatever comes at their front, and answer it at once, until their guard
##   is beaten down, they are struck from behind, or they are caught in an opening.
## - Turns. Only two enemies press the attack at a time; the rest wait at arm's length.

const GRAVITY := 950.0
const GEAR_DROP := 0.04
const STEADY := 1.0        ## seconds after a stagger in which it cannot be staggered again
const OPEN_BONUS := 1.5    ## damage taken while recovering from its own attack
const TURNS := 2           ## how many enemies may be mid-attack at once

var kind := "slime"
var key := ""  ## id inside the area, used to remember that it is dead
var _bar := HurtBar.new()
var _tame: Interactable   ## offered when it is nearly beaten and the knight has something to feed it
var tag := ""  ## set on a quest's named elite: bigger, tougher, and reported by this tag when it dies
var elite_name := ""
var area: GameArea
var stats := {}
var facing := -1
var home := Vector2.ZERO
var size := Vector2(16, 12)
var speed := 40.0
var flying := false
var cooldown := 0.0
var _base_speed := 40.0
var _tint := Color.WHITE
var _hop := 0.0
var _airborne := false
var _reach := 30.0
# what a fight with it turns on
var poise := 1.0
var poise_max := 1.0
var armored := false    ## mid-attack: blows land but do not interrupt
var open := 0.0         ## seconds left of an opening
var guard := 0.0        ## frontal blows it can still turn aside
var guard_max := 0.0
var riposte := false    ## it has just turned a blow and means to answer
var attacking := false  ## it holds one of the area's attack turns
var evade_cd := 0.0
var contact_base := 0
var _steady := 0.0
var _unhit := 9.0
var _stance := false
# status effects
var _dot := 0.0      # damage per second from burning or poison
var _dot_t := 0.0
var _dot_tick := 0.0
var _dot_color := Color.WHITE
var _chill := 0
var _chill_t := 0.0
var _stun := 0.0
var _weak := 0.0

@onready var sprite: SheetSprite = $Sprite
@onready var health: Health = $Health
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var contact: Hitbox = $Contact
@onready var weapon: Hitbox = $Weapon
@onready var fsm: StateMachine = $States


func _ready() -> void:
	add_to_group(&"enemies")
	_bar.enemy = self
	add_child(_bar)
	_tame = Interactable.make(self, "Tame  (1 Brambleberry)", Vector2(34, 34))
	_tame.enabled = false
	_tame.interacted.connect(func(_p: Player) -> void: Companion.tame(self))
	stats = DB.ENEMIES[kind]
	size = Vector2(stats.size[0], stats.size[1])
	var might := 1.0
	var toughness := 1.0
	if tag != "":
		might = 1.4
		toughness = 5.0
		size *= 1.3
	_base_speed = stats.speed
	speed = _base_speed
	flying = stats.get("flying", false)
	sprite.sheet = stats.sheet
	if stats.get("tint", "") != "":
		_tint = Color(stats.tint)
	if tag != "":
		sprite.scale = Vector2(1.3, 1.3)
		_tint = _tint.lerp(Color("fede5e"), 0.3)
		var label := UiTheme.shadowed(elite_name, UiTheme.GOLD)
		label.theme = UiTheme.make()
		add_child(label)
		label.reset_size()
		label.position = Vector2(-label.size.x * 0.5, -size.y - 22.0)
		label.z_index = 30
	sprite.self_modulate = _tint
	var center := Vector2.ZERO if flying else Vector2(0, -size.y * 0.5)
	_box($Collision, size, center)
	_box($Hurtbox/Shape, size + Vector2(4, 2), center)
	_box($Contact/Shape, size - Vector2(2, 2), center)
	_reach = float(stats.get("swing", {}).get("reach", 30.0))
	_box($Weapon/Shape, Vector2(_reach, 40), Vector2(7.0 + _reach * 0.5, -24))
	health.setup(roundi(float(stats.hp) * toughness))
	contact.damage = roundi(float(stats.dmg) * might)
	contact_base = contact.damage
	poise_max = float(stats.get("poise", 2.0 if stats.ai == "melee" else 1.0)) * (2.0 if tag != "" else 1.0)
	poise = poise_max
	guard_max = float(stats.get("guard", 0.0))
	guard = guard_max
	contact.landed.connect(_on_contact)
	contact.active = stats.get("contact", true)
	weapon.damage = roundi(float(stats.dmg) * might)
	var element: String = stats.get("element", "")
	if element in ["burn", "freeze"]:
		contact.effects = {element: 0.5}
		weapon.effects = {element: 0.5}
	hurtbox.hit.connect(_on_hit)
	health.died.connect(_on_died)
	home = global_position
	fsm.start(self, &"Patrol")


func _physics_process(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)
	if _tame != null:
		_tame.enabled = Companion.can_tame(self)
		_tame.prompt_offset = Vector2(0, -size.y - 22.0)
	evade_cd = maxf(0.0, evade_cd - delta)
	open = maxf(0.0, open - delta)
	_steady = maxf(0.0, _steady - delta)
	_unhit += delta
	if _unhit > 2.5:
		poise = poise_max
	if _unhit > 4.0:
		guard = guard_max
	var on_platforms := not flying and (area == null or not area.inside_platform(global_position, size.x * 0.5, size.y))
	set_collision_mask_value(8, on_platforms)
	_tick_status(delta)


func _box(node: CollisionShape2D, extents: Vector2, at: Vector2) -> void:
	var r := RectangleShape2D.new()
	r.size = extents
	node.shape = r
	node.position = at


func player() -> Player:
	var p := get_tree().get_first_node_in_group(&"player") as Player
	return p if p != null and not p.health.is_dead() else null


func sees(p: Player) -> bool:
	var d := p.global_position - global_position
	return absf(d.x) < float(stats.sight) and absf(d.y) < (140.0 if flying else 70.0)


func face(dir: float) -> void:
	if dir == 0.0:
		return
	facing = 1 if dir > 0.0 else -1
	sprite.flip_h = facing < 0
	($Weapon/Shape as Node2D).position.x = (7.0 + _reach * 0.5) * facing


func gravity(delta: float) -> void:
	if not flying:
		velocity.y = minf(velocity.y + GRAVITY * delta, 520.0)


## True when the next step that way (its facing, unless told otherwise) would walk off a drop deeper
## than two tiles. Shallow steps are fine.
func ledge_ahead(side := 0) -> bool:
	if area == null:
		return false
	var ahead := global_position + Vector2((facing if side == 0 else side) * (size.x * 0.5 + 6.0), 0.0)
	for depth: float in [6.0, 22.0, 38.0]:
		if area.solid_at(ahead + Vector2(0, depth)):
			return false
	return true


## Ground movement: hoppers travel in hops (or slides, shuffles and blinks, by their "hop" stats),
## everything else walks.
func walk(dir: float, mult: float, delta: float) -> void:
	if stats.ai == "hop":
		var hop: Dictionary = stats.get("hop", {})
		_hop -= delta
		if is_on_floor():
			if _airborne:
				_airborne = false
				_touch_down()
			if _hop <= 0.0 and dir != 0.0:
				var wait: Array = hop.get("wait", [0.7, 1.1])
				_hop = randf_range(float(wait[0]), float(wait[1]))
				sprite.play("run", true)
				if stats.get("blink", false) and mult >= 1.0:
					_blink(dir)
				else:
					velocity = Vector2(dir * speed * float(hop.get("k", 2.4)) * mult, -float(hop.get("v", 200.0)))
					_airborne = true
			else:
				velocity.x = move_toward(velocity.x, 0.0, float(hop.get("grip", 700.0)) * delta)
				if not sprite.playing or sprite.anim != "run":
					sprite.play("idle")
	else:
		if Stepper.climb(self, dir) > 0.0:
			velocity.x = dir * speed * mult
		velocity.x = move_toward(velocity.x, dir * speed * mult, 500.0 * delta)
		sprite.play("run" if dir != 0.0 else "idle")


## Steps through the dark to a spot nearer the player, if there is floor there.
func _blink(dir: float) -> void:
	var to := global_position + Vector2(dir * 64.0, 0.0)
	if area != null and (not area.solid_at(to + Vector2(0, 6)) or area.solid_at(to + Vector2(0, -6))):
		return
	Art.fx(get_parent(), global_position + Vector2(0, -8), "spark", Color("6d63c6"))
	global_position = to
	Art.fx(get_parent(), global_position + Vector2(0, -8), "spark", Color("c7a3d9"))


func _touch_down() -> void:
	var trail: String = stats.get("trail", "")
	if trail == "" or health.is_dead():
		return
	var h := Hazard.make(get_parent(), global_position, Rect2(-9, -7, 18, 7), maxi(1, contact.damage / 3), Color("f89646")).sprite(trail)
	h.live = 1.6
	h.continuous = true
	h.knockback = 30.0
	h.effects = contact.effects
	h.z_index = 5


# ------------------------------------------------------------------ status effects

## burn / poison: damage over time. freeze: each hit slows, the third freezes solid.
## shock: a short stun. holy: an extra smite. void: takes 20% more damage for a while.
func apply_status(effect: String, hit_damage: int) -> void:
	match effect:
		"burn":
			_dot = maxf(_dot, 3.0 + hit_damage * 0.2)
			_dot_t = 3.0
			_dot_color = Combat.COLORS["burn"]
		"poison":
			_dot = maxf(_dot, 2.0 + hit_damage * 0.12)
			_dot_t = 5.0
			_dot_color = Combat.COLORS["poison"]
		"freeze":
			_chill += 1
			_chill_t = 4.0
			if _chill >= 3:
				_chill = 0
				stun(1.6)
		"shock":
			stun(0.5)
		"holy":
			health.damage(roundi(hit_damage * 0.3))
		"void":
			_weak = 4.0


func stun(seconds: float) -> void:
	if not health.is_dead():
		_stun = maxf(_stun, seconds)


func _tick_status(delta: float) -> void:
	var color := _tint
	if _dot_t > 0.0:
		_dot_t -= delta
		_dot_tick += delta
		color = _tint.lerp(_dot_color, 0.6)
		if _dot_tick >= 0.5:
			_dot_tick = 0.0
			health.damage(maxi(1, roundi(_dot * 0.5)))
	else:
		_dot = 0.0
	if _chill_t > 0.0:
		_chill_t -= delta
		color = _tint.lerp(Combat.COLORS["freeze"], 0.6)
	else:
		_chill = 0
	if _weak > 0.0:
		_weak -= delta
		color = _tint.lerp(Combat.COLORS["void"], 0.6)
	speed = _base_speed * (1.0 - 0.3 * mini(_chill, 2))
	if _stun > 0.0:
		_stun -= delta
		velocity = Vector2.ZERO
		color = Color(0.7, 0.9, 1.0)
	fsm.frozen = _stun > 0.0 and not health.is_dead()
	# Unseen enemies shimmer into view only when close, or always with the All-Seeing Palm.
	if stats.get("invisible", false) and not health.is_dead():
		var p := player()
		var near := p != null and global_position.distance_to(p.global_position) < 56.0
		color.a = 1.0 if (near or Gear.relic("relic_palm")) else 0.06
	sprite.self_modulate = color


## How far its weapon reaches from its middle.
func reach() -> float:
	return 7.0 + _reach


## How sharp it is, as a chance: later enemies read a swing and step out of it more often.
func wits() -> float:
	return clampf(0.2 + 0.05 * float(stats.get("tier", 1)), 0.25, 0.8)


## Only a couple of enemies press the attack at once; the rest hold off and wait.
func may_attack() -> bool:
	var busy := 0
	for n in get_tree().get_nodes_in_group(&"enemies"):
		if n != self and (n as Enemy).attacking:
			busy += 1
	return busy < TURNS


## Turning aside blows from the front. Not while attacking, reeling or held.
func guarding() -> bool:
	return guard > 0.0 and not armored and open <= 0.0 and _stun <= 0.0 and fsm.is_in(&"Chase")


## Stands braced behind its guard (the first frame of its attack, held) or drops out of it.
func stance(on: bool) -> void:
	if on == _stance:
		return
	_stance = on
	if on:
		sprite.play("attack", true)
		sprite.speed = 0.0
	else:
		sprite.speed = 1.0


func _on_contact(_h: Hurtbox) -> void:
	if flying:
		cooldown = maxf(cooldown, 1.4)  # it has had its pass: climb away before the next


func _on_hit(damage: int, from: Vector2, knockback: float) -> void:
	if fsm.is_in(&"Dead"):
		return
	var box := hurtbox.last
	var weight := box.poise if box != null else 1.0
	var r := Combat.resolve(box, damage, get_tree())
	var dmg: int = maxi(1, roundi(r.damage * Settings.deal_scale()))
	var away := signf(global_position.x - from.x)
	_unhit = 0.0
	if guarding() and signf(from.x - global_position.x) == float(facing):
		# turned aside: a fifth of the hurt, and it will answer unless that was the last of its guard
		guard -= weight
		health.damage(maxi(1, dmg / 5))
		_bar.ping()
		Audio.play("guard", -3.0)
		Art.number(get_parent(), global_position + Vector2(0, -size.y - 6.0), str(maxi(1, dmg / 5)), Color("a2b9dd"))
		Art.flash(sprite, Color(1.2, 1.6, 2.6))
		Art.fx(get_parent(), global_position + Vector2(facing * 10.0, -size.y * 0.6), "spark", Color(0.7, 0.85, 1.0))
		if health.is_dead():
			return
		if guard <= 0.0:
			open = 1.0
			_steady = STEADY
			poise = poise_max
			fsm.to(&"Hurt", {"dir": away, "kb": knockback, "time": 0.6})
		else:
			riposte = true
			velocity.x = away * 50.0
		return
	if _weak > 0.0:
		dmg = roundi(dmg * 1.2)
	var punished := open > 0.0
	if punished:
		dmg = roundi(dmg * OPEN_BONUS)
	Art.flash(sprite, Color(3.0, 2.6, 1.2) if punished else Color(3, 3, 3))
	for e: String in r.effects:
		apply_status(e, dmg)
	health.damage(dmg)
	_bar.ping()
	Art.number(get_parent(), global_position + Vector2(0, -size.y - 6.0), str(dmg), Color("fede5e") if punished else Color("fbf7ee"))
	poise -= weight
	if health.is_dead():
		return
	var helpless := punished or _stun > 0.0
	if _steady <= 0.0 and (helpless or (not armored and poise <= 0.0)):
		poise = poise_max
		_steady = STEADY
		fsm.to(&"Hurt", {"dir": away, "kb": knockback})
	elif not armored:
		velocity.x += away * knockback * 0.2  # it feels the blow, but keeps its feet


func _on_died() -> void:
	fsm.frozen = false
	fsm.to(&"Dead")


## Called once by the Dead state: remember the kill, tell the world, drop loot.
func die() -> void:
	Audio.play("enemy_die", -5.0, 0.12)
	if area != null:
		area.mark_dead(key)
		var at := global_position + Vector2(0, -size.y * 0.5 if not flying else 0.0)
		var coins: Array = stats.get("coins", [0, 0])
		var n := randi_range(int(coins[0]), int(coins[1]))
		if n > 0:
			area.drop(at, "coin", n)
		for d: Array in stats.get("drops", []):
			if randf() < float(d[1]):
				area.drop(at, d[0], 1)
		if randf() < 0.15:
			area.drop(at, "stick" if randf() < 0.55 else "gravel", 1)
		if randf() < GEAR_DROP:
			var pool := GearDB.armor_of_tier(int(stats.get("tier", 1)))
			area.drop(at, pool.pick_random(), 1)
	Events.enemy_killed.emit(kind)
	if tag != "":
		if area != null:
			area.drop(global_position + Vector2(0, -size.y * 0.5), "coin", 20 * int(stats.get("tier", 1)))
		Events.toast.emit("%s is dead" % elite_name)
		Events.enemy_killed.emit(tag)
