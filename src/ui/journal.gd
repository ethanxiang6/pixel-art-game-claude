class_name Journal
extends Control
## The [J] journal: every questline with its progress and where to go next, then every quest under
## way. Pick an entry to read it; E on a quest puts it on the HUD.

const ORDER := ["prologue", "year", "cures", "vigil", "white_death", "rootmother", "last_titan", "sun_tyrant", "bell_keeper", "world_eater",
	"storm_herald", "thousand_handed", "crimson_wyrm", "mountain_maw", "fallen_seraph", "abyssal_eye", "epilogue"]

var list := MenuList.new()
var _detail := RichTextLabel.new()
var _keys: Array[String] = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	list.position = Vector2(8, 4)
	list.max_rows = 9
	list.list.custom_minimum_size.x = 200
	list.list.item_selected.connect(_show)
	add_child(list)
	var panel := PanelContainer.new()
	panel.position = Vector2(234, 4)
	panel.size = Vector2(238, 258)
	add_child(panel)
	_detail.bbcode_enabled = true
	_detail.scroll_active = false
	_detail.custom_minimum_size = Vector2(218, 238)
	_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.add_theme_color_override(&"default_color", UiTheme.CREAM)
	panel.add_child(_detail)


func open() -> void:
	var entries := []
	_keys = []
	for line: String in ORDER:
		var p := Quests.line_progress(line)
		if int(p.total) == 0:
			continue
		var title: String = DB.QUESTS[DB.LINE_QUESTS[line][0]].line_title
		entries.append({"text": "%s  %d/%d" % [title, int(p.done), int(p.total)], "call": Callable()})
		_keys.append("line:" + line)
	var active := Quests.active_ids()
	for id: String in active:
		entries.append({"text": "  " + DB.QUESTS[id].title, "call": _track.bind(id)})
		_keys.append(id)
	var sides := 0
	for id: String in Quests.done_ids():
		if DB.QUESTS[id].get("side", false):
			sides += 1
	list.show_entries("Journal", entries, "%d under way   %d side stories told\nE follow on screen   [%s] close" % [active.size(), sides, Settings.label(&"journal")])
	list.focus()
	_show(maxi(0, list.selected()))


func _track(id: String) -> void:
	Quests.tracked = id
	Events.toast.emit("Tracking: " + DB.QUESTS[id].title)


func _who(npc: String) -> String:
	if not DB.NPCS.has(npc):
		return "the road itself"
	var def: Dictionary = DB.NPCS[npc]
	return "%s, %s" % [def.name, DB.area(def.schedule[0].area).title]


func _show(i: int) -> void:
	if i < 0 or i >= _keys.size():
		_detail.text = ""
		return
	var key := _keys[i]
	var out: Array[String] = []
	if key.begins_with("line:"):
		var line := key.trim_prefix("line:")
		var p := Quests.line_progress(line)
		var first: Dictionary = DB.QUESTS[DB.LINE_QUESTS[line][0]]
		out.append(first.line_title)
		out.append("%d of %d quests done" % [int(p.done), int(p.total)])
		out.append("")
		var next: String = p.next
		if next == "":
			out.append("This story is told.")
		else:
			var qd: Dictionary = DB.QUESTS[next]
			if Quests.state(next) == "active":
				out.append("Under way: " + qd.title)
				out.append(Quests.stage_text(next))
			elif Quests.available(next):
				out.append("Next: " + qd.title)
				out.append("Speak to " + _who(qd.giver))
			elif line == "epilogue":
				out.append("Begins when the year has turned.")
			elif line in ["year", "cures", "vigil"]:
				out.append("Next: " + qd.title)
				var why := Story.waiting(next)
				out.append_array(why if not why.is_empty() else ["More of this comes clear as the twelve fall."])
			elif int(p.done) == 0:
				out.append("Begins with %s, once the prologue is finished." % _who(qd.giver))
			else:
				out.append("Next: " + qd.title)
	else:
		var qd: Dictionary = DB.QUESTS[key]
		out.append(qd.title)
		if qd.get("line", "") != "":
			out.append("%s, %d of %d" % [qd.line_title, int(qd.n), int(qd.of)])
		out.append("From " + _who(qd.giver))
		out.append("")
		var at := Quests.stage(key)
		for s in qd.stages.size():
			var text: String = Quests.stage_text(key) if s == at else qd.stages[s].text
			out.append(("  done  " if s < at else ("> " if s == at else "  ")) + text)
		var r: Dictionary = qd.get("reward", {})
		var rewards: Array[String] = []
		if r.has("coins"):
			rewards.append("%d coins" % int(r.coins))
		for g: String in r.get("gear", []):
			rewards.append(DB.item_name(g))
		for it: String in r.get("items", {}):
			rewards.append("%s x%d" % [DB.item_name(it), int(r.items[it])])
		if not rewards.is_empty():
			out.append("")
			out.append("Reward: " + ", ".join(rewards))
	# the first line is the head of the page; what is done is dimmed, what is next is gold
	var page: Array[String] = []
	for k in out.size():
		var line := out[k].replace("[", "[lb]")
		if k == 0:
			page.append("[color=#fede5e]%s[/color]" % line)
		elif line.begins_with("  done  "):
			page.append("[color=#7893a3]%s[/color]" % line)
		elif line.begins_with("> ") or line.begins_with("Next: ") or line.begins_with("Under way: "):
			page.append("[color=#faeda0]%s[/color]" % line)
		elif line.begins_with("Reward: "):
			page.append("[color=#f5af51]%s[/color]" % line)
		else:
			page.append(line)
	_detail.text = "\n".join(page)
