extends BossMoves
## The Mountain Maw: a mouth in the rock, too large to move much. Stone jaws close out of the floor,
## the ground erupts, boulders fall and then roll, and it spits stones that come bounding at you.
## Enraged, the fire under the whole hall comes up. It has no limbs to warn you with, only a brow
## and a jaw, so nearly everything it does is marked on the floor before it happens.

const POSES := {
	"gape": {"jaw": [0, 0, 16], "brow": [8, 0, -8], "crown": [0, 0, -3], "rock": [0, 0, -10]},
	"snap": {"jaw": [0, 0, -54], "brow": [-10, 0, 8], "crown": [0, 0, 3], "rock": [0, 0, 6]},
	"rumble": {"jaw": [0, 0, -20], "brow": [-6, 0, 3], "rock": [0, 0, 8]},
	"bellow": {"jaw": [0, 0, 20], "brow": [12, 0, -11], "crown": [0, 0, -5], "rock": [0, 0, -18]},
	"hawk": {"jaw": [0, 0, -36], "brow": [-8, 0, 5]},
	"spit": {"jaw": [0, 0, 18], "brow": [6, 0, -5], "rock": [0, 0, -8]},
	"swallow": {"jaw": [0, 0, -52], "brow": [-12, 0, 9], "crown": [0, 0, 4]},
}


func list() -> Array:
	return ["stone_jaws", "eruption", "rockfall", "spew"]


func rage() -> Array:
	return ["magma_tide"]


func near() -> Array:
	return ["stone_jaws", "eruption"]


func far() -> Array:
	return ["spew", "rockfall", "magma_tide"]


## Its own jaws open and shut, and a second pair of stone closes out of the floor where you stand.
func stone_jaws() -> float:
	var w := quick(1.0)
	act([[0.0, "gape", w * 0.75, 2], [w - 0.06, "snap", 0.09, 1], [w + 0.6, "rest", 0.5, 0]])
	_jaws(px(), 1.0)
	if enraged:
		at(w + randf_range(0.15, 0.4), _jaws_again)
	return 2.1 if not enraged else 2.9


func _jaws(at_x: float, warn: float) -> void:
	slash("maw_bite", Vector2(at_x, ground - 55.0), Vector2(160, 100), warn, 1.4, false, "ground")


func _jaws_again() -> void:
	swing(0.7, "gape", "snap", 0.5)
	_jaws(around(60.0), 0.7)


## The floor splits and fire stands up out of it, here and there, with no order to it.
func eruption() -> float:
	var n := more(4, 6)
	channel(n * 0.35 + 1.2, "rumble")
	var t := 0.2
	for i in n:
		at(t, _geyser)
		t += randf_range(0.2, 0.5)
	return t + 1.4


func _geyser() -> void:
	erupt("lava_geyser", px() if randf() < 0.35 else around(270.0), randf_range(0.65, 0.85), 0.6, 1.1)
	jolt(1.5)


## Bellows the roof down. Each boulder that lands rolls on, away from the mouth.
func rockfall() -> float:
	var n := more(3, 4)
	channel(n * 0.5 + 1.0, "bellow")
	var t := 0.5
	for i in n:
		at(t, _boulder)
		t += randf_range(0.3, 0.7)
	return t + 1.6


func _boulder() -> void:
	var h := drop("big_boulder", around(240.0), randf_range(330.0, 390.0), 1.0)
	h.spin = 3.0
	h.on_land = _roll_on


func _roll_on(pos: Vector2) -> void:
	jolt(4.0)
	dust(pos.x)
	var d := 1.0 if pos.x > x() else -1.0
	var h := runner("rolling_stone", pos.x, d, randf_range(105.0, 145.0), 280.0, 0.9, 23.0, 0.8)
	h.spin = d * 5.0


## Spits stones that bound along the floor: no two the same height, so each has to be read.
func spew() -> float:
	var d := side()
	var n := more(3, 5)
	var w := quick(0.7)
	act([[0.0, "hawk", w * 0.8, 2]])
	var t := w
	for i in n:
		at(t - 0.05, b._strike.bind("spit"))
		at(t + 0.2, pose.bind("hawk", 0.2, 2))
		at(t, _stone.bind(d, randf_range(170.0, 350.0)))
		t += randf_range(0.45, 0.8)
	at(t, pose.bind("rest", 0.5))
	return t + 1.0


func _stone(d: float, bounce: float) -> void:
	var from := b.part("jaw", Vector2(d * 150.0, -30.0))
	var h := hazard(from, _rect("rolling_stone", 0.55, 0.55), 0.9).sprite("rolling_stone")
	h.vel = Vector2(d * randf_range(155.0, 195.0), -40.0)
	h.grav = 620.0
	h.floor_y = ground - 23.0
	h.bounce = bounce
	h.on_land = _stone_lands
	h.spin = d * 6.0
	h.reach = 900.0
	h.live = 6.0


func _stone_lands(pos: Vector2) -> void:
	dust(pos.x)


## Closes its mouth and the fire has to go somewhere: it comes up all over the hall, a geyser
## at a time, wherever the floor is thinnest.
func magma_tide() -> float:
	var w := quick(1.0)
	act([[0.0, "bellow", w * 0.75, 2], [w - 0.06, "swallow", 0.09, 1], [w + 2.2, "rest", 0.5, 0]])
	var t := w
	for i in 16:
		at(t, _tide_geyser)
		t += randf_range(0.08, 0.22)
	return t + 1.2


func _tide_geyser() -> void:
	erupt("lava_geyser", randf_range(left(), right()) if randf() < 0.6 else around(120.0), randf_range(0.6, 0.8), 0.34, 1.1)
