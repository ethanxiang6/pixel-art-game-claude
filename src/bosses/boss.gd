class_name Boss
extends Node2D
## An endgame boss, driven by World.BOSSES. This script is the body: the layered rig, how it walks or
## drifts about its arena, taking damage and dying. What it does to you lives in its own move set
## (src/bosses/moves/<kind>.gd); no two bosses share an attack. Below half health it enters a second
## phase: shorter rests, denser attacks, and a move it has been holding back.
##
## How it fights:
## - It chooses. Moves are weighed by where you are standing (each set says which of its moves suit
##   a close knight and which a distant one), by what it has just done, and by what has already hit
##   you: it comes back to what works.
## - It is guarded while it attacks and spent afterwards. Blows landed while a move is under way do
##   much less; in the pause after a move it sags, its lights dim, and blows do much more. Enough
##   hurt in one such pause staggers it and stretches the pause.
## - It does not let you stand under it swinging. A handful of blows landed in the middle of one
##   move is pressure: it cuts its next pause to almost nothing and answers with a close-range move.
##   And time spent inside its reach while it is busy adds up: it gathers itself and throws you
##   off, hard. Its whole body is the warning. Roll out, or roll through the instant it bursts.
## - Enraged, it sometimes runs two moves together with barely a breath between.
##
## Moves schedule their steps on a small timeline (`_at`) instead of awaiting, so nothing is left
## running if the area is unloaded mid-fight.

const WAKE_RANGE := 400.0
const GUARDED := 0.3        ## share of a blow that gets through while it is mid-move
const SPENT := 1.5          ## and how much more one does in the pause afterwards
const STAGGERED := 2.0      ## and while it is staggered
const PRESSURE := 3         ## blows landed during one move that make it turn on you
const PAUSE := 1.15         ## the breath it takes after a move: the opening
const PAUSE_ENRAGED := 0.75
const CROWD := 1.3          ## seconds under it, while it is busy, before it throws the knight off
const CROWD_ENRAGED := 0.9
const THROW_WARN := 0.55    ## how long it gathers itself first
const THROW_EVERY := 4.0    ## and how long before it can again
const THROW_HIT := 1.0      ## the weight of it, against its usual blow
const WEAK := 0.8           ## how much of the painted weak spot can really be hurt
const BREAK := 0.07         ## share of its health, taken in one pause, that staggers it
const NEAR := 190.0
const FAR := 300.0

var kind := ""
var area: GameArea
var def := {}
var health := Health.new()
var hurtbox := Hurtbox.new()
var phase := 1
var active := false
var dead := false
var dmg := 20
var color := Color.WHITE

var moves: BossMoves
var _poses := {}           ## the rig's poses plus the ones its moves bring
var _lift := 0.0           ## height off its usual footing, while leaping or diving
var _sag := 0.0            ## how far it droops while spent
var _pose_ease := 0
var _squash := 0.0         ## flattened (positive) or stretched; springs back to nothing
var _squash_v := 0.0
var _vel_was := Vector2.ZERO
var _lift_was := 0.0
var _blink_in := 3.0
var _blink_t := 0.0
var _rig := Node2D.new()   ## every body layer hangs off this; bobbing, leaning and shaking move it
var _layers: Array = []    ## {name, base, side, node, rest, lag, idle}
var _glows: Array[Sprite2D] = []
var _eye_glows: Array[Sprite2D] = []   ## the lit part of whatever layer holds the eyes: these blink
var _back := Sprite2D.new()
var _size := Vector2(400, 320)
var _said: Label
var _anim := {}            ## this boss's entry in BossRigs.RIGS
var _rest_pose := {}       ## layer name -> Vector3(rotation degrees, x, y)
var _pose_from := {}
var _pose_to := {}
var _pose_t := 1.0
var _pose_dur := 0.2
var _walk := 0.0           ## walk cycle phase
var _moving := false
var _vx := 0.0
var _hold_until := 0.0     ## stands still while an attack aimed from its own position plays out
var _lunging := false
var _shake := 0.0
var _min_x := 330.0
var _max_x := 900.0
var _ground := 0.0
var _home := Vector2.ZERO
var _clock := 0.0
var _rest_until := 0.0
var _queue: Array = []  # [time, Callable]
var _last := ""
var _before := ""          ## the move before the last
var _move_end := 0.0       ## when the move under way is over and the pause begins
var _pressure := 0
var _pace := 1.0           ## the later fights rest for less of the pause between moves
var _chain := 0.35         ## and, enraged, go straight into the next one more often
var _pressed := false      ## the next choice is an answer to being crowded
var _reach := 120.0        ## how far from its middle still counts as under it
var _crowd := 0.0          ## how long the knight has been there while it was busy
var _throw_ready := 0.0
var _gather_until := 0.0   ## it glares white-hot while it gathers itself for a throw
var _break := 0.0
var _stagger_until := 0.0
var _break_ready := 0.0
var _worked := {}          ## move -> how many times it has hit the knight
var _effects := {}
var _dot := 0.0
var _dot_t := 0.0
var _dot_tick := 0.0

