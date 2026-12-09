extends Node2D
## One 20x15-tile room (exactly one screen). Builds its TileSet from generated art.

const TILE := 16
const FLOOR_TILE := Vector2i(0, 0)
const WALL_TILE := Vector2i(1, 0)

## '#' wall, '.' floor
const ROOM := [
	"####################",
	"#..................#",
	"#..................#",
	"#......####........#",
	"#......####........#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#..................#",
	"####################",
]

@onready var _tiles: TileMapLayer = $Tiles
@onready var _player: Player = $Entities/Player
@onready var _dialogue: DialogueBox = $DialogueBox


func _ready() -> void:
	if OS.is_debug_build():
		AssetGenerator.save_all()
	_tiles.tile_set = _build_tile_set()
	_build_room()
	_dialogue.started.connect(func(): _player.frozen = true)
	_dialogue.finished.connect(func(): _player.frozen = false)
	for node in get_tree().get_nodes_in_group("interactable"):
		node.dialogue_requested.connect(_dialogue.start)


func _build_tile_set() -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE, TILE)
	tile_set.add_physics_layer()
	tile_set.set_physics_layer_collision_layer(0, 1)  # "solid"
	tile_set.set_physics_layer_collision_mask(0, 0)

	var source := TileSetAtlasSource.new()
	source.texture = AssetGenerator.get_texture("tiles")
	source.texture_region_size = Vector2i(TILE, TILE)
	tile_set.add_source(source, 0)
	source.create_tile(FLOOR_TILE)
	source.create_tile(WALL_TILE)

	var half := TILE / 2.0
	var wall_data := source.get_tile_data(WALL_TILE, 0)
	wall_data.add_collision_polygon(0)
	wall_data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half),
	]))
	return tile_set


func _build_room() -> void:
	for y in ROOM.size():
		for x in ROOM[y].length():
			var atlas_coords := WALL_TILE if ROOM[y][x] == "#" else FLOOR_TILE
			_tiles.set_cell(Vector2i(x, y), 0, atlas_coords)
