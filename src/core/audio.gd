extends Node
## Sound and music (all of it made by tools/audio/gen_audio.py).
##
##   Audio.play("hit")          a sound, with a little random pitch so repeats do not grate
##   Audio.music("meadow")      crossfades to a looping piece; the same piece is left playing
##
## It also listens to the game's signals and plays the obvious things by itself: the music of the
## country you walk into, a great beast's fight, quest chimes, the page of a conversation.

const SFX := "res://assets/audio/sfx/%s.wav"
const MUSIC := "res://assets/audio/music/%s.wav"
const VOICES := 10
const FADE := 1.2

## Which piece plays where: by region, unless the place is a town, a lair or a cutscene.
const REGION_MUSIC := {"meadow": "meadow", "wood": "meadow", "moor": "wilds", "autumn": "wilds", "snow": "wilds", "jungle": "wilds",
	"desert": "ash", "ash": "ash", "cave": "deep", "deep": "deep", "abyss": "deep", "sky": "sky", "heaven": "sky"}

var _streams := {}
var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _a: AudioStreamPlayer      ## the piece that is playing
var _b: AudioStreamPlayer      ## the one it is fading from
var _track := ""
var _out: Tween
var _in: Tween
var _place := ""               ## the piece the current place calls for (a fight or a cutscene borrows the player)
var _last := {}                ## when each sound was last played, so a burst of the same one is thinned


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in ["Music", "Sfx"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in VOICES:
		var v := AudioStreamPlayer.new()
		v.bus = &"Sfx"
		add_child(v)
		_voices.append(v)
	_a = _music_player()
	_b = _music_player()
	Settings.changed.connect(_apply)
	_apply()
	Events.area_entered.connect(_on_area)
	Events.boss_started.connect(func(_boss: Node) -> void:
		play("roar", -2.0, 0.0)
		music("boss"))
	Events.boss_ended.connect(func() -> void: music(_place))
	Events.player_died.connect(func() -> void: play("fall", -3.0, 0.0))
	Events.toast.connect(_on_toast)
	Events.cutscene_finished.connect(func(_id: String) -> void: music(_place))
	Events.quit_to_title.connect(func() -> void: music("title"))
	Events.waystone_used.connect(func(_id: String) -> void: play("chime", -6.0))
	Events.rest_requested.connect(func(_id: String) -> void: play("rest", -4.0, 0.0))
	Dialogue.line.connect(func(_w: String, _t: String, _c: Array) -> void: play("talk", -8.0, 0.12))
	music("title")


func _music_player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = &"Music"
	p.volume_db = -60.0
	add_child(p)
	return p


func _apply() -> void:
	_set_bus("Music", float(Settings.value("music")))
	_set_bus("Sfx", float(Settings.value("sound")))


func _set_bus(bus: String, level: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(i, level <= 0.01)
	AudioServer.set_bus_volume_db(i, linear_to_db(clampf(level, 0.01, 1.0)))


func _stream(path: String, loop: bool) -> AudioStream:
	if not _streams.has(path):
		var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
		if s is AudioStreamWAV and loop:
			var w := (s as AudioStreamWAV).duplicate() as AudioStreamWAV
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = int(w.get_length() * w.mix_rate)
			s = w
		_streams[path] = s
	return _streams[path]


## Plays a sound. `vary` is how far its pitch may wander either way.
func play(sound: String, db := 0.0, vary := 0.06) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_last.get(sound, -1000)) < 45:
		return   # the same sound twice in one breath is only louder, not better
	_last[sound] = now
	var s := _stream(SFX % sound, false)
	if s == null:
		return
	var v := _voices[_next]
	_next = (_next + 1) % VOICES
	v.stream = s
	v.volume_db = db - 4.0
	v.pitch_scale = 1.0 + randf_range(-vary, vary)
	v.play()


## Crossfades to a piece of music ("" for silence). Asking for what is playing does nothing.
func music(track: String) -> void:
	if track == _track:
		return
	_track = track
	var old := _a
	_a = _b
	_b = old
	for old_tween: Tween in [_out, _in]:
		if old_tween != null and old_tween.is_valid():
			old_tween.kill()
	_out = create_tween()
	_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_out.tween_property(_b, "volume_db", -60.0, FADE)
	_out.tween_callback(_b.stop)
	if track == "":
		return
	var s := _stream(MUSIC % track, true)
	if s == null:
		return
	_a.stream = s
	_a.volume_db = -60.0
	_a.play()
	_in = create_tween()
	_in.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_in.tween_property(_a, "volume_db", -7.0, FADE)


## The piece a place calls for.
func place_music(area_id: String) -> String:
	if not DB.has_area(area_id):
		return "meadow"
	var def: Dictionary = DB.area(area_id)
	if def.get("arena", false):
		return "deep" if def.region in ["cave", "deep", "abyss"] else "wilds"   # the lair before the fight: the boss piece starts with the beast
	if World.HUBS.has(area_id) or area_id == "village":
		return "town"
	return REGION_MUSIC.get(def.region, "wilds")


func _on_area(area_id: String, _title: String) -> void:
	_place = place_music(area_id)
	if Game.playing:
		music(_place)


func _on_toast(text: String) -> void:
	if text.begins_with("Quest complete"):
		play("quest", -5.0, 0.0)
	elif text.begins_with("New quest"):
		play("quest_new", -7.0, 0.0)


## The music of a cutscene, until it is over.
func story() -> void:
	music("story")
