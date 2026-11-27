extends TestCase
## FP-02: placeholder tileset. Every tile is solid on the `world` layer so
## Level Designers can paint chunks now and swap the art in Phase 2.

const TILESET_PATH: String = "res://resources/tilesets/grey_box.tres"
const TILES: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]


func test_tileset_is_16_px_on_world_layer() -> void:
	var tile_set: TileSet = load(TILESET_PATH) as TileSet
	check(tile_set != null, "grey_box.tres loads as a TileSet")
	if tile_set == null:
		return
	check_eq(tile_set.tile_size, Vector2i(16, 16), "16 px tiles")
	check_eq(tile_set.get_physics_layers_count(), 1, "one physics layer")
	check_eq(tile_set.get_physics_layer_collision_layer(0), 1, "collides as layer 1 (world)")
	check_eq(tile_set.get_physics_layer_collision_mask(0), 0, "terrain detects nothing")


func test_every_tile_has_a_full_collision_square() -> void:
	var tile_set: TileSet = load(TILESET_PATH) as TileSet
	if tile_set == null:
		check(false, "grey_box.tres loads")
		return
	var source: TileSetAtlasSource = tile_set.get_source(0) as TileSetAtlasSource
	check(source != null, "source 0 is an atlas")
	if source == null:
		return
	check_eq(source.get_tiles_count(), 3, "rock, ledge, breakable_marker")
	for coords: Vector2i in TILES:
		check(source.has_tile(coords), "tile %s exists" % coords)
		if not source.has_tile(coords):
			continue
		var data: TileData = source.get_tile_data(coords, 0)
		check_eq(data.get_collision_polygons_count(0), 1, "tile %s has one polygon" % coords)
		var points: PackedVector2Array = data.get_collision_polygon_points(0, 0)
		var box: Rect2 = Rect2(points[0], Vector2.ZERO)
		for point: Vector2 in points:
			box = box.expand(point)
		check_eq(box, Rect2(-8, -8, 16, 16), "tile %s collision covers the whole tile" % coords)
