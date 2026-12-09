extends Node
## Root scene: owns the world (one GameArea at a time plus the persistent Player), travel between
## areas, rest and death, and the sky / ambient light that follow the clock and the region.

const PLAYER_SCENE := preload("res://src/player/player.tscn")
const VIEW := Vector2(960, 540)
const SKY_SHADER := preload("res://src/world/sky.gdshader")

var area: GameArea
var player: Player
var busy := false

var _sky := ShaderMaterial.new()
var _stars: TextureRect
var _clouds: Array[Sprite2D] = []
var _title_cam: Camera2D

@onready var world: Node2D = $World
@onready var ambient: CanvasModulate = $Ambient
@onready var weather: Weather = $WeatherLayer/Weather
@onready var ui: GameUI = $UI


func _ready() -> void:
	Events.story_choice.connect(_on_story_choice)
	Events.cutscene_finished.connect(_on_cutscene_finished)
	Events.area_entered.connect(_on_area_for_story)
	_make_sky()
	ui.start_requested.connect(start_game)
	Events.area_exit_requested.connect(func(to: String, tag: String) -> void: _travel(to, tag))
	Events.player_died.connect(_on_died)
	Events.rest_requested.connect(_on_rest)
	Events.quit_to_title.connect(show_title)
	show_title()


# ------------------------------------------------------------------ title / start

func show_title() -> void:
	if Game.playing:
		Game.stop()
	get_tree().paused = false
	_clear_world()
	Game.data = Game.new_data()
	Game.runtime = {}
	Game.data.hour = 18.3  # the title screen always sits at sunset
	_load_area("lakeside")
	_title_cam = Camera2D.new()
	_title_cam.position = Vector2(VIEW.x * 0.5, area.bottom() - VIEW.y * 0.5)
	world.add_child(_title_cam)
	_title_cam.make_current()
	ui.show_title()


func start_game(slot: int) -> void:
	if busy:
		return
	busy = true
	ui.locked = true
	await ui.fade(1.0, 0.3)
	_clear_world()
	Game.begin(slot)
	player = PLAYER_SCENE.instantiate()
	world.add_child(player)
	_load_area(Game.data.area)
	area.bind_player(player, Game.data.spawn)
	player.cam.make_current()
	ui.show_game()
	Events.area_entered.emit(area.id, area.def.title)
	await ui.fade(0.0, 0.5)
	ui.locked = false
	busy = false
	ui.play_cutscene("dead_fire")   # the first thing a new game shows; a loaded one has seen it


# ------------------------------------------------------------------ the end of the Long Year

## Once the Hollow King has seen who is standing there, the key is offered, as often as it takes.
func _offer_key() -> void:
	if not Game.flag("boss_hollow_king") or Game.flag("year_turned") or area == null or area.id != "hollow_throne":
		return
	var pages := ["The key is warm from his hand. It has not been turned in thirty years.",
		"If it turns, the year turns: for him, for the kingdom, for everyone who was held. And for you."]
	if Game.flag("held_once"):
		pages.insert(0, "You have stood here before, and stayed. It was not a failure. It was only not an ending. He has been holding the key out to you ever since.")
	if Game.flag("daybook_read"):
		pages.insert(1, "You have read his daybook. You know how he came to this: out of a held morning, and a child's question about a bell, and the counting of days. Out of every kind thing anybody did for you that year.")
	Dialogue.ask(pages,
		[{"text": "Turn the key.", "do": ["story:turn"]}, {"text": "Leave it. Stay in the hour with him.", "do": ["story:hold"]}])


func _on_story_choice(what: String) -> void:
	if what == "turn":
		Game.set_flag("year_turned")
		Game.save()
		Events.cutscene_requested.emit("year_turns", 0.4)
	else:
		Game.set_flag("held_once")
		Game.save()
		Events.cutscene_requested.emit("thirteenth_hour", 0.4)
		if not Game.cutscenes:
			Events.quit_to_title.emit.call_deferred()


func _on_cutscene_finished(id: String) -> void:
	match id:
		"the_key":
			_offer_key.call_deferred()
		"year_turns":
			# up the stair, into the first January in thirty years
			Events.area_exit_requested.emit("aurelle", "door:under_in")
		"thirteenth_hour":
			Game.data.flags.erase("cut_thirteenth_hour")   # the hour can always be chosen again
			Events.quit_to_title.emit()


func _on_area_for_story(area_id: String, _title: String) -> void:
	if area_id == "hollow_throne" and Game.flag("cut_the_key"):
		get_tree().create_timer(1.2).timeout.connect(_offer_key)


func _clear_world() -> void:
	for c in world.get_children():
		c.free()
	area = null
	player = null
	_title_cam = null


func _load_area(id: String) -> void:
	area = GameArea.new()
	world.add_child(area)
	area.build(id)
	Companion.ensure(area, player)
	weather.region = area.region
	weather.set_kind(Story.weather(area.region, DB.REGIONS[area.region].weather))


# ------------------------------------------------------------------ travel, rest, death

