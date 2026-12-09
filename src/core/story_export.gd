class_name StoryExport
## Writes every line of the story out of the game's own data into one readable file, so that the
## script can be read (and argued with) in one place:
##   godot --headless --path . -- --story-out=docs/SCRIPT.md
## Nothing is written by hand here: change the data and run it again.

const ACTS := {1: "Act I", 5: "Act II", 9: "Act III", 15: "Act IV"}   ## where each act of the main line begins (quest number)


static func write(path: String) -> void:
	var out: Array[String] = []
	out.append("# A Knight's Road: the script")
	out.append("")
	out.append("*Every line of story the game shows, in the order a player meets it, generated from the game's data by `src/core/story_export.gd`. The plan behind it (who everyone is, what happened, why) is in `docs/STORY.md`. Edit the data files named under each heading, not this file; then regenerate it.*")
	out.append("")
	out.append("Contents: 1 Prologue · 2 The main line · 3 Everything He Tried · 4 The Two Ends of the Road · 5 Epilogue · 6 Cutscenes · 7 The twelve Keepers and the King · 8 Things that can be read · 9 What people say as the story moves · 10 The twelve towns' own stories · 11 Small text")
	out.append("")
	_line(out, "1. Prologue", "prologue", "`data/questlines.gd` (PROLOGUE), Maren's own conversation in `data/npcs.gd`")
	_maren(out)
	_line(out, "2. The main line: The Stopped Kingdom", "year", "`data/story.gd` (QUESTS)")
	_line(out, "3. Everything He Tried", "cures", "`data/story.gd` (CURES)")
	_line(out, "4. The Two Ends of the Road", "vigil", "`data/story.gd` (VIGIL)")
	_line(out, "5. Epilogue: The Thaw", "epilogue", "`data/questlines.gd` (EPILOGUE)")
	_cutscenes(out)
	_keepers(out)
	_reads(out)
	_talk(out)
	_towns(out)
	_small(out)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("could not write " + path)
		return
	var text := "\n".join(out) + "\n"
	for action: StringName in InputSetup.KEYS:
		text = text.replace("{k:%s}" % action, OS.get_keycode_string(InputSetup.KEYS[action][0]))
	f.store_string(text)
	print("wrote ", path, ": ", out.size(), " lines, about ", " ".join(out).split(" ", false).size(), " words")


static func _who(npc: String) -> String:
	if npc == "" or not DB.NPCS.has(npc):
		return "nobody (it begins by itself)"
	var def: Dictionary = DB.NPCS[npc]
	var where := ""
	if def.has("schedule") and not (def.schedule as Array).is_empty():
		where = ", " + str(DB.area(def.schedule[0].area).get("title", ""))
	return str(def.name) + where


static func _quote(out: Array[String], pages: Array) -> void:
	for page: Variant in pages:
		out.append("> " + str(page).replace("\n", " "))
		out.append(">")
	if not pages.is_empty():
		out.pop_back()
	out.append("")


static func _when(req: String) -> String:
	var parts: Array[String] = []
	for part: String in req.split(" & ", false):
		var p := part.split(":")
		match p[0]:
			"released":
				parts.append("%s of the twelve released" % p[1])
			"flag":
				parts.append({"prologue_done": "the prologue is finished", "king_lives": "it is known the King is alive", "year_turned": "the year has turned"}.get(p[1], "flag " + p[1]))
			"!flag":
				parts.append("before " + {"year_turned": "the year has turned"}.get(p[1], p[1]))
			"quest":
				if DB.QUESTS.has(p[1]):
					parts.append("after \"%s\"" % DB.QUESTS[p[1]].title)
	return ", ".join(parts)


