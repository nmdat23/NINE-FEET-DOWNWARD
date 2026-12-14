extends TestCase
## VS-30: TerrainArt picks the atlas tile of each solid cell from its neighbours
## (docs/art/style_guide.md section 5), and ChunkStack applies it to the whole stack.

const ATLAS: Texture2D = preload("res://assets/tilesets/upper_caverns.png")
const GREY_BOX: TileSet = preload("res://resources/tilesets/grey_box.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BIOME: BiomeData = preload("res://resources/biomes/upper_caverns.tres")
const ROCK: Vector2i = Vector2i(0, 0)
const LEDGE: Vector2i = Vector2i(1, 0)
const ROWS: int = LevelChunk.ROWS_PER_UNIT


func _solid(cells: Array[Vector2i]) -> Dictionary[Vector2i, bool]:
	var out: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		out[cell] = true
	return out


## A one-unit chunk with both walls and the given extra cells.
func _chunk_scene(extra: Array[Vector2i], tile: Vector2i = ROCK) -> PackedScene:
	var root: LevelChunk = LevelChunk.new()
	var terrain: TileMapLayer = TileMapLayer.new()
	terrain.name = "Terrain"
	terrain.tile_set = GREY_BOX
	root.add_child(terrain)
	terrain.owner = root
	for row: int in ROWS:
		terrain.set_cell(Vector2i(0, row), 0, ROCK)
		terrain.set_cell(Vector2i(LevelChunk.COLUMNS - 1, row), 0, ROCK)
	for cell: Vector2i in extra:
		terrain.set_cell(cell, 0, tile)
	var enemies: Node2D = Node2D.new()
	enemies.name = "Enemies"
	root.add_child(enemies)
	enemies.owner = root
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


func _stack(scenes: Array[PackedScene], atlas: Texture2D = ATLAS) -> ChunkStack:
	var stack: ChunkStack = ChunkStack.new()
	stack.chunks = scenes
	stack.tileset_atlas = atlas
	add_child(stack)
	return stack


func _art(stack: ChunkStack, index: int) -> TerrainArt:
	return stack.get_child(index).get_node_or_null("TerrainArt") as TerrainArt


func test_each_neighbour_combination_has_its_own_tile() -> void:
	# [above, right, below, left] are solid -> atlas cell, as in the style guide table.
	var cases: Array[Array] = [
		[false, true, true, false, Vector2i(0, 0), "top left corner"],
		[false, true, true, true, Vector2i(1, 0), "top"],
		[false, false, true, true, Vector2i(2, 0), "top right corner"],
		[false, false, true, false, Vector2i(3, 0), "column top"],
		[true, true, true, false, Vector2i(0, 1), "left edge"],
		[true, true, true, true, Vector2i(1, 1), "inside"],
		[true, false, true, true, Vector2i(2, 1), "right edge"],
		[true, false, true, false, Vector2i(3, 1), "column body"],
		[true, true, false, false, Vector2i(0, 2), "bottom left corner"],
		[true, true, false, true, Vector2i(1, 2), "bottom"],
		[true, false, false, true, Vector2i(2, 2), "bottom right corner"],
		[true, false, false, false, Vector2i(3, 2), "column foot"],
		[false, true, false, false, Vector2i(0, 3), "thin platform, left end"],
		[false, true, false, true, Vector2i(1, 3), "thin platform, middle"],
		[false, false, false, true, Vector2i(2, 3), "thin platform, right end"],
		[false, false, false, false, Vector2i(3, 3), "single block"],
	]
	var cell: Vector2i = Vector2i(5, 5)
	var sides: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	for case: Array in cases:
		var cells: Array[Vector2i] = [cell]
		for i: int in sides.size():
			if case[i]:
				cells.append(cell + sides[i])
		check_eq(TerrainArt.tile_for(_solid(cells), cell), case[4], str(case[5]))


func test_an_open_diagonal_between_two_solid_sides_gets_an_inner_corner() -> void:
	var cell: Vector2i = Vector2i(5, 5)
	var block: Array[Vector2i] = []
	for x: int in range(4, 7):
		for y: int in range(4, 7):
			block.append(Vector2i(x, y))
	check_eq(TerrainArt.inner_corners_for(_solid(block), cell), [] as Array[Vector2i], "no corner when every diagonal is solid")
	var diagonals: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]
	for i: int in diagonals.size():
		var open: Dictionary[Vector2i, bool] = _solid(block)
		open.erase(cell + diagonals[i])
		check_eq(TerrainArt.inner_corners_for(open, cell), [Vector2i(i, 4)] as Array[Vector2i], "open diagonal %s" % diagonals[i])


