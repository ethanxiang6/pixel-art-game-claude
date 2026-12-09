extends BossMoves
## The Crimson Wyrm: fire, and the weight of a dragon. Its breath runs along the floor and leaves
## the stone burning, its fireballs burst into embers, its claws rake whichever side it chooses,
## and its wings shake cinders loose. Enraged, it takes to the air and comes down on you.
## Watch the jaws and the forelegs; what falls from above is marked where it will land.

const POSES := {
	"inhale": {"head": [-4, 0, -12], "jaw": [0, 0, -20], "wing": [14, 0, -8], "body": [0, 0, -5], "horn": [3, 0, 0]},
	"exhale": {"head": [0, 0, 14], "jaw": [0, 0, 16], "wing": [-8, 0, 3], "body": [0, 0, 4], "horn": [-3, 0, 0]},
	"spit_up": {"head": [-8, 0, -18], "jaw": [0, 0, 18], "wing": [20, 0, -8], "body": [0, 0, -3]},
	"claw_up_l": {"leg_l": [-14, 0, -46], "wing": [10, 0, -4], "head": [4, 6, 0], "jaw": [0, 0, -6], "body": [0, 4, 0]},
	"claw_down_l": {"leg_l": [10, -10, 8], "head": [-4, -8, 8], "jaw": [0, 0, 8], "body": [0, -4, 4]},
	"claw_up_r": {"leg_r": [14, 0, -46], "wing": [10, 0, -4], "head": [-4, -6, 0], "jaw": [0, 0, -6], "body": [0, -4, 0]},
	"claw_down_r": {"leg_r": [-10, 10, 8], "head": [4, 8, 8], "jaw": [0, 0, 8], "body": [0, 4, 4]},
	"wings_high": {"wing": [34, 0, -14], "head": [0, 0, -6], "jaw": [0, 0, -8], "body": [0, 0, -4]},
	"wings_beat": {"wing": [-26, 0, 10], "head": [0, 0, 6], "jaw": [0, 0, 4], "body": [0, 0, 4]},
	"gather": {"wing": [-16, 0, 8], "leg": [5, 0, 8], "body": [0, 0, 10], "head": [0, 0, 12], "jaw": [0, 0, -18]},
	"aloft": {"wing": [38, 0, -16], "leg": [-14, 0, -24], "head": [0, 0, -8], "jaw": [0, 0, 8]},
	"crash": {"wing": [-20, 0, 10], "leg": [8, 0, 8], "body": [0, 0, 8], "head": [0, 0, 14], "jaw": [0, 0, 18]},
}


func list() -> Array:
	return ["fire_breath", "fireball", "claw", "cinder_rain"]


func rage() -> Array:
	return ["dive"]


func near() -> Array:
	return ["claw", "fire_breath"]


func far() -> Array:
	return ["fireball", "cinder_rain", "dive"]


## Breathes along the floor. The flame runs on, and the stone behind it stays alight for a while.
func fire_breath() -> float:
	var d := side()
	swing(0.9, "inhale", "exhale", 0.9)
	hold(1.6)
	glint(b.part("jaw", Vector2(0, 40)), 0.9)
	at(quick(0.9), _flame.bind(d, randf_range(195.0, 230.0)))
	if enraged:
		at(quick(0.9) + randf_range(0.5, 0.9), _flame.bind(d, randf_range(250.0, 290.0)))
	return 2.4


func _flame(d: float, speed: float) -> void:
	var h := runner("fire_wave", x() + d * 130.0, d, speed, 520.0, 0.9, 0.0, 0.6)
	h.trail = _scorch
	h.trail_step = randf_range(100.0, 150.0)


func _scorch(pos: Vector2) -> void:
	pool("ember_pool", pos.x, 1.3, 0.3)


## Coughs fireballs into the air. Each bursts where it lands and throws embers wherever they fly.
func fireball() -> float:
	var n := more(2, 3)
	swing(0.6, "inhale", "spit_up", 0.3 + n * 0.35)
	var t := quick(0.6)
	for i in n:
		at(t, _ball)
		t += randf_range(0.25, 0.5)
	return t + 1.7


func _ball() -> void:
	var h := lob("fireball", b.part("jaw", Vector2(0, 20)), around(170.0), randf_range(0.9, 1.2), 0.9)
	h.face_vel = true
	h.on_land = _burst


func _burst(pos: Vector2) -> void:
	jolt(2.0)
	for i in 5:
		var h := shot("ember", pos + Vector2(0, -6), Vector2.from_angle(deg_to_rad(randf_range(-165.0, -15.0))) * randf_range(140.0, 200.0), 0.4, 2.0)
		h.grav = 520.0
		h.floor_y = ground


## Rakes the ground with a foreleg: the one it lifts is the side that is coming.
func claw() -> float:
	var d: float = side() if randf() < 0.7 else -side()
	_rake(d, 0.7)
	hold(1.0)
	if enraged:
		at(quick(0.7) + 0.3, _rake.bind(either(-1.0, 1.0), 0.6))
		return 2.3
	return 1.5


func _rake(d: float, warn: float) -> void:
	var suffix := "_r" if d > 0.0 else "_l"
	swing(warn, "claw_up" + suffix, "claw_down" + suffix, 0.35)
	slash("claw", Vector2(x() + d * 140.0, ground - 45.0), Vector2(120, 86), warn, 1.2, d < 0.0)


## Beats its wings. Cinders come down on a slant, driven toward you.
func cinder_rain() -> float:
	var d := side()
	var n := more(8, 12)
	act([[0.0, "wings_high", 0.4, 2], [0.5, "wings_beat", 0.1, 1], [0.78, "wings_high", 0.2, 0], [1.0, "wings_beat", 0.1, 1], [1.28, "wings_high", 0.2, 0],
		[1.5, "wings_beat", 0.1, 1], [2.1, "rest", 0.5, 0]])
	var t := 0.6
	for i in n:
		at(t, _cinder.bind(d))
		t += randf_range(0.06, 0.26)
	return maxf(2.6, t + 0.8)


func _cinder(d: float) -> void:
	var land := around(250.0)
	var slant := randf_range(60.0, 120.0)
	var from := Vector2(land - d * slant * (440.0 / 300.0), ground - 440.0)
	var h := shot("ember", from, Vector2(d * slant, 300.0), 0.5, 3.0)
	h.floor_y = ground
	h.tele = "mark"
	h.mark_x = land


## Leaves the ground and comes down where you are, fire running out both ways from the landing.
func dive() -> float:
	var to := px()
	pose("gather", 0.45, 2)
	hold(2.2)
	at(quick(0.5), _take_off.bind(to))
	return 2.6


func _take_off(to: float) -> void:
	var time := quick(0.95)
	pose("aloft", 0.2, 1)
	b.leap(to, 210.0, time)
	at(time, _come_down.bind(to))


func _come_down(to: float) -> void:
	b._strike("crash")
	at(0.55, pose.bind("rest", 0.5))
	var body := hazard(Vector2(to, ground), Rect2(-80, -60, 160, 60), 1.3)
	body.live = 0.15
	for d: float in [-1.0, 1.0]:
		runner("fire_wave", to + d * 90.0, d, randf_range(230.0, 270.0), 420.0, 0.9, 0.0, 0.6)
