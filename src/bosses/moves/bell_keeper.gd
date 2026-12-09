extends BossMoves
## The Bell Keeper: everything it does is sound. Its toll runs along the floor and stuns, small
## bells fall and ring where they land, its chain lashes at whatever height it likes, and the
## knell travels at head height so that jumping is the mistake. Enraged, it plays a carillon with
## no tune to it at all.

const POSES := {
	"swing_a": {"bell": [30, 0, 0], "arm": [14, 0, 0], "fore": [10, 0, 0], "chain": [10, 0, 0], "head": [3, 0, 0]},
	"swing_b": {"bell": [-30, 0, 0], "arm": [-8, 0, 0], "fore": [-6, 0, 0], "chain": [-10, 0, 0], "head": [-3, 0, 0]},
	"bless": {"arm": [46, 0, -10], "fore": [60, 0, 0], "head": [0, 0, -7], "jaw": [0, 0, 8], "bell": [8, 0, 0], "horn": [4, 0, 0]},
	"lash_back_r": {"arm_r": [-60, 0, -6], "fore_r": [-50, 0, 0], "head": [-4, 0, -2], "bell": [-8, 0, 0], "body": [0, -3, 0]},
	"lash_out_r": {"arm_r": [34, 10, 8], "fore_r": [30, 0, 0], "head": [4, 0, 3], "bell": [12, 0, 0], "body": [0, 4, 2]},
	"lash_back_l": {"arm_l": [60, 0, -6], "fore_l": [50, 0, 0], "head": [4, 0, -2], "bell": [8, 0, 0], "body": [0, 3, 0]},
	"lash_out_l": {"arm_l": [-34, -10, 8], "fore_l": [-30, 0, 0], "head": [-4, 0, 3], "bell": [-12, 0, 0], "body": [0, -4, 2]},
	"heft": {"bell": [0, 0, -34], "chain": [0, 0, -14], "arm": [36, 0, -14], "fore": [70, 0, 0], "head": [0, 0, -7], "jaw": [0, 0, 6], "body": [0, 0, -4]},
	"slam": {"bell": [0, 0, 22], "arm": [-16, 0, 10], "fore": [-20, 0, 0], "head": [0, 0, 9], "jaw": [0, 0, -6], "body": [0, 0, 5]},
}


func list() -> Array:
	return ["toll", "bell_fall", "chain_lash", "knell"]


func rage() -> Array:
	return ["carillon"]


func near() -> Array:
	return ["knell", "chain_lash"]


func far() -> Array:
	return ["bell_fall", "toll", "carillon"]


func _note(when: float, lift: float, flip: bool) -> void:
	at(when - 0.3, pose.bind("swing_a" if flip else "swing_b", 0.26, 2))
	at(when - 0.04, b._strike.bind("swing_b" if flip else "swing_a"))
	at(when, _ring.bind(lift, 240.0, 460.0, x()))


func _ring(lift: float, speed: float, reach: float, from: float) -> void:
	for d: float in [-1.0, 1.0]:
		var h := runner("toll_ring", from + d * 30.0, d, speed, reach, 0.7, lift)
		h.stun = 1.0
	spark(Vector2(from, ground - 60.0 - lift))


## Swings the great bell. The toll runs out along the floor both ways and holds whoever it touches.
func toll() -> float:
	var strokes := more(1, 2)
	var t := 0.7
	for i in strokes:
		_note(t, 0.0, i % 2 == 0)
		t += randf_range(0.45, 0.75)
	hold(t + 0.2)
	at(t + 0.1, pose.bind("rest", 0.5))
	return t + 0.8


## Small bells drop around you. Each rings once when it lands.
func bell_fall() -> float:
	var n := more(3, 5)
	channel(n * 0.3 + 1.2, "bless")
	var t := 0.4
	for i in n:
		at(t, _bell)
		t += randf_range(0.18, 0.42)
	return t + 1.4


func _bell() -> void:
	var h := drop("small_bell", around(220.0), randf_range(300.0, 360.0), 0.8)
	h.on_land = _bell_lands


func _bell_lands(pos: Vector2) -> void:
	dust(pos.x)
	_ring(0.0, 190.0, 96.0, pos.x)


## The chain cracks out at your shins or at your head, and you find out which from the line it
## draws in the air as it comes.
func chain_lash() -> float:
	var d := side()
	var suffix := "_r" if d > 0.0 else "_l"
	var n := more(2, 3)
	var t := 0.8
	for i in n:
		var height: float = either(16.0, 86.0)
		at(quick(t) - 0.42, pose.bind("lash_back" + suffix, 0.34, 2))
		at(quick(t) - 0.05, b._strike.bind("lash_out" + suffix))
		slash("chain_lash", Vector2(x() + d * 180.0, ground - height), Vector2(190, 18), t, 1.0, d < 0.0, "thread")
		t += randf_range(0.5, 0.8)
	hold(t)
	at(quick(t), pose.bind("rest", 0.5))
	return t + 0.9


## Lifts the bell and drives it into the floor. The ground near it is deadly, and the note it
## strikes travels at head height: do not be in the air when it passes.
func knell() -> float:
	var w := quick(1.0)
	act([[0.0, "heft", w * 0.75, 2], [w - 0.06, "slam", 0.09, 1], [w + 0.7, "rest", 0.5, 0]])
	hold(1.5)
	var zone := hazard(Vector2(x(), ground), Rect2(-140, -44, 280, 44), 1.3)
	zone.warn = w
	zone.live = 0.2
	at(w, _knell_rings)
	return 2.2


func _knell_rings() -> void:
	jolt(6.0)
	dust(x() - 90.0)
	dust(x() + 90.0)
	_ring(64.0, 250.0, 480.0, x())
	if enraged:
		at(randf_range(0.25, 0.5), _ring.bind(either(0.0, 64.0), 250.0, 480.0, x()))


## Four notes, each low or high as the fancy takes it, and not evenly spaced either.
func carillon() -> float:
	var t := 0.8
	for i in 4:
		_note(t, either(0.0, 64.0), i % 2 == 0)
		t += randf_range(0.38, 0.7)
	hold(t)
	at(t, pose.bind("rest", 0.5))
	return t + 0.8
