extends BossMoves
## The Hollow King: a father who has sat in one hour for thirty years. He does not get up. He does
## not mean any of it; he pushes you away the way a sleeper pushes away a hand. Everything he does
## is time: the pendulum, the minute hand, the sand of hourglasses that never emptied, the frost of
## a held breath. Enraged, the hour starts giving you back to yourself: echoes of a knight who has
## died on this road ten thousand times.

const POSES := {
	"flinch": {"head": [0, 0, 5], "arm": [-6, 0, 2], "fore": [-10, 0, 0], "body": [0, 0, 3], "cloak": [0, 0, 2]},
	"lift": {"head": [-6, 0, -12], "arm": [8, 0, -4], "body": [0, 0, -3], "hand_m": [-10, 0, 0]},
	"swing_l": {"pendulum": [58, 0, 0], "head": [5, 0, 2], "body": [0, -3, 0], "cloak": [4, 0, 0]},
	"swing_r": {"pendulum": [-58, 0, 0], "head": [-5, 0, 2], "body": [0, 3, 0], "cloak": [-4, 0, 0]},
	"wind_back": {"hand_m": [-70, 0, 0], "hand_h": [-12, 0, 0], "head": [-4, 0, -6], "arm_r": [-10, 0, -2]},
	"sweep_on": {"hand_m": [200, 0, 0], "hand_h": [20, 0, 0], "head": [4, 0, 4]},
	"tip_glass": {"arm_l": [70, 0, -8], "fore_l": [60, 0, 0], "head": [-5, 0, -8], "body": [0, 0, -2]},
	"pour": {"arm_l": [96, 0, -8], "fore_l": [-30, 0, 0], "head": [5, 0, 2]},
	"hold_breath": {"head": [0, 0, -10], "body": [0, 0, -5], "arm": [10, 0, -4], "frost": [0, 0, -10], "cloak": [0, 0, -3]},
	"breathe_out": {"head": [0, 0, 9], "body": [0, 0, 5], "arm": [-8, 0, 4], "frost": [0, 0, 6], "cloak": [0, 0, 3]},
	"remember": {"head": [-8, 0, -14], "arm": [20, 0, -6], "fore": [30, 0, 0], "hand_m": [-30, 0, 0], "hand_h": [-30, 0, 0], "pendulum": [20, 0, 0]},
	"refuse": {"head": [6, 0, 8], "arm": [-14, 0, 6], "fore": [-24, 0, 0], "hand_m": [10, 0, 0], "pendulum": [-20, 0, 0], "body": [0, 0, 4]},
}


func list() -> Array:
	return ["pendulum", "minute_hand", "falling_sand", "held_breath"]


func rage() -> Array:
	return ["echoes"]


func near() -> Array:
	return ["pendulum", "held_breath"]


func far() -> Array:
	return ["minute_hand", "falling_sand", "echoes"]


## The pendulum, stopped for thirty years, swings once: out to whichever side it leans toward
## first, low across the floor.
func pendulum() -> float:
	murmur(["Hush. Hush, now.", "Who is that? It is very late.", "Mind the clock. Do not touch the clock."])
	var swings := more(1, 2)
	var t := 0.0
	var d := side()
	for i in swings:
		var w := quick(0.9) if i == 0 else 0.6
		at(t, pose.bind("swing_r" if d > 0.0 else "swing_l", w * 0.7, 2))   # it draws back the other way first
		at(t + w - 0.06, b._strike.bind("swing_l" if d > 0.0 else "swing_r"))
		at(t, _blade.bind(d, w))
		t += w + 0.25
		d = either(-1.0, 1.0)
	at(t + 0.2, pose.bind("rest", 0.6))
	hold(t + 0.4)
	return t + 1.0


func _blade(d: float, warn: float) -> void:
	var h := slash("pendulum_swing", Vector2(x() + d * 150.0, ground - 24.0), Vector2(250, 44), 0.0, 1.2, d < 0.0)
	h.warn = warn


