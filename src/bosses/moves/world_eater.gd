extends BossMoves
## The World Eater: a serpent with the hall inside its coils. It spits venom that pools where it
## lands, strikes with its head, sends its own coils up through the floor under you, and rakes the
## ground with the light in its throat. Enraged, it lunges the length of the hall, mouth first.
## The head tells you where the head is going; the floor shows where the coils will break it.

const POSES := {
	"rear": {"head": [0, 0, -30], "neck": [0, 0, -10], "jaw": [0, 0, 6], "fang": [24, 0, 0]},
	"spit": {"head": [0, 0, 10], "neck": [0, 0, 4], "jaw": [0, 0, 16], "fang": [34, 0, 0]},
	"draw_back": {"head": [0, 0, -36], "neck": [0, 0, -14], "jaw": [0, 0, -6], "fang": [-14, 0, 0], "coil": [0, 0, -4]},
	"bite_l": {"head": [-10, -80, 40], "neck": [0, -30, 14], "jaw": [0, 0, 18], "fang": [40, 0, 0]},
	"bite_r": {"head": [10, 80, 40], "neck": [0, 30, 14], "jaw": [0, 0, 18], "fang": [40, 0, 0]},
	"shut": {"jaw": [0, 0, -12], "fang": [-18, 0, 0], "head": [0, 0, 4]},
	"sink": {"head": [0, 0, 24], "neck": [0, 0, 10], "coil": [0, 0, 10], "jaw": [0, 0, -8], "fang": [-10, 0, 0]},
	"gape": {"head": [0, 0, -16], "neck": [0, 0, -6], "jaw": [0, 0, 20], "fang": [44, 0, 0]},
	"low_l": {"head": [-8, -50, 44], "neck": [0, -20, 16], "jaw": [0, 0, 18], "fang": [40, 0, 0], "coil": [0, 0, 6]},
	"low_r": {"head": [8, 50, 44], "neck": [0, 20, 16], "jaw": [0, 0, 18], "fang": [40, 0, 0], "coil": [0, 0, 6]},
}


func list() -> Array:
	return ["venom_spit", "strike", "coil_burst", "throat_light"]


func rage() -> Array:
	return ["devour"]


func near() -> Array:
	return ["strike", "coil_burst"]


func far() -> Array:
	return ["venom_spit", "throat_light", "devour"]


## Rears and spits. Each glob leaves a pool that goes on burning.
func venom_spit() -> float:
	var n := more(3, 5)
	swing(0.7, "rear", "spit", 0.3 + n * 0.2)
	var t := quick(0.7)
	for i in n:
		at(t, _glob.bind(randf_range(-150.0, 150.0), randf_range(0.8, 1.25)))
		t += randf_range(0.12, 0.3)
	return t + 1.4


func _glob(offset: float, time: float) -> void:
	var h := lob("venom_glob", b.part("head", Vector2(0, 90)), clampf(px() + offset, left(), right()), time)
	h.face_vel = true
	h.on_land = _splash


func _splash(pos: Vector2) -> void:
	pool("venom_pool", pos.x, 3.2, 0.3)


## Draws its head back and strikes at where you stand.
func strike() -> float:
	var to := px()
	var suffix := "_r" if to > x() else "_l"
	var w := quick(0.9)
	act([[0.0, "draw_back", w * 0.75, 2], [w - 0.06, "bite" + suffix, 0.09, 1], [w + 0.14, "shut", 0.08, 1], [w + 0.6, "rest", 0.5, 0]])
	hold(1.4)
	slash("serpent_bite", Vector2(to, ground - 42.0), Vector2(120, 72), 0.9, 1.3)
	if enraged:
		at(w + randf_range(0.2, 0.45), _second_strike)
	return 2.0 if not enraged else 2.8


func _second_strike() -> void:
	var to := px()
	var suffix := "_r" if to > x() else "_l"
	act([[0.0, "draw_back", 0.4, 2], [0.54, "bite" + suffix, 0.09, 1], [0.74, "shut", 0.08, 1], [1.1, "rest", 0.5, 0]])
	slash("serpent_bite", Vector2(to, ground - 42.0), Vector2(120, 72), 0.6, 1.3)


## Its coils come up through the floor: sometimes under you, sometimes where you were about to go.
func coil_burst() -> float:
	var n := more(3, 5)
	channel(n * 0.5 + 0.9, "sink")
	var t := 0.3
	for i in n:
		at(t, _coil)
		t += randf_range(0.3, 0.65)
	return t + 1.0


func _coil() -> void:
	erupt("coil", px() if randf() < 0.5 else around(140.0), randf_range(0.55, 0.75), 0.7, 1.1)
	jolt(2.0)


## Opens its mouth; the light in its throat sweeps the floor, outward or inward as it turns its head.
func throat_light() -> float:
	var d := side()
	var near_a := 82.0 if d > 0.0 else 98.0
	var far_a := 26.0 if d > 0.0 else 154.0
	var outward := randf() < 0.5
	var from := b.part("head", Vector2(0, 86))
	channel(2.4 if not enraged else 3.4, "gape")
	hold(2.2 if not enraged else 3.2)
	ray("rune_beam", from, near_a if outward else far_a, far_a if outward else near_a, 640.0, 0.9, 1.1)
	if enraged:
		at(quick(0.9) + 1.15, _sweep_back.bind(from, far_a if outward else near_a, near_a if outward else far_a))
	return 2.7 if not enraged else 3.8


func _sweep_back(from: Vector2, a0: float, a1: float) -> void:
	ray("rune_beam", from, a0, a1, 640.0, 0.15, 1.0)


## Lunges the length of the hall with its mouth on the floor, leaving venom behind it.
func devour() -> float:
	var d := side()
	var from := x()
	var to := clampf(px() + d * randf_range(100.0, 200.0), left() + 120.0, right() - 120.0)
	var suffix := "_r" if d > 0.0 else "_l"
	pose("draw_back", 0.7, 2)
	hold(2.6)
	at(quick(1.0), _lunge.bind(from, to, suffix))
	return 3.0


func _lunge(from: float, to: float, suffix: String) -> void:
	b._strike("low" + suffix)
	b.dash(to, 0.45, 1.0)
	var lane := hazard(Vector2(minf(from, to), ground), Rect2(0, -60, absf(to - from), 60), 1.3)
	lane.warn = 0.2
	lane.live = 0.25
	for i in 4:
		at(0.3 + i * 0.08, _splash.bind(Vector2(lerpf(from, to, randf()), ground)))
	slash("serpent_bite", Vector2(to + signf(to - from) * 60.0, ground - 42.0), Vector2(120, 72), 0.4, 1.3)
	at(0.5, b._strike.bind("shut"))
