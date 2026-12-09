extends BossMoves
## The Last Titan: a walking keep. It brings its tower down, hurls masonry in high arcs, bowls
## boulders along the floor and stamps the ceiling loose. Enraged, both arms come down at once.
## Its arms tell you where the blows are going; the falling stone is marked where it will land.

const POSES := {
	"club_back": {"arm_l": [20, 0, 0], "fore_l": [30, 0, 0], "club": [-30, 0, 0], "head": [3, 0, 2], "shoulder_l": [-3, 0, 2]},
	"club_up": {"arm_l": [96, 0, -8], "fore_l": [40, 0, 0], "club": [-20, 0, 0], "arm_r": [-8, 0, 0], "head": [-4, 0, -5], "shoulder": [6, 0, -4], "body": [0, 0, -3]},
	"club_down": {"arm_l": [-24, 0, 8], "fore_l": [-34, 0, 0], "club": [64, 0, 0], "head": [4, 0, 6], "shoulder": [0, 0, 3], "body": [0, 0, 4]},
	"wind": {"arm_r": [-70, 0, -6], "fore_r": [-60, 0, 0], "head": [-3, 0, -3], "shoulder_r": [-5, 0, -3], "body": [0, 0, -2]},
	"throw": {"arm_r": [34, 0, 5], "fore_r": [20, 0, 0], "head": [3, 0, 3], "body": [0, 0, 2]},
	"heave": {"arm": [46, 0, -8], "fore": [50, 0, 0], "head": [0, 0, -4], "club": [-40, 0, 0], "body": [0, 0, -3]},
	"shove": {"arm": [-20, 0, 8], "fore": [-30, 0, 0], "head": [0, 0, 6], "shoulder": [0, 0, 4], "body": [0, 0, 4]},
	"foot_up": {"leg_l": [-8, 0, -36], "head": [0, 0, -4], "arm": [14, 0, -2], "fore": [10, 0, 0], "body": [0, 0, -4]},
	"foot_down": {"leg_l": [2, 0, 6], "head": [0, 0, 8], "shoulder": [0, 0, 5], "arm": [-6, 0, 4], "body": [0, 0, 5]},
	"both_up": {"arm": [86, 0, -9], "fore": [50, 0, 0], "club": [-30, 0, 0], "head": [0, 0, -7], "shoulder": [7, 0, -5], "body": [0, 0, -4]},
	"both_down": {"arm": [-26, 0, 10], "fore": [-34, 0, 0], "club": [60, 0, 0], "head": [0, 0, 8], "shoulder": [0, 0, 5], "body": [0, 0, 5]},
}


func list() -> Array:
	return ["tower_slam", "brick_toss", "boulder_roll", "quake"]


func rage() -> Array:
	return ["collapse"]


func near() -> Array:
	return ["tower_slam", "quake", "collapse"]


func far() -> Array:
	return ["brick_toss", "boulder_roll"]


## The tower comes down where you stand; rubble runs out from the blow.
func tower_slam() -> float:
	var to := px()
	var w := quick(0.95)
	act([[0.0, "club_back", w * 0.3, 0], [w * 0.3, "club_up", w * 0.45, 2], [w - 0.06, "club_down", 0.09, 1], [w + 0.5, "rest", 0.5, 0]])
	hold(1.4)
	slash("tower_slam", Vector2(to, ground - 30.0), Vector2(130, 60), 0.95, 1.3)
	at(w + 0.08, _rubble.bind(to, 160.0, 300.0))
	return 2.0


func _rubble(from: float, speed: float, reach: float) -> void:
	jolt(5.0)
	for d: float in [-1.0, 1.0]:
		runner("rubble_wave", from + d * 50.0, d, speed, reach)
		dust(from + d * 30.0)


## Tears bricks from its own shoulder and lobs them high. Watch where the marks fall.
func brick_toss() -> float:
	var n := more(3, 5)
	swing(0.6, "wind", "throw", 0.3 + n * 0.16)
	var t := quick(0.6)
	for i in n:
		at(t, _brick.bind(randf_range(-130.0, 130.0), randf_range(0.9, 1.3)))
		t += randf_range(0.1, 0.24)
	return t + 1.3


func _brick(offset: float, time: float) -> void:
	var h := lob("brick", b.part("fore_r", Vector2(0, -20)), clampf(px() + offset, left(), right()), time)
	h.spin = 7.0
	h.on_land = _brick_lands


func _brick_lands(pos: Vector2) -> void:
	dust(pos.x)


## Sets a boulder rolling along the floor. Enraged, a second one comes bounding after it.
func boulder_roll() -> float:
	var d := side()
	swing(0.8, "heave", "shove")
	hold(1.2)
	at(quick(0.8), _boulder.bind(d, 0.0))
	if enraged:
		at(quick(0.8) + randf_range(0.5, 1.0), _boulder.bind(d, randf_range(200.0, 290.0)))
	return 2.1


func _boulder(d: float, bounce: float) -> void:
	var h := runner("boulder", x() + d * 110.0, d, randf_range(135.0, 170.0), 560.0, 0.9, 17.0, 0.8)
	h.spin = d * 7.0
	if bounce > 0.0:
		h.grav = 620.0
		h.floor_y = ground - 17.0
		h.bounce = bounce
		h.vel.y = -bounce


## Stamps. The ceiling answers, a stone at a time, wherever it was weakest.
func quake() -> float:
	swing(0.7, "foot_up", "foot_down")
	hold(1.0)
	at(quick(0.7), jolt.bind(6.0))
	var n := more(9, 15)
	var t := quick(0.7) + 0.15
	for i in n:
		at(t, _fall.bind(randf_range(260.0, 290.0)))
		t += randf_range(0.06, 0.2)
	return t + 0.9


func _fall(spread: float) -> void:
	var h := drop("brick", around(spread), randf_range(340.0, 420.0))
	h.spin = 5.0
	h.on_land = _brick_lands


## Both arms at once, either side of itself, and the masonry that shakes loose after.
func collapse() -> float:
	var w := quick(1.0)
	act([[0.0, "heave", w * 0.3, 0], [w * 0.3, "both_up", w * 0.45, 2], [w - 0.06, "both_down", 0.09, 1], [w + 0.6, "rest", 0.5, 0]])
	hold(1.5)
	for d: float in [-1.0, 1.0]:
		slash("tower_slam", Vector2(x() + d * 170.0, ground - 30.0), Vector2(130, 60), 1.0, 1.3, d < 0.0)
		at(w + 0.08, _rubble.bind(x() + d * 170.0, 210.0, 420.0))
	var t := w + 0.4
	for i in 6:
		at(t, _fall.bind(150.0))
		t += randf_range(0.1, 0.3)
	return t + 0.8
