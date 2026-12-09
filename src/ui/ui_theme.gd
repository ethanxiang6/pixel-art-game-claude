class_name UiTheme
## The look of the interface, built in code from the kit drawn by tools/art/uikit.py: brass-bound
## frames on deep blue, a pixel text font, and Roman display capitals for the heads of things.

## All from the master palette (tools/art/palette.py).
const INK := Color("082230")
const PANEL := Color(0.012, 0.102, 0.224, 0.93)  # 031a39
const CREAM := Color("f5e7c3")
const DIM := Color("7893a3")
const GOLD := Color("fede5e")
const BRASS := Color("b5ae5e")
const BRASS_DARK := Color("595d42")
const RED := Color("f06376")
const FONT_SIZE := 11

static var _theme: Theme
static var _fonts := {}


static func font() -> Font:
	return load("res://assets/fonts/pixel.fnt")


## The display capitals. "title" is gilded and large (place names, the great beasts); "head" is
## small and takes whatever colour it is given (the heads of panels). Anything they have no
## letter for falls back to the text font.
static func display(which: String) -> Font:
	if not _fonts.has(which):
		var f: FontFile = load("res://assets/fonts/%s.fnt" % which)
		f.fallbacks = [font()]
		_fonts[which] = f
	return _fonts[which]


## The one size a display font is drawn at.
static func dsize(which: String) -> int:
	return (display(which) as FontFile).fixed_size


## The width of a line set in a display font.
static func dwidth(which: String, s: String) -> float:
	return display(which).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, dsize(which)).x


