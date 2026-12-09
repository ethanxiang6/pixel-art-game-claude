class_name ParallaxBackdrop
extends Node2D
## Five repeating depth layers behind the world, optional light shafts, and a dark foreground frame
## in front of it. Hand-rolled instead of Parallax2D so the layers stay pinned to the bottom of the
## area and snap to whole pixels.

const VIEW := Vector2(960, 540)
## Horizontal scroll factor per depth layer, far to near. Vertical movement is 40% of that.
const FACTORS := [0.03, 0.07, 0.14, 0.26, 0.45]
const RAYS_FACTOR := 0.2
const FRONT_FACTOR := 1.3

var area_bottom := 352.0
var _layers: Array = []  # [sprite, factor x, factor y]

static var _add: CanvasItemMaterial


func setup(region: String, bottom_px: float) -> void:
	area_bottom = bottom_px
	z_index = -50
	process_priority = 100  # after the camera has moved
	for i in FACTORS.size():
		_layers.append([_sprite("bg/%s_%d.png" % [region, i]), FACTORS[i], FACTORS[i] * 0.4])
		if i == 2 and Art.tex("bg/%s_rays.png" % region) != null:
			var rays := _sprite("bg/%s_rays.png" % region)
			if _add == null:
				_add = CanvasItemMaterial.new()
				_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			rays.material = _add
			rays.modulate.a = 0.55
			_layers.append([rays, RAYS_FACTOR, 0.0])
	var front := _sprite("bg/%s_front.png" % region)
	front.z_as_relative = false
	front.z_index = 40
	_layers.append([front, FRONT_FACTOR, 0.0])


func _sprite(path: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Art.tex(path)
	s.centered = false
	s.light_mask = 0  # lanterns should not light the distant hills
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, VIEW.x * 2.0, VIEW.y)
	add_child(s)
	return s


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var tl := cam.get_screen_center_position() - VIEW * 0.5
	var lowest := area_bottom - VIEW.y  # camera top when it rests on the area floor
	for l: Array in _layers:
		var fx: float = l[1]
		var fy: float = l[2]
		(l[0] as Sprite2D).position = Vector2(tl.x - fposmod(tl.x * fx, VIEW.x), tl.y + (lowest - tl.y) * fy).round()
