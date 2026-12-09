extends BossMoves
## The Storm Herald: a bird the size of the weather. Lightning strikes where it will; feathers
## come in a loose stream; its wingbeats send gusts that throw you down the hall; and it stoops,
## talons first, the length of the floor. Enraged, it does two of those at once. The wings and
## the stoop are their own warning; the lightning is marked a breath before it lands.

const POSES := {
	"call": {"wing": [38, 0, -12], "wingtip": [30, 0, 0], "head": [-4, 0, -12], "beak": [0, 0, 8], "tail": [0, 0, 6], "crest": [0, 0, -5]},
	"fold": {"wing": [-24, 0, 4], "wingtip": [-50, 0, 0], "head": [0, 0, 7], "leg": [8, 0, 2], "body": [0, 0, 4]},
	"loose": {"wing": [18, 0, -5], "wingtip": [34, 0, 0], "head": [0, 0, 2], "beak": [0, 0, 5]},
	"wings_back": {"wing": [34, 0, -10], "wingtip": [40, 0, 0], "head": [0, 0, -5], "leg": [-10, 0, 0], "body": [0, 0, -4]},
	"beat": {"wing": [-36, 0, 8], "wingtip": [-30, 0, 0], "head": [0, 0, 7], "tail": [0, 0, -4], "body": [0, 0, 5]},
	"hover": {"wing": [20, 0, -4], "wingtip": [10, 0, 0], "leg": [-16, 0, -4], "head": [0, 0, 8], "tail": [0, 0, -6]},
	"stoop": {"wing": [-34, 0, 8], "wingtip": [-60, 0, 0], "head": [0, 0, 16], "beak": [0, 0, 8], "leg": [22, 0, 14], "tail": [0, 0, -10]},
	"tempest": {"wing": [44, 0, -14], "wingtip": [36, 0, 0], "head": [-6, 0, -14], "beak": [0, 0, 10], "leg": [-14, 0, -4], "tail": [0, 0, 8], "crest": [0, 0, -8]},
}


func list() -> Array:
	return ["lightning", "feather_stream", "gale", "stoop"]


func rage() -> Array:
	return ["tempest"]


func near() -> Array:
	return ["gale", "lightning"]


func far() -> Array:
	return ["feather_stream", "stoop", "tempest"]


## Calls the storm. Bolts strike on you and near you, with no beat to count.
func lightning() -> float:
	var n := more(4, 6)
	channel(n * 0.42 + 1.0, "call")
	var t := 0.3
	for i in n:
		at(t, _bolt_somewhere)
		t += randf_range(0.25, 0.6)
	return t + 1.0


func _bolt_somewhere() -> void:
	_bolt(px() if randf() < 0.6 else around(130.0))


func _bolt(at_x: float) -> void:
	var h := pillar("lightning", at_x, 0.5, 0.16, 1.0)
	h.scroll = Vector2(0.0, 900.0)
	h.on_live = jolt.bind(2.5)


## Folds its wings and looses feathers in a ragged stream, some ahead of you and some behind.
func feather_stream() -> float:
	var n := more(7, 11)
	swing(0.6, "fold", "loose", 0.3 + n * 0.11)
	var t := quick(0.6)
	for i in n:
		at(t, _dart.bind(randf_range(-130.0, 130.0)))
		t += randf_range(0.06, 0.17)
	return t + 0.9


func _dart(lead: float) -> void:
	var wing: String = either("wingtip_l", "wingtip_r")
	var from := b.part(wing, Vector2(-40.0 if wing == "wingtip_l" else 40.0, 30.0))
	var h := shot("feather_dart", from, (Vector2(px() + lead, ground - 14.0) - from).normalized() * randf_range(310.0, 370.0), 0.5, 3.0)
	h.face_vel = true
	h.floor_y = ground


## Wingbeats, and a gust along the floor from each. They hurt little and throw you a long way.
func gale() -> float:
	var d := side()
	var n := more(3, 4)
	pose("wings_back", 0.45, 2)
	var t := 0.6
	for i in n:
		at(t - 0.04, b._strike.bind("beat"))
		at(t + 0.16, pose.bind("wings_back", 0.22, 2))
		at(t, _gust.bind(d))
		t += randf_range(0.4, 0.75)
	at(t, pose.bind("rest", 0.5))
	hold(t)
	return t + 0.7


func _gust(d: float) -> void:
	var h := runner("gust_wave", x() + d * 90.0, d, randf_range(240.0, 300.0), 560.0, 0.4)
	h.knockback = 380.0


## Hangs a moment with its talons down, then rakes them the length of the floor. Be through it,
## or behind it.
func stoop() -> float:
	var d := side()
	var from := x()
	var to := clampf(px() + d * randf_range(180.0, 300.0), left() + 140.0, right() - 140.0)
	act([[0.0, "wings_back", 0.4, 2], [0.45, "hover", 0.3, 0]])
	hold(2.4)
	at(quick(0.9), _rake.bind(from, to, d))
	return 2.7


func _rake(from: float, to: float, d: float) -> void:
	b._strike("stoop")
	at(0.7, pose.bind("rest", 0.5))
	b.dash(to, 0.5, 0.0)
	b.soar(-20.0, 0.6)
	var n := maxi(1, int(absf(to - from) / 200.0) + 1)
	for i in n:
		var mid := lerpf(from, to, (i + 0.5) / n)
		slash("talon_rake", Vector2(mid, ground - 34.0), Vector2(absf(to - from) / n, 62), 0.12 + i * 0.5 / n, 1.2, d < 0.0)
	if enraged:
		at(0.6, _bolt.bind(to))


## Lightning anywhere it likes, and the wind at your back while you dodge it.
func tempest() -> float:
	var d := side()
	channel(3.2, "tempest")
	var t := 0.4
	for i in 10:
		at(t, _bolt_near)
		t += randf_range(0.12, 0.4)
	var g := 0.9
	for i in 2:
		at(g, _gust.bind(d))
		g += randf_range(0.7, 1.4)
	return maxf(t, g) + 0.9


func _bolt_near() -> void:
	_bolt(around(180.0))
