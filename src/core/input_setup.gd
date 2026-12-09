extends Node
## Registers the input map in code so bindings live in one readable place: keyboard, mouse and
## controller. Settings may then move a key (see Settings.rebind).

const KEYS := {
	&"move_left": [KEY_A, KEY_LEFT],
	&"move_right": [KEY_D, KEY_RIGHT],
	&"move_up": [KEY_W, KEY_UP],
	&"move_down": [KEY_S, KEY_DOWN],
	&"jump": [KEY_W, KEY_UP],
	&"dodge": [KEY_SHIFT],
	&"sprint": [KEY_CTRL],
	&"interact": [KEY_E],
	&"mount": [KEY_F],
	&"quick": [KEY_Q],
	&"menu": [KEY_TAB, KEY_I],
	&"map": [KEY_M],
	&"gear": [KEY_G],
	&"journal": [KEY_J],
	&"bow": [KEY_R],
	&"craft": [KEY_C],
	&"ability1": [KEY_1],
	&"ability2": [KEY_2],
	&"next_way": [KEY_TAB],
	&"pause": [KEY_ESCAPE],
	# Extra keys for the built-in UI actions so menus work with WASD + E.
	&"ui_up": [KEY_W],
	&"ui_down": [KEY_S],
	&"ui_left": [KEY_A],
	&"ui_right": [KEY_D],
	&"ui_accept": [KEY_E],
}
const MOUSE := {&"attack": MOUSE_BUTTON_LEFT, &"cast": MOUSE_BUTTON_RIGHT}
## Controller buttons. The d-pad opens the four books (pack, map, gear, journal); B closes them.
const PAD := {
	&"jump": [JOY_BUTTON_A], &"dodge": [JOY_BUTTON_B], &"attack": [JOY_BUTTON_X], &"interact": [JOY_BUTTON_Y],
	&"quick": [JOY_BUTTON_LEFT_SHOULDER], &"cast": [JOY_BUTTON_RIGHT_SHOULDER], &"craft": [JOY_BUTTON_RIGHT_STICK],
	&"ability1": [JOY_BUTTON_LEFT_STICK], &"ability2": [JOY_BUTTON_BACK], &"pause": [JOY_BUTTON_START],
	&"menu": [JOY_BUTTON_DPAD_UP], &"map": [JOY_BUTTON_DPAD_RIGHT], &"gear": [JOY_BUTTON_DPAD_DOWN], &"journal": [JOY_BUTTON_DPAD_LEFT],
	&"next_way": [JOY_BUTTON_RIGHT_SHOULDER], &"ui_accept": [JOY_BUTTON_A], &"ui_cancel": [JOY_BUTTON_B],
}
## Controller axes: [axis, direction].
const AXES := {
	&"move_left": [JOY_AXIS_LEFT_X, -1.0], &"move_right": [JOY_AXIS_LEFT_X, 1.0], &"move_up": [JOY_AXIS_LEFT_Y, -1.0], &"move_down": [JOY_AXIS_LEFT_Y, 1.0],
	&"mount": [JOY_AXIS_TRIGGER_LEFT, 1.0], &"bow": [JOY_AXIS_TRIGGER_RIGHT, 1.0],
}


func _enter_tree() -> void:
	restore()


## Puts every binding back to what is written above.
func restore() -> void:
	for action: StringName in (KEYS.keys() + MOUSE.keys() + PAD.keys() + AXES.keys()):
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.4)
	for action: StringName in KEYS:
		for old in InputMap.action_get_events(action):
			if old is InputEventKey and not String(action).begins_with("ui_"):
				InputMap.action_erase_event(action, old)
		for key: Key in KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			if not InputMap.action_has_event(action, ev):
				InputMap.action_add_event(action, ev)
	for action: StringName in MOUSE:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE[action]
		if not InputMap.action_has_event(action, mb):
			InputMap.action_add_event(action, mb)
	for action: StringName in PAD:
		for button: JoyButton in PAD[action]:
			var jb := InputEventJoypadButton.new()
			jb.button_index = button
			if not InputMap.action_has_event(action, jb):
				InputMap.action_add_event(action, jb)
	for action: StringName in AXES:
		var jm := InputEventJoypadMotion.new()
		jm.axis = AXES[action][0]
		jm.axis_value = AXES[action][1]
		if not InputMap.action_has_event(action, jm):
			InputMap.action_add_event(action, jm)