static func _line(out: Array[String], heading: String, line: String, source: String) -> void:
	out.append("---")
	out.append("")
	out.append("## " + heading)
	out.append("")
	out.append("*Source: %s.*" % source)
	out.append("")
	var ids: Array = DB.LINE_QUESTS.get(line, [])
	for i in ids.size():
		var q: Dictionary = DB.QUESTS[ids[i]]
		if line == "year" and ACTS.has(i + 1):
			out.append("### " + ACTS[i + 1])
			out.append("")
		out.append("#### %d. %s" % [i + 1, q.title])
		out.append("")
		var note := "*Given by %s.*" % _who(q.get("giver", ""))
		var when := _when(q.get("requires", ""))
		if when != "":
			note += " *Opens: %s.*" % when
		out.append(note)
		out.append("")
		if not (q.get("offer", []) as Array).is_empty():
			out.append("**The offer**")
			out.append("")
			_quote(out, q.offer)
		out.append("**What the player does**")
		out.append("")
		var stages: Array = q.stages
		for k in stages.size():
			var st: Dictionary = stages[k]
			out.append("%d. %s" % [k + 1, st.get("text", st.type)])
			var say: Variant = st.get("say", [])
			if say is Array and not (say as Array).is_empty():
				out.append("")
				for page: Variant in say:
					out.append("   > " + str(page))
					out.append("   >")
				out.pop_back()
				out.append("")
		out.append("")
		if not (q.get("done", []) as Array).is_empty():
			out.append("**On finishing**")
			out.append("")
			_quote(out, q.done)
		var r: Dictionary = q.get("reward", {})
		var got: Array[String] = []
		if r.has("coins") and int(r.coins) > 0:
			got.append("%d coins" % int(r.coins))
		if r.has("cut"):
			got.append("cutscene \"%s\"" % Cutscenes.TITLES.get(r.cut, r.cut))
		if not got.is_empty():
			out.append("*Then: %s.*" % ", ".join(got))
			out.append("")


static func _maren(out: Array[String]) -> void:
	out.append("### Elder Maren's own conversation (Brindlewick)")
	out.append("")
	out.append("*What she says when spoken to outside a quest. Each is the first whose condition holds.*")
	out.append("")
	var tree: Dictionary = DB.DIALOGUES.get("elder", {})
	for rule: Array in tree.get("start", []):
		var node: Dictionary = tree.nodes[rule[1]]
		out.append("**%s**%s" % [rule[1], "" if rule[0] == "" else "  (when `%s`)" % rule[0]])
		out.append("")
		var t: Variant = node.get("text", "")
		_quote(out, t if t is Array else [t])
		for c: Dictionary in node.get("choices", []):
			out.append("- choice: \"%s\"" % c.text)
		if node.has("choices"):
			out.append("")


static func _cutscenes(out: Array[String]) -> void:
	out.append("---")
	out.append("")
	out.append("## 6. Cutscenes")
	out.append("")
	out.append("*Source: `data/cutscenes.gd`. Painted stills with text shown a line at a time. In the order the Memories list keeps them.*")
	out.append("")
	var on_flag := {}
	for f: String in Cutscenes.ON_FLAG:
		on_flag[Cutscenes.ON_FLAG[f]] = f
	var on_area := {}
	for a: String in Story.AREA_CUTS:
		on_area[Story.AREA_CUTS[a][0]] = a
	var on_quest := {}
	for id: String in DB.QUESTS:
		var r: Dictionary = DB.QUESTS[id].get("reward", {})
		if r.has("cut"):
			on_quest[r.cut] = DB.QUESTS[id].title
	for id: String in Cutscenes.TITLES:
		out.append("### " + str(Cutscenes.TITLES[id]))
		out.append("")
		var when := "at the start of a new game" if id == "dead_fire" else ""
		if on_flag.has(id):
			var f: String = on_flag[id]
			when = "when %s is released" % World.BOSSES[f.trim_prefix("boss_")].name if f.begins_with("boss_") and World.BOSSES.has(f.trim_prefix("boss_")) else "when " + f
			if f == "boss_hollow_king":
				when = "when the Hollow King is beaten"
			elif f == "epilogue_done":
				when = "when the epilogue is finished"
		elif on_area.has(id):
			when = "on first entering %s" % DB.area(on_area[id]).get("title", on_area[id])
		elif on_quest.has(id):
			when = "on finishing \"%s\"" % on_quest[id]
		elif id == "year_turns":
			when = "the choice: turn the key"
		elif id == "thirteenth_hour":
			when = "the choice: leave it"
		out.append("*Plays %s.*" % when)
		out.append("")
		var shots: Array = Cutscenes.SCENES.get(id, [])
		for k in shots.size():
			if shots.size() > 1:
				out.append("*(picture %d of %d: %s)*" % [k + 1, shots.size(), shots[k][0]])
				out.append("")
			_quote(out, shots[k][1])