static var _add: CanvasItemMaterial


func _ready() -> void:
	add_to_group(&"bosses")
	def = World.BOSSES[kind]
	var st := World.boss_stats(kind)
	dmg = st.dmg
	_pace = st.pace
	_chain = st.chain
	color = Color(def.color)
	if def.element in ["burn", "freeze"]:
		_effects = {def.element: 0.6}
	_ground = position.y
	position.y -= float(def.hover)
	_home = position
	z_index = -2
	var sprite_name: String = def.get("sprite", kind)
	var meta: Dictionary = SheetMeta.BOSS_RIGS[sprite_name]
	_size = Vector2(meta.w, meta.h)
	_anim = BossRigs.RIGS.get(kind, {})
	moves = (load("res://src/bosses/moves/%s.gd" % kind) as GDScript).new()
	moves.b = self
	_poses = (_anim.get("poses", {}) as Dictionary).merged(moves.poses(), true)
	_min_x = 330.0
	_max_x = area.w * GameArea.T - 240.0
	if _add == null:
		_add = CanvasItemMaterial.new()
		_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	# a wash of backlight so the silhouette reads against the arena, as in the reference paintings
	_back.texture = Art.tex("light.png")
	_back.material = _add
	_back.modulate = Color(color, 0.32)
	_back.scale = _size / 128.0 * 1.25
	_back.position = Vector2(0, -_size.y * 0.5)
	add_child(_back)
	add_child(_rig)
	_build_rig(sprite_name, meta)
	_rest_pose = _resolve(_anim.get("rest", {}))
	_pose_from = _rest_pose
	_pose_to = _rest_pose
	# motes drifting off the body in the boss's colour
	var motes := CPUParticles2D.new()
	motes.texture = Art.tex("p_snow.png")
	motes.material = _add
	motes.amount = 46
	motes.lifetime = 4.0
	motes.preprocess = 4.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(_size.x * 0.42, _size.y * 0.4)
	motes.position = Vector2(0, -_size.y * 0.5)
	motes.direction = Vector2(0.2, -1.0)
	motes.spread = 40.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 8.0
	motes.initial_velocity_max = 30.0
	motes.color = Color(color.lightened(0.3), 0.8)
	add_child(motes)
	add_child(health)
	health.setup(int(st.hp))
	health.died.connect(_on_died)
	hurtbox.collision_layer = 16
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	# weak spots were laid out against the first, smaller sprites; scale them with the art
	var k := _size.x / float(def.size[0])
	var weak: Array = def.weak
	var shape := RectangleShape2D.new()
	shape.size = Vector2(weak[2], weak[3]) * k * WEAK
	_reach = float(weak[2]) * k * 0.5 + 46.0
	var cs := CollisionShape2D.new()
	cs.shape = shape
	# the part that can be hurt is smaller than the part that is painted, and keeps its footing
	cs.position = Vector2(float(weak[0]) + float(weak[2]) * 0.5, float(weak[1]) + float(weak[3]) * (1.0 - WEAK * 0.5)) * k
	hurtbox.add_child(cs)
	add_child(hurtbox)
	hurtbox.hit.connect(_on_hit)


