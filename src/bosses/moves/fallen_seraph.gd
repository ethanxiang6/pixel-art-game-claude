extends BossMoves
## The Fallen Seraph: six wings and a sword. It flings feathers, closes the distance and cuts,
## passes sentence with a slab of light, and scythes its lower wings along the ground or over your
## head. Enraged, it rises out of reach and light falls all over the hall. The sword and the wings
## are their own warning; the light is marked where it will fall.

const POSES := {
	"mantle": {"wing_u": [32, 0, -8], "wing_m": [26, 0, -2], "wing_d": [18, 0, 0], "head": [0, 0, -3], "arm": [16, 0, 0], "fore": [20, 0, 0], "halo": [0, 0, -6]},
	"fling": {"wing_u": [-24, 0, 4], "wing_m": [-20, 0, 2], "wing_d": [-10, 0, 0], "head": [0, 0, 3], "arm": [-8, 0, 2], "tabard": [10, 0, 0]},
	"sword_back": {"arm_l": [30, 0, 0], "fore_l": [-40, 0, 0], "sword": [-30, 0, 0], "head": [4, 0, 0], "wing_u": [8, 0, 0]},
	"sword_high": {"arm_l": [120, 0, -4], "fore_l": [40, 0, 0], "sword": [30, 0, 0], "arm_r": [-12, 0, 0], "head": [-3, 0, -3], "wing_u": [16, 0, -3], "body": [0, 0, -3]},
	"sword_cut": {"arm_l": [-30, 0, 6], "fore_l": [-30, 0, 0], "sword": [-50, 0, 0], "wing_u": [-14, 0, 2], "tabard": [12, 0, 0], "head": [4, 0, 3], "body": [0, 0, 3]},
	"sentence": {"halo": [0, 0, -18], "arm": [48, 0, -4], "fore": [70, 0, 0], "head": [0, 0, -5], "wing_u": [22, 0, -5], "wing_m": [10, 0, 0]},
	"condemn": {"halo": [0, 0, 6], "arm": [-10, 0, 4], "fore": [-20, 0, 0], "head": [0, 0, 4], "wing_u": [-10, 0, 2]},
	"wings_back": {"wing_d": [34, 0, -4], "wing_m": [22, 0, 0], "wing_u": [10, 0, 0], "leg": [5, 0, -4], "arm": [10, 0, 0]},
	"scythe": {"wing_d": [-36, 0, 8], "wing_m": [-24, 0, 4], "wing_u": [-6, 0, 0], "head": [0, 0, 4], "tabard": [-10, 0, 0]},
	"ascend": {"wing_u": [36, 0, -10], "wing_m": [30, 0, -4], "wing_d": [24, 0, 0], "arm": [70, 0, 0], "fore": [40, 0, 0], "halo": [0, 0, -12], "leg": [6, 0, 0]},
}


func list() -> Array:
	return ["feather_fan", "sword_arc", "sentence", "wing_scythe"]


func rage() -> Array:
	return ["curtain"]


func near() -> Array:
	return ["sword_arc", "wing_scythe"]


func far() -> Array:
	return ["feather_fan", "sentence", "curtain"]


## Mantles its wings and flings feathers from them, each where the wind takes it.
func feather_fan() -> float:
	var fans := more(1, 2)
	var t := 0.0
	for i in fans:
		at(t, _wind_fan)
		t += randf_range(0.8, 1.1)
	return 1.6 + t


func _wind_fan() -> void:
	swing(0.7, "mantle", "fling", 0.35)
	at(quick(0.7), _fan)


func _fan() -> void:
	for wing: String in ["wing_u_l", "wing_u_r"]:
		var from := b.part(wing, Vector2(-80.0 if wing.ends_with("_l") else 80.0, -40.0))
		var aim := (Vector2(px(), ground - 26.0) - from).angle()
		for k in 5:
			var h := shot("feather_blade", from, Vector2.from_angle(aim + deg_to_rad(randf_range(-34.0, 34.0))) * randf_range(230.0, 290.0), 0.6, 3.0)
			h.face_vel = true


## Closes on you and cuts.
func sword_arc() -> float:
	var d := side()
	var to := px()
	var w := quick(0.9)
	act([[0.0, "sword_back", w * 0.3, 0], [w * 0.3, "sword_high", w * 0.45, 2], [w - 0.06, "sword_cut", 0.09, 1], [w + 0.5, "rest", 0.5, 0]])
	hold(1.4)
	b.dash(to - d * 90.0, quick(0.6), 0.0)
	slash("sword_arc", Vector2(to, ground - 50.0), Vector2(140, 96), 0.9, 1.3, d < 0.0)
	if enraged:
		at(w + randf_range(0.25, 0.5), _back_cut)
	return 1.9 if not enraged else 2.7


func _back_cut() -> void:
	var d := side()
	swing(0.5, "sword_high", "sword_cut")
	slash("sword_arc", Vector2(x() + d * 90.0, ground - 50.0), Vector2(140, 96), 0.5, 1.3, d < 0.0)


## Raises its halo. A slab of light three pillars wide falls on the place you stood.
func sentence() -> float:
	var times := more(1, 2)
	var t := 0.0
	for i in times:
		at(t, _slab)
		t += randf_range(0.9, 1.3)
	return t + 1.4


func _slab() -> void:
	act([[0.0, "sentence", 0.5, 2], [quick(0.8) - 0.06, "condemn", 0.09, 1], [quick(0.8) + 0.4, "rest", 0.5, 0]])
	var mid := around(40.0)
	for k in range(-1, 2):
		pillar("light_pillar", mid + k * 40.0, 0.8, 0.35, 1.2)


## Draws its wings back and scythes them out both sides at once: along the floor, or at the
## height of your head. The line they draw as they come tells you which.
func wing_scythe() -> float:
	var sweeps := more(1, 2)
	var t := 0.8
	for i in sweeps:
		var height: float = either(17.0, 88.0)
		at(quick(t) - 0.5, pose.bind("wings_back", 0.4, 2))
		at(quick(t) - 0.06, b._strike.bind("scythe"))
		for d: float in [-1.0, 1.0]:
			slash("wing_sweep", Vector2(x() + d * 120.0, ground - height), Vector2(225, 28), t, 1.0, d < 0.0, "thread")
		t += randf_range(0.6, 0.85)
	hold(t)
	at(quick(t), pose.bind("rest", 0.5))
	return t + 1.0


## Rises out of reach. Light falls all over the hall, a pillar at a time, in no order.
func curtain() -> float:
	channel(3.4, "ascend")
	hold(3.4)
	b.soar(120.0, 3.2)
	var t := 0.2
	for i in 18:
		at(t, _pillar_anywhere)
		t += randf_range(0.06, 0.2)
	return t + 1.6


func _pillar_anywhere() -> void:
	pillar("light_pillar", randf_range(left(), right()) if randf() < 0.55 else around(110.0), randf_range(0.75, 0.95), 0.22, 1.0)
