extends Node
## Quest progress. State lives in Game.data.quests as {id: {"state", "stage", "count"}}.
##
## A quest is a list of stages worked through in order. Stage types:
##   kill   defeat `n` of an enemy kind (or a boss)          have   hold `n` of an item
##   talk   speak to an NPC (hands over gathered items)       visit  reach a tile in an area
##   hunt   kill the named elite the area spawns for it       way    attune a waystone
##   quest  wait until another quest is finished             read   find and read one of Story.READS
##   released  wait until this many of the twelve Keepers are free
## kill and hunt advance on Events.enemy_killed, have on inventory changes, talk through Dialogue,
## and the rest are polled a few times a second.

const POLL := 0.4
const VISIT_RANGE := 6  ## tiles

var tracked := ""  ## the quest shown on the HUD: whichever was started or advanced last
var _t := 0.0
var _quiet := false  ## set while complete() fast-forwards a quest, so it does not narrate


func _ready() -> void:
	Events.enemy_killed.connect(_on_enemy_killed)
	Events.inventory_changed.connect(_check_have)


func state(id: String) -> String:
	return Game.data.quests.get(id, {}).get("state", "none")


func stage(id: String) -> int:
	return int(Game.data.quests.get(id, {}).get("stage", -1))


func current(id: String) -> Dictionary:
	var stages: Array = DB.QUESTS[id].stages
	return stages[clampi(stage(id), 0, stages.size() - 1)]


func available(id: String) -> bool:
	return state(id) == "none" and Dialogue.check(DB.QUESTS[id].get("requires", ""))


func start(id: String) -> void:
	if state(id) != "none" or not DB.QUESTS.has(id):
		return
	Game.data.quests[id] = {"state": "active", "stage": 0, "count": 0}
	for f: String in DB.QUESTS[id].get("start_flags", []):
		Game.set_flag(f)   # taking some quests changes the world at once (a door unlocked, someone setting out)
	tracked = id
	Events.toast.emit("New quest: " + DB.QUESTS[id].title)
	Events.quest_changed.emit(id)
	_check_have()


func advance(id: String) -> void:
	if state(id) != "active":
		return
	var q: Dictionary = Game.data.quests[id]
	q.stage += 1
	q.count = 0
	tracked = id
	var def: Dictionary = DB.QUESTS[id]
	if q.stage >= def.stages.size():
		q.state = "done"
		_reward(def.get("reward", {}))
		Events.toast.emit("Quest complete: " + def.title)
		var last: Dictionary = def.stages[-1]
		if not _quiet and last.type != "talk" and not (def.get("done", []) as Array).is_empty():
			Dialogue.say_pages.call_deferred(def.done)
		_follow_on(def)
		if not _quiet:
			_announce_next(def)
	elif not _quiet:
		Events.toast.emit(def.stages[q.stage].text)
	Events.quest_changed.emit(id)
	Game.save()
	_check_have()


## Finishes a quest outright, rewards and all. For tests and cheats.
func complete(id: String) -> void:
	_quiet = true
	if state(id) == "none":
		start(id)
	while state(id) == "active":
		advance(id)
	_quiet = false


func stage_text(id: String) -> String:
	var q: Dictionary = Game.data.quests[id]
	var st := current(id)
	match st.type:
		"kill":
			return "%s (%d/%d)" % [st.text, q.count, st.n]
		"have":
			return "%s (%d/%d)" % [st.text, mini(Inv.count(st.item), st.n), st.n]
	return st.text


func active_ids() -> Array:
	return Game.data.quests.keys().filter(func(id: String) -> bool: return state(id) == "active")


func done_ids() -> Array:
	return Game.data.quests.keys().filter(func(id: String) -> bool: return state(id) == "done")


## Items the talk stage at `at` will collect: every "have" stage directly before it.
func needs_before(id: String, at: int) -> Dictionary:
	var needs := {}
	var stages: Array = DB.QUESTS[id].stages
	var i := at - 1
	while i >= 0 and stages[i].type == "have":
		needs[stages[i].item] = int(needs.get(stages[i].item, 0)) + int(stages[i].n)
		i -= 1
	return needs


## What this NPC has to do with the player's quests right now:
## {"kind": "handin" | "offer" | "progress", "quest": id}, or {} for nothing.
func business(npc_id: String) -> Dictionary:
	for id: String in active_ids():
		var st := current(id)
		if st.type == "talk" and st.get("at", "") == npc_id:
			return {"kind": "handin", "quest": id}
	var theirs: Array = DB.NPCS.get(npc_id, {}).get("quests", [])
	for id: String in theirs:
		if available(id):
			return {"kind": "offer", "quest": id}
	for id: String in theirs:
		if state(id) == "active":
			return {"kind": "progress", "quest": id}
	return {}


## Progress through a questline: {"done", "total", "next" (quest id on offer or under way, or "")}.
func line_progress(line: String) -> Dictionary:
	var done := 0
	var total := 0
	var next := ""
	for id: String in DB.LINE_QUESTS.get(line, []):
		total += 1
		var s := state(id)
		if s == "done":
			done += 1
		elif next == "":
			next = id
	return {"done": done, "total": total, "next": next}


## Some quests have no giver: they simply begin when the one before them ends.
func _follow_on(def: Dictionary) -> void:
	if def.get("line", "") == "":
		return
	var next: String = line_progress(def.line).next
	if next != "" and DB.QUESTS[next].get("auto", false) and available(next):
		start(next)


func _announce_next(def: Dictionary) -> void:
	if def.get("line", "") == "":
		return
	var next: String = line_progress(def.line).next
	if next != "" and available(next) and DB.NPCS.has(DB.QUESTS[next].giver):
		Events.toast.emit("%s has more for you" % DB.NPCS[DB.QUESTS[next].giver].name)


func _on_enemy_killed(kind: String) -> void:
	for id: String in active_ids():
		var st := current(id)
		if st.type == "kill" and st.target == kind:
			var q: Dictionary = Game.data.quests[id]
			q.count += 1
			if q.count >= int(st.n):
				advance(id)
			else:
				Events.quest_changed.emit(id)
		elif st.type == "hunt" and st.tag == kind:
			advance(id)


func _check_have() -> void:
	if not Game.playing:
		return
	for id: String in active_ids():
		var st := current(id)
		if st.type == "have" and Inv.count(st.item) >= int(st.n):
			advance(id)
			return


func _process(delta: float) -> void:
	_t += delta
	if _t < POLL or not Game.playing:
		return
	_t = 0.0
	var p := get_tree().get_first_node_in_group(&"player") as Player
	for id: String in active_ids():
		var st := current(id)
		var met := false
		match st.type:
			"visit":
				met = p != null and p.area != null and p.area.id == st.area \
						and absi(int(p.global_position.x / GameArea.T) - int(st.x)) <= VISIT_RANGE
			"way":
				met = Game.way_unlocked(st.id)
			"quest":
				met = state(st.id) == "done"
			"released":
				met = Game.released() >= int(st.n)
			"read":
				met = Game.flag("read_" + st.id)   # something the story left lying about has been found and read
		if met:
			advance(id)
			return


func _reward(r: Dictionary) -> void:
	if r.has("coins"):
		Game.add_coins(int(r.coins))
	for item_id: String in r.get("items", {}):
		Inv.add(item_id, int(r.items[item_id]))
	for gear_id: String in r.get("gear", []):
		Gear.add(gear_id)
	for f: String in r.get("flags", []):
		Game.set_flag(f)
	if r.has("cut"):
		Events.cutscene_requested.emit(r.cut, 0.6)