## Builds one Node2D per exported layer, positioned at its pivot so it can swing, with the layer's
## sprite (and glow) hanging off it. A layer with a parent (a jaw on a head, a forearm on an arm, a
## tower in a fist) is that node's child and follows it; "behind" tucks it under its parent. Soft
## layers (cloth, chains, tails, wingtips) get a spring each, so they swing and settle on their own.
func _build_rig(sprite_name: String, meta: Dictionary) -> void:
	var origin := Vector2(-_size.x * 0.5, -_size.y)
	var dark: bool = DB.REGIONS[area.region].get("dark", false)
	var nodes := {}
	var pivots := {}
	var idle: Dictionary = _anim.get("idle", {})
	for l: Dictionary in meta.layers:
		var node := Node2D.new()
		var pivot := Vector2(l.px, l.py)
		for suffix: String in (["", "_glow"] if l.glow else [""]):
			var spr := Sprite2D.new()
			spr.texture = Art.tex("boss/%s/%s%s.png" % [sprite_name, l.name, suffix])
			spr.centered = false
			spr.position = Vector2(l.x, l.y) - pivot
			if suffix == "":
				spr.light_mask = 0  # lit by its own painted light, not the arena's lanterns
				if dark:
					spr.self_modulate = Color(1.7, 1.7, 1.7)  # hold its own against the gloom underground
			else:
				spr.material = _add
				_glows.append(spr)
				if l.base in ["head", "eyes"]:
					_eye_glows.append(spr)
			node.add_child(spr)
		nodes[l.name] = node
		pivots[l.name] = pivot
	for l: Dictionary in meta.layers:
		var node: Node2D = nodes[l.name]
		var parent: Node2D = _rig
		var rest := origin + (pivots[l.name] as Vector2)
		if l.parent != "" and nodes.has(l.parent):
			parent = nodes[l.parent]
			rest = (pivots[l.name] as Vector2) - (pivots[l.parent] as Vector2)
			node.show_behind_parent = l.get("behind", false)
		node.position = rest
		parent.add_child(node)
		var mirror := -1.0 if int(l.side) > 0 else 1.0
		var motions := []
		for m: Array in idle.get(l.name, idle.get(l.base, [])):
			motions.append([m[0], float(m[1]) * (1.0 if m[0] in ["y", "sy", "spin"] else mirror), float(m[2]), float(m[3])])
		_layers.append({"name": l.name, "base": l.base, "side": int(l.side), "node": node, "rest": rest, "lag": float(l.lag), "idle": motions,
			"soft": float(l.get("soft", 0.0)), "swing": 0.0, "swing_v": 0.0, "phase": randf() * TAU})


## Turns a pose from BossRigs (keyed by layer, side or prefix) into exact per-layer offsets.
func _resolve(pose: Dictionary) -> Dictionary:
	var out := {}
	for L: Dictionary in _layers:
		var v: Variant = null
		var mirrored := false
		for key: String in pose:
			if key.ends_with("*") and (L.base as String).begins_with(key.trim_suffix("*")):
				v = pose[key]
				mirrored = true
		if pose.has(L.base):
			v = pose[L.base]
			mirrored = true
		if pose.has(L.name) and L.name != L.base:
			v = pose[L.name]
			mirrored = false
		if v != null:
			var flip := -1.0 if (mirrored and L.side > 0) else 1.0
			out[L.name] = Vector3(float(v[0]) * flip, float(v[1]) * flip, float(v[2]))
	return out


## Moves every layer toward a named pose over `time` seconds. "rest" returns to the resting pose.
## style: 0 settles smoothly, 1 snaps past the pose and comes back (a blow landing), 2 starts slow and
## ends fast (gathering for one).
func _pose(pose_name: String, time := 0.25, style := 0) -> void:
	var now := {}
	var k := _eased(_pose_t)
	for L: Dictionary in _layers:
		var a: Vector3 = _pose_from.get(L.name, Vector3.ZERO)
		var b: Vector3 = _pose_to.get(L.name, Vector3.ZERO)
		now[L.name] = a + (b - a) * k
	_pose_from = now
	var target := _rest_pose.duplicate()
	if pose_name != "rest":
		target.merge(_resolve(_poses.get(pose_name, {})), true)
	_pose_to = target
	_pose_t = 0.0
	_pose_dur = maxf(0.01, time)
	_pose_ease = style
	# whatever hangs loose is set swinging by the change
	for L: Dictionary in _layers:
		if L.soft > 0.0:
			L.swing_v += randf_range(-1.0, 1.0) * L.soft * (2.4 if style == 1 else 1.0)


