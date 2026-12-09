class_name UiRule
extends Control
## A brass rule across a panel, with or without a diamond in the middle of it.

var gem := true


func _init(with_gem := true) -> void:
	gem = with_gem
	custom_minimum_size = Vector2(0, 7 if with_gem else 3)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	UiTheme.rule(self, Rect2(0, size.y * 0.5 - 1.0, size.x, 2), gem)