static func _keepers(out: Array[String]) -> void:
	out.append("---")
	out.append("")
	out.append("## 7. The twelve Keepers and the King")
	out.append("")
	out.append("*Source: `data/story.gd` (KEEPERS), `src/bosses/moves/hollow_king.gd`, `src/main.gd`.*")
	out.append("")
	out.append("| Boss | Was | Month | Kept | Says at half health | Says as it is released |")
	out.append("|---|---|---|---|---|---|")
	for kind: String in Story.TWELVE:
		var k: Array = Story.KEEPERS[kind]
		out.append("| %s | %s | %s | %s | \"%s\" | \"%s\" |" % [World.BOSSES[kind].name, k[1], k[0], k[2], k[4], k[3]])
	out.append("")
	out.append("*Until the names are read at the end of Act I, the last line is shown as \"A voice, a person's voice\". Afterwards it has the Keeper's name on it.*")
	out.append("")
	out.append("### The Hollow King, during his fight")
	out.append("")
	out.append("*He says one of these, at random, as each attack begins.*")
	out.append("")
	var src := FileAccess.get_file_as_string("res://src/bosses/moves/hollow_king.gd")
	var re := RegEx.new()
	re.compile("func (\\w+)\\(\\) -> float:\\n\\tmurmur\\(\\[(.*)\\]\\)")
	var quoted := RegEx.new()
	quoted.compile("\"([^\"]*)\"")
	for m in re.search_all(src):
		var said: Array[String] = []
		for q in quoted.search_all(m.get_string(2)):
			said.append("\"%s\"" % q.get_string(1))
		out.append("- **%s**: %s" % [m.get_string(1).replace("_", " "), "  /  ".join(said)])
	out.append("")
	out.append("### The choice")
	out.append("")
	var main_src := FileAccess.get_file_as_string("res://src/main.gd")
	var a := main_src.find("func _offer_key")
	var b := main_src.find("func _on_story_choice")
	if a >= 0 and b > a:
		var pages: Array[String] = []
		var answers: Array[String] = []
		for q in quoted.search_all(main_src.substr(a, b - a)):
			var t := q.get_string(1)
			if not t.contains(" "):
				continue   # a flag or an id, not something said
			if t.begins_with("Turn the key") or t.begins_with("Leave it"):
				answers.append(t)
			else:
				pages.append(t)
		_quote(out, pages)
		out.append("**The two answers**")
		out.append("")
		for t: String in answers:
			out.append("- \"%s\"" % t)
		out.append("")
	out.append("*\"You have stood here before\" is only shown after choosing to leave it once; the daybook line only after finishing Everything He Tried. Turning the key plays \"The Key Turns\" and begins the epilogue; leaving it plays \"The Frost Closes\" and returns to the title.*")
	out.append("")

static func _reads(out: Array[String]) -> void:
	out.append("---")
	out.append("")
	out.append("## 8. Things that can be read, looked at or listened to")
	out.append("")
	out.append("*Source: `data/story.gd` (READS). Where a thing has more than one text, the first whose condition holds is shown; the last is what it says to begin with.*")
	out.append("")
	var placed := {}
	for area_id: String in World.SPECS:
		for t: Dictionary in World.SPECS[area_id].get("things", []):
			if t.get("t", "") == "read":
				placed[t.id] = World.SPECS[area_id].title
	for area_id: String in ["meadow", "village"]:
		for t: Dictionary in DB.area(area_id).get("things", []):
			if t.get("t", "") == "read":
				placed[t.id] = DB.area(area_id).title
	for id: String in Story.READS:
		var where: String = placed.get(id, "")
		if where == "" and id.begins_with("left_"):
			where = "the lair of %s, once it is released" % World.BOSSES[id.trim_prefix("left_")].name
		out.append("### %s%s" % [id.replace("_", " ").capitalize(), "" if where == "" else "  (" + where + ")"])
		out.append("")
		var rows: Array = Story.READS[id]
		for k in range(rows.size() - 1, -1, -1):
			var row: Array = rows[k]
			out.append("*%s*" % ("At first:" if row[0] == "" and rows.size() > 1 else ("Always:" if row[0] == "" else "When `%s`:" % row[0])))
			out.append("")
			_quote(out, row[1])