func _eased(t: float) -> float:
	match _pose_ease:
		1:
			var u := t - 1.0
			return 1.0 + 2.2 * u * u * u + 1.2 * u * u  # back-out: overshoots, then settles
		2:
			return t * t * t
	return smoothstep(0.0, 1.0, t)


func _strike(pose_name: String) -> void:
	_pose(pose_name, 0.09, 1)
	_shake = 0.25
	_squash_v += 0.7
	_jolt(3.0)


func _roar(length: float) -> void:
	_pose("roar", 0.35)
	_at(maxf(0.5, length - 0.3), _pose.bind("rest", 0.4))


func _jolt(strength: float) -> void:
	var p := _player()
	if p != null:
		p.shake = maxf(p.shake, strength)


func _animate(delta: float, p: Player) -> void:
	_pose_t = minf(1.0, _pose_t + delta / _pose_dur)
	var k := _eased(_pose_t)
	var walk: Array = _anim.get("walk", [0.0, 0.0, 1.0])
	var track: Dictionary = _anim.get("track", {})
	var blink: Dictionary = _anim.get("blink", {})
	# how hard the whole body is being thrown about: this is what sets loose things swinging
	var vel := Vector2(_vx, -(_lift - _lift_was) / maxf(delta, 0.001))
	var accel := (vel - _vel_was) / maxf(delta, 0.001)
	_vel_was = vel
	_lift_was = _lift
	# blinking: now and then, briefly
	_blink_in -= delta
	if _blink_in <= 0.0:
		_blink_in = randf_range(2.5, 6.0)
		_blink_t = 0.22
	_blink_t = maxf(0.0, _blink_t - delta)
	var shut := sin(clampf(_blink_t / 0.22, 0.0, 1.0) * PI)
	for L: Dictionary in _layers:
		var a: Vector3 = _pose_from.get(L.name, Vector3.ZERO)
		var v := a + ((_pose_to.get(L.name, Vector3.ZERO) as Vector3) - a) * k
		var rot := deg_to_rad(v.x)
		var off := Vector2(v.y, v.z)
		var stretch := 1.0
		for m: Array in L.idle:
			var wave := sin(_clock * float(m[2]) + float(m[3])) * float(m[1])
			match m[0]:
				"rot":
					rot += deg_to_rad(wave)
				"x":
					off.x += wave
				"y":
					off.y += wave
				"sy":
					stretch += wave        # breathing: the layer swells and sinks
				"spin":
					rot += _clock * float(m[1])  # turns for ever (a crown of rays)
		if L.base == "leg" and _moving:
			off.y -= float(walk[0]) * maxf(0.0, sin(_walk + (PI if L.side > 0 else 0.0)))
		if L.lag > 0.0:
			off.x -= L.lag * (position.x - _home.x)
		if p != null and track.has(L.name):
			var reach: Array = track[L.name]
			var to := p.global_position + Vector2(0, -30) - (L.node as Node2D).global_position
			off += Vector2(clampf(to.x * 0.08, -float(reach[0]), float(reach[0])), clampf(to.y * 0.04, -float(reach[1]), float(reach[1])))
		if blink.has(L.name):
			var b: Array = blink[L.name]
			off += Vector2(float(b[1]), float(b[2])) * shut
		if L.soft > 0.0:
			# a spring: pulled back to rest, pushed by the body's motion and a little wind
			var soft: float = L.soft
			var drive := (-accel.x * 0.00028 + accel.y * 0.00012 * (1.0 if L.side >= 0 else -1.0)) * soft
			drive += sin(_clock * 1.7 + float(L.phase)) * 0.35 * soft
			L.swing_v += (-L.swing * lerpf(90.0, 26.0, soft) - L.swing_v * lerpf(11.0, 4.0, soft) + drive * 60.0) * delta
			L.swing = clampf(L.swing + L.swing_v * delta, -0.7, 0.7)
			rot += L.swing
		(L.node as Node2D).rotation = rot
		(L.node as Node2D).position = (L.rest as Vector2) + off
		(L.node as Node2D).scale = Vector2(1.0, stretch)
	# the whole body: the bob of a walk or a hover, a lean into movement, hit shake, and squash:
	# it flattens as a blow lands or it comes down, and springs back
	var bob := 0.0
	if float(def.hover) > 0.0:
		bob = sin(_clock * 1.6) * 6.0
	elif _moving:
		bob = -absf(sin(_walk)) * float(walk[1])
	_shake = maxf(0.0, _shake - delta)
	var jitter := Vector2(randf_range(-2.0, 2.0), randf_range(-1.0, 1.0)) * (1.0 if _shake > 0.0 else 0.0)
	if _moving and _anim.get("move", "") == "creep":
		jitter += Vector2(randf_range(-1.0, 1.0), 0.0)
	_squash_v += (-_squash * 140.0 - _squash_v * 13.0) * delta
	_squash += _squash_v * delta
	_rig.position = (Vector2(0, bob + _sag) + jitter).round()
	_rig.rotation = lerpf(_rig.rotation, clampf(_vx * 0.0016, -0.07, 0.07) if _anim.get("move", "") == "float" else clampf(_vx * 0.0005, -0.02, 0.02), 0.08)
	_rig.scale = Vector2(1.0 + _squash * 0.6, 1.0 - _squash)


