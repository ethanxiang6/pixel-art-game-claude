class_name Stepper
## Lets a walking body climb a one-tile ledge without jumping. The terrain is made of square blocks,
## so without this every knee-high step would stop characters dead.

const STEP := 16.0


## Call after move_and_slide(). If the body is on the floor and pushing (toward `dir`) against a ledge
## no taller than one tile with room on top, it is moved onto the ledge. Returns the height climbed.
static func climb(body: CharacterBody2D, dir: float) -> float:
	if dir == 0.0 or not body.is_on_floor() or not body.is_on_wall():
		return 0.0
	if body.get_wall_normal().x * dir > 0.0:
		return 0.0  # the wall is behind us
	var lift := Vector2(0, -(STEP + 1.0))
	if body.test_move(body.global_transform, lift):
		return 0.0  # no headroom
	var raised := body.global_transform.translated(lift)
	var forward := Vector2(signf(dir) * 3.0, 0)
	if body.test_move(raised, forward):
		return 0.0  # taller than a single step
	var y0 := body.global_position.y
	body.global_position += lift + forward
	body.move_and_collide(Vector2(0, STEP + 2.0))  # settle onto the step
	return y0 - body.global_position.y
