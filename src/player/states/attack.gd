extends PlayerState
## A three-swing combo: two quick cuts and a heavier third. Each is a short wind-up, a short active
## window and a short recovery, stretched or shortened by the equipped weapon's speed. You keep
## walking and jumping throughout; standing still adds a lunge into the swing instead.
##
## It is built to flow. A press made any time during a swing queues the next one, which starts
## part-way through the recovery rather than after it. A tap of Shift cancels the wind-up or the
## recovery into a roll. And a swing started shortly after the last one carries the combo on.
## Each swing is weighed as it starts (Player.ready_blow): weak if he is out of breath, a counter
## if he has just rolled clean through an attack.

const WINDUP := 0.1
const ACTIVE := 0.12
const RECOVER := 0.14
const CHAIN_AT := 0.4      ## share of the recovery after which a queued swing may begin
const LUNGE := 95.0
const SWINGS := 3
const FINISHER := 1.3      ## the third swing hits this much harder, and takes a little longer
const SHEET_TIME := 0.545  ## how long the attack animations run at their own pace

var combo := 0
var queued := false
var struck := false
var pace := 1.0
var windup := WINDUP
var recover := RECOVER


func enter(_prev: StringName, data: Dictionary) -> void:
	combo = int(data.get("combo", 0)) % SWINGS
	queued = false
	struck = false
	var last := combo == SWINGS - 1
	windup = WINDUP * (1.5 if last else 1.0)
	recover = RECOVER * (1.4 if last else 1.0)
	pace = 1.0 / maxf(0.4, Gear.stats().atk_speed)
	p.sprite.speed = SHEET_TIME / ((windup + ACTIVE + recover) * pace)
	p.ready_blow(FINISHER if last else 1.0)
	p.sprite.play("attack%d" % (combo % 2 + 1), true)


func update(delta: float) -> void:
	var t := machine.time / pace
	if t >= windup and not struck:
		struck = true
		p.sword.active = true
		if p.is_on_floor() and p.axis() == 0.0:
			p.velocity.x = p.facing * LUNGE
	if t >= windup + ACTIVE and p.sword.active:
		p.sword.active = false
	if p.attack_buffer > 0.0:
		p.attack_buffer = 0.0
		queued = true
	# a roll cancels anything but the cut itself
	if not p.sword.active and p.try_dodge():
		return
	p.action_move(delta)
	if queued and combo < SWINGS - 1 and t >= windup + ACTIVE + recover * CHAIN_AT and p.spend(Player.ATTACK_COST):
		p.face_mouse()
		machine.to(&"Attack", {"combo": combo + 1})
		return
	if t >= windup + ACTIVE + recover:
		p.combo_step = (combo + 1) % SWINGS
		p.combo_keep = Player.COMBO_KEEP if combo < SWINGS - 1 else 0.0
		if queued:
			p.attack_buffer = Player.BUFFER  # pressed again after the last swing: start afresh at once
		p.ground_or_air()


func exit() -> void:
	p.sword.active = false
	p.sprite.speed = 1.0