## Between attacks (and during ones that are not aimed from its own position) the boss repositions:
## walkers stomp to one side of you, floaters drift, creepers grind forward.
func _move(delta: float, p: Player) -> void:
	_moving = false
	_vx = move_toward(_vx, 0.0, 200.0 * delta)
	if p == null or _lunging or _clock < _hold_until or _anim.is_empty() or float(_anim.speed) <= 0.0:
		return   # (some never leave where they are)
	var side := signf(position.x - p.global_position.x)
	if side == 0.0:
		side = 1.0
	var want := clampf(p.global_position.x + side * float(_anim.keep), _min_x, _max_x)
	var dx := want - position.x
	if absf(dx) < 8.0:
		return
	_moving = true
	_vx = signf(dx) * float(_anim.speed) * (1.3 if phase == 2 else 1.0)
	position.x += _vx * delta
	var before := _walk
	_walk += delta * float((_anim.get("walk", [0.0, 0.0, 1.0]) as Array)[2]) * TAU * 0.5
	if _anim.move == "walk" and floorf(before / PI) != floorf(_walk / PI):  # a foot comes down
		Art.fx(area.entities(), Vector2(global_position.x + randf_range(-60.0, 60.0), _ground - 8.0), "dust")
		if absf(p.global_position.x - global_position.x) < 420.0:
			_jolt(1.5)


func _physics_process(delta: float) -> void:
	if dead:
		return
	_clock += delta
	# its lights are its guard: bright and quick while it attacks, guttering when it is spent
	var open := spent() or staggered()
	var glow_a := 0.65 + 0.35 * sin(_clock * (5.0 if phase == 2 else 3.0))
	if open:
		glow_a = 0.18 + 0.1 * sin(_clock * 9.0)
	for g in _glows:
		g.modulate.a = move_toward(g.modulate.a, glow_a, delta * 3.0)
	# a blink is the eyes going dark for an instant; a boss with eyelids shuts those instead
	if not _anim.has("blink"):
		for g in _eye_glows:
			g.self_modulate.a = 1.0 - 0.85 * sin(clampf(_blink_t / 0.22, 0.0, 1.0) * PI)
	_back.modulate.a = move_toward(_back.modulate.a, 0.16 if open else ((0.42 if phase == 1 else 0.6) + 0.06 * sin(_clock * 2.0)), delta * 1.5)
	_sag = move_toward(_sag, (9.0 if staggered() else 4.0) if open else 0.0, delta * 30.0)
	_animate(delta, _player())
	position.y = _home.y - _lift
	if _dot_t > 0.0:
		_dot_t -= delta
		_dot_tick += delta
		if _dot_tick >= 0.5:
			_dot_tick = 0.0
			health.damage(maxi(1, roundi(_dot * 0.5)))
	var p := _player()
	if not active:
		if p != null and absf(p.global_position.x - global_position.x) < WAKE_RANGE:
			active = true
			_rest_until = _clock + 1.8
			_hold_until = _clock + 1.6
			_roar(1.5)  # it notices you
			_shake = 0.5
			_jolt(4.0)
			Events.boss_started.emit(self)
		return
	_move(delta, p)
	_crowding(delta, p)
	if _clock < _gather_until:
		_rig.modulate = Color.WHITE.lerp(Color(2.3, 2.1, 1.5), 0.5 + 0.5 * sin(_clock * 38.0))
	elif _gather_until > 0.0:
		_gather_until = 0.0
		_rig.modulate = Color.WHITE
	var due := _queue.filter(func(e: Array) -> bool: return float(e[0]) <= _clock)
	_queue = _queue.filter(func(e: Array) -> bool: return float(e[0]) > _clock)
	for e: Array in due:
		(e[1] as Callable).call()
	if p != null and _clock >= _rest_until and _queue.is_empty():
		_next()


