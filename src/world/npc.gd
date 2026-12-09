class_name Npc
extends CharacterBody2D
## A villager with a daily schedule (DB.NPCS). Uses a small node-based state machine: Idle and Walk.
## Between appointments most of them stroll around their spot; those with "lines" simply chat.

const SPEED := 30.0
const GRAVITY := 950.0

var npc_id := ""
var area: GameArea
var def := {}
var target := Vector2.ZERO
var anchor := Vector2.ZERO  ## where the schedule wants them; strolls stay near it
var stroll := 0.0           ## how far from the anchor they wander, in pixels
var pause := 2.0            ## seconds until the next stroll
var speed := SPEED
var present := false
var _line := 0
var _mark: Label
var _mark_t := 0.0
var sprite: SheetSprite
var fsm: StateMachine
var _it: Interactable


class IdleState extends State:
	func update(delta: float) -> void:
		var n := host as Npc
		n.velocity.x = move_toward(n.velocity.x, 0.0, 400.0 * delta)
		n.step(delta)
		n.sprite.play("idle")
		var p := n.area.player
		if p != null and absf(p.global_position.x - n.global_position.x) < 60.0:
			n.face(p.global_position.x - n.global_position.x)  # stop and look at the knight
			return
		if n.stroll > 0.0:
			n.pause -= delta
			if n.pause <= 0.0:
				var limit := n.area.w * GameArea.T - 24.0
				n.target = Vector2(clampf(n.anchor.x + randf_range(-n.stroll, n.stroll), 24.0, limit), n.anchor.y)
				machine.to(&"Walk")


class WalkState extends State:
	func update(delta: float) -> void:
		var n := host as Npc
		var dx := n.target.x - n.global_position.x
		if absf(dx) < 4.0 or machine.time > 14.0:  # arrived, or gave up on somewhere it cannot reach
			n.pause = randf_range(2.0, 7.0)
			machine.to(&"Idle")
			return
		n.face(dx)
		if Stepper.climb(n, dx) <= 0.0 and n.is_on_wall() and n.is_on_floor():
			n.velocity.y = -330.0  # too tall to step over: hop
		n.velocity.x = signf(dx) * n.speed
		n.step(delta)
		n.sprite.play("run")


func _ready() -> void:
	def = DB.NPCS[npc_id]
	speed = def.get("speed", SPEED)
	pause = randf_range(0.5, 6.0)
	collision_layer = 0
	collision_mask = 129
	floor_snap_length = 18.0
	z_index = 3
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 44)
	var shape := CollisionShape2D.new()
	shape.shape = rect
	shape.position = Vector2(0, -22)
	add_child(shape)
	sprite = SheetSprite.new()
	sprite.sheet = def.sheet
	if def.get("tint", "") != "":
		sprite.self_modulate = Color(def.tint)
	add_child(sprite)
	_it = Interactable.make(self, "Talk", Vector2(34, 50))
	_it.prompt_offset = Vector2(0, -62)
	_it.interacted.connect(_talk)
	_mark = UiTheme.shadowed("", UiTheme.GOLD)
	_mark.theme = UiTheme.make()
	_mark.scale = Vector2(2, 2)
	_mark.position = Vector2(-4, -92)
	_mark.z_index = 30
	add_child(_mark)
	fsm = StateMachine.new()
	for pair: Array in [["Idle", IdleState.new()], ["Walk", WalkState.new()]]:
		(pair[1] as Node).name = pair[0]
		fsm.add_child(pair[1])
	add_child(fsm)
	fsm.start(self, &"Idle")
	Events.hour_changed.connect(_on_hour)
	_reschedule(true)


func _on_hour(_h: int) -> void:
	_reschedule(false)


## "!" over someone with a quest to offer, "?" over someone waiting to hear back.
func _process(delta: float) -> void:
	_mark_t -= delta
	if _mark_t > 0.0 or not present:
		return
	_mark_t = 0.5
	var b := Quests.business(npc_id)
	var kind: String = b.get("kind", "")
	_mark.text = "!" if kind == "offer" else ("?" if kind == "handin" else "")
	_it.rank = 2 if kind == "handin" else (1 if kind == "offer" else 0)
	_mark.add_theme_color_override(&"font_color", UiTheme.GOLD if kind == "offer" else Color("59cab7"))


func face(dir: float) -> void:
	if dir != 0.0:
		sprite.flip_h = dir < 0.0


func step(delta: float) -> void:
	set_collision_mask_value(8, not area.inside_platform(global_position, 5.0, 44.0))
	velocity.y = minf(velocity.y + GRAVITY * delta, 500.0)
	move_and_slide()


func _slot() -> Dictionary:
	# some people are only where the story has put them: "when" is a condition as in Dialogue.check
	if def.has("when") and not Dialogue.check(def.when):
		return {}
	var hr := Clock.hour
	for s: Dictionary in def.schedule:
		if s.area == area.id and hr >= float(s.h[0]) and hr < float(s.h[1]):
			return s
	# off the clock, but anyone the story is waiting on stays up for the knight
	var b := Quests.business(npc_id)
	if b.get("kind", "") == "handin" or (b.get("kind", "") == "offer" and not DB.QUESTS[b.quest].side):
		for i in range(def.schedule.size() - 1, -1, -1):
			if def.schedule[i].area == area.id:
				return def.schedule[i]
	return {}


func _reschedule(instant: bool) -> void:
	var s := _slot()
	if s.is_empty():
		_set_present(false)
		return
	target = area.thing_pos(s)
	anchor = target
	stroll = float(s.get("stroll", 0)) * GameArea.T
	if instant or not present:
		global_position = target + Vector2(0, -1)
		_set_present(true)
	else:
		fsm.to(&"Walk")


func _set_present(v: bool) -> void:
	present = v
	visible = v
	_it.enabled = v
	fsm.set_physics_process(v)


func _talk(p: Player) -> void:
	face(p.global_position.x - global_position.x)
	p.face(global_position.x - p.global_position.x)
	if Dialogue.quest_talk(npc_id, def):
		return
	# what they always say, and whatever the story has since given them to say
	var lines: Array = Story.town_lines(npc_id, def.get("lines", []))
	if not lines.is_empty():
		Dialogue.say(lines[_line % lines.size()], def.name)
		_line += 1
	elif def.has("dialogue"):
		Dialogue.start(def.dialogue, def.name)
	else:
		Dialogue.start_npc(npc_id, def)
