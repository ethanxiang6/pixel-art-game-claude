class_name SheetSprite
extends Sprite2D
## Plays named animations from a generated sprite sheet (see assets/sheet_meta.gd).
## The sprite's origin sits at the sheet's anchor point (the feet for characters).

signal finished(anim: String)

@export var sheet := "":
	set(v):
		sheet = v
		_apply()

var anim := ""
var frame_i := 0
var playing := false
var speed := 1.0
var _meta := {}
var _t := 0.0


func _apply() -> void:
	_meta = SheetMeta.SHEETS.get(sheet, {})
	if _meta.is_empty():
		return
	texture = load(_meta.path)
	centered = false
	region_enabled = true
	offset = -Vector2(_meta.ox, _meta.oy)
	anim = ""
	play(_meta.anims.keys()[0])


func has_anim(a: String) -> bool:
	return _meta.get("anims", {}).has(a)


func play(a: String, restart := false) -> void:
	if not has_anim(a) or (a == anim and not restart):
		return
	anim = a
	frame_i = 0
	_t = 0.0
	playing = true
	_show()


func duration(a: String) -> float:
	if not has_anim(a):
		return 0.0
	var d: Array = _meta.anims[a]
	return float(d[1]) / float(d[2])


## Seconds from the start of animation `a` to its frame `frame_index`.
func time_of(a: String, frame_index: int) -> float:
	if not has_anim(a):
		return 0.0
	return float(frame_index) / float((_meta.anims[a] as Array)[2])


func info(key: String, fallback: Variant = null) -> Variant:
	return _meta.get(key, fallback)


func _process(delta: float) -> void:
	if not playing or anim == "":
		return
	var d: Array = _meta.anims[anim]
	_t += delta * speed * float(d[2])
	if _t < 1.0:
		return
	var steps := int(_t)
	_t -= steps
	frame_i += steps
	if frame_i >= int(d[1]):
		if d[3]:
			frame_i %= int(d[1])
		else:
			frame_i = int(d[1]) - 1
			playing = false
			_show()
			finished.emit(anim)
			return
	_show()


func _show() -> void:
	var d: Array = _meta.anims[anim]
	region_rect = Rect2(frame_i * int(_meta.fw), int(d[0]) * int(_meta.fh), _meta.fw, _meta.fh)