## Time spent under it while it is in the middle of something adds up, and comes off again
## twice as fast in its pauses and at a distance. Enough of it and the knight is thrown off.
func _crowding(delta: float, p: Player) -> void:
	var under := p != null and absf(p.global_position.x - global_position.x) < _reach
	if under and not spent() and not staggered():
		_crowd += delta
	else:
		_crowd = maxf(0.0, _crowd - delta * 2.0)
	if _crowd >= (CROWD_ENRAGED if phase == 2 else CROWD):
		throw_off()


## Gathers itself, then bursts outward: whoever is still under it is hit and flung clear. It
## does this on top of whatever else it is doing. Returns false if it cannot just now.
func throw_off() -> bool:
	if dead or not active or _lunging or staggered() or _clock < _throw_ready:
		return false
	var warn := THROW_WARN * (0.8 if phase == 2 else 1.0)
	_throw_ready = _clock + THROW_EVERY * (0.75 if phase == 2 else 1.0)
	_crowd = 0.0
	_squash_v += 1.2   # down onto its haunches
	_shake = maxf(_shake, 0.35)
	Art.flash(_rig, Color(2.4, 2.4, 2.9))
	Audio.play("roar", -9.0, 0.2)
	var half := _reach + 34.0
	var tall := _size.y * 0.55
	var h := moves.hazard(Vector2(global_position.x, _ground), Rect2(-half, -tall, half * 2.0, tall), THROW_HIT)
	h.warn = warn
	h.live = 0.1
	h.tele = "burst"
	h.knockback = 430.0
	_gather_until = _clock + warn
	h.on_live = _burst.bind(half)
	moves.glint(Vector2(global_position.x, _ground - tall * 0.5), warn)
	return true


func _burst(half: float) -> void:
	_squash_v -= 2.2
	_shake = 0.5
	_jolt(5.0)
	Audio.play("hit_heavy", -4.0, 0.1)
	for d: float in [-1.0, -0.5, 0.5, 1.0]:
		Art.fx(area.entities(), Vector2(global_position.x + d * half, _ground - 8.0), "dust")


func _player() -> Player:
	var p := area.player if area != null else null
	return p if p != null and not p.health.is_dead() else null


func _px() -> float:
	var p := _player()
	return clampf(p.global_position.x if p != null else global_position.x, 40.0, area.w * GameArea.T - 40.0)


func _at(delay: float, fn: Callable) -> void:
	_queue.append([_clock + delay, fn])


## True in the pause after a move: it has spent itself and can be properly hurt.
func spent() -> bool:
	return active and not dead and _clock >= _move_end and _queue.is_empty() and not _lunging


func staggered() -> bool:
	return _clock < _stagger_until


## How much of a blow gets through right now.
func damage_scale() -> float:
	if staggered():
		return STAGGERED
	return SPENT if spent() else GUARDED


## Picks the next move by weight rather than by lot.
func choose() -> String:
	var options: Array = moves.list() + (moves.rage() if phase == 2 else [])
	var dist := absf(_px() - global_position.x)
	var near: Array = moves.near()
	var far: Array = moves.far()
	if _pressed:
		# crowded: only something that punishes standing close will do
		var close := options.filter(func(n: String) -> bool: return n in near and n != _last)
		if not close.is_empty():
			return close.pick_random()
	var total := 0.0
	var weights := []
	for n: String in options:
		var w := 1.0
		if n == _last:
			w = 0.0
		elif n == _before:
			w = 0.4
		if dist < NEAR:
			w *= 3.0 if n in near else (0.3 if n in far else 1.0)
		elif dist > FAR:
			w *= 3.0 if n in far else (0.3 if n in near else 1.0)
		w *= 1.0 + 0.5 * minf(2.0, float(_worked.get(n, 0)))
		weights.append(w)
		total += w
	var roll := randf() * total
	for i in options.size():
		roll -= float(weights[i])
		if roll <= 0.0:
			return options[i]
	return options[options.size() - 1]


