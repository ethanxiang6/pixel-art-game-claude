class_name SheepFold
extends Node2D
## Tobin's fold in the meadow, and the flock that strays from it. Walk every sheep back between
## the fences and count them for a few coins, once a day.

const REWARD := 40

var area: GameArea
var strays: Array = []       ## tile x of where each sheep has got to
var x0 := 0.0                ## the fold, in pixels
var x1 := 0.0
var range_x0 := 0.0          ## how far a sheep may be driven
var range_x1 := 0.0
var flock: Array[Sheep] = []


func _ready() -> void:
	var home := int(Game.data.get("herd_day", -1)) == int(Game.data.day)
	for k in [-2, 2]:   # the fences either end
		var f := Sprite2D.new()
		f.texture = Art.prop("fence")
		f.centered = false
		if f.texture != null:
			f.offset = Vector2(-floorf(f.texture.get_width() * 0.5), -f.texture.get_height())
		f.position = Vector2(k * 26.0, 0)
		add_child(f)
	for i in strays.size():
		var s := Sheep.new()
		s.area = area
		s.fold = self
		s.penned = home
		s.position = Vector2(randf_range(x0 + 14.0, x1 - 14.0) if home else float(strays[i]) * GameArea.T, position.y)
		get_parent().add_child.call_deferred(s)
		flock.append(s)
	var it := Interactable.make(self, "Count the flock", Vector2(60, 40))
	it.prompt_offset = Vector2(0, -52)
	it.interacted.connect(_count)


func penned() -> int:
	return flock.filter(func(s: Sheep) -> bool: return is_instance_valid(s) and s.penned).size()


## Called by a sheep as it comes in.
func count_in() -> void:
	var n := penned()
	Events.toast.emit("%d of %d in the fold" % [n, flock.size()] if n < flock.size() else "The whole flock is home. Count them at the fold.")


func _count(_p: Player) -> void:
	var n := penned()
	if n < flock.size():
		Dialogue.say("Tobin's fold. %s of his %d sheep %s in it. The rest are out on the meadow: walk round behind one and it will go the other way." % [
			["None", "One", "Two", "Three", "Four"][mini(n, 4)], flock.size(), "is" if n == 1 else "are"])
	elif int(Game.data.get("herd_day", -1)) == int(Game.data.day):
		Dialogue.say("All %d, and all asleep. Tobin has paid for today. They will have wandered again by morning." % flock.size())
	else:
		Game.data["herd_day"] = int(Game.data.day)
		Game.data["herded"] = int(Game.data.get("herded", 0)) + 1
		Game.add_coins(REWARD)
		Audio.play("quest", -6.0, 0.0)
		Dialogue.say("All %d, counted twice. There is a purse nailed to the gatepost with %d coins in it, and a note in Tobin's hand: FOR WHOEVER WALKED THEM HOME." % [flock.size(), REWARD])