func test_an_outer_corner_has_no_inner_corner() -> void:
	var cell: Vector2i = Vector2i(5, 5)
	var solid: Dictionary[Vector2i, bool] = _solid([cell, cell + Vector2i.RIGHT, cell + Vector2i.DOWN, cell + Vector2i(1, 1)] as Array[Vector2i])
	check_eq(TerrainArt.inner_corners_for(solid, cell), [] as Array[Vector2i], "the open sides already draw their own edges")


func test_outside_the_well_counts_as_rock() -> void:
	var wall: Array[Vector2i] = [Vector2i(0, 4), Vector2i(0, 5), Vector2i(0, 6)]
	check_eq(TerrainArt.tile_for(_solid(wall), Vector2i(0, 5)), Vector2i(2, 1), "the left wall only shows its right edge")
	var right: int = LevelChunk.COLUMNS - 1
	wall = [Vector2i(right, 4), Vector2i(right, 5), Vector2i(right, 6)]
	check_eq(TerrainArt.tile_for(_solid(wall), Vector2i(right, 5)), Vector2i(0, 1), "the right wall only shows its left edge")


func test_walls_have_no_seam_between_chunks_or_at_the_ends() -> void:
	var plain: PackedScene = _chunk_scene([])
	var stack: ChunkStack = _stack([plain, plain] as Array[PackedScene])
	for index: int in 2:
		var art: TerrainArt = _art(stack, index)
		check(art != null, "chunk %d has TerrainArt" % index)
		if art == null:
			return
		for row: int in [0, ROWS - 1]:
			check_eq(art.tiles.get(Vector2i(0, row)), Vector2i(2, 1), "chunk %d row %d is plain wall" % [index, row])


func test_a_block_across_two_chunks_is_drawn_as_one() -> void:
	var upper: PackedScene = _chunk_scene([Vector2i(5, ROWS - 1)] as Array[Vector2i])
	var lower: PackedScene = _chunk_scene([Vector2i(5, 0)] as Array[Vector2i])
	var stack: ChunkStack = _stack([upper, lower] as Array[PackedScene])
	check_eq(_art(stack, 0).tiles.get(Vector2i(5, ROWS - 1)), Vector2i(3, 0), "top half in the upper chunk")
	check_eq(_art(stack, 1).tiles.get(Vector2i(5, 0)), Vector2i(3, 2), "bottom half in the lower chunk")


func test_ledge_tiles_are_drawn_like_rock() -> void:
	var stack: ChunkStack = _stack([_chunk_scene([Vector2i(6, 10)] as Array[Vector2i], LEDGE)] as Array[PackedScene])
	check_eq(_art(stack, 0).tiles.get(Vector2i(6, 10)), Vector2i(3, 3), "a lone ledge is a single block")


func test_art_replaces_the_grey_boxes_and_stays_behind_the_enemies() -> void:
	var stack: ChunkStack = _stack([_chunk_scene([])] as Array[PackedScene])
	var chunk: Node = stack.get_child(0)
	check(not (chunk.get_node("Terrain") as TileMapLayer).visible, "the grey boxes are hidden")
	check(_art(stack, 0).get_index() < chunk.get_node("Enemies").get_index(), "art is drawn before the enemies")


func test_without_an_atlas_the_grey_boxes_stay() -> void:
	var stack: ChunkStack = _stack([_chunk_scene([])] as Array[PackedScene], null)
	check((stack.get_child(0).get_node("Terrain") as TileMapLayer).visible, "grey boxes are visible")
	check(_art(stack, 0) == null, "no art node")


func test_the_player_still_lands_on_hidden_terrain() -> void:
	var floor_cells: Array[Vector2i] = []
	for x: int in range(1, LevelChunk.COLUMNS - 1):
		floor_cells.append(Vector2i(x, 10))
	_stack([_chunk_scene(floor_cells)] as Array[PackedScene])
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(112, 100)
	add_child(player)
	for i: int in 60:
		await get_tree().physics_frame
	check(player.is_on_floor(), "the player stands on the floor")
	check(player.global_position.y < 160.0, "the player is above the floor: y = %f" % player.global_position.y)


func test_the_biome_hands_its_atlas_to_the_stack() -> void:
	var stack: ChunkStack = ChunkStack.new()
	add_child(stack)
	ChunkLoader.populate_stack(stack, BIOME)
	check_eq(stack.tileset_atlas, ATLAS, "upper_caverns.tres uses upper_caverns.png")
	for index: int in stack.get_child_count():
		check(_art(stack, index) != null, "%s has TerrainArt" % stack.get_child(index).name)


## Contract with the Artist: 4 x 5 tiles of 16 px.
func test_the_atlas_has_the_agreed_size() -> void:
	check_eq(ATLAS.get_size(), Vector2(64, 80), "16 tiles and 4 inner corners")