func _next() -> void:
	_before = _last
	_last = choose()
	var length: float = moves.call(_last)
	_move_end = _clock + length
	var pause := (PAUSE_ENRAGED if phase == 2 else PAUSE) * _pace
	if phase == 2 and not _pressed and randf() < _chain:
		pause = 0.25  # no breath between this one and the next
	_rest_until = _move_end + pause
	_pressure = 0
	_pressed = false
	_break = 0.0


func _on_move_landed(_target: Hurtbox, move: String) -> void:
	_worked[move] = int(_worked.get(move, 0)) + 1


## The global position of a layer's pivot: where a head, a hand or a weapon is right now.
func part(layer: String, offset := Vector2.ZERO) -> Vector2:
	for L: Dictionary in _layers:
		if L.name == layer:
			return (L.node as Node2D).to_global(offset)  # the offset turns with the layer
	return global_position + Vector2(0, -_size.y * 0.45) + offset


## Jumps in an arc to `to_x`, coming down after `time` seconds.
func leap(to_x: float, height: float, time: float) -> void:
	_lunging = true
	create_tween().tween_property(self, "position:x", clampf(to_x, 160.0, area.w * GameArea.T - 160.0), time)
	var up := create_tween()
	up.tween_property(self, "_lift", height, time * 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	up.tween_property(self, "_lift", 0.0, time * 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	up.tween_callback(_landed)


func _landed() -> void:
	_lunging = false
	_squash_v += 1.3
	_shake = 0.3
	_jolt(5.0)


## Rushes to `to_x` and, if `back` is above zero, returns to where it started over that long.
func dash(to_x: float, time: float, back := 0.7) -> void:
	var from := position.x
	_lunging = true
	_jolt(4.0)
	var tw := create_tween()
	tw.tween_property(self, "position:x", clampf(to_x, 120.0, area.w * GameArea.T - 120.0), time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	if back > 0.0:
		tw.tween_property(self, "position:x", from, back)
	tw.tween_callback(_end_lunge)


## Rises (or sinks, with a negative height) from its footing for `time` seconds, then returns.
func soar(height: float, time: float) -> void:
	var up := create_tween()
	up.tween_property(self, "_lift", height, time * 0.3).set_ease(Tween.EASE_OUT)
	up.tween_interval(time * 0.4)
	up.tween_property(self, "_lift", 0.0, time * 0.3).set_ease(Tween.EASE_IN)


func _end_lunge() -> void:
	_lunging = false
	_pose("rest", 0.3)


# ------------------------------------------------------------------ taking damage, dying

## Bell stuns and the like only buy a short pause against a boss.
func stun(seconds: float) -> void:
	_queue.clear()
	_pose("rest", 0.3)
	_shake = 0.4
	_rest_until = maxf(_rest_until, _clock + minf(seconds, 0.8))


func _on_hit(damage: int, _from: Vector2, _knockback: float) -> void:
	if dead:
		return
	var r := Combat.resolve(hurtbox.last, damage, get_tree())
	var amount: int = maxi(1, roundi(r.damage * Settings.deal_scale()))
	for e: String in r.effects:
		if e in ["burn", "poison"]:
			_dot = maxf(_dot, 3.0 + amount * 0.1)
			_dot_t = 3.0
		else:
			amount = roundi(amount * 1.1)  # other effects only add a little against something this large
	var through := damage_scale()
	amount = maxi(1, roundi(amount * through))
	Art.flash(_rig, Color(2.6, 2.3, 1.2) if through > 1.0 else Color(1.5, 1.5, 1.6))
	_squash_v += 0.25 if through > 1.0 else 0.1
	for L: Dictionary in _layers:
		if L.soft > 0.0:
			L.swing_v += randf_range(-1.5, 1.5) * L.soft
	_shake = maxf(_shake, 0.12 if through > 1.0 else 0.04)
	health.damage(amount)
	Art.number(area.entities(), _from + Vector2(signf(global_position.x - _from.x) * 26.0, -46.0), str(amount),
		Color("fede5e") if through > 1.0 else (Color("a2b9dd") if through < 1.0 else Color("fbf7ee")))
	if through > 1.0:
		# hurt in its pause: enough of it and it staggers
		_break += amount
		if not staggered() and _clock >= _break_ready and _break >= health.max_hp * BREAK and not dead:
			_stagger_until = _clock + 1.6
			_break_ready = _clock + 9.0
			_rest_until = maxf(_rest_until, _stagger_until)
			_shake = 0.6
			_jolt(3.0)
			for i in 4:
				Art.fx(area.entities(), part("head", Vector2(randf_range(-60, 60), randf_range(-40, 40))), "spark", Color("fede5e"))
	elif active and _clock < _move_end:
		# struck in the middle of a move: once is nothing, a flurry is someone standing under it
		_pressure += 1
		if _pressure >= PRESSURE and not _pressed:
			_pressed = true
			_rest_until = minf(_rest_until, _move_end + 0.2)
			throw_off()
	if phase == 1 and health.hp * 2 < health.max_hp and not dead:
		# second phase: it rears up and roars before pressing harder
		phase = 2
		_queue.clear()
		_roar(1.4)
		if Story.rage_words(kind) != "":
			speak(Story.rage_words(kind))   # for a moment it has a person's voice
		_shake = 0.8
		_jolt(5.0)
		_rest_until = _clock + 1.5
		_hold_until = _clock + 1.4
		for i in 5:
			Art.fx(area.entities(), part("head", Vector2(randf_range(-80, 80), randf_range(-60, 60))), "spark", color)


## What its fall gives and changes, apart from the dying: the flag the world turns on, its coin,
## its gear and its relic. (TestSaves pays these out too, for a save made past this fight.)
static func spoils(boss: String) -> void:
	var d: Dictionary = World.BOSSES[boss]
	Game.set_flag("boss_" + boss)
	Game.add_coins(150 * int(d.tier))
	for id: String in d.get("gear", []):
		Gear.add(id)
	if d.has("relic"):
		Gear.add_relic(d.relic)


func _on_died() -> void:
	dead = true
	_queue.clear()
	spoils(kind)
	Events.toast.emit(def.get("end_text", Story.last_words(kind, "%s has fallen." % def.name)))
	Audio.play("boss_die", 0.0, 0.0)
	Events.enemy_killed.emit(kind)
	Events.boss_ended.emit()
	get_tree().call_group(&"hazards", &"queue_free")
	for i in 6:
		Art.fx(area.entities(), global_position + Vector2(randf_range(-120, 120), -randf_range(20, _size.y * 0.8)), "spark", color)
	# it comes apart: every piece sags, tumbles and fades
	_jolt(6.0)
	var tw := create_tween().set_parallel(true)
	for L: Dictionary in _layers:
		var node: Node2D = L.node
		var fall := Vector2(randf_range(-50.0, 50.0), randf_range(50.0, 150.0))
		tw.tween_property(node, "position", node.position + fall, 1.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(node, "rotation", node.rotation + randf_range(-0.7, 0.7), 1.8)
	tw.tween_property(self, "modulate:a", 0.0, 1.8).set_delay(0.4)
	tw.chain().tween_callback(queue_free)
	Game.save()


## Words over its head, for the one of them that still has words.
func speak(text: String) -> void:
	if _said != null and is_instance_valid(_said):
		_said.queue_free()
	var l := UiTheme.shadowed(text, UiTheme.CREAM)
	l.theme = UiTheme.make()
	l.scale = Vector2(2, 2)
	l.z_index = 40
	add_child(l)
	# beside it, toward the room, where there is dark to read it against
	l.position = Vector2(-_size.x * 0.4 - l.get_minimum_size().x * 2.0, -_size.y * 0.56)
	if global_position.x + l.position.x < 24.0:
		l.position.x = _size.x * 0.4   # no room on that side
	l.modulate.a = 0.0
	_said = l
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.4)
	tw.tween_interval(2.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(l.queue_free)