func _travel(to: String, tag: String, respawn := false) -> void:
	if busy:
		return
	busy = true
	ui.locked = true
	get_tree().paused = true
	await ui.fade(1.0, 0.25)
	area.leave()
	area.free()
	if respawn:
		Game.respawn_all()
	_load_area(to)
	area.bind_player(player, tag)
	Game.data.area = to
	Game.data.spawn = tag
	Game.save()
	Events.area_entered.emit(to, area.def.title)
	get_tree().paused = false
	await ui.fade(0.0, 0.3)
	ui.locked = false
	busy = false


func _on_rest(camp_id: String) -> void:
	Game.data.camp = {"area": area.id, "id": camp_id}
	player.revive()
	Events.toast.emit("Rested. Progress saved.")
	_travel(area.id, "camp:" + camp_id, true)


func _on_died() -> void:
	await get_tree().create_timer(1.6).timeout
	if player == null:
		return
	var camp: Dictionary = Game.data.camp
	player.revive()
	Game.data["deaths"] = int(Game.data.get("deaths", 0)) + 1   # Tam Ashby will have put up another stone
	Events.toast.emit(Story.waking())
	if camp.is_empty():
		_travel(Game.START_AREA, "start", true)
	else:
		_travel(camp.area, "camp:" + str(camp.id), true)


# ------------------------------------------------------------------ sky and light

func _make_sky() -> void:
	_sky.shader = SKY_SHADER
	var rect := ColorRect.new()
	rect.material = _sky
	rect.size = VIEW
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Sky.add_child(rect)
	_stars = TextureRect.new()
	_stars.texture = Art.tex("bg/stars.png")
	_stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Sky.add_child(_stars)
	for spec: Array in [["bg/clouds_far.png", 150, 170], ["bg/clouds_near.png", 260, 30]]:
		var c := Sprite2D.new()
		c.texture = Art.tex(spec[0])
		c.centered = false
		c.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		c.region_enabled = true
		c.region_rect = Rect2(0, 0, VIEW.x, spec[1])
		c.position = Vector2(0, spec[2])
		$Sky.add_child(c)
		_clouds.append(c)
	# Vignette sits above the world and weather, below the UI.
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	var v := TextureRect.new()
	v.texture = Art.tex("bg/vignette.png")
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(v)


func _process(delta: float) -> void:
	var reg: Dictionary = DB.REGIONS[area.region if area != null else "meadow"]
	var amb := Clock.ambient()
	var tint: Color = reg.tint
	var dark: bool = reg.get("dark", false)
	if dark:
		# Underground there is no day: a fixed gloom, lifted by the Eye of the Abyss.
		amb = Color(0.95, 0.95, 1.0) if Gear.relic("relic_eye") else Color(0.72, 0.72, 0.8)
	ambient.color = amb * tint
	if player != null:
		player.lamp.enabled = dark
	var mix: float = reg.sky_mix
	var region_sky: Color = (reg.sky as Color) * (Color.WHITE if dark else amb)
	_sky.set_shader_parameter(&"top", Clock.sky_top().lerp(region_sky.darkened(0.25), mix))
	_sky.set_shader_parameter(&"bottom", Clock.sky_bottom().lerp(region_sky.lightened(0.2), mix))
	_update_orb(1.0 - mix)
	var night := Clock.night()
	_stars.modulate.a = 0.0 if dark else night * (1.0 - mix)
	for i in _clouds.size():
		_clouds[i].modulate = Color(amb.lightened(0.2), float(reg.clouds) * (0.75 if i == 0 else 0.95))
		_clouds[i].region_rect.position.x += delta * (1.5 if i == 0 else 4.0)
	# Lanterns glow at night, and all day in gloomy regions.
	var glow := 1.0 if dark else maxf(night, (1.0 - tint.r) * 1.8)
	for l: PointLight2D in get_tree().get_nodes_in_group(&"night_lights"):
		var f := lerpf(float(l.get_meta(&"day")), 1.0, clampf(glow, 0.0, 1.0))
		l.energy = float(l.get_meta(&"base_energy")) * f
		(l.get_child(0) as Sprite2D).modulate.a = 0.45 * f


## The sun arcs across the sky from 06:00 to 18:30, the moon takes the night shift.
func _update_orb(visibility: float) -> void:
	var h := Clock.hour
	var t := (h - 6.0) / 12.5
	var color := Color(1.0, 0.96, 0.82)
	var radius := 16.0
	var power := visibility
	if t >= 0.0 and t <= 1.0:
		color = Color(1.0, 0.56, 0.3).lerp(color, clampf(sin(PI * t) * 1.6, 0.0, 1.0))
	else:
		t = fposmod(h - 18.5, 24.0) / 11.5
		color = Color(0.82, 0.88, 1.0)
		radius = 11.0
		power *= 0.7
	_sky.set_shader_parameter(&"orb", Vector2(lerpf(120.0, 840.0, t), 440.0 - sin(PI * t) * 350.0))
	_sky.set_shader_parameter(&"orb_color", color)
	_sky.set_shader_parameter(&"orb_radius", radius)
	_sky.set_shader_parameter(&"orb_power", power)
