extends TestCase
## FP-16: ChunkStack stacks chunks in a fixed order by LevelChunk.height_px() (TDD 7)
## and sets the camera's bottom limit from the stack.

const TEMPLATE: PackedScene = preload("res://scenes/levels/chunk_template.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const UNIT_PX: int = 352


## A bare chunk of `units` height units, packed as a scene.
func _chunk_scene(units: int) -> PackedScene:
	var root: LevelChunk = LevelChunk.new()
	root.height_units = units
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


func _loader(scenes: Array[PackedScene]) -> ChunkStack:
	var loader: ChunkStack = ChunkStack.new()
	loader.chunks = scenes
	add_child(loader)
	return loader


func test_stack_offsets_add_up_heights_from_the_top() -> void:
	check_eq(ChunkStack.stack_offsets([352, 704, 352] as Array[int]), [0, 352, 1056] as Array[int], "each chunk starts below the ones above")
	check_eq(ChunkStack.stack_offsets([] as Array[int]), [] as Array[int], "no chunks, no offsets")


func test_chunks_are_stacked_in_the_given_order() -> void:
	var two_units: PackedScene = _chunk_scene(2)
	var scenes: Array[PackedScene] = [TEMPLATE, two_units, TEMPLATE]
	var loader: ChunkStack = _loader(scenes)
	check_eq(loader.get_child_count(), 3, "one node per chunk")
	var expected_y: Array[float] = [0.0, 352.0, 1056.0]
	for i: int in loader.get_child_count():
		var chunk: LevelChunk = loader.get_child(i) as LevelChunk
		check_eq(chunk.position, Vector2(0.0, expected_y[i]), "chunk %d is at x 0 and the summed height" % i)
	check_eq((loader.get_child(1) as LevelChunk).height_units, 2, "the second node is the two-unit chunk, so the order is kept")


func test_bottom_is_the_sum_of_heights() -> void:
	var scenes: Array[PackedScene] = [TEMPLATE, _chunk_scene(2), TEMPLATE]
	var loader: ChunkStack = _loader(scenes)
	check_eq(loader.bottom_y(), 4 * UNIT_PX, "4 height units in total")


func test_camera_bottom_limit_follows_the_stack() -> void:
	var camera: DescentCamera = DescentCamera.new()
	add_child(camera)
	var loader: ChunkStack = ChunkStack.new()
	loader.chunks = [TEMPLATE, TEMPLATE] as Array[PackedScene]
	loader.camera = camera
	add_child(loader)
	check_eq(camera.limit_bottom, 2 * UNIT_PX, "camera stops at the bottom of the last chunk")


func test_no_chunks_leaves_the_camera_alone() -> void:
	var camera: DescentCamera = DescentCamera.new()
	add_child(camera)
	var before: int = camera.limit_bottom
	var loader: ChunkStack = ChunkStack.new()
	loader.camera = camera
	add_child(loader)
	check_eq(loader.get_child_count(), 0, "nothing to load")
	check_eq(camera.limit_bottom, before, "an empty list does not squash the camera limit to 0")


func test_building_again_does_not_duplicate_chunks() -> void:
	var loader: ChunkStack = _loader([TEMPLATE, TEMPLATE] as Array[PackedScene])
	loader.build()
	check_eq(loader.get_child_count(), 2, "still two chunks after a rebuild")
	check_eq(loader.bottom_y(), 2 * UNIT_PX, "same bottom")


func test_a_scene_that_is_not_a_chunk_is_skipped_with_an_error() -> void:
	var plain: Node2D = Node2D.new()
	var plain_scene: PackedScene = PackedScene.new()
	plain_scene.pack(plain)
	plain.free()
	expect_error("is not a LevelChunk")
	var loader: ChunkStack = _loader([TEMPLATE, plain_scene, TEMPLATE] as Array[PackedScene])
	check_eq(loader.get_child_count(), 2, "the bad scene is skipped")
	check_eq((loader.get_child(1) as LevelChunk).position.y, float(UNIT_PX), "the next chunk closes the gap")


func test_an_empty_list_entry_is_skipped_with_an_error() -> void:
	expect_error("empty entry")
	var loader: ChunkStack = _loader([TEMPLATE, null] as Array[PackedScene])
	check_eq(loader.get_child_count(), 1, "the null entry is skipped")


func test_player_falls_from_one_chunk_into_the_next() -> void:
	# The exit hole of chunk n lines up with the entry of chunk n + 1 (level_metrics 6.3).
	_loader([TEMPLATE, TEMPLATE] as Array[PackedScene])
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(40, 20)
	add_child(player)
	for i: int in 120:
		await get_tree().physics_frame
	check(player.global_position.y > UNIT_PX + 16.0, "the player passed through the exit hole into the second chunk: y = %f" % player.global_position.y)
