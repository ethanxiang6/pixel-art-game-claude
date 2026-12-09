extends BossMoves
## The White Death: a beast of the snowfields. It pounces, howls icicles down, breathes a bank of
## frost along the ground and stamps avalanches loose. Enraged, it walls you in with ice first.
## What its body does is the warning for everything it does itself; only the ice that comes up out
## of the floor or down out of the sky is marked on the ground, and that falls where it likes.

const POSES := {
	"crouch": {"head": [0, 0, 14], "jaw": [0, 0, -18], "back": [0, 0, 10], "leg": [6, 0, 6], "horn": [-4, 0, 0], "spines": [0, 0, 4]},
	"airborne": {"head": [0, 0, -14], "jaw": [0, 0, 12], "leg": [-16, 0, -22], "horn": [6, 0, 0], "back": [0, 0, -6]},
	"land": {"head": [0, 0, 18], "jaw": [0, 0, -16], "back": [0, 0, 8], "leg": [8, 0, 4], "horn": [-6, 0, 0]},
	"inhale": {"head": [-3, 0, -6], "jaw": [0, 0, -14], "back": [0, 0, -4], "horn": [3, 0, 0]},
	"howl": {"head": [-6, 0, -22], "jaw": [0, 0, 16], "horn": [8, 0, 0], "back": [0, 0, -8], "leg": [-2, 0, -4], "spines": [0, 0, -6]},
	"breathe": {"head": [0, 0, 18], "jaw": [0, 0, 14], "back": [0, 0, 4], "horn": [-5, 0, 0]},
	"rear": {"head": [0, 0, -16], "jaw": [0, 0, 6], "leg": [-12, 0, -40], "back": [0, 0, -8], "horn": [6, 0, 0]},
	"stamp": {"head": [0, 0, 12], "jaw": [0, 0, -14], "leg": [5, 0, 8], "back": [0, 0, 6], "horn": [-4, 0, 0]},
}


func list() -> Array:
	return ["pounce", "icicles", "frost_breath", "avalanche"]


func rage() -> Array:
	return ["glacier"]


func near() -> Array:
	return ["avalanche", "frost_breath"]


func far() -> Array:
	return ["pounce", "icicles"]


## Crouches, then leaps onto where you were standing. Ice bursts up around the landing, wherever
## the ground happens to split.
func pounce() -> float:
	var to := px()
	var leap_time := quick(0.7)
	var crouch_time := quick(0.55)
	act([[0.0, "crouch", crouch_time * 0.85, 2]])
	hold(crouch_time + leap_time + 0.6)
	at(crouch_time, _spring.bind(to, leap_time))
	return crouch_time + leap_time + 1.1


func _spring(to: float, time: float) -> void:
	pose("airborne", 0.16, 1)
	b.leap(to, 150.0, time)
	at(time, _crash.bind(to))


func _crash(to: float) -> void:
	b._strike("land")
	at(0.5, pose.bind("rest", 0.5))
	var body := hazard(Vector2(to, ground), Rect2(-70, -50, 140, 50), 1.2)
	body.live = 0.15
	for i in more(4, 7):
		var d: float = either(-1.0, 1.0)
		erupt("ice_spike", to + d * randf_range(90.0, 250.0), randf_range(0.2, 0.75), 0.45, 0.9)


## Throws its head back; icicles come down around you and leave a breath of frost where they break.
func icicles() -> float:
	var n := more(6, 9)
	act([[0.0, "inhale", 0.3, 2], [0.32, "howl", 0.2, 1]])
	at(n * 0.24 + 0.7, pose.bind("rest", 0.5))
	var t := 0.5
	for i in n:
		at(t, _icicle)
		t += randf_range(0.12, 0.34)
	return t + 0.9


func _icicle() -> void:
	var h := drop("icicle", around(230.0), randf_range(360.0, 440.0))
	h.on_land = _shatter


func _shatter(pos: Vector2) -> void:
	pool("frost_puff", pos.x, 1.3, 0.3, 13.0)


## Lowers its head and breathes: a rolling bank of frost at whatever height each gust comes out.
func frost_breath() -> float:
	var d := side()
	var n := more(6, 9)
	act([[0.0, "inhale", 0.5, 2], [0.62, "breathe", 0.1, 1]])
	at(n * 0.13 + 1.3, pose.bind("rest", 0.5))
	hold(n * 0.13 + 1.2)
	glint(b.part("jaw", Vector2(0, 30)), 0.7)
	for i in n:
		at(0.7 + i * 0.13 + randf_range(-0.04, 0.04), _puff.bind(d, randf_range(10.0, 46.0)))
	return n * 0.13 + 1.9


func _puff(d: float, lift: float) -> void:
	var h := runner("frost_puff", x() + d * 110.0, d, randf_range(130.0, 175.0), 360.0, 0.6, lift, 0.6)
	h.knockback = 60.0


## Rears and stamps. Snow runs out along the ground both ways.
func avalanche() -> float:
	swing(0.8, "rear", "stamp")
	hold(1.2)
	at(quick(0.8), _snow.bind(190.0))
	if enraged:
		at(quick(0.8) + randf_range(0.4, 0.75), _snow.bind(250.0))
	return 1.9


func _snow(speed: float) -> void:
	jolt(4.0)
	var foot := hazard(Vector2(x(), ground), Rect2(-105, -70, 210, 70), 1.2)   # under it is the worst place to be
	foot.live = 0.12
	foot.knockback = 320.0
	for d: float in [-1.0, 1.0]:
		runner("snow_wave", x() + d * 100.0, d, speed, 480.0)
		dust(x() + d * 80.0)


## Raises walls of ice somewhere either side of you, then brings the ceiling down between them.
func glacier() -> float:
	var mid := px()
	act([[0.0, "inhale", 0.4, 2], [0.45, "howl", 0.2, 1]])
	at(2.8, pose.bind("rest", 0.5))
	var lo := mid - randf_range(90.0, 170.0)
	var hi := mid + randf_range(90.0, 170.0)
	for wall: float in [lo, lo - randf_range(24.0, 40.0), hi, hi + randf_range(24.0, 40.0)]:
		erupt("ice_spike", wall, randf_range(0.65, 0.85), 2.4, 0.9)
	var t := 0.9
	for i in 7:
		at(t, _caged_icicle.bind(lo + 26.0, hi - 26.0))
		t += randf_range(0.15, 0.35)
	return 3.3


func _caged_icicle(lo: float, hi: float) -> void:
	drop("icicle", randf_range(lo, hi), 380.0)
