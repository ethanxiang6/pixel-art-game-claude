class_name Player
extends CharacterBody2D
## The knight. Movement and combat live in the States child (a StateMachine); this script owns the
## shared stats, helpers and hit handling the states build on. Stats come from equipped gear (Gear).

const JOG := 95.0
const SPRINT := 155.0
const RIDE := 230.0
const ACCEL := 1500.0
const FRICTION := 1900.0
const GRAVITY := 950.0
const MAX_FALL := 520.0
const JUMP_V := -350.0
const COYOTE := 0.1
const JUMP_BUFFER := 0.12
const ATTACK_COST := 8.0
const DODGE_COST := 14.0
const CAST_COST := 10.0
const STAMINA_REGEN := 62.0
const STAMINA_DELAY := 0.4   ## how long after spending stamina before it starts to come back
const DANGER_RANGE := 300.0  ## sprinting only costs stamina with something hostile this close
const LOOK_AHEAD := 36.0     ## pixels the camera leads him by at a run
const MANA_REGEN := 2.0
const FLY_COST := 14.0   ## stamina per second while flying with the Sixth Wing
const ACTION_MOVE := 1.0   ## share of jogging speed kept while swinging, casting or shooting
const BUFFER := 0.2        ## a press this long before it could be acted on still counts
const DODGE_BUFFER := 0.3  ## a press of Shift waits this long for the knight to be able to roll
const COMBO_KEEP := 0.35   ## how long after a swing the next one still continues the combo
const BELL_COOLDOWN := 40.0
const BELL_RANGE := 320.0

var facing := 1
var stamina := 100.0
var max_stamina := 100.0
var mana := 50.0
var max_mana := 50.0
var spell_damage := 9
var defence := 0.0
var speed_mult := 1.0
var bow_mode := false
var area: GameArea
var focused: Interactable
var coyote := 0.0
var jump_buffer := 0.0
var stamina_delay := 0.0
var winded := false    ## the last thing he did was paid for with stamina he did not have
var counter := 0.0     ## seconds left to cash in a clean dodge: the next blow lands much harder
var _atk := 10
var _poise := 1.0
var _evade_lock := 0.0
# Presses are remembered for a moment, so one made a little early (mid-swing, mid-roll, in the air)
# happens the instant it can instead of being lost.
var attack_buffer := 0.0
var dodge_buffer := 0.0
var sprinting := false     ## Shift is held: he runs flat out (after the roll the press began with)
var no_wind := 0.0         ## counts down after something was refused for want of stamina: the HUD shows it
var in_danger := false     ## something hostile is close enough that running costs something
var combo_step := 0        ## which swing of the combo comes next
var combo_keep := 0.0
var _danger_t := 0.0
var safe_pos := Vector2.ZERO   ## where he last stood on something
var _fell := 0.0
var input_lock := 0.0  ## ignores action input briefly after a menu closes
## Visual only: after an instant one-tile step the sprite eases to the body instead of popping.
var step_offset := 0.0
var sprite_base := Vector2.ZERO  ## where the rider sits while mounted, otherwise zero
var sword_reach := 1.0
var bell_ready := 0.0
var shake := 0.0  ## camera shake strength in pixels; bosses set it, it decays on its own
var _look_x := 0.0  ## the camera leans a little toward where he is going
var _drop := 0.0
var _burn := 0.0
var _burn_tick := 0.0
var _chill := 0.0
var _look := ""
var _air_jump := true
var _regen := 0.0

@onready var sprite: SheetSprite = $Sprite
@onready var horse: SheetSprite = $Horse
@onready var health: Health = $Health
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var sword: Hitbox = $Sword
@onready var interactor: Area2D = $Interactor
@onready var cam: Camera2D = $Camera
@onready var lamp: PointLight2D = $Lamp
@onready var fsm: StateMachine = $States


