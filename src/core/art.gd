class_name Art
## Texture lookup helpers for the generated art.

const SPR := "res://assets/sprites/"

static var _cache := {}
static var _glow: CanvasItemMaterial


static func tex(rel: String) -> Texture2D:
	if not _cache.has(rel):
		_cache[rel] = load(SPR + rel) if ResourceLoader.exists(SPR + rel) else null
	return _cache[rel]


## A prop in the most local style there is: the place's own ("props/hrimhold_house0.png"), else the
## region's ("props/snow_tree0.png"), else the shared one.
static func prop(prop_name: String, region := "", place := "") -> Texture2D:
	var t := tex("props/%s_%s.png" % [place, prop_name]) if place != "" else null
	if t == null and region != "":
		t = tex("props/%s_%s.png" % [region, prop_name])
	return t if t else tex("props/%s.png" % prop_name)


static func icon(icon_name: String) -> AtlasTexture:
	var key := "icon:" + icon_name
	if not _cache.has(key):
		var a := AtlasTexture.new()
		a.atlas = tex("icons.png")
		a.region = Rect2(int(SheetMeta.ICONS.get(icon_name, 0)) * 16, 0, 16, 16)
		_cache[key] = a
	return _cache[key]


static func item_icon(item_id: String) -> AtlasTexture:
	return icon(DB.item(item_id).get("icon", "coin"))


static func item_tint(item_id: String) -> Color:
	var t: String = DB.item(item_id).get("tint", "")
	return Color(t) if t != "" else Color.WHITE


## Warm point light. Lights in the "night_lights" group are dimmed by day in main.gd.
## `day` is the share of its energy the light keeps in full daylight.
static func light(color := Color(1.0, 0.6, 0.24), size := 1.0, energy := 0.9, day := 0.08) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = tex("light.png")
	l.color = color
	l.texture_scale = size
	l.energy = energy
	l.set_meta(&"base_energy", energy)
	l.set_meta(&"day", day)
	l.add_to_group(&"night_lights")
	# A soft additive halo so the lamp glows in the air, not only on what it lights.
	if _glow == null:
		_glow = CanvasItemMaterial.new()
		_glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var halo := Sprite2D.new()
	halo.texture = tex("light.png")
	halo.scale = Vector2.ONE * size * 0.75
	halo.material = _glow
	halo.modulate = Color(color, 0.0)
	l.add_child(halo)
	return l


## One-shot effect animation ("spark", "dust") that frees itself.
static func fx(parent: Node, pos: Vector2, anim: String, tint := Color.WHITE) -> void:
	if parent == null:
		return
	var s := SheetSprite.new()
	s.sheet = "fx"
	s.play(anim, true)
	s.position = pos
	s.modulate = tint
	s.z_index = 20
	s.finished.connect(func(_a: String) -> void: s.queue_free())
	parent.add_child(s)


## Brief white-ish flash used when something takes a hit.
static func flash(node: CanvasItem, color := Color(3, 3, 3)) -> void:
	node.modulate = color
	node.create_tween().tween_property(node, "modulate", Color.WHITE, 0.18)


## A number that drifts up and fades: what a blow did, or what was picked up.
static func number(parent: Node, pos: Vector2, text: String, color := Color.WHITE) -> void:
	if parent == null or not Settings.value("numbers"):
		return
	var l := UiTheme.shadowed(text, color)
	l.theme = UiTheme.make()
	l.scale = Vector2(2, 2)
	l.z_index = 40
	parent.add_child(l)
	l.position = pos + Vector2(randf_range(-6.0, 6.0) - l.get_minimum_size().x, -8.0)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 24.0, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, 0.3).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)


## Where a sprite was a moment ago: a fading copy left behind it (a roll, a dash).
static func ghost(src: Sprite2D, body: Node2D, color: Color, life := 0.22) -> void:
	var parent := body.get_parent()
	if parent == null:
		return
	var g := Sprite2D.new()
	g.texture = src.texture
	g.centered = src.centered
	g.region_enabled = src.region_enabled
	g.region_rect = src.region_rect
	g.offset = src.offset
	g.flip_h = src.flip_h
	g.material = src.material
	g.modulate = color
	g.z_index = body.z_index
	parent.add_child(g)
	parent.move_child(g, body.get_index())   # behind whoever left it
	g.global_position = src.global_position
	g.global_scale = src.global_scale
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, life)
	tw.tween_callback(g.queue_free)
