class_name State
extends Node
## One state of a StateMachine. Subclasses override the hooks they need.

var machine: StateMachine
var host: Node


## Called once when the machine starts; cast `host` to its concrete type here.
func setup() -> void:
	pass


func enter(_prev: StringName, _data: Dictionary) -> void:
	pass


func exit() -> void:
	pass


## Runs every physics tick while this state is current.
func update(_delta: float) -> void:
	pass
