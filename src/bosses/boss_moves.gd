class_name BossMoves
extends RefCounted
## Base of a boss's own move set. Every boss has a script in src/bosses/moves that extends this,
## names its attacks in list() (and the ones it only uses when enraged in rage()), and implements
## each as a method that schedules the attack and returns how long it takes.
##
## The helpers below are the building blocks. They only fill in the boss's damage, colour and
## element; what an attack looks like and how it is dodged is decided by the move itself.

## A move set also declares `const POSES`: the body poses its moves use, merged over the ones in
## BossRigs. name -> {layer: [rotation in degrees, x, y]}, with the same keys as BossRigs.

var b: Boss

var ground: float:
	get:
		return b._ground

var enraged: bool:
	get:
		return b.phase == 2


func list() -> Array:
	return []


func rage() -> Array:
	return []


## Moves suited to a knight who is close, and to one who is far. The boss leans on these when
## choosing what to do next; a move in neither list is as good at any distance.
func near() -> Array:
	return []


func far() -> Array:
	return []


func poses() -> Dictionary:
	return (get_script() as GDScript).get_script_constant_map().get("POSES", {})


# ------------------------------------------------------------------ shorthand

## Something said aloud, over its head.
func murmur(lines: Array) -> void:
	b.speak(lines[randi() % lines.size()])


func at(delay: float, fn: Callable) -> void:
	b._at(delay, fn)


## The player's x, kept inside the arena.
func px() -> float:
	return b._px()


func x() -> float:
	return b.global_position.x


## Somewhere within `spread` pixels of the player: where the unpredictable things land.
func around(spread: float) -> float:
	return clampf(px() + randf_range(-spread, spread), left(), right())


## Either of two things, by the toss of a coin.
func either(a: Variant, c: Variant) -> Variant:
	return a if randf() < 0.5 else c


## Which way the player is from the boss: -1 or 1.
func side() -> float:
	return -1.0 if px() < x() else 1.0


func left() -> float:
	return 24.0


func right() -> float:
	return b.area.w * GameArea.T - 24.0


## Warnings shorten when the boss is enraged.
func quick(t: float) -> float:
	return t * (0.75 if enraged else 0.92)


## `calm` normally, `angry` once enraged.
func more(calm: int, angry: int) -> int:
	return angry if enraged else calm


func pose(pose_name: String, time := 0.25, style := 0) -> void:
	b._pose(pose_name, time, style)


## The body language of a blow: gather into `raise` (slowly at first, then quickly), hang there a
## beat, snap through `strike` so hard it overshoots, then sag back to rest. The blow lands
## `windup` seconds from now.
func swing(windup: float, raise: String, strike: String, recover := 0.45) -> void:
	var w := quick(windup)
	pose(raise, w * 0.7, 2)
	at(w - 0.06, b._strike.bind(strike))
	at(w + recover, pose.bind("rest", 0.5))


## Hold one pose for the length of a drawn-out attack.
func channel(length: float, pose_name: String) -> void:
	pose(pose_name, 0.4)
	at(maxf(0.5, length - 0.3), pose.bind("rest", 0.5))


## A sequence of poses for an attack with more than one beat: [[when, pose, how long, style], ...]
## (style as in Boss._pose: 0 smooth, 1 snap and overshoot, 2 gather).
func act(keys: Array) -> void:
	for key: Array in keys:
		var style := int(key[3]) if key.size() > 3 else 0
		if float(key[0]) <= 0.0:
			pose(key[1], float(key[2]), style)
		elif style == 1:
			at(float(key[0]), b._strike.bind(key[1]))
		else:
			at(float(key[0]), pose.bind(key[1], float(key[2]), style))


func hold(seconds: float) -> void:
	b._hold_until = maxf(b._hold_until, b._clock + seconds)


func jolt(strength: float) -> void:
	b._jolt(strength)


func spark(pos: Vector2) -> void:
	Art.fx(b.area.entities(), pos, "spark", b.color)


func dust(at_x: float) -> void:
	Art.fx(b.area.entities(), Vector2(at_x, ground - 8.0), "dust")


# ------------------------------------------------------------------ building blocks

func _meta(sheet: String) -> Dictionary:
	return SheetMeta.SHEETS["fx_" + sheet]


func _tile(tile_name: String) -> Texture2D:
	return Art.tex("bossfx/tile_%s.png" % tile_name)


## The dangerous part of a sprite: `wk` and `hk` of its frame, sitting on its anchor.
func _rect(sheet: String, wk: float, hk: float) -> Rect2:
	var m := _meta(sheet)
	var w := float(m.fw) * wk
	var h := float(m.fh) * hk
	if int(m.oy) >= int(m.fh) - 3:
		return Rect2(-w * 0.5, -h, w, h)  # stands on the floor
	return Rect2(-w * 0.5, -h * 0.5, w, h)


func hazard(pos: Vector2, rect: Rect2, mult := 1.0) -> Hazard:
	var h := Hazard.make(b.area.entities(), pos, rect, roundi(b.dmg * mult), b.color)
	h.effects = b._effects
	h.landed.connect(b._on_move_landed.bind(b._last))  # it remembers what has worked on you
	return h


## Light gathering at a point on the boss before something is loosed from there: the warning for
## beams and breath, in place of a line across the floor.
func glint(pos: Vector2, warn: float) -> void:
	var h := hazard(pos, Rect2(-2, -2, 4, 4), 0.0)
	h.collision_mask = 0
	h.warn = quick(warn)
	h.live = 0.0
	h.tele = "charge"


## A warning with nothing behind it: marks a place an attack is about to use.
func omen(pos: Vector2, rect: Rect2, warn: float, tele: String) -> void:
	var h := hazard(pos, rect, 0.0)
	h.collision_mask = 0
	h.warn = quick(warn)
	h.live = 0.0
	h.tele = tele


