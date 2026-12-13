class_name ChunkStack
extends Node2D
## Builds the level by stacking hand-made chunks in the order of `chunks` (FP-16, TDD 7).
##
## Attach it to `World/LevelChunks` and fill `chunks` from top to bottom. Chunk n sits at
## x 0 and at the summed `height_px()` of the chunks above it, so the player falls
## out of one into the empty entry rows of the next (level_metrics.md 6.3). It also sets the camera's bottom limit
## to the bottom of the last chunk. In game.tscn the list is empty: ChunkLoader fills it each run.
## It does not look inside a chunk: the chunk standard is checked by test_chunk_standard.gd.

## Chunk scenes from top to bottom. Each root must be a LevelChunk.
@export var chunks: Array[PackedScene] = []
## Camera whose `limit_bottom` is set to the bottom of the stack. Optional.
@export var camera: Camera2D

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
	_bottom = 0
	if not loaded.is_empty():
		_bottom = offsets[-1] + heights[-1]
	if camera != null and _bottom > 0:
		camera.limit_bottom = _bottom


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
