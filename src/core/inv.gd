extends Node
## Grid inventory with stacking. Slots live in Game.data.inventory as null or {"id", "n"}.

const STACK := 99
const COOLDOWN := 4.0   ## seconds of play between one thing eaten or drunk and the next

var cooling := 0.0      ## what is left of that


func _process(delta: float) -> void:
	cooling = maxf(0.0, cooling - delta)   # the game's own time: it does not pass in a menu


func slots() -> Array:
	return Game.data.inventory


## What did not fit in the pack: {id: n}. Nothing given to the knight is ever lost; it waits here
## and comes back as room is made. It counts as his (quests see it), but cannot be used or sold.
func aside() -> Dictionary:
	if not Game.data.has("aside"):
		Game.data["aside"] = {}
	return Game.data.aside


func aside_total() -> int:
	var total := 0
	for id: String in aside():
		total += int(aside()[id])
	return total


## Adds items, filling existing stacks first. Returns how many did not fit and were kept aside.
func add(id: String, n := 1) -> int:
	n = _put(id, n)
	if n > 0:
		aside()[id] = int(aside().get(id, 0)) + n
		Events.toast.emit("Your pack is full: %s kept aside until there is room" % DB.item_name(id))
	Events.inventory_changed.emit()
	return n


func _put(id: String, n: int) -> int:
	var s := slots()
	for i in s.size():
		if n > 0 and s[i] != null and s[i].id == id and s[i].n < STACK:
			var put := mini(n, STACK - int(s[i].n))
			s[i].n += put
			n -= put
	for i in s.size():
		if n > 0 and s[i] == null:
			var put := mini(n, STACK)
			s[i] = {"id": id, "n": put}
			n -= put
	return n


## Moves what was kept aside back into the pack, as far as there is room for it.
func _settle() -> void:
	var a := aside()
	for id: String in a.keys():
		var left := _put(id, int(a[id]))
		if left > 0:
			a[id] = left
		else:
			a.erase(id)


func count(id: String) -> int:
	var total := 0
	for s: Variant in slots():
		if s != null and s.id == id:
			total += int(s.n)
	return total + int(aside().get(id, 0))


func remove(id: String, n := 1) -> bool:
	if count(id) < n:
		return false
	var s := slots()
	for i in range(s.size() - 1, -1, -1):
		if n > 0 and s[i] != null and s[i].id == id:
			var take := mini(n, int(s[i].n))
			s[i].n -= take
			n -= take
			if s[i].n <= 0:
				s[i] = null
	if n > 0:   # the rest of it was kept aside
		aside()[id] = int(aside().get(id, 0)) - n
		if int(aside()[id]) <= 0:
			aside().erase(id)
	_settle()
	Events.inventory_changed.emit()
	return true


func has_all(needs: Dictionary) -> bool:
	for id: String in needs:
		if count(id) < int(needs[id]):
			return false
	return true


func remove_all(needs: Dictionary) -> void:
	for id: String in needs:
		remove(id, int(needs[id]))


func usable(id: String) -> bool:
	var def := DB.item(id)
	return def.has("heal") or def.has("mana")


## Eats / drinks one of the item. Returns false if it is not consumable or would be wasted.
func use(id: String) -> bool:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or not usable(id) or count(id) - int(aside().get(id, 0)) <= 0:
		return false
	var def := DB.item(id)
	var hp_full := player.health.hp >= player.health.max_hp
	var mp_full := player.mana >= player.max_mana
	if (not def.has("heal") or hp_full) and (not def.has("mana") or mp_full):
		Events.toast.emit("No need for that right now")
		return false
	if cooling > 0.0:
		Audio.play("deny", -8.0)
		return false
	cooling = COOLDOWN
	player.health.heal(int(def.get("heal", 0)))
	player.mana = minf(player.max_mana, player.mana + float(def.get("mana", 0)))
	remove(id, 1)
	Events.stats_changed.emit()
	return true