func _ready() -> void:
	add_to_group(&"player")
	lamp.texture = Art.tex("light.png")
	hurtbox.hit.connect(_on_hit)
	sword.landed.connect(_on_sword_landed)
	hurtbox.evaded.connect(_on_evaded)
	health.changed.connect(func(_h: int, _m: int) -> void: Events.stats_changed.emit())
	health.died.connect(func() -> void: fsm.to(&"Dead"))
	Events.upgrades_changed.connect(refresh_stats)
	Events.gear_changed.connect(refresh_stats)
	Events.ui_closed.connect(func() -> void: input_lock = 0.2)
	refresh_stats()
	health.setup(health.max_hp, int(Game.data.get("hp", -1)))
	mana = max_mana
	face(1)
	fsm.start(self, &"Ground")


func refresh_stats() -> void:
	var st := Gear.stats()
	health.max_hp = 100 + roundi(st.hp)
	health.hp = mini(health.hp, health.max_hp)
	max_mana = 50.0 + st.mana
	max_stamina = 100.0 + st.stamina
	defence = st.def
	speed_mult = 1.0 + st.speed_pct / 100.0
	_atk = roundi(st.atk)
	_poise = clampf(1.0 / maxf(0.5, float(st.atk_speed)), 0.8, 1.5)  # slow, heavy weapons stagger harder
	sword.damage = _atk
	sword.poise = _poise
	sword.knockback = st.kb
	sword_reach = st.reach
	Combat.arm(sword, st, st.proc)
	spell_damage = 9 + roundi(st.spell)
	var shape := ($Sword/Shape as CollisionShape2D)
	(shape.shape as RectangleShape2D).size.x = 42.0 * sword_reach
	if bow_mode and Gear.equipped("bow").is_empty():
		bow_mode = false
	_apply_look()
	face(facing)
	Events.stats_changed.emit()


## What the knight looks like follows what he wears and carries: the chest armour's archetype gives
## the silhouette, its material the colours (through armor.gdshader), and the weapon in hand its
## own shape and its own pair of attacks.
func _apply_look() -> void:
	var chest: String = Gear.equipped("chest").get("id", "")
	var kind := "bow" if bow_mode else GearDB.weapon_kind(Gear.equipped("weapon").get("id", ""))
	var want := "knight_%d_%s" % [GearDB.archetype_index(chest), kind]
	if want != _look:
		_look = want
		var flip := sprite.flip_h
		sprite.sheet = want
		sprite.flip_h = flip
	if sprite.material == null:
		var m := ShaderMaterial.new()
		m.shader = preload("res://src/player/armor.gdshader")
		sprite.material = m
	var metal := Color(String(GearDB.items.get(chest, {}).get("tint", "7893a3")))
	var mat := sprite.material as ShaderMaterial
	mat.set_shader_parameter("dark", metal.lerp(Color("082230"), 0.55))
	mat.set_shader_parameter("base", metal)
	mat.set_shader_parameter("light", metal.lerp(Color("fbf7ee"), 0.55))


func toggle_bow() -> void:
	if Gear.equipped("bow").is_empty():
		Events.toast.emit("No bow equipped")
		return
	bow_mode = not bow_mode
	_apply_look()
	Events.toast.emit("Bow drawn  (%d arrows)" % int(Game.data.arrows) if bow_mode else "Sword drawn")
	Events.stats_changed.emit()


