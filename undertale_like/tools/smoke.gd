extends SceneTree
## Scripted playthrough: godot --path . --script res://tools/smoke.gd -- <screenshot dir>
## Needs a window (not --headless) to capture frames.

var failures := 0
var out_dir := "user://smoke"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run()


func _run() -> void:
	var world: Node = load("res://src/world.tscn").instantiate()
	root.add_child(world)
	var player: Player = world.get_node("Entities/Player")
	var npc: Npc = world.get_node("Entities/Npc")
	var box: DialogueBox = world.get_node("DialogueBox")
	await _frames(3)
	_shot("01_room")

	# movement + 4-direction rule
	var start := player.position
	Input.action_press("move_right")
	Input.action_press("move_up")
	await _frames(30)
	var moved := player.position - start
	_check((moved.x != 0.0) != (moved.y != 0.0), "right+up moves on exactly one axis (%s)" % moved)
	Input.action_release("move_right")
	Input.action_release("move_up")

	# wall collision: run left far past the wall
	Input.action_press("move_left")
	await _frames(240)
	Input.action_release("move_left")
	_check(player.position.x >= 16.0 + 5.0 - 0.5, "left wall blocks the player (x=%.1f)" % player.position.x)
	_check(player.position.x < 24.0, "player reached the wall (x=%.1f)" % player.position.x)

	# interact with nothing -> nothing happens
	await _press("interact")
	_check(not box.active, "no dialogue when facing empty floor")

	# walk to the NPC and face it
	player.position = Vector2(npc.position.x - 20, npc.position.y)
	Input.action_press("move_right")
	await _frames(40)
	Input.action_release("move_right")
	await _frames(2)
	_check(player.facing == Vector2.RIGHT, "player faces right")
	await _press("interact")
	_check(box.active and player.frozen, "dialogue opened and player frozen")
	await _frames(20)
	_shot("02_typing")
	var shown: int = box.get_node("Box/Text").visible_characters
	_check(shown > 0 and shown < 40, "typewriter is partway through the line (%d chars)" % shown)

	Input.action_press("move_left")
	var frozen_pos := player.position
	await _frames(10)
	Input.action_release("move_left")
	_check(player.position == frozen_pos, "player cannot move during dialogue")

	await _press("interact")  # finish line
	_check(box.get_node("Box/Text").visible_characters == -1, "interact completes the line")
	await _frames(2)
	_shot("03_line_done")
	await _press("interact")  # next line
	await _frames(30)
	_shot("04_line_two")
	await _press("interact")
	await _press("interact")
	await _frames(100)
	await _press("interact")
	await _press("interact")
	_check(not box.active and not player.frozen, "dialogue closed, player free again")
	_check(box.visible == false, "box hidden")
	await _frames(2)
	_shot("05_closed")

	print("SMOKE DONE, failures: %d" % failures)
	quit(failures)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _press(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await _frames(2)
	ev = InputEventAction.new()
	ev.action = action
	ev.pressed = false
	Input.parse_input_event(ev)
	await _frames(2)


func _check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		failures += 1


func _shot(name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png("%s/%s.png" % [out_dir, name])
	print("shot %s (%dx%d)" % [name, img.get_width(), img.get_height()])
