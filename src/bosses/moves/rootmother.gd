extends BossMoves
## The Rootmother: the patience of the forest, run out. Roots spear up out of the floor, seed
## pods burst into choking spores, a vine snares you and drags you in to where a root is about
## to rise, and spore drifts across at whatever height the air carries it. Enraged, the roots
## come up all round you. Her arms warn of the vine; the floor warns of the roots.

const POSES := {
	"arms_up": {"arm": [56, 0, -12], "fore": [50, 0, 0], "crown": [0, 0, -6], "head": [0, 0, -4], "body": [0, 0, -3]},
	"drive": {"arm": [-26, 0, 12], "fore": [-40, 0, 0], "crown": [0, 0, 6], "head": [0, 0, 6], "root": [-6, 0, 0], "body": [0, 0, 4]},
	"cradle": {"arm": [-16, 8, 6], "fore": [70, 0, 0], "head": [0, 0, 6], "crown": [0, 0, 3]},
	"scatter": {"arm": [70, 0, -14], "fore": [20, 0, 0], "crown": [0, 0, -8], "head": [0, 0, -5], "body": [0, 0, -3]},
	"whip_back_r": {"arm_r": [-64, 0, -10], "fore_r": [-50, 0, 0], "crown": [-4, 0, 0], "head": [-3, 0, 0], "body": [0, -3, 0]},
	"whip_out_r": {"arm_r": [40, 8, 10], "fore_r": [34, 0, 0], "crown": [4, 0, 0], "head": [3, 0, 3], "body": [0, 4, 2]},
	"whip_back_l": {"arm_l": [64, 0, -10], "fore_l": [50, 0, 0], "crown": [4, 0, 0], "head": [3, 0, 0], "body": [0, 3, 0]},
	"whip_out_l": {"arm_l": [-40, -8, 10], "fore_l": [-34, 0, 0], "crown": [-4, 0, 0], "head": [-3, 0, 3], "body": [0, -4, 2]},
	"sigh": {"head": [0, 0, 8], "crown": [0, 0, 6], "arm": [-10, 0, 4], "fore": [-14, 0, 0], "body": [0, 0, 3]},
	"gather": {"arm": [40, 10, -6], "fore": [80, 0, 0], "root": [10, 0, 0], "crown": [0, 0, -10], "head": [0, 0, -4]},
	"clench": {"arm": [-8, 16, 4], "fore": [110, 0, 0], "root": [-8, 0, 0], "crown": [0, 0, 6], "head": [0, 0, 6]},
}


func list() -> Array:
	return ["roots", "seed_pods", "snare", "spore_drift"]


func rage() -> Array:
	return ["thicket"]


func near() -> Array:
	return ["snare", "thicket"]


func far() -> Array:
	return ["roots", "seed_pods", "spore_drift"]


## Drives her arms into the earth. Roots spear up between her and you, and beyond you, wherever
## they find a way through.
func roots() -> float:
	var n := more(6, 9)
	swing(0.7, "arms_up", "drive", 0.4 + n * 0.12)
	hold(1.0)
	for i in n:
		var at_x := lerpf(x() + side() * 120.0, px() + side() * 140.0, randf())
		erupt("root_spike", clampf(at_x, left(), right()), 0.7 + randf_range(0.0, n * 0.12), 0.5)
	return 1.7 + n * 0.12


## Scatters seed pods. Where one lands, a cloud of spores hangs; enraged, one of them hatches.
func seed_pods() -> float:
	var n := more(3, 4)
	swing(0.8, "cradle", "scatter", 0.5)
	var hatcher := randi() % n if enraged else -1
	var t := quick(0.8)
	for i in n:
		at(t, _pod.bind(i == hatcher))
		t += randf_range(0.08, 0.24)
	return t + 1.8


func _pod(hatches: bool) -> void:
	var h := lob("seed_pod", b.part("fore_l" if randf() < 0.5 else "fore_r", Vector2(0, 40)), around(190.0), randf_range(1.0, 1.35))
	h.spin = 4.0
	h.on_land = _hatch if hatches and adds_alive() < 3 else _spores


func _spores(pos: Vector2) -> void:
	pool("spore_cloud", pos.x, 2.6, 0.3, 24.0)


func _hatch(pos: Vector2) -> void:
	spark(pos + Vector2(0, -20))
	summon(b.def.adds, pos.x)


## A vine cracks along the floor from whichever arm she draws back. If it catches you it drags
## you toward her, where a root is about to rise.
func snare() -> float:
	var d := side()
	var suffix := "_r" if d > 0.0 else "_l"
	swing(0.8, "whip_back" + suffix, "whip_out" + suffix)
	hold(1.3)
	# The vine's anchor is its far end, so being struck throws you back toward her.
	var size := Vector2(250, 22)
	var far_end := Vector2(x() + d * 350.0, ground - 16.0)
	var rect := Rect2(Vector2(-size.x if d > 0.0 else 0.0, -size.y * 0.5), size)
	var h := hazard(far_end, rect, 0.8).sprite("vine_whip", Vector2(-d * size.x * 0.5, 0.0), d < 0.0)
	h.warn = quick(0.8)
	h.live = 0.2
	h.knockback = 330.0
	for i in more(1, 2):
		erupt("root_spike", x() + d * randf_range(100.0, 190.0), randf_range(1.4, 1.6), 0.6, 1.1)
	return 2.3


## Breathes out. Spore drifts across the hall, each cloud at its own height and its own pace.
func spore_drift() -> float:
	var d := side()
	var n := more(3, 5)
	channel(n * 0.9 + 0.6, "sigh")
	var t := 0.5
	for i in n:
		at(t, _cloud.bind(d, either(26.0, 88.0)))
		t += randf_range(0.6, 1.1)
	return t + 0.6


func _cloud(d: float, lift: float) -> void:
	var h := runner("spore_cloud", x() + d * 130.0, d, randf_range(62.0, 96.0), 520.0, 0.5, lift, 0.6)
	h.continuous = true
	h.knockback = 50.0


## Roots come up all round you, near and far, in no order. Read the floor and keep moving.
func thicket() -> float:
	var w := quick(1.0)
	act([[0.0, "gather", w * 0.75, 2], [w - 0.06, "clench", 0.09, 1], [w + 2.0, "rest", 0.5, 0]])
	var t := 0.0
	for i in 14:
		at(t, _thorn)
		t += randf_range(0.1, 0.26)
	return t + 1.6


func _thorn() -> void:
	erupt("root_spike", px() if randf() < 0.25 else around(260.0), randf_range(0.65, 0.9), 0.4, 1.0)
