class_name Combat
## Shared hit resolution: criticals, life leech and which status effects a hit applies.

const COLORS := {"burn": Color(1.0, 0.6, 0.35), "poison": Color(0.6, 1.0, 0.5), "freeze": Color(0.6, 0.85, 1.0),
	"shock": Color(1.0, 1.0, 0.6), "holy": Color(1.0, 0.95, 0.75), "void": Color(0.75, 0.6, 1.0)}


## Returns {"damage": int, "effects": Array[String]} for a hit by `box` with a base damage.
static func resolve(box: Hitbox, damage: int, tree: SceneTree) -> Dictionary:
	var out := {"damage": damage, "effects": []}
	if box == null:
		return out
	var dmg := float(damage)
	if box.crit > 0.0 and randf() * 100.0 < box.crit:
		dmg *= 1.5
		if box.leech > 0.0:
			var p := tree.get_first_node_in_group(&"player") as Player
			if p != null:
				p.health.heal(int(box.leech))
	for e: String in box.effects:
		if randf() < float(box.effects[e]):
			out.effects.append(e)
	if not out.effects.is_empty():
		dmg *= 1.0 + box.elem_pct / 100.0
	out.damage = maxi(1, roundi(dmg))
	return out


## Copies the player's proc chances onto one of their hitboxes.
static func arm(box: Hitbox, stats: Dictionary, procs: Dictionary) -> void:
	box.effects = procs
	box.crit = stats.crit
	box.leech = stats.leech
	box.elem_pct = stats.elem_pct


static var _stop_end := 0   ## when the current hit-stop is due to end (msec ticks)
static var _stop_id := 0    ## which hit-stop is the latest: only its timer lets the world go


## The world holds its breath for a few hundredths of a second when a blow lands. Short enough
## not to be noticed as a pause; long enough to be felt as weight.
static func hitstop(tree: SceneTree, seconds: float) -> void:
	if tree == null or seconds <= 0.0:
		return
	var now := Time.get_ticks_msec()
	var until := now + int(seconds * 1000.0)
	if Engine.time_scale < 1.0 and until <= _stop_end:
		return   # already held for at least that long
	_stop_end = until
	_stop_id += 1
	var id := _stop_id
	Engine.time_scale = 0.06
	tree.create_timer(seconds, true, false, true).timeout.connect(func() -> void:
		if id == _stop_id:
			Engine.time_scale = 1.0)


## A guard against the world ever being left held: called every frame by the knight.
static func release_if_overdue() -> void:
	if Engine.time_scale < 1.0 and Time.get_ticks_msec() > _stop_end + 60:
		Engine.time_scale = 1.0
