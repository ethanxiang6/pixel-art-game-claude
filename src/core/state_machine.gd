class_name StateMachine
extends Node
## Node-based finite state machine: every child State node is a state, addressed by node name.
## The host calls start() from its _ready(), so states can rely on the host being fully set up.

signal changed(from: StringName, to: StringName)

var current: State
var current_name: StringName
var time := 0.0  ## seconds spent in the current state
var frozen := false  ## while true the current state does not run (stuns)


func start(host: Node, first: StringName) -> void:
	for c in get_children():
		if c is State:
			c.machine = self
			c.host = host
			c.setup()
	to(first)


func to(state_name: StringName, data := {}) -> void:
	var next := get_node_or_null(NodePath(state_name)) as State
	if next == null:
		push_error("%s has no state '%s'" % [get_parent().name, state_name])
		return
	var prev := current_name
	if current:
		current.exit()
	current = next
	current_name = state_name
	time = 0.0
	current.enter(prev, data)
	changed.emit(prev, state_name)


func is_in(state_name: StringName) -> bool:
	return current_name == state_name


func _physics_process(delta: float) -> void:
	if current and not frozen:
		time += delta
		current.update(delta)