func _physics_process(delta: float) -> void:
	input_lock = maxf(0.0, input_lock - delta)
	# Nothing in the kingdom is bottomless. If he ever ends up under it he is put back where he
	# last stood; and if that will not hold him either, at the way in.
	_fell = maxf(0.0, _fell - delta)
	if is_on_floor() and (area == null or global_position.y < area.bottom()):
		safe_pos = global_position
	elif area != null and global_position.y > area.bottom() + 120.0:
		global_position = area.spawns.get("start", safe_pos) if _fell > 0.0 else safe_pos
		velocity = Vector2.ZERO
		_fell = 3.0
		cam.reset_smoothing()
	coyote = COYOTE if is_on_floor() else maxf(0.0, coyote - delta)
	jump_buffer = maxf(0.0, jump_buffer - delta)
	if pressed(&"jump"):
		jump_buffer = JUMP_BUFFER
	attack_buffer = maxf(0.0, attack_buffer - delta)
	# A press of Shift made where he cannot roll yet (in the air, mid-stagger) keeps for longer.
	dodge_buffer = maxf(0.0, dodge_buffer - delta * (1.0 if is_on_floor() else 0.5))
	combo_keep = maxf(0.0, combo_keep - delta)
	if pressed(&"attack"):
		attack_buffer = BUFFER
	# Shift rolls the moment it goes down, however long it is then held; holding it on is a
	# sprint. Read here, and not through the input lock, so the press counts in any state.
	if Input.is_action_just_pressed(&"dodge"):
		dodge_buffer = DODGE_BUFFER
	sprinting = held(&"dodge") or held(&"sprint")   # Ctrl runs without the roll
	no_wind = maxf(0.0, no_wind - delta)
	_danger_t -= delta
	if _danger_t <= 0.0:
		_danger_t = 0.25
		in_danger = _hostile_near()
	stamina_delay = maxf(0.0, stamina_delay - delta)
	counter = maxf(0.0, counter - delta)
	_evade_lock = maxf(0.0, _evade_lock - delta)
	if stamina_delay <= 0.0 and stamina < max_stamina:
		stamina = minf(max_stamina, stamina + STAMINA_REGEN * delta)
	if mana < max_mana:
		mana = minf(max_mana, mana + MANA_REGEN * delta)
	_drop = maxf(0.0, _drop - delta)
	if is_on_floor():
		_air_jump = true
	if Gear.relic("relic_root") and not health.is_dead():
		_regen += delta
		if _regen >= 2.0:  # the Heartroot
			_regen = 0.0
			health.heal(1)
	bell_ready = maxf(0.0, bell_ready - delta)
	# One-way platforms are solid only when we are clear of them, never when beside or inside one.
	var clear := area == null or not area.inside_platform(global_position, 6.0, 50.0)
	set_collision_mask_value(8, _drop <= 0.0 and clear)
	_tick_status(delta)
	_update_focus()
	if not fsm.is_in(&"Dead") and not fsm.is_in(&"Busy"):
		if pressed(&"bow"):
			toggle_bow()
		if pressed(&"craft"):
			Gear.craft_arrows()
			Events.stats_changed.emit()
		if pressed(&"ability1"):
			ring_bell()
		if pressed(&"ability2"):
			call_sun()


func _process(delta: float) -> void:
	step_offset = move_toward(step_offset, 0.0, 150.0 * delta)
	sprite.position = sprite_base + Vector2(0, roundf(step_offset))
	horse.position.y = roundf(step_offset)
	shake = move_toward(shake, 0.0, 14.0 * delta)
	Combat.release_if_overdue()
	_look_x = lerpf(_look_x, clampf(velocity.x / SPRINT, -1.0, 1.0) * LOOK_AHEAD, 1.0 - exp(-2.0 * delta))
	cam.position.x = roundf(_look_x)
	cam.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake)).round() if shake > 0.1 and Settings.value("shake") else Vector2.ZERO


## move_and_slide() for grounded movement: glides down one-tile drops (floor snap) and walks up
## one-tile steps, smoothing the sprite so neither looks like a teleport.
func slide(dir: float) -> void:
	var was_floor := is_on_floor()
	var y0 := global_position.y
	var vx := velocity.x
	move_and_slide()
	if was_floor and is_on_floor() and global_position.y - y0 > 4.0:
		step_offset -= global_position.y - y0
	var climbed := Stepper.climb(self, dir)
	if climbed > 0.0:
		step_offset += climbed
		velocity.x = vx


# ------------------------------------------------------------------ input helpers

func pressed(action: StringName) -> bool:
	return input_lock <= 0.0 and Input.is_action_just_pressed(action)


func held(action: StringName) -> bool:
	return input_lock <= 0.0 and Input.is_action_pressed(action)


func axis() -> float:
	return signf(Input.get_axis(&"move_left", &"move_right")) if input_lock <= 0.0 else 0.0


# ------------------------------------------------------------------ movement helpers