## Bursts out of the floor at `at_x` after a warning: spikes, geysers, grasping things.
func erupt(sheet: String, at_x: float, warn: float, live := 0.5, mult := 1.0) -> Hazard:
	var h := hazard(Vector2(at_x, ground), _rect(sheet, 0.6, 0.85), mult).sprite(sheet)
	h.warn = quick(warn)
	h.live = live
	h.rise = true
	h.tele = "ground"
	return h


## A single flash of art over a rectangle: slashes, bites, thrusts. The boss's own body is the
## warning for these; pass tele "ground" only for something that comes up out of the floor.
func slash(sheet: String, center: Vector2, size: Vector2, warn: float, mult := 1.0, flip := false, tele := "") -> Hazard:
	var h := hazard(center, Rect2(-size * 0.5, size), mult).sprite(sheet, Vector2.ZERO, flip)
	h.warn = quick(warn)
	h.live = 0.2
	h.tele = tele
	return h


## A column from the sky to the floor.
func pillar(tile_name: String, at_x: float, warn: float, live := 0.4, mult := 1.0) -> Hazard:
	var width := float(_tile(tile_name).get_width())
	var rect := Rect2(-width * 0.5, -470.0, width, 470.0)
	var h := hazard(Vector2(at_x, ground), rect, mult).tile(tile_name, rect)
	h.warn = quick(warn)
	h.live = live
	h.tele = "strike"   # it comes from the sky, so the floor shows where
	h.scroll = Vector2(0.0, -260.0)
	return h


## A level beam from x0 to x1, `height` above the floor.
func beam(tile_name: String, x0: float, x1: float, height: float, warn: float, live := 0.45, mult := 1.2) -> Hazard:
	var thick := float(_tile(tile_name).get_height())
	var rect := Rect2(0.0, -thick * 0.5, x1 - x0, thick)
	var h := hazard(Vector2(x0, ground - height), rect, mult).tile(tile_name, rect)
	h.warn = quick(warn)
	h.live = live
	h.scroll = Vector2(-320.0, 0.0)
	return h


## A beam from a point that swings from one angle to another (degrees: 0 points right, 90 down).
func ray(tile_name: String, from: Vector2, a0: float, a1: float, length: float, warn: float, live: float, mult := 1.0) -> Hazard:
	var thick := float(_tile(tile_name).get_height())
	var rect := Rect2(0.0, -thick * 0.5, length, thick)
	var h := hazard(from, rect, mult).tile(tile_name, rect)
	h.warn = quick(warn)
	h.live = live
	h.sweep = Vector2(deg_to_rad(a0), deg_to_rad(a1))
	h.tele = "charge"   # light gathers where it will come from
	h.scroll = Vector2(-320.0, 0.0)
	return h


## Runs along the floor (or `lift` above it) in direction `d`.
func runner(sheet: String, at_x: float, d: float, speed: float, reach := 460.0, mult := 0.8, lift := 0.0, hk := 0.8) -> Hazard:
	var h := hazard(Vector2(at_x, ground - lift), _rect(sheet, 0.55, hk), mult).sprite(sheet, Vector2.ZERO, d < 0.0)
	h.vel = Vector2(d * speed, 0.0)
	h.reach = reach
	h.live = 30.0
	return h


## Flies where it is sent and is spent on the first thing it hits.
func shot(sheet: String, from: Vector2, velocity: Vector2, mult := 0.6, life := 5.0) -> Hazard:
	var m := _meta(sheet)
	var r := minf(float(m.fw), float(m.fh)) * 0.3
	var h := hazard(from, Rect2(-r, -r, r * 2.0, r * 2.0), mult).sprite(sheet)
	h.vel = velocity
	h.live = life
	h.pops = true
	h.knockback = 90.0
	h.z_index = 31
	return h


## Thrown in an arc to come down at `to_x` after `time` seconds.
func lob(sheet: String, from: Vector2, to_x: float, time: float, mult := 0.7) -> Hazard:
	var g := 620.0
	var vy := (ground - from.y - 0.5 * g * time * time) / time
	var h := shot(sheet, from, Vector2((to_x - from.x) / time, vy), mult, time + 0.5)
	h.grav = g
	h.floor_y = ground
	h.tele = "mark"
	h.mark_x = to_x
	return h


## Falls straight down out of the sky onto `at_x`.
func drop(sheet: String, at_x: float, speed := 420.0, mult := 0.7, height := 440.0) -> Hazard:
	var h := shot(sheet, Vector2(at_x, ground - height), Vector2(0.0, speed), mult, 4.0)
	h.floor_y = ground
	h.tele = "mark"
	return h


## Sits where it is and keeps hurting whoever stands in it.
func pool(sheet: String, at_x: float, time: float, mult := 0.35, lift := 0.0) -> Hazard:
	var h := hazard(Vector2(at_x, ground - lift), _rect(sheet, 0.8, 0.7), mult).sprite(sheet)
	h.live = time
	h.continuous = true
	h.knockback = 40.0
	h.z_index = 12
	return h


func adds_alive() -> int:
	return b.get_tree().get_nodes_in_group(&"enemies").filter(func(n: Node) -> bool: return n is Enemy and not n.health.is_dead()).size()


func summon(kind: String, at_x: float) -> void:
	var e: Enemy = GameArea.ENEMY_SCENE.instantiate()
	e.kind = kind
	e.area = b.area
	e.position = Vector2(clampf(at_x, left() + 20.0, right() - 20.0), ground - 60.0)
	b.area.entities().add_child.call_deferred(e)
