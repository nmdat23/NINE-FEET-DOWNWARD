class_name ChunkStack
extends Node2D
## Builds the level by stacking hand-made chunks in the order of `chunks` (FP-16, TDD 7).
##
## Attach it to `World/LevelChunks` and fill `chunks` from top to bottom. Chunk n sits at
## x 0 and at the summed `height_px()` of the chunks above it, so the player falls
## out of one into the empty entry rows of the next (level_metrics.md 6.3). It also sets the camera's bottom limit
## to the bottom of the last chunk. In game.tscn the list is empty: ChunkLoader fills it each run.
## With a `tileset_atlas` it also covers each chunk's grey-box `Terrain` with TerrainArt (VS-30).
## It does not check the chunk standard: test_chunk_standard.gd does.

## Chunk scenes from top to bottom. Each root must be a LevelChunk.
@export var chunks: Array[PackedScene] = []
## Camera whose `limit_bottom` is set to the bottom of the stack. Optional.
@export var camera: Camera2D
## Biome tileset drawn over the grey boxes (TDD 7, Terrain art). None keeps the grey boxes.
@export var tileset_atlas: Texture2D

## Chance that a gem block (`Breakable.random_gems`) keeps its gems when the level is built. The
## others become blocks without gems. 1 keeps them all. A proposal for the Lead (GDD 3.5).
@export_range(0.0, 1.0) var gem_block_chance: float = 0.6
## Dice for the gem blocks. Null = a fresh, randomized one on each build. Tests set a seed.
var rng: RandomNumberGenerator

var _bottom: int = 0


func _ready() -> void:
	build()


## (Re)builds the stack from `chunks`. Bad entries are skipped with an error.
func build() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	var loaded: Array[LevelChunk] = []
	for scene: PackedScene in chunks:
		if scene == null:
			push_error("ChunkStack: empty entry in the chunk list")
			continue
		var node: Node = scene.instantiate()
		var chunk: LevelChunk = node as LevelChunk
		if chunk == null:
			push_error("ChunkStack: %s is not a LevelChunk" % scene.resource_path)
			node.free()
			continue
		loaded.append(chunk)
	var heights: Array[int] = []
	for chunk: LevelChunk in loaded:
		heights.append(chunk.height_px())
	var offsets: Array[int] = stack_offsets(heights)
	for i: int in loaded.size():
		loaded[i].position = Vector2(0.0, float(offsets[i]))
		add_child(loaded[i])
	_roll_gem_blocks(loaded)
	if tileset_atlas != null:
		_add_terrain_art(loaded)
	_bottom = 0
	if not loaded.is_empty():
		_bottom = offsets[-1] + heights[-1]
	if camera != null and _bottom > 0:
		camera.limit_bottom = _bottom


## Each gem block with `random_gems` keeps its gems with chance `gem_block_chance`, otherwise it
## becomes a block without gems. A chunk with a big gem marker is a reward room and keeps all of its blocks.
func _roll_gem_blocks(loaded: Array[LevelChunk]) -> void:
	if gem_block_chance >= 1.0:
		return
	var dice: RandomNumberGenerator = rng
	if dice == null:
		dice = RandomNumberGenerator.new()
		dice.randomize()
	for chunk: LevelChunk in loaded:
		var holder: Node = chunk.get_node_or_null("Breakables")
		if holder == null or is_reward_room(chunk):
			continue
		for child: Node in holder.get_children():
			var block: Breakable = child as Breakable
			if block != null and block.random_gems and dice.randf() >= gem_block_chance:
				block.remove_gems()


## True if the chunk has a big gem marker: a child of `Markers` whose name starts with `BigGem`
## (`BigGem`, `BigGem1`, `BigGem2` for a room with two veins).
static func is_reward_room(chunk: LevelChunk) -> bool:
	var markers: Node = chunk.get_node_or_null("Markers")
	if markers == null:
		return false
	for marker: Node in markers.get_children():
		if String(marker.name).begins_with("BigGem"):
			return true
	return false


## Bottom edge of the last chunk in px, 0 when there are no chunks.
func bottom_y() -> int:
	return _bottom


## Top y of each chunk when stacked from y = 0, given the chunk heights from top to bottom.
static func stack_offsets(heights: Array[int]) -> Array[int]:
	var offsets: Array[int] = []
	var y: int = 0
	for height: int in heights:
		offsets.append(y)
		y += height
	return offsets


## Reads the terrain of the whole stack first, because the tiles at the edge of a chunk
## depend on the chunk above or below it.
func _add_terrain_art(loaded: Array[LevelChunk]) -> void:
	var solid: Dictionary[Vector2i, bool] = {}
	var rows: int = 0
	for chunk: LevelChunk in loaded:
		var terrain: TileMapLayer = _terrain_of(chunk)
		if terrain != null:
			for cell: Vector2i in terrain.get_used_cells():
				solid[cell + Vector2i(0, rows)] = true
		rows += chunk.height_units * LevelChunk.ROWS_PER_UNIT
	# The rock goes on past both ends of the stack, so the walls are not capped there.
	for column: int in LevelChunk.COLUMNS:
		if solid.has(Vector2i(column, 0)):
			solid[Vector2i(column, -1)] = true
		if solid.has(Vector2i(column, rows - 1)):
			solid[Vector2i(column, rows)] = true
	var first_row: int = 0
	for chunk: LevelChunk in loaded:
		var terrain: TileMapLayer = _terrain_of(chunk)
		if terrain != null:
			var art: TerrainArt = TerrainArt.new()
			art.name = "TerrainArt"
			art.setup(tileset_atlas, terrain.get_used_cells(), solid, first_row)
			chunk.add_child(art)
			# Same place in the draw order as the grey boxes it replaces.
			chunk.move_child(art, terrain.get_index() + 1)
			terrain.visible = false
		first_row += chunk.height_units * LevelChunk.ROWS_PER_UNIT


func _terrain_of(chunk: LevelChunk) -> TileMapLayer:
	return chunk.get_node_or_null("Terrain") as TileMapLayer
