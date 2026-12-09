extends BossMoves
## The Many-Handed: it never strikes you itself. Eyes leave its palms and follow you, great
## hands come up out of the floor and sweep it, its fingers point and light comes down, and it
## beckons things out of the dark. Enraged, palms open around you and close. Nothing it does is
## where its body is, so everything is marked on the floor a moment before it happens.

const POSES := {
	"open_palms": {"arm_a": [34, 0, 0], "arm_b": [6, 0, 0], "arm_c": [-28, 0, 0], "fore_a": [50, 0, 0], "fore_b": [40, 0, 0], "fore_c": [30, 0, 0], "head": [0, 0, -4]},
	"reach_wide": {"arm_a": [14, -6, 0], "arm_b": [-14, -8, 0], "arm_c": [-40, -8, 4], "fore_a": [-30, 0, 0], "fore_b": [-40, 0, 0], "fore_c": [-50, 0, 0], "head": [0, 0, 3]},
	"clap": {"arm_a": [-16, 8, 0], "arm_b": [-34, 12, 4], "arm_c": [-56, 14, 8], "fore_a": [60, 0, 0], "fore_b": [70, 0, 0], "fore_c": [80, 0, 0], "head": [0, 0, 5]},
	"point_up": {"arm_a": [44, 0, -2], "arm_b": [30, 0, -2], "arm_c": [10, 0, 0], "fore_a": [70, 0, 0], "fore_b": [80, 0, 0], "fore_c": [90, 0, 0], "head": [0, 0, -5]},
	"point_down": {"arm_a": [-24, 0, 2], "arm_b": [-38, 0, 4], "arm_c": [-48, 0, 6], "fore_a": [-40, 0, 0], "fore_b": [-30, 0, 0], "fore_c": [-20, 0, 0], "head": [0, 0, 5]},
	"beckon": {"arm_a": [48, 0, -4], "arm_b": [34, 0, -2], "arm_c": [-10, 0, 0], "fore_a": [100, 0, 0], "fore_b": [110, 0, 0], "fore_c": [60, 0, 0], "head": [0, 0, -6]},
	"enfold": {"arm_a": [26, 6, 0], "arm_b": [10, 8, 0], "arm_c": [-6, 10, 0], "fore_a": [110, 0, 0], "fore_b": [120, 0, 0], "fore_c": [130, 0, 0], "robe0": [0, 3, 0], "robe2": [0, -3, 0]},
	"crush": {"arm_a": [-20, 10, 4], "arm_b": [-30, 12, 6], "arm_c": [-40, 12, 8], "fore_a": [20, 0, 0], "fore_b": [10, 0, 0], "fore_c": [0, 0, 0], "head": [0, 0, 6]},
}


func list() -> Array:
	return ["palm_eyes", "sweeping_hands", "finger_light", "beckon"]


func rage() -> Array:
	return ["closing_palms"]


func near() -> Array:
	return ["finger_light", "closing_palms"]


func far() -> Array:
	return ["palm_eyes", "sweeping_hands", "beckon"]


func _hand() -> Vector2:
	var layer: String = ["fore_a_l", "fore_a_r", "fore_b_l", "fore_b_r", "fore_c_l", "fore_c_r"].pick_random()
	return b.part(layer, Vector2(-60.0 if layer.ends_with("_l") else 60.0, -10.0))


## Eyes drift out of its palms and follow you. They are slow, and they do not give up quickly.
func palm_eyes() -> float:
	var n := more(3, 5)
	channel(n * 0.4 + 1.0, "open_palms")
	var t := 0.5
	for i in n:
		at(t, _eye)
		t += randf_range(0.25, 0.55)
	return t + 1.1


func _eye() -> void:
	var from := _hand()
	var h := shot("palm_orb", from, (Vector2(px(), ground - 30.0) - from).normalized() * randf_range(90.0, 120.0), 0.6, 4.5)
	h.turn = 1.6


## Great hands come up out of the floor somewhere along it and sweep toward you.
func sweeping_hands() -> float:
	var n := more(2, 3)
	var w := quick(0.9)
	act([[0.0, "reach_wide", w * 0.75, 2], [w - 0.06, "clap", 0.09, 1], [w + 1.2, "rest", 0.5, 0]])
	var t := 0.7
	for i in n:
		var d: float = either(-1.0, 1.0)
		_sweep(px() - d * randf_range(200.0, 280.0), d, t)
		t += randf_range(0.4, 0.7)
	return t + 1.9


func _sweep(from: float, d: float, warn: float) -> void:
	var h := runner("hand_slap", clampf(from, left(), right()), d, 205.0, 340.0, 1.0, 0.0, 0.6)
	h.warn = quick(warn)
	h.rise = true
	h.tele = "ground"


## Every finger points. Light falls wherever one of them happened to be pointing.
func finger_light() -> float:
	var rounds := more(2, 3)
	act([[0.0, "point_up", 0.5, 2], [0.7, "point_down", 0.1, 1]])
	at(rounds * 0.75 + 1.0, pose.bind("rest", 0.5))
	for r in rounds:
		for i in 6:
			pillar("finger_light", around(270.0), 0.9 + r * 0.75 + randf_range(-0.12, 0.12), 0.3, 0.9)
		at(0.7 + r * 0.75, b._strike.bind("point_down" if r % 2 == 0 else "point_up"))
	return rounds * 0.75 + 1.6


## Beckons, and things answer. If enough have come already, it sends eyes instead.
func beckon() -> float:
	if adds_alive() >= 3:
		return palm_eyes()
	channel(1.6, "beckon")
	for i in 2:
		var at_x := around(200.0)
		omen(Vector2(at_x, ground), Rect2(-20, -40, 40, 40), 0.9, "ground")
		at(0.9, _arrive.bind(at_x))
	at(1.0, _eye)
	return 1.9


func _arrive(at_x: float) -> void:
	spark(Vector2(at_x, ground - 50.0))
	summon(b.def.adds, at_x)


## Palms open in the air around you, wherever they like, and close on the place you stood.
func closing_palms() -> float:
	var mid := Vector2(px(), ground - 24.0)
	act([[0.0, "enfold", 0.8, 2], [0.9, "crush", 0.09, 1], [1.8, "rest", 0.5, 0]])
	for i in 7:
		var angle := PI + randf_range(0.08, 0.92) * PI
		var h := shot("palm_orb", mid + Vector2.from_angle(angle) * randf_range(140.0, 185.0), Vector2.ZERO, 0.7, 2.6)
		at(0.95 + randf_range(0.0, 0.25), _close.bind(h, mid))
	return 2.5


func _close(h: Hazard, mid: Vector2) -> void:
	if is_instance_valid(h):
		h.vel = (mid - h.position).normalized() * 250.0
		h.floor_y = ground - 8.0
