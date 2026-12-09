extends Node
## Runs branching dialogue trees from DB.DIALOGUES. The dialogue UI listens to `line` and `ended`.

signal line(who: String, text: String, choices: Array)
signal ended

var active := false
var _tree := {}
var _node := {}
var _page := 0
var _who := ""
var _choices: Array = []
var _after: Array = []


func start(id: String, who := "") -> void:
	if active or not DB.DIALOGUES.has(id):
		return
	_tree = DB.DIALOGUES[id]
	_who = who
	_after = []
	active = true
	for rule: Array in _tree.start:
		if check(rule[0]):
			_enter(rule[1])
			return
	_finish()


## Shows free text (signs, examine lines) with the same box.
func say(text: String, who := "") -> void:
	if active:
		return
	_tree = {"nodes": {"a": {"text": text}}}
	_who = who
	_after = []
	active = true
	_enter("a")


## Several pages of narration in the same box (quest endings that no one is there to speak).
## Puts a question on screen with choices: [{"text": "...", "do": ["flag:x", "story:turn", ...]}, ...].
func ask(pages: Array, choices: Array, who := "") -> void:
	_tree = {"nodes": {"a": {"text": pages, "choices": choices}}}
	_who = who
	_after = []
	active = true
	_enter("a")


func say_pages(pages: Array, who := "") -> void:
	if active or pages.is_empty():
		return
	_tree = {"nodes": {"a": {"text": pages}}}
	_who = who
	_after = []
	active = true
	_enter("a")


## If this NPC has quest business with the player (something to hand in, or a quest to offer),
## runs that conversation and returns true. Otherwise the caller falls back to ordinary talk.
func quest_talk(npc_id: String, def: Dictionary) -> bool:
	if active:
		return true
	var b := Quests.business(npc_id)
	if b.is_empty():
		return false
	var q: String = b.quest
	var qd: Dictionary = DB.QUESTS[q]
	var node := {}
	match b.kind:
		"handin":
			var at := Quests.stage(q)
			var needs := Quests.needs_before(q, at)
			if not Inv.has_all(needs):
				var missing: Array[String] = []
				for item: String in needs:
					missing.append("%d %s" % [int(needs[item]), DB.item_name(item)])
				node = {"text": "You are short. I need %s." % ", ".join(missing)}
			else:
				var actions: Array = []
				for item: String in needs:
					actions.append("take:%s:%d" % [item, int(needs[item])])
				actions.append("advance:" + q)
				var pages: Array = (qd.stages[at].get("say", []) as Array).duplicate()
				if at == qd.stages.size() - 1:
					pages.append_array(qd.get("done", []))
				if pages.is_empty():
					pages = ["I see. Go on, then."]
				node = {"text": pages, "do": actions}
		"offer":
			node = {"text": qd.get("offer", ["I have work for you."]),
				"choices": [{"text": "I will do it.", "do": ["quest:" + q], "goto": "accept"}, {"text": "Not now."}]}
		"progress":
			if def.has("lines") or def.has("dialogue") or not Story.town_lines(npc_id, []).is_empty():
				return false  # nothing new to say about the quest: let them chat instead
			node = {"text": "%s. %s." % [qd.title, Quests.stage_text(q)]}
	_add_services(node, def)
	_tree = {"nodes": {"a": node, "accept": {"text": "Then go, and come back in one piece."}}}
	_who = def.get("name", "")
	_after = []
	active = true
	_enter("a")
	return true


func _add_services(node: Dictionary, def: Dictionary) -> void:
	var services: Array = def.get("services", [])
	if services.is_empty():
		return
	var choices: Array = (node.get("choices", []) as Array).duplicate()
	for sv: String in services:
		choices.append({"text": "Improve my gear." if sv == "upgrade" else "Show me your wares.", "do": [sv]})
	if choices[-1].get("text", "") != "Not now." and not choices.any(func(c: Dictionary) -> bool: return c.text == "Not now."):
		choices.append({"text": "Farewell."})
	node["choices"] = choices


## An NPC with nothing quest-related to say: a greeting, plus whatever they sell or forge.
func start_npc(_npc_id: String, def: Dictionary) -> void:
	if active:
		return
	var node := {"text": def.get("greet", "...")}
	_add_services(node, def)
	_tree = {"nodes": {"a": node}}
	_who = def.name
	_after = []
	active = true
	_enter("a")


func advance() -> void:
	if not active or not _choices.is_empty():
		return
	_page += 1
	if _page < _pages().size():
		_emit()
	elif _node.has("goto"):
		_enter(_node.goto)
	else:
		_finish()


func choose(i: int) -> void:
	if not active or i < 0 or i >= _choices.size():
		return
	var c: Dictionary = _choices[i]
	_run(c.get("do", []))
	if c.has("goto"):
		_enter(c.goto)
	else:
		_finish()


