extends Node
## What the player has chosen about the game itself: the window, how loud, how hard, which keys.
## Kept in user://settings.json, apart from the saves. Also knows whether a controller is in use,
## and what to print on a keycap for an action.

const PATH := "user://settings.json"
const DEFAULTS := {"fullscreen": false, "music": 0.7, "sound": 0.8, "numbers": true, "shake": true, "tips": true, "difficulty": 1, "keys": {}}
const DIFFICULTY := ["Gentle", "Standard", "Hard"]
const TAKE := [0.7, 1.0, 1.35]    ## how hard the knight is hit, by difficulty
const DEAL := [1.25, 1.0, 0.9]    ## how hard the knight hits

## The actions that can be given another key, in the order the Keys page lists them.
const REBINDABLE := [[&"move_left", "Move left"], [&"move_right", "Move right"], [&"jump", "Jump"], [&"move_down", "Down / drop"],
	[&"dodge", "Roll"], [&"sprint", "Sprint"], [&"interact", "Use / talk"], [&"quick", "Quick item"], [&"bow", "Bow"],
	[&"craft", "Make arrows"], [&"mount", "Horse"], [&"ability1", "Bell relic"], [&"ability2", "Sun relic"],
	[&"menu", "Pack"], [&"gear", "Gear"], [&"map", "Map"], [&"journal", "Journal"]]

## What each action is on a controller, for the keycaps.
const PAD_LABELS := {&"jump": "A", &"dodge": "B", &"attack": "X", &"interact": "Y", &"quick": "LB", &"cast": "RB", &"mount": "LT",
	&"bow": "RT", &"craft": "R3", &"ability1": "L3", &"ability2": "Back", &"pause": "Start", &"menu": "Up", &"map": "Right",
	&"gear": "Down", &"journal": "Left", &"ui_accept": "A", &"ui_cancel": "B", &"sprint": "B"}

var data := DEFAULTS.duplicate(true)
var pad := false        ## the last thing pressed was on a controller
var persist := true     ## off during the scripted playthrough, which must not touch the player's file

signal changed
signal device_changed   ## keyboard to controller or back: prompts on screen should be drawn again


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f != null:
		var read: Variant = JSON.parse_string(f.get_as_text())
		if read is Dictionary:
			for k: String in DEFAULTS:
				if not (read as Dictionary).has(k):
					continue
				if typeof(DEFAULTS[k]) == TYPE_INT and read[k] is float:
					data[k] = int(read[k])
				elif typeof(read[k]) == typeof(DEFAULTS[k]):
					data[k] = read[k]
	apply.call_deferred()


func _input(event: InputEvent) -> void:
	var was := pad
	_note_device(event)
	if pad != was:
		device_changed.emit()


func _note_device(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5):
		pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		pad = false


## Back to how the game ships, without touching the file (the scripted playthrough uses this).
func use_defaults() -> void:
	persist = false
	data = DEFAULTS.duplicate(true)
	apply()


func value(key: String) -> Variant:
	return data.get(key, DEFAULTS.get(key))


func set_value(key: String, v: Variant) -> void:
	data[key] = v
	apply()
	save()


func save() -> void:
	if not persist:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))


func apply() -> void:
	if persist:   # the window is the player's; a test run leaves it alone
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if data.fullscreen else DisplayServer.WINDOW_MODE_MAXIMIZED
		var now := DisplayServer.window_get_mode()
		if data.fullscreen != (now == DisplayServer.WINDOW_MODE_FULLSCREEN or now == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN):
			DisplayServer.window_set_mode(want)
	for action: String in data.keys:
		_bind(StringName(action), int(data.keys[action]))
	changed.emit()


func take_scale() -> float:
	return TAKE[clampi(int(data.difficulty), 0, 2)]


func deal_scale() -> float:
	return DEAL[clampi(int(data.difficulty), 0, 2)]


# ------------------------------------------------------------------ keys

## The keyboard key an action is on now (its first one).
func key_of(action: StringName) -> Key:
	if not InputMap.has_action(action):
		return KEY_NONE
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			return (ev as InputEventKey).physical_keycode
	return KEY_NONE


## What to print on a keycap for an action: the key, or the controller button if one is in use.
func label(action: StringName) -> String:
	if pad and PAD_LABELS.has(action):
		return PAD_LABELS[action]
	if action == &"attack":
		return "LMB"
	if action == &"cast":
		return "RMB"
	return key_name(key_of(action))


static func key_name(key: Key) -> String:
	match key:
		KEY_NONE:
			return "-"
		KEY_ESCAPE:
			return "Esc"
		KEY_CTRL:
			return "Ctrl"
		KEY_SHIFT:
			return "Shift"
		KEY_SPACE:
			return "Space"
		KEY_ENTER:
			return "Enter"
		KEY_TAB:
			return "Tab"
		KEY_ALT:
			return "Alt"
		KEY_UP:
			return "Up"
		KEY_DOWN:
			return "Down"
		KEY_LEFT:
			return "Left"
		KEY_RIGHT:
			return "Right"
	return OS.get_keycode_string(key)


## Gives an action a new key (its controller buttons and any second key are kept).
func rebind(action: StringName, key: Key) -> void:
	_bind(action, key)
	data.keys[String(action)] = int(key)
	save()
	changed.emit()


func _bind(action: StringName, key: Key) -> void:
	if not InputMap.has_action(action):
		return
	var first := true
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey and first:
			InputMap.action_erase_event(action, ev)
			first = false
	var fresh := InputEventKey.new()
	fresh.physical_keycode = key
	InputMap.action_add_event(action, fresh)
	# the key is listed first again, so label() and the next rebind find it
	var rest: Array = []
	for other in InputMap.action_get_events(action):
		if not (other is InputEventKey and (other as InputEventKey).physical_keycode == key):
			rest.append(other)
			InputMap.action_erase_event(action, other)
	for other: InputEvent in rest:
		InputMap.action_add_event(action, other)


func reset_keys() -> void:
	data.keys = {}
	InputSetup.restore()
	save()
	changed.emit()
