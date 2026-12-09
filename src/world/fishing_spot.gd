class_name FishingSpot
extends Node2D
## Cast with [E], wait for the float to dip, then press [E] or attack within the bite window.

enum { IDLE, WAIT, BITE }

const BITE_WINDOW := 0.7

var region := "meadow"
var cast := Vector2(-28, 3)  ## where the float lands, relative to the spot
var _state := IDLE
var _timer := 0.0
var _elapsed := 0.0
var _player: Player
var _bobber: Sprite2D
var _mark: Label
var _it: Interactable


func _ready() -> void:
	_it = Interactable.make(self, "Fish", Vector2(30, 40))
	_it.interacted.connect(_start)
	_bobber = Sprite2D.new()
	_bobber.texture = Art.tex("bobber.png")
	_bobber.visible = false
	_bobber.z_index = 11
	add_child(_bobber)
	_mark = UiTheme.shadowed("!", UiTheme.GOLD)
	_mark.theme = UiTheme.make()
	_mark.scale = Vector2(2, 2)
	_mark.visible = false
	_mark.z_index = 30
	add_child(_mark)


func _start(p: Player) -> void:
	_player = p
	p.face(cast.x)
	p.set_busy(true)
	_it.enabled = false
	_state = WAIT
	_elapsed = 0.0
	_timer = randf_range(1.6, 4.2)
	_bobber.position = cast
	_bobber.visible = true
	Events.toast.emit("Waiting for a bite...  (move to stop)")


func _stop() -> void:
	_state = IDLE
	_bobber.visible = false
	_mark.visible = false
	_it.enabled = true
	if _player != null:
		_player.set_busy(false)


func _process(delta: float) -> void:
	if _state == IDLE:
		return
	if _player == null or not _player.fsm.is_in(&"Busy"):
		_player = null
		_stop()
		return
	_elapsed += delta
	_timer -= delta
	var strike := _elapsed > 0.3 and (Input.is_action_just_pressed(&"interact") or Input.is_action_just_pressed(&"attack"))
	if Input.is_action_just_pressed(&"move_left") or Input.is_action_just_pressed(&"move_right") or Input.is_action_just_pressed(&"jump"):
		_stop()
		return
	if _state == WAIT:
		_bobber.position.y = cast.y + sin(_elapsed * 3.0)
		if strike:
			Events.toast.emit("Too soon!")
			_timer = randf_range(1.6, 4.2)
		elif _timer <= 0.0:
			_state = BITE
			_timer = BITE_WINDOW
			_bobber.position.y = cast.y + 4.0
			_mark.position = Vector2(-2, -66)
			_mark.visible = true
	elif strike:
		_catch()
		_stop()
	elif _timer <= 0.0:
		Events.toast.emit("It got away")
		_mark.visible = false
		_state = WAIT
		_timer = randf_range(1.6, 4.2)


func _catch() -> void:
	var table: Array = DB.FISH.get(region, DB.FISH["meadow"])
	# Golden fish bite more at dawn.
	var dawn := Clock.hour >= 5.0 and Clock.hour < 8.0
	var total := 0.0
	var weights: Array[float] = []
	for row: Array in table:
		var wgt := float(row[1]) * (3.0 if dawn and row[0] == "gold_fish" else 1.0)
		weights.append(wgt)
		total += wgt
	var roll := randf() * total
	var item: String = table[0][0]
	for i in table.size():
		roll -= weights[i]
		if roll <= 0.0:
			item = table[i][0]
			break
	Inv.add(item, 1)
	Events.toast.emit("Caught a %s!" % DB.item_name(item))
	Art.fx(get_parent(), position + cast, "spark", Color(0.7, 0.9, 1.0))
