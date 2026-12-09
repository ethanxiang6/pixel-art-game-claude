class_name Tiles
## Builds one TileSet per region from the generated 16px strips (assets/sprites/tiles_<region>.png).
## Tile order matches SheetMeta.REGIONS.tiles.

const SIZE := 16
const TOP := 0
const TOP_L := 1
const TOP_R := 2
const TOP_LR := 3
const FILL_A := 4
const FILL_B := 5
const WALL_L := 6
const WALL_R := 7
const STONE_TOP := 8
const STONE := 9
const PLAT := 10
const PLAT_L := 11
const PLAT_R := 12
const WATER_TOP := 13
const WATER := 14
const COBBLE := 15
const COUNT := 16

const WORLD_LAYER := 1
const PLATFORM_LAYER := 128

static var _sets := {}


static func tileset(region: String) -> TileSet:
	if _sets.has(region):
		return _sets[region]
	var ts := TileSet.new()
	ts.tile_size = Vector2i(SIZE, SIZE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, WORLD_LAYER)
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(1, PLATFORM_LAYER)
	ts.set_physics_layer_collision_mask(1, 0)
	var src := TileSetAtlasSource.new()
	src.texture = Art.tex("tiles_%s.png" % region)
	src.texture_region_size = Vector2i(SIZE, SIZE)
	ts.add_source(src, 0)
	var h := SIZE * 0.5
	var full := PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)])
	var thin := PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, -h + 4), Vector2(-h, -h + 4)])
	for i in COUNT:
		var at := Vector2i(i, 0)
		src.create_tile(at)
		var td := src.get_tile_data(at, 0)
		if i in [PLAT, PLAT_L, PLAT_R]:
			td.add_collision_polygon(1)
			td.set_collision_polygon_points(1, 0, thin)
			td.set_collision_polygon_one_way(1, 0, true)
		elif i != WATER and i != WATER_TOP:
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, full)
	_sets[region] = ts
	return ts
