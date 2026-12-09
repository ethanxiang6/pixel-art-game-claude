class_name AssetGenerator
extends RefCounted
## Builds every texture, the font and the talk blip in code. Nothing is loaded from disk.
## Results are cached, so each asset is created once per run.
## Sprite legend: '#' white, '0' opaque black, '.' transparent.

const WHITE := Color.WHITE
const BLACK := Color.BLACK
const CLEAR := Color(0, 0, 0, 0)
const TILE := 16

const PLAYER_ROWS := [
	"................",
	"....########....",
	"...##########...",
	"...##########...",
	"...##0####0##...",
	"...##########...",
	"....########....",
	"......####......",
	"..############..",
	"..############..",
	"..#0000000000#..",
	"..############..",
	"....########....",
	"....###..###....",
	"....###..###....",
	"...####..####...",
]

const NPC_ROWS := [
	"................",
	".....######.....",
	"....########....",
	"...##########...",
	"...#00####00#...",
	"...#00####00#...",
	"...##########...",
	"...####00####...",
	"...##########...",
	"...##########...",
	"...##########...",
	"...##########...",
	"...##########...",
	"...##########...",
	"...###.##.###...",
	"...##..##..##...",
]

const FLOOR_DOTS := [Vector2i(3, 3), Vector2i(11, 6), Vector2i(6, 11), Vector2i(13, 13)]

## Ids passed to get_texture(). "tiles" is a 2-tile atlas: floor, then wall.
const TEXTURE_IDS := ["player", "npc", "floor", "wall", "tiles"]

static var _textures := {}
static var _font: FontFile
static var _blip: AudioStreamWAV


static func get_texture(id: String) -> ImageTexture:
	if not _textures.has(id):
		_textures[id] = ImageTexture.create_from_image(_make_image(id))
	return _textures[id]


static func get_font() -> FontFile:
	if _font == null:
		_font = PixelFont.build()
	return _font


## Short square-wave beep played per typed character.
static func get_blip() -> AudioStreamWAV:
	if _blip == null:
		var rate := 22050
		var count := int(rate * 0.04)
		var data := PackedByteArray()
		data.resize(count * 2)
		for i in count:
			var polarity := 1 if (i % 37) < 18 else -1
			var envelope := 1.0 - float(i) / count
			data.encode_s16(i * 2, int(polarity * 7000 * envelope))
		_blip = AudioStreamWAV.new()
		_blip.format = AudioStreamWAV.FORMAT_16_BITS
		_blip.mix_rate = rate
		_blip.data = data
	return _blip


## Optional: writes every texture as a PNG so you can inspect the art.
static func save_all(dir := "user://generated") -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	for id in TEXTURE_IDS:
		get_texture(id).get_image().save_png("%s/%s.png" % [dir, id])


static func _make_image(id: String) -> Image:
	match id:
		"player": return _from_rows(PLAYER_ROWS)
		"npc": return _from_rows(NPC_ROWS)
		"floor": return _make_floor()
		"wall": return _make_wall()
		"tiles": return _make_atlas([_make_floor(), _make_wall()])
	push_error("AssetGenerator: unknown texture '%s'" % id)
	return _blank(TILE, TILE, CLEAR)


static func _blank(w: int, h: int, color: Color) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return img


static func _from_rows(rows: Array) -> Image:
	var img := _blank(rows[0].length(), rows.size(), CLEAR)
	for y in rows.size():
		for x in rows[y].length():
			match rows[y][x]:
				"#": img.set_pixel(x, y, WHITE)
				"0": img.set_pixel(x, y, BLACK)
	return img


static func _make_floor() -> Image:
	var img := _blank(TILE, TILE, BLACK)
	for p in FLOOR_DOTS:
		img.set_pixelv(p, WHITE)
	return img


## White bricks (8x4) separated by black mortar, odd courses shifted by half a brick.
static func _make_wall() -> Image:
	var img := _blank(TILE, TILE, WHITE)
	for y in TILE:
		var course := y / 4
		for x in TILE:
			var offset := 4 if course % 2 == 1 else 0
			if y % 4 == 3 or (x + offset) % 8 == 7:
				img.set_pixel(x, y, BLACK)
	return img


static func _make_atlas(tiles: Array) -> Image:
	var img := _blank(TILE * tiles.size(), TILE, BLACK)
	for i in tiles.size():
		img.blit_rect(tiles[i], Rect2i(0, 0, TILE, TILE), Vector2i(i * TILE, 0))
	return img
