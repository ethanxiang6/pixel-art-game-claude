extends Node
## Owned and equipped gear, and the combat stats that follow from it.
## Gear lives in Game.data.gear (owned, unequipped instances {"id", "lvl"}) and Game.data.equip (slot -> instance).

const ARROW_BASE := 25
const ARROW_SPEED := 540.0

var _stats := {}
var _dirty := true


func _ready() -> void:
	Events.gear_changed.connect(func() -> void: _dirty = true)
	Events.upgrades_changed.connect(func() -> void: _dirty = true)


func item(inst: Dictionary) -> Dictionary:
	return GearDB.items.get(inst.get("id", ""), {})


func equipped(slot: String) -> Dictionary:
	return Game.data.equip.get(slot, {})


func relic(id: String) -> bool:
	return Game.data.relics.has(id)


func add(id: String, announce := true) -> void:
	if not GearDB.items.has(id):
		return
	Game.data.gear.append({"id": id, "lvl": 0})
	if announce:
		Events.toast.emit("Gear: " + GearDB.items[id].name)
	Events.gear_changed.emit()


func add_relic(id: String) -> void:
	Game.data.relics[id] = true
	Events.toast.emit("Relic: %s" % GearDB.RELICS[id][0])
	Events.gear_changed.emit()


## Equips the owned piece at `index`; whatever was in that slot goes back to the pack.
func equip(index: int) -> void:
	var owned: Array = Game.data.gear
	if index < 0 or index >= owned.size():
		return
	var inst: Dictionary = owned[index]
	var slot: String = item(inst).slot
	owned.remove_at(index)
	if Game.data.equip.has(slot):
		owned.append(Game.data.equip[slot])
	Game.data.equip[slot] = inst
	Events.gear_changed.emit()


func unequip(slot: String) -> void:
	if Game.data.equip.has(slot):
		Game.data.gear.append(Game.data.equip[slot])
		Game.data.equip.erase(slot)
		Events.gear_changed.emit()


func label(inst: Dictionary) -> String:
	var lvl := int(inst.get("lvl", 0))
	return item(inst).get("name", "?") + (" +%d" % lvl if lvl > 0 else "")


func _mult(inst: Dictionary) -> float:
	return 1.0 + 0.1 * int(inst.get("lvl", 0))


## The set whose bonus is active: all four armour slots filled, and every non-wild piece from one set.
func active_set() -> String:
	var found := ""
	for slot: String in GearDB.ARMOR_SLOTS:
		var d := item(equipped(slot))
		if d.is_empty():
			return ""
		if d.get("wild", false):
			continue
		if found != "" and d.set != found:
			return ""
		found = d.set
	return found


func upgrade_cost(inst: Dictionary) -> Dictionary:
	var lvl := int(inst.get("lvl", 0))
	var tier := int(item(inst).get("tier", 1))
	return {"coins": 25 * tier * (lvl + 1), "mats": {"scrap": lvl + 1}}


func arrow_cap() -> int:
	return ARROW_BASE + int(stats().arrows)


## Turns one stick and one gravel into five arrows. Returns false if nothing was made.
func craft_arrows() -> bool:
	if int(Game.data.arrows) >= arrow_cap():
		Events.toast.emit("Quiver is full")
		return false
	if Inv.count("stick") < 1 or Inv.count("gravel") < 1:
		Events.toast.emit("Arrows need 1 stick and 1 gravel")
		return false
	Inv.remove("stick", 1)
	Inv.remove("gravel", 1)
	Game.data.arrows = mini(arrow_cap(), int(Game.data.arrows) + 5)
	Events.toast.emit("Crafted arrows (%d/%d)" % [int(Game.data.arrows), arrow_cap()])
	return true


func stats() -> Dictionary:
	if _dirty:
		_stats = _compute()
		_dirty = false
	return _stats


func _compute() -> Dictionary:
	var s := {"hp": 0.0, "def": 0.0, "atk": 8.0, "atk_speed": 1.0, "reach": 1.0, "kb": 150.0, "bow": 0.0, "bow_draw": 0.4, "bow_range": 0.0,
		"mana": 0.0, "spell": 0.0, "stamina": 0.0, "speed_pct": 0.0, "arrows": 0.0, "crit": 0.0, "leech": 0.0, "elem_pct": 0.0,
		"proc": {}, "bow_proc": {}, "set": "", "set_text": ""}
	var weapon := equipped("weapon")
	if not weapon.is_empty():
		var d := item(weapon)
		s.atk = float(d.atk) * _mult(weapon)
		s.atk_speed = d.get("speed", 1.0)
		s.reach = d.get("reach", 1.0)
		s.kb = d.get("kb", 150.0)
		_merge(s.proc, d.get("proc", {}))
	var bow := equipped("bow")
	if not bow.is_empty():
		var d := item(bow)
		s.bow = float(d.atk) * _mult(bow)
		s.bow_draw = d.draw
		s.bow_range = d.range
		_merge(s.bow_proc, d.get("proc", {}))
	for slot: String in GearDB.ARMOR_SLOTS:
		var inst := equipped(slot)
		if not inst.is_empty():
			var d := item(inst)
			s.def += float(d.get("def", 0)) * _mult(inst)
			s.hp += float(d.get("hp", 0)) * _mult(inst)
	var set_id := active_set()
	if set_id != "":
		var info: Dictionary = GearDB.sets[set_id]
		s.set = info.name
		s.set_text = info.text
		var bow_pct := 0.0
		for k: String in info.bonus:
			if k == "proc":
				_merge(s.proc, info.bonus[k])
				_merge(s.bow_proc, info.bonus[k])
			elif k == "bow_pct":
				bow_pct = info.bonus[k]
			else:
				s[k] += float(info.bonus[k])
		s.bow *= 1.0 + bow_pct / 100.0
	s.mana += 15.0 * Game.upgrade("focus")
	s.spell += 3.0 * Game.upgrade("focus")
	s.arrows += 5.0 * Game.upgrade("quiver")
	if relic("relic_mountain"):
		s.atk *= 1.25
		s.def += 30.0
	return s


func _merge(into: Dictionary, from: Dictionary) -> void:
	for e: String in from:
		into[e] = minf(1.0, float(into.get(e, 0.0)) + float(from[e]))
