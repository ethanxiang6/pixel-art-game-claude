extends BossMoves
## The Abyssal Eye: it watches, and what it looks at burns. Its gaze sweeps the floor like a
## searchlight, tentacles come up through the floor and stay, void spreads out from the pupil, and
## spears fall out of the dark. Enraged, it stops being alone. The eye narrows before it looks;
## everything else arrives from below or above, and is marked where it will arrive.

const POSES := {
	"narrow": {"lid_u": [0, 0, 22], "lid_d": [0, 0, -18], "tent": [10, 0, 0], "tusk": [-6, 0, 0], "tendril*": [0, 0, -4]},
	"stare": {"lid_u": [0, 0, -16], "lid_d": [0, 0, 12], "tent": [36, 0, -8], "tusk": [16, 0, 0], "tendril*": [0, 0, 8], "eye": [0, 0, 2]},
	"burrow": {"tent": [-28, 0, 12], "tendril*": [0, 0, 18], "tusk": [-8, 0, 0], "lid_u": [0, 0, 10], "body": [0, 0, 6]},
	"heave": {"tent": [24, 0, -10], "tendril*": [0, 0, -10], "tusk": [10, 0, 0], "lid_u": [0, 0, -8], "body": [0, 0, -6]},
	"dilate": {"lid_u": [0, 0, -20], "lid_d": [0, 0, 16], "tusk": [22, 0, 0], "tent": [14, 0, -2], "tendril*": [0, 0, -6]},
	"call_spears": {"tendril*": [0, 0, -14], "tent": [30, 0, -6], "tusk": [8, 0, 0], "lid_u": [0, 0, -6], "chain": [6, 0, 0]},
	"weep": {"tent": [-14, 0, 8], "tusk": [-12, 0, 0], "tendril*": [0, 0, 12], "lid_u": [0, 0, 26], "lid_d": [0, 0, -10], "eye": [0, 0, 4]},
}


func list() -> Array:
	return ["gaze", "grasp", "void_rings", "spear_fall"]


func rage() -> Array:
	return ["nightmare"]


func near() -> Array:
	return ["grasp", "void_rings"]


func far() -> Array:
	return ["gaze", "spear_fall", "nightmare"]


## Narrows, looks away, then drags its gaze across the floor: from the left or from the right.
func gaze() -> float:
	var d: float = either(-1.0, 1.0)
	var a0 := 90.0 + d * 62.0
	var a1 := 90.0 - d * 62.0
	act([[0.0, "narrow", 0.5, 2], [quick(0.9) - 0.06, "stare", 0.09, 1]])
	at(2.3 if not enraged else 3.6, pose.bind("rest", 0.5))
	hold(2.4 if not enraged else 3.7)
	_look(a0, a1, 0.9)
	if enraged:
		at(quick(0.9) + 1.5, _look.bind(a1, a0, 0.2))
	return 2.9 if not enraged else 4.2


func _look(from_angle: float, to_angle: float, warn: float) -> void:
	ray("gaze_beam", b.part("pupil"), from_angle, to_angle, 720.0, warn, 1.4, 1.2)


## Tentacles come up through the floor around you and stand there; the gaps between them are
## wherever they happen to be.
func grasp() -> float:
	var n := more(3, 5)
	act([[0.0, "burrow", 0.5, 2], [quick(0.7) - 0.06, "heave", 0.09, 1], [2.4, "rest", 0.5, 0]])
	for i in n:
		erupt("tentacle", around(170.0), randf_range(0.6, 1.0), randf_range(1.2, 1.9), 0.9)
	at(quick(0.7) + randf_range(0.3, 0.6), _under_you)
	return 3.0


func _under_you() -> void:
	erupt("tentacle", px(), 0.6, 0.8, 1.1)


## The pupil widens. Void drifts outward in bursts with no shape to them.
func void_rings() -> float:
	var bursts := more(2, 3)
	act([[0.0, "narrow", 0.4, 2], [0.5, "dilate", 0.1, 1]])
	at(bursts * 0.7 + 0.9, pose.bind("rest", 0.5))
	var t := 0.6
	for r in bursts:
		at(t, _burst)
		t += randf_range(0.5, 0.9)
	return t + 1.0


func _burst() -> void:
	var from := b.part("pupil")
	for i in 9:
		shot("void_orb", from, Vector2.from_angle(randf() * TAU) * randf_range(95.0, 150.0), 0.6, 4.5)


## Spears come down out of the dark, around you and elsewhere, as fast as it can find them.
func spear_fall() -> float:
	var n := more(14, 22)
	channel(n * 0.09 + 1.3, "call_spears")
	var t := 0.6
	for i in n:
		at(t, _spear)
		t += randf_range(0.03, 0.16)
	return t + 1.3


func _spear() -> void:
	drop("void_spear", around(280.0), randf_range(480.0, 560.0), 0.8)


## It calls what lives behind it. They are hard to see, and it does not stop looking while they hunt.
func nightmare() -> float:
	if adds_alive() >= 3:
		return void_rings()
	channel(1.8, "weep")
	for i in 2:
		var at_x := around(190.0)
		omen(Vector2(at_x, ground), Rect2(-20, -40, 40, 40), 0.8, "ground")
		at(0.8, summon.bind(b.def.adds, at_x))
	at(1.2, _burst)
	return 2.4