static func _talk(out: Array[String]) -> void:
	out.append("---")
	out.append("")
	out.append("## 9. What people say as the story moves")
	out.append("")
	out.append("*Source: `data/story.gd` (PEOPLE, LEADERS_AFTER, TOWN_AFTER, SCOUT_AFTER, WAKING). These replace or join what someone says between errands.*")
	out.append("")
	out.append("### The people the story adds")
	out.append("")
	for id: String in Story.PEOPLE:
		var def: Dictionary = Story.PEOPLE[id]
		out.append("**%s**" % def.name)
		out.append("")
		_quote(out, def.get("lines", []))
		for row: Array in def.get("lines_when", []):
			out.append("*When `%s`:*" % row[0])
			out.append("")
			_quote(out, row[1])
	out.append("### The leaders of the towns")
	out.append("")
	for id: String in Story.LEADERS_AFTER:
		out.append("**%s**" % (DB.NPCS[id].name if DB.NPCS.has(id) else id))
		out.append("")
		var rows: Array = Story.LEADERS_AFTER[id]
		for k in range(rows.size() - 1, -1, -1):
			out.append("*When `%s`:*" % rows[k][0])
			out.append("")
			_quote(out, rows[k][1])
	out.append("### Townsfolk")
	out.append("")
	for town: String in Story.TOWN_AFTER:
		out.append("**%s**" % str(DB.area(town).get("title", town)))
		out.append("")
		var rows: Array = Story.TOWN_AFTER[town]
		for k in range(rows.size() - 1, -1, -1):
			out.append("*When `%s`:*" % rows[k][0])
			out.append("")
			_quote(out, rows[k][1])
	out.append("### The scouts outside each lair, once the beast is gone")
	out.append("")
	_quote(out, Story.SCOUT_AFTER)
	out.append("### Waking at a fire after dying")
	out.append("")
	_quote(out, Story.WAKING)
	out.append("*While Maren is in the garden:* \"You wake beside the fire. It is stacked badly and burning well. Corwin's work.\"  *After the year turns:* \"You wake beside the fire. It is morning, and a different morning from the last one.\"")
	out.append("")


static func _towns(out: Array[String]) -> void:
	out.append("---")
	out.append("")
	out.append("## 10. The twelve towns' own stories")
	out.append("")
	out.append("*Source: `data/questlines.gd` (LINES). Each boss has a questline of thirteen chapters. Below, for each chapter: its name, the line that opens it, and the line that closes it. The quests inside a chapter are assembled from these and from a few shared sentences (scouting, a supply run, a purge, a hunt), which are not repeated here.*")
	out.append("")
	for line: String in Questlines.LINES:
		var L: Dictionary = Questlines.LINES[line]
		out.append("### %s  (%s)" % [L.title, World.BOSSES[L.boss].name])
		out.append("")
		var chapters: Array = L.chapters
		for k in chapters.size():
			var ch: Array = chapters[k]
			out.append("%d. **%s.** %s  *Closes:* %s" % [k + 1, ch[0], ch[1], ch[2]])
		out.append("")


static func _small(out: Array[String]) -> void:
	out.append("---")
	out.append("")
	out.append("## 11. Small text")
	out.append("")
	out.append("### What a locked door says")
	out.append("")
	for area_id: String in World.SPECS:
		for d: Array in World.SPECS[area_id].get("doors", []):
			if d.size() > 7:
				out.append("- **%s** (in %s): %s" % [d[4], World.SPECS[area_id].title, d[7]])
	out.append("")
	out.append("### On falling")
	out.append("")
	out.append("> You fall")
	out.append(">")
	out.append("> The road stops here, for tonight.")
	out.append("")
	out.append("### What the knight knows so far (the recap page), one line for each thing learned")
	out.append("")
	var src := FileAccess.get_file_as_string("res://data/story.gd")
	var a := src.find("static func recap()")
	var b := src.find("for row: Array in rows:", a)
	var quoted := RegEx.new()
	quoted.compile("\\[\"([^\"]*)\", \"([^\"]*)\"\\]")
	if a >= 0 and b > a:
		out.append("> You woke beside a fire somebody else had lit, with a sword and a helm and no orders. A road ran east.")
		out.append(">")
		for m in quoted.search_all(src.substr(a, b - a)):
			out.append("> %s  *(`%s`)*" % [m.get_string(2), m.get_string(1)])
			out.append(">")
		out.pop_back()
		out.append("")