func check(cond: String) -> bool:
	for part: String in cond.split(" & ", false):
		var neg := part.begins_with("!")
		var p := part.trim_prefix("!").split(":")
		var ok := false
		match p[0]:
			"flag":
				ok = Game.flag(p[1])
			"quest":
				ok = Quests.state(p[1]) == p[2]
			"stage":
				ok = Quests.state(p[1]) == "active" and Quests.stage(p[1]) == int(p[2])
			"has":
				ok = Inv.count(p[1]) >= int(p[2])
			"released":
				ok = Game.released() >= int(p[1])  # this many of the twelve Keepers are free
			"past":
				ok = Quests.state(p[1]) == "done" or (Quests.state(p[1]) == "active" and Quests.stage(p[1]) >= int(p[2]))
		if ok == neg:
			return false
	return true


func _pages() -> Array:
	if is_same(_fit_for, _node) and not _fitted.is_empty():
		return _fitted
	var t: Variant = _node.get("text", "")
	var raw: Array = t if t is Array else [t]
	# Quest text is written "Name: what they say", with lines of plain telling in between. The
	# name is shown above the box, so it comes off the text; and a page without it, among pages
	# that have it, is nobody speaking.
	var tag := _who + ": "
	var tagged := _who != "" and raw.any(func(x: String) -> bool: return x.begins_with(tag))
	var out := []
	_spoken = []
	for page: String in raw:
		# ...and a page that names them, as a story would, is being told about them, not said by them
		var said := page.begins_with(tag) if tagged else (_who == "" or not page.contains(_who))
		for part: String in fit(page.substr(tag.length()) if tagged and said else page):
			out.append(part)
			_spoken.append(said)
	_fit_for = _node
	_fitted = out
	return out


var _fit_for := {}
var _fitted: Array = []
var _spoken: Array = []   ## for each fitted page, whether it is said by whoever the dialogue is with


## A page is as much as the box holds. Anything longer is told over two pages or three, broken
## where a sentence ends (or failing that, between words), so no line of the story runs off it.
const PAGE := 210


## "{k:bow}" in a line becomes whatever that action is on now: the key it was moved to, or the
## button on the controller in the player's hands.
func keyed(text: String) -> String:
	var at := text.find("{k:")
	while at >= 0:
		var end := text.find("}", at)
		if end < 0:
			break
		text = text.substr(0, at) + Settings.label(StringName(text.substr(at + 3, end - at - 3))) + text.substr(end + 1)
		at = text.find("{k:")
	return text


static func fit(page: String) -> Array:
	if page.length() <= PAGE:
		return [page]
	var out := []
	var rest := page
	while rest.length() > PAGE:
		var cut := -1
		for stop: String in [". ", "? ", "! ", ".\" ", ": ", "; ", ", "]:
			var at := rest.rfind(stop, PAGE - stop.length())
			if at * 3 > PAGE:
				cut = at + stop.length()
				break
		if cut < 0:
			cut = rest.rfind(" ", PAGE)
			cut = PAGE if cut <= 0 else cut + 1
		out.append(rest.substr(0, cut).strip_edges())
		rest = rest.substr(cut)
	if rest.strip_edges() != "":
		out.append(rest.strip_edges())
	return out


func _enter(node_id: String) -> void:
	_node = _tree.nodes[node_id]
	_page = 0
	_run(_node.get("do", []))
	_emit()


func _emit() -> void:
	_choices = []
	if _page == _pages().size() - 1:
		for c: Dictionary in _node.get("choices", []):
			if check(c.get("if", "")):
				_choices.append(c)
	var pages := _pages()
	line.emit(_who if _spoken[_page] else "", keyed(pages[_page]), _choices.map(func(c: Dictionary) -> String: return c.text))


func _run(actions: Array) -> void:
	for a: String in actions:
		var p := a.split(":")
		match p[0]:
			"flag":
				Game.set_flag(p[1])
			"quest":
				Quests.start(p[1])
			"advance":
				Quests.advance(p[1])
			"give":
				Inv.add(p[1], int(p[2]))
				Events.toast.emit("Received %s x%s" % [DB.item_name(p[1]), p[2]])
			"take":
				Inv.remove(p[1], int(p[2]))
			"coins":
				Game.add_coins(int(p[1]))
			"cut":
				Events.cutscene_requested.emit(p[1], 0.3)
			"story":
				Events.story_choice.emit(p[1])
			"shop", "upgrade":
				_after.append(a)


func _finish() -> void:
	active = false
	ended.emit()
	for a: String in _after:
		if a == "upgrade":
			Events.upgrade_requested.emit()
		else:
			Events.shop_requested.emit(a.split(":")[1])
	_after = []