## Facing follows movement. Attacks, spells and shots call face_mouse() first, so the knight only
## snaps toward the cursor at the moment he starts one.
func face(dir: float) -> void:
	if dir == 0.0:
		return
	facing = 1 if dir > 0.0 else -1
	sprite.flip_h = facing < 0
	horse.flip_h = facing < 0
	($Sword/Shape as Node2D).position.x = (5.0 + 21.0 * sword_reach) * facing
	($Interactor/Shape as Node2D).position.x = 10.0 * facing
	if fsm.is_in(&"Mounted"):
		sprite_base.x = float(horse.info("seat")[0]) * facing


func face_mouse() -> void:
	face(aim_point().x - global_position.x)


## Where he is aiming: the mouse; or, with a controller, along the right stick, else the way he
## is pushing the left one, else straight ahead.
func aim_point() -> Vector2:
	if not Settings.pad:
		return get_global_mouse_position()
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	var push := Input.get_axis(&"move_left", &"move_right")
	var dir := stick.normalized() if stick.length() > 0.35 else Vector2(signf(push) if absf(push) > 0.3 else float(facing), 0.0)
	return global_position + Vector2(0, -34) + dir * 200.0


func gravity(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


func move_h(dir: float, speed: float, delta: float, accel := ACCEL) -> void:
	var slow := 0.7 if _chill > 0.0 else 1.0
	velocity.x = move_toward(velocity.x, dir * speed * speed_mult * slow, (accel if dir != 0.0 else FRICTION) * delta)


## Movement during a swing, spell or shot: you keep walking (and can jump) at a slightly reduced
## pace, while the knight keeps facing the way the attack was aimed. Returns the input direction.
func action_move(delta: float) -> float:
	var dir := axis()
	if is_on_floor():
		move_h(dir, JOG * ACTION_MOVE, delta)
	elif dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * JOG * ACTION_MOVE * speed_mult, 700.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
	gravity(delta)
	if try_jump() or not is_on_floor():
		move_and_slide()
	else:
		slide(dir)
	return dir


## Spends stamina. Like a Souls game you may act on any sliver of stamina, but not on none; an
## action begun without enough to pay for it is a winded one (see ready_blow).
func spend(cost: float) -> bool:
	if stamina <= 1.0:
		if no_wind <= 0.0:
			Audio.play("deny", -10.0)
		no_wind = 0.45
		return false
	winded = stamina < cost
	stamina = maxf(0.0, stamina - cost)
	stamina_delay = STAMINA_DELAY
	return true


## Whether anything that means him harm is near: an enemy that is awake, or a great beast.
func _hostile_near() -> bool:
	for b in get_tree().get_nodes_in_group(&"bosses"):
		if is_instance_valid(b) and b.get("active") and not b.get("dead"):
			return true
	for e in get_tree().get_nodes_in_group(&"enemies"):
		if is_instance_valid(e) and (e as Node2D).global_position.distance_to(global_position) < DANGER_RANGE:
			return true
	return false


func try_jump(power := 1.0) -> bool:
	if jump_buffer > 0.0 and coyote <= 0.0 and _air_jump and not is_on_floor() and Gear.relic("relic_gale"):
		_air_jump = false  # the Gale Feather: one more jump in mid-air
		jump_buffer = 0.0
		velocity.y = JUMP_V * 0.9
		Art.fx(get_parent(), global_position + Vector2(0, -6), "dust")
		return true
	if jump_buffer <= 0.0 or coyote <= 0.0:
		return false
	jump_buffer = 0.0
	coyote = 0.0
	if held(&"move_down") and is_on_floor() and _on_platform():  # drop through a one-way platform
		set_collision_mask_value(8, false)
		_drop = 0.25
		position.y += 1.0
		return true
	velocity.y = JUMP_V * power
	Audio.play("jump", -10.0)
	return true


func _on_platform() -> bool:
	return area != null and area.platform_at(global_position + Vector2(0, 4))


## Shared action checks for the Ground and Air states. Returns true if the state changed.
## Rolls if a tap of Shift is waiting and he is on his feet with the wind for it.
func try_dodge() -> bool:
	if dodge_buffer <= 0.0 or not is_on_floor():
		return false
	dodge_buffer = 0.0
	if not spend(DODGE_COST):
		return false
	fsm.to(&"Dodge")
	return true


func try_actions(grounded: bool) -> bool:
	if attack_buffer > 0.0:
		attack_buffer = 0.0
		if bow_mode:
			if int(Game.data.arrows) <= 0:
				Events.toast.emit("Out of arrows  [C] crafts 5 from a stick and gravel")
			else:
				face_mouse()
				fsm.to(&"Shoot")
				return true
		elif spend(ATTACK_COST):
			face_mouse()
			fsm.to(&"Attack", {"combo": combo_step if combo_keep > 0.0 else 0})
			return true
	if pressed(&"cast") and mana >= CAST_COST:
		face_mouse()
		fsm.to(&"Cast")
		return true
	if pressed(&"quick") and Game.data.quick != "":
		if Inv.use(Game.data.quick):
			Art.fx(get_parent(), global_position + Vector2(0, -30), "spark", Color(0.6, 1.0, 0.6))
	if not grounded:
		return false
	if pressed(&"interact") and focused != null:
		velocity.x = 0.0
		focused.interact(self)
		return not fsm.is_in(&"Ground")
	if pressed(&"mount"):
		if not Game.flag("has_horse"):
			Events.toast.emit("You have no mount yet")
		else:
			fsm.to(&"Mounted")
			return true
	return false


func ground_or_air() -> void:
	fsm.to(&"Ground" if is_on_floor() else &"Air")


## Locks the knight in place for dialogue, fishing, resting.
func set_busy(busy: bool) -> void:
	if busy and not fsm.is_in(&"Dead"):
		fsm.to(&"Busy")
	elif not busy and fsm.is_in(&"Busy"):
		fsm.to(&"Ground")


func revive() -> void:
	refresh_stats()
	health.setup(health.max_hp)
	stamina = max_stamina
	mana = max_mana
	velocity = Vector2.ZERO
	_burn = 0.0
	_chill = 0.0
	sprite.modulate = Color.WHITE
	hurtbox.invincible = 1.5
	fsm.to(&"Ground")


func cast_origin() -> Vector2:
	return global_position + Vector2(14.0 * facing, -36.0)


# ------------------------------------------------------------------ relic abilities

## The Last Bell: stuns every enemy in earshot.
func ring_bell() -> void:
	if not Gear.relic("relic_bell"):
		return
	if bell_ready > 0.0:
		Events.toast.emit("The bell is still ringing  (%ds)" % ceili(bell_ready))
		return
	bell_ready = BELL_COOLDOWN
	Art.fx(get_parent(), global_position + Vector2(0, -34), "spark", Color(1.0, 0.85, 0.4))
	for n in get_tree().get_nodes_in_group(&"enemies"):
		if n is Enemy and n.global_position.distance_to(global_position) < BELL_RANGE:
			n.stun(2.5)
	for b in get_tree().get_nodes_in_group(&"bosses"):
		if b is Boss:
			b.stun(2.5)
	Events.toast.emit("The Last Bell tolls")


## Heart of the Sun: a pillar of sunlight at the cursor, once per in-game day.
func call_sun() -> void:
	if not Gear.relic("relic_sun") or area == null:
		return
	if int(Game.data.sun_day) == int(Game.data.day):
		Events.toast.emit("The sun answers once a day")
		return
	Game.data.sun_day = int(Game.data.day)
	var x := aim_point().x
	var top := float(area.bottom()) - 540.0
	BossZone.spawn(area.entities(), Rect2(x - 30.0, top, 60.0, 540.0), 0.5, 0.5, 120 + sword.damage * 2, Color(1.0, 0.85, 0.4), {"burn": 1.0}, true)
	Events.toast.emit("Sunlight answers")


# ------------------------------------------------------------------ interaction focus

func _update_focus() -> void:
	var best: Interactable = null
	if fsm.is_in(&"Ground"):
		var best_d := INF
		for a in interactor.get_overlapping_areas():
			var i := a as Interactable
			if i != null and i.enabled:
				var d := absf(i.global_position.x - global_position.x) - 1000.0 * i.rank
				if d < best_d:
					best_d = d
					best = i
	if best != focused:
		focused = best
		Events.focus_changed.emit(best)


# ------------------------------------------------------------------ combat

func _tick_status(delta: float) -> void:
	_chill = maxf(0.0, _chill - delta)
	if _burn > 0.0:
		_burn -= delta
		_burn_tick += delta
		if _burn_tick >= 0.6:
			_burn_tick = 0.0
			health.damage(maxi(1, health.max_hp / 60))
	var tint := Color.WHITE
	if _burn > 0.0:
		tint = Combat.COLORS["burn"]
	elif _chill > 0.0:
		tint = Combat.COLORS["freeze"]
	if counter > 0.0 and tint == Color.WHITE:
		tint = Color(1.25, 1.15, 0.8)  # a counter is ready
	sprite.self_modulate = tint
	horse.self_modulate = tint


func _on_hit(damage: int, from: Vector2, knockback: float) -> void:
	if fsm.is_in(&"Dead"):
		return
	var box := hurtbox.last
	var dmg := float(damage)
	var hold := 0.0
	if box != null:
		hold = box.stun
		for e: String in box.effects:
			if randf() >= float(box.effects[e]):
				continue
			if e == "burn":
				if Gear.relic("relic_wyrm"):
					dmg *= 0.5
				else:
					_burn = 3.0
			elif e == "freeze":
				_chill = 3.0
	dmg = maxf(1.0, dmg * 100.0 / (100.0 + defence) * Settings.take_scale())
	Audio.play("hurt", -2.0)
	hurtbox.invincible = 0.8
	Art.flash(sprite, Color(3, 1.2, 1.2))
	Art.fx(get_parent(), global_position + Vector2(0, -30), "spark", Color(1, 0.6, 0.5))
	Art.number(get_parent(), global_position + Vector2(0, -58), str(roundi(dmg)), Color("f06376"))
	shake = maxf(shake, 3.0)
	Combat.hitstop(get_tree(), 0.07)
	health.damage(roundi(dmg))
	if not health.is_dead():
		fsm.to(&"Hurt", {"dir": signf(global_position.x - from.x), "kb": knockback, "time": 0.22 + hold})


## Sets up the blow that is about to be swung. A winded swing is weak and staggers nothing, so
## swinging without pause stops working after half a dozen blows; a swing made just after rolling
## clean through an attack is a counter: much harder, and enough to break a guard.
func ready_blow(weight := 1.0) -> void:
	var mult := weight
	Audio.play("swing_heavy" if weight > 1.0 else "swing", -7.0, 0.1)
	sword.poise = _poise
	sword.poise = _poise * weight
	if winded:
		mult = 0.6
		sword.poise = 0.0
	elif counter > 0.0:
		mult = 1.6 * weight
		sword.poise = _poise * 3.0
		counter = 0.0
		Art.fx(get_parent(), global_position + Vector2(facing * 14.0, -30.0), "spark", Color("fede5e"))
	sword.damage = roundi(_atk * mult)


## Something struck at the knight and could not hurt him. If that was because he was mid-roll, it
## was a clean dodge: he gets his wind back and a moment in which to counter.
func _on_evaded(_box: Hitbox) -> void:
	if not fsm.is_in(&"Dodge") or _evade_lock > 0.0:
		return
	_evade_lock = 0.6
	counter = 1.6
	Audio.play("evade", -6.0)
	stamina = minf(max_stamina, stamina + 30.0)
	Art.flash(sprite, Color(2.4, 2.2, 1.2))
	Art.fx(get_parent(), global_position + Vector2(0, -30), "spark", Color("fede5e"))


func _on_sword_landed(target: Hurtbox) -> void:
	shake = maxf(shake, 1.4)  # a blow that lands is felt
	Audio.play("hit_heavy" if sword.damage > _atk else "hit", -3.0, 0.1)
	Combat.hitstop(get_tree(), 0.06 if sword.damage > _atk else 0.035)   # and a heavy one, more
	Art.fx(get_parent(), target.global_position + Vector2(0, -8), "spark")