## The minute hand moves. It winds back, and then it sweeps the floor from one side of the room to
## the other, as far as it would have gone in the time he has kept.
func minute_hand() -> float:
	murmur(["It is not midnight yet.", "A little longer. Only a little.", "There is time. There is all the time there is."])
	var d: float = either(-1.0, 1.0)
	var a0 := 90.0 + d * 64.0
	var a1 := 90.0 - d * 64.0
	act([[0.0, "wind_back", quick(0.9) * 0.8, 2], [quick(0.9) - 0.06, "sweep_on", 0.09, 1]])
	at(2.4 if not enraged else 3.6, pose.bind("rest", 0.6))
	hold(2.4 if not enraged else 3.6)
	_sweep(a0, a1, 0.9)
	if enraged:
		at(quick(0.9) + 1.4, _sweep.bind(a1, a0, 0.25))
	return 2.9 if not enraged else 4.1


func _sweep(from_angle: float, to_angle: float, warn: float) -> void:
	ray("hand_beam", b.part("hand_m"), from_angle, to_angle, 700.0, warn, 1.3, 1.2)


## He tips an hourglass that never finished. Its sand comes down wherever it comes down, and
## lies in drifts that drag at your feet.
func falling_sand() -> float:
	murmur(["She has not finished her supper.", "One more day. I asked for one.", "It was not meant to run out."])
	var n := more(6, 9)
	act([[0.0, "tip_glass", 0.5, 2], [0.6, "pour", 0.1, 1]])
	at(n * 0.22 + 1.0, pose.bind("rest", 0.6))
	var t := 0.6
	for i in n:
		at(t, _sand)
		t += randf_range(0.12, 0.34)
	return t + 1.1


func _sand() -> void:
	var h := drop("sand_fall", around(250.0), randf_range(320.0, 400.0), 0.8)
	h.on_land = _drift


func _drift(pos: Vector2) -> void:
	pool("sand_drift", pos.x, 2.4, 0.25)


## He holds his breath, and lets it go. The frost that has grown round the chair comes up
## through the floor, wherever the cold has got to.
func held_breath() -> float:
	murmur(["Quietly. You will wake her.", "She is only sleeping.", "Shut the door. There is a draught on the child."])
	var n := more(5, 8)
	var w := quick(0.9)
	act([[0.0, "hold_breath", w * 0.8, 2], [w - 0.06, "breathe_out", 0.09, 1], [w + 1.2, "rest", 0.6, 0]])
	for i in n:
		erupt("frost_grasp", px() if (i == 0 and randf() < 0.6) else around(230.0), randf_range(0.7, 1.4), 0.5, 1.0)
	return 2.6


## The hour gives you back to yourself. Where you have stood, a knight stands up out of the
## floor, in your armour, and cuts at the place you are standing now.
func echoes() -> float:
	murmur(["I know that armour.", "...Maren did those buckles.", "No. No, you are in the bed. I am looking straight at you."])
	var n := more(3, 4)
	var w := quick(0.8)
	act([[0.0, "remember", w * 0.8, 2], [w - 0.06, "refuse", 0.09, 1], [w + 2.0, "rest", 0.6, 0]])
	var t := 0.0
	for i in n:
		at(t, _echo)
		t += randf_range(0.35, 0.7)
	return t + 2.0


func _echo() -> void:
	var at_x := around(150.0)
	var d := 1.0 if px() > at_x else -1.0
	var ghost := erupt("echo_knight", at_x, 0.7, 0.9, 0.0)
	ghost.collision_mask = 0   # the echo itself is only a memory; its sword is not
	if d < 0.0:
		(ghost.art as Sprite2D).flip_h = true
	var cut := slash("echo_slash", Vector2(at_x + d * 44.0, ground - 34.0), Vector2(86, 62), 0.0, 1.1, d < 0.0)
	cut.warn = quick(0.7) + 0.3
