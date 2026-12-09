extends Node
## Day/night clock. One in-game day lasts DAY_SECONDS of real time.

const DAY_SECONDS := 720.0

## hour, ambient light, sky top, sky bottom
const KEYS := [
	[0.0, Color(0.40, 0.48, 0.78), Color("031a39"), Color("13304b")],
	[5.0, Color(0.44, 0.52, 0.80), Color("13304b"), Color("2f4671")],
	[6.5, Color(0.96, 0.80, 0.76), Color("4b6797"), Color("f29279")],
	[8.0, Color(1, 1, 1), Color("418dc1"), Color("bbd2e8")],
	[16.5, Color(1, 1, 1), Color("418dc1"), Color("bbd2e8")],
	[18.5, Color(1.0, 0.78, 0.64), Color("4c589e"), Color("f89646")],
	[20.0, Color(0.60, 0.58, 0.82), Color("3f3d54"), Color("b63a49")],
	[21.5, Color(0.40, 0.48, 0.78), Color("031a39"), Color("13304b")],
	[24.0, Color(0.40, 0.48, 0.78), Color("031a39"), Color("13304b")],
]

var hour: float:
	get:
		return Game.data.get("hour", 12.0)
	set(v):
		var before := int(Game.data.get("hour", 12.0))
		Game.data.hour = fposmod(v, 24.0)
		if int(Game.data.hour) != before:  # however the hour changes, schedules hear about it
			Events.hour_changed.emit(int(Game.data.hour))


func _process(delta: float) -> void:
	if not Game.playing:
		return
	var h := hour + delta * 24.0 / DAY_SECONDS
	if h >= 24.0:
		Game.data.day = int(Game.data.day) + 1
	hour = h


func _sample(i: int) -> Color:
	var h := hour
	for k in range(KEYS.size() - 1):
		if h < KEYS[k + 1][0]:
			var t: float = (h - KEYS[k][0]) / (KEYS[k + 1][0] - KEYS[k][0])
			return (KEYS[k][i] as Color).lerp(KEYS[k + 1][i], t)
	return KEYS[0][i]


func ambient() -> Color:
	return _sample(1)


func sky_top() -> Color:
	return _sample(2)


func sky_bottom() -> Color:
	return _sample(3)


## 0 in full daylight, 1 in the dead of night.
func night() -> float:
	return clampf((1.0 - ambient().r) / 0.6, 0.0, 1.0)


func text() -> String:
	return "%02d:%02d" % [int(hour), int(fmod(hour, 1.0) * 60.0)]