## A line in a display font, drawn onto a canvas. `at` is the left end of its baseline.
static func dtext(ci: CanvasItem, which: String, at: Vector2, s: String, color := Color.WHITE, shadow := true) -> void:
	if shadow:
		ci.draw_string(display(which), at + Vector2(0, 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, dsize(which), INK)
	ci.draw_string(display(which), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, dsize(which), color)


static func tex(name: String) -> Texture2D:
	return Art.tex("ui/%s.png" % name)


## A nine-patch from the kit. `m` is the fixed border [left, top, right, bottom]; `shadow` is how
## much of the right and bottom of the picture is drop shadow, drawn outside the box.
static func patch(name: String, m: Array, content := 8, shadow := 0, tile := true) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex(name)
	sb.texture_margin_left = m[0]
	sb.texture_margin_top = m[1]
	sb.texture_margin_right = m[2] + shadow
	sb.texture_margin_bottom = m[3] + shadow
	sb.expand_margin_right = shadow
	sb.expand_margin_bottom = shadow
	sb.set_content_margin_all(content)
	if tile:
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return sb


static func panel() -> StyleBoxTexture:
	return patch("panel", [14, 14, 14, 14], 9, 3)


static func panel_small() -> StyleBoxTexture:
	return patch("panel_small", [6, 6, 6, 6], 6, 2, false)


static func box(bg: Color, border: Color, margin := 5) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_content_margin_all(margin)
	sb.anti_aliasing = false
	return sb


static func make() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = font()
	t.default_font_size = FONT_SIZE
	t.set_stylebox(&"panel", &"PanelContainer", panel())
	t.set_color(&"font_color", &"Label", CREAM)
	t.set_constant(&"line_spacing", &"Label", 1)
	var clear := StyleBoxEmpty.new()
	t.set_stylebox(&"panel", &"ItemList", clear)
	t.set_stylebox(&"focus", &"ItemList", clear)
	var sel := patch("sel", [8, 2, 14, 2], 2, 0, false)
	var sel_dim := patch("sel_dim", [8, 2, 14, 2], 2, 0, false)
	t.set_stylebox(&"selected", &"ItemList", sel_dim)
	t.set_stylebox(&"selected_focus", &"ItemList", sel)
	t.set_stylebox(&"hovered", &"ItemList", box(Color(1, 1, 1, 0.05), Color(0, 0, 0, 0), 1))
	t.set_stylebox(&"hovered_selected", &"ItemList", sel_dim)
	t.set_stylebox(&"hovered_selected_focus", &"ItemList", sel)
	t.set_stylebox(&"cursor", &"ItemList", clear)
	t.set_stylebox(&"cursor_unfocused", &"ItemList", clear)
	t.set_color(&"font_color", &"ItemList", CREAM)
	t.set_color(&"font_hovered_color", &"ItemList", CREAM)
	t.set_color(&"font_selected_color", &"ItemList", GOLD)
	t.set_color(&"font_hovered_selected_color", &"ItemList", GOLD)
	t.set_color(&"font_disabled_color", &"ItemList", Color(0.55, 0.55, 0.62, 0.7))
	t.set_color(&"guide_color", &"ItemList", Color(0.7, 0.68, 0.37, 0.14))
	t.set_constant(&"v_separation", &"ItemList", 4)
	t.set_constant(&"h_separation", &"ItemList", 5)
	# a thin brass runner for anything that scrolls
	var track := box(Color(0.03, 0.06, 0.14, 0.8), Color(0, 0, 0, 0), 0)
	track.set_border_width_all(0)
	track.content_margin_left = 2
	track.content_margin_right = 2
	var grab := box(BRASS, INK, 0)
	var grab_lit := box(GOLD, INK, 0)
	t.set_stylebox(&"scroll", &"VScrollBar", track)
	t.set_stylebox(&"scroll_focus", &"VScrollBar", track)
	t.set_stylebox(&"grabber", &"VScrollBar", grab)
	t.set_stylebox(&"grabber_highlight", &"VScrollBar", grab_lit)
	t.set_stylebox(&"grabber_pressed", &"VScrollBar", grab_lit)
	t.set_constant(&"separation", &"VBoxContainer", 3)
	t.set_constant(&"separation", &"HBoxContainer", 6)
	_theme = t
	return t


## Label with a hard 1px drop shadow, readable over the world without a panel.
static func shadowed(text := "", color := CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override(&"font_color", color)
	l.add_theme_color_override(&"font_shadow_color", INK)
	l.add_theme_constant_override(&"shadow_offset_x", 1)
	l.add_theme_constant_override(&"shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## The head of a panel, in the small display capitals.
static func heading(text := "", color := GOLD) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override(&"font", display("head"))
	l.add_theme_font_size_override(&"font_size", dsize("head"))
	l.add_theme_color_override(&"font_color", color)
	l.add_theme_color_override(&"font_shadow_color", INK)
	l.add_theme_constant_override(&"shadow_offset_x", 0)
	l.add_theme_constant_override(&"shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# ------------------------------------------------------------------ things drawn straight onto a canvas

static func text(ci: CanvasItem, at: Vector2, s: String, color := CREAM, f: Font = null) -> void:
	var use := f if f != null else font()
	ci.draw_string(use, at + Vector2.ONE, s, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, INK)
	ci.draw_string(use, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)


static func width(s: String, f: Font = null) -> float:
	return (f if f != null else font()).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x


## A key to press, drawn as a keycap with its letter on it. `at` is its top left; returns its width.
static func key(ci: CanvasItem, at: Vector2, label: String, alpha := 1.0) -> float:
	var w := maxf(13.0, width(label) + 7.0)
	ci.draw_style_box(_keycap(), Rect2(at, Vector2(w, 13)))
	if alpha < 1.0:
		ci.draw_rect(Rect2(at + Vector2(1, 1), Vector2(w - 2, 11)), Color(0.03, 0.1, 0.22, 1.0 - alpha))
	ci.draw_string(font(), at + Vector2(roundf((w - width(label)) * 0.5), 9), label, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, INK)
	return w


static var _key_box: StyleBoxTexture


static func _keycap() -> StyleBoxTexture:
	if _key_box == null:
		_key_box = patch("key", [4, 4, 4, 4], 0, 0, false)
	return _key_box


## A rule across a panel: brass thinning away to both sides of a small diamond.
static func rule(ci: CanvasItem, rect: Rect2, gem := true) -> void:
	var y := roundf(rect.position.y + rect.size.y * 0.5)
	var half := rect.size.x * 0.5
	var mid := roundf(rect.position.x + half)
	for side: float in [-1.0, 1.0]:
		var steps := 8
		for k in steps:
			var x0 := mid + side * half * (float(k) / steps)
			var x1 := mid + side * half * (float(k + 1) / steps)
			var a := 1.0 - float(k) / steps
			ci.draw_rect(Rect2(minf(x0, x1), y, absf(x1 - x0), 1), Color(BRASS, a * 0.9))
			ci.draw_rect(Rect2(minf(x0, x1), y + 1, absf(x1 - x0), 1), Color(INK, a * 0.7))
	if gem:
		ci.draw_texture(tex("diamond"), Vector2(mid - 4, y - 4))


## A three-piece frame stretched to a width: fixed ends, the middle pulled between them.
static func frame3(ci: CanvasItem, t: Texture2D, at: Vector2, w: float, cap: float) -> void:
	var h := float(t.get_height())
	var tw := float(t.get_width())
	ci.draw_texture_rect_region(t, Rect2(at, Vector2(cap, h)), Rect2(0, 0, cap, h))
	ci.draw_texture_rect_region(t, Rect2(at + Vector2(cap, 0), Vector2(maxf(0.0, w - cap * 2.0), h)), Rect2(cap, 0, tw - cap * 2.0, h))
	ci.draw_texture_rect_region(t, Rect2(at + Vector2(w - cap, 0), Vector2(cap, h)), Rect2(tw - cap, 0, cap, h))


## Hint text such as "W/S choose   E start": the keys become keycaps. Chunks are separated by
## three spaces; a chunk that does not begin with a key is left as words. Returns the size used;
## with `measure` nothing is drawn.
static func hints(ci: CanvasItem, at: Vector2, s: String, color := DIM, measure := false) -> Vector2:
	if Settings.pad:
		s = for_pad(s)
	var size := Vector2.ZERO
	var y := at.y
	for line: String in s.split("\n"):
		var x := at.x
		for chunk: String in line.split("   ", false):
			var words := chunk.strip_edges().split(" ", false)
			var first: String = words[0].trim_prefix("[").trim_suffix("]") if words.size() > 0 else ""
			var bracketed := words.size() > 0 and words[0].begins_with("[") and first.length() <= 5   # "[1]": a key, whatever it is
			var is_key := words.size() >= 2 and (bracketed or _is_keys(first))
			if is_key:
				var keys: Array = Array(first.split("/"))
				var used := 1
				while bracketed and used < words.size() - 1 and words[used].begins_with("[") and words[used].ends_with("]"):
					keys.append(words[used].trim_prefix("[").trim_suffix("]"))   # "[A] [D] move": both are keys
					used += 1
				for k: String in keys:
					if not measure:
						key(ci, Vector2(x, y), k)
					x += maxf(13.0, width(k) + 7.0) + 2.0
				x += 2.0
				var rest := " ".join(words.slice(used))
				if not measure:
					text(ci, Vector2(x, y + 10), rest, color)
				x += width(rest) + 12.0
			else:
				var plain := chunk.strip_edges()
				if not measure:
					text(ci, Vector2(x, y + 10), plain, color)
				x += width(plain) + 12.0
		size.x = maxf(size.x, x - 12.0 - at.x)
		y += 15.0
	size.y = y - at.y - 1.0
	return size


## What the menus' keys are on a controller.
const PAD_KEYS := {"W/S": "[Stick]", "A/D": "[Stick]", "E": "[A]", "Esc": "[B]", "Tab": "[RB]", "X": "[X]", "G": "[B]"}


## The same hint with a controller's buttons in place of the keyboard's keys.
static func for_pad(s: String) -> String:
	var lines := PackedStringArray()
	for line: String in s.split("\n"):
		var chunks := PackedStringArray()
		for chunk: String in line.split("   ", false):
			var words := chunk.strip_edges().split(" ", false)
			if words.size() >= 2 and PAD_KEYS.has(words[0]):
				words[0] = PAD_KEYS[words[0]]
			chunks.append(" ".join(words))
		lines.append("   ".join(chunks))
	return "\n".join(lines)


static func _is_keys(s: String) -> bool:
	for k: String in s.split("/"):
		var letter := k.length() == 1 and k.to_upper() != k.to_lower()   # a single letter, not a figure
		if not (letter or k in ["Tab", "Esc", "Shift", "Space", "Enter", "LMB", "RMB"]):
			return false
	return s != "" and s not in ["A", "I", "a"]   # words, not keys
