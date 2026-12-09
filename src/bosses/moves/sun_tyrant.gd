extends BossMoves
## The Sun Tyrant: a king with a spear of noon. He thrusts it, levels a beam across the hall, sets
## a column of sunlight walking after you and hangs flares that wait before they dive. Enraged,
## the spear throws fire in every direction. The spear tells you what is coming and a thread of
## light tells you how high; the light that falls from the sky is marked on the floor.

const POSES := {
	"couch_r": {"arm_r": [-50, 0, 4], "fore_r": [-60, 0, 0], "spear": [60, 0, 0], "head": [3, 0, 2], "body": [0, 0, 3]},
	"thrust_r": {"arm_r": [-76, 6, 6], "fore_r": [-14, 0, 0], "spear": [70, 0, 0], "head": [5, 0, 4], "body": [0, 3, 4], "arm_l": [-10, 0, 0]},
	"couch_l": {"arm_r": [-20, 0, -4], "fore_r": [40, 0, 0], "spear": [-70, 0, 0], "head": [-3, 0, 2], "body": [0, 0, 3]},
	"thrust_l": {"arm_r": [-30, -8, 0], "fore_r": [70, 0, 0], "spear": [-96, 0, 0], "head": [-5, 0, 4], "body": [0, -3, 4]},
	"gather": {"arm": [20, 0, -4], "fore": [34, 0, 0], "spear": [-8, 0, 0], "head": [0, 0, 3], "body": [0, 0, 2]},
	"level": {"arm_r": [-64, 0, -10], "fore_r": [-80, 0, 0], "spear": [44, 0, 0], "arm_l": [30, 0, -6], "fore_l": [40, 0, 0], "head": [0, 0, -6]},
	"plant": {"arm_r": [-14, 0, 8], "fore_r": [-10, 0, 0], "spear": [8, 0, 16], "head": [0, 0, 6], "tabard": [5, 0, 0], "body": [0, 0, 4]},
	"offer": {"arm": [64, 0, -12], "fore": [50, 0, 0], "head": [0, 0, -9], "spear": [-22, 0, 0], "body": [0, 0, -3]},
	"whirl_a": {"arm_r": [-110, 0, -10], "fore_r": [-40, 0, 0], "spear": [-70, 0, 0], "arm_l": [30, 0, -4], "head": [0, 0, -4]},
	"whirl_b": {"arm_r": [-110, 0, -10], "fore_r": [-40, 0, 0], "spear": [110, 0, 0], "arm_l": [30, 0, -4], "head": [0, 0, -4]},
}


func list() -> Array:
	return ["spear_thrust", "sunbeam", "walking_sun", "flares"]


func rage() -> Array:
	return ["corona"]


func near() -> Array:
	return ["spear_thrust", "corona"]


func far() -> Array:
	return ["sunbeam", "flares", "walking_sun"]


## Couches the spear and drives it at you: low, or at the height of your head. Enraged, twice.
func spear_thrust() -> float:
	var d := side()
	var suffix := "_r" if d > 0.0 else "_l"
	var thrusts := more(1, 2)
	var t := 0.0
	hold(0.5 + thrusts * 0.75)
	for i in thrusts:
		var height: float = either(20.0, 84.0)
		var w := quick(0.85) if i == 0 else 0.6
		at(t, pose.bind("couch" + suffix, w * 0.7, 2))
		at(t + w - 0.06, b._strike.bind("thrust" + suffix))
		at(t, _lance.bind(d, height, w))
		t += w + 0.2
	at(t + 0.3, pose.bind("rest", 0.5))
	return t + 1.0


func _lance(d: float, height: float, warn: float) -> void:
	var h := slash("thrust", Vector2(x() + d * 190.0, ground - height), Vector2(230, 22), 0.0, 1.2, d < 0.0, "thread")
	h.warn = warn


## Levels the spear: a beam across the whole hall, at your shins or at your head; a thread of
## light runs ahead of it to say which. Enraged, one of each, in whichever order he pleases.
func sunbeam() -> float:
	var beams := [either(16.0, 88.0)]
	if enraged:
		beams.append(104.0 - float(beams[0]))
	act([[0.0, "gather", 0.4, 2], [0.45, "level", 0.3, 0]])
	var t := 0.0
	for height: float in beams:
		at(t, _beam.bind(height))
		t += randf_range(0.7, 0.95)
	hold(t + 1.0)
	at(t + 0.9, pose.bind("rest", 0.5))
	return t + 1.6


func _beam(height: float) -> void:
	glint(b.part("spear", Vector2(80, -248)), 1.0)
	var h := beam("sunbeam", left(), right(), height, 1.0, 0.3)
	h.tele = "thread"


## Plants the spear. A column of sunlight walks after you until it burns out.
func walking_sun() -> float:
	act([[0.0, "gather", 0.3, 2], [0.35, "plant", 0.1, 1]])
	at(3.0, pose.bind("rest", 0.5))
	hold(1.0)
	_sun(around(200.0))
	if enraged:
		_sun(around(260.0))
	return 3.5


func _sun(from: float) -> void:
	var h := pillar("sun_pillar", from, 0.8, 2.4, 0.9)
	h.continuous = true
	for i in 12:
		at(quick(0.8) + i * 0.2, _steer.bind(h))


func _steer(h: Hazard) -> void:
	if is_instance_valid(h):
		h.vel.x = clampf((px() - h.position.x) * 1.6, -105.0, 105.0)


## Flares rise from the spear, hang over the hall, then fall on wherever you are by then.
func flares() -> float:
	var n := more(3, 5)
	channel(2.6, "offer")
	var t := 0.4
	for i in n:
		at(t, _flare.bind(randf_range(-240.0, 240.0), randf_range(0.9, 1.5)))
		t += randf_range(0.12, 0.3)
	return t + 2.0


func _flare(offset: float, wait: float) -> void:
	var h := shot("flare", b.part("spear", Vector2(80, -248)), Vector2.ZERO, 0.8, 4.5)
	h.floor_y = ground - 6.0
	var hang := Vector2(clampf(px() + offset, left(), right()), ground - randf_range(200.0, 260.0))
	at(0.02, _rise.bind(h, hang))
	at(wait, _dive.bind(h))


func _rise(h: Hazard, to: Vector2) -> void:
	if is_instance_valid(h):
		h.create_tween().tween_property(h, "position", to, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


func _dive(h: Hazard) -> void:
	if is_instance_valid(h):
		h.vel = (Vector2(px(), ground - 20.0) - h.position).normalized() * 340.0


## Whirls the spear overhead; fire spills off it in bursts, in whatever directions it is flung.
func corona() -> float:
	act([[0.0, "gather", 0.3, 2], [0.35, "whirl_a", 0.25, 0], [0.7, "whirl_b", 0.22, 0], [1.1, "whirl_a", 0.22, 0], [1.5, "whirl_b", 0.22, 0], [2.0, "rest", 0.5, 0]])
	hold(2.0)
	var t := 0.7
	for i in 3:
		at(t, _burst)
		t += randf_range(0.3, 0.55)
	return t + 0.9


func _burst() -> void:
	var from := b.part("spear", Vector2(80, -248))
	for i in 6:
		var h := shot("flare", from, Vector2.from_angle(deg_to_rad(randf_range(10.0, 170.0))) * randf_range(140.0, 200.0), 0.7, 4.0)
		h.floor_y = ground - 6.0
