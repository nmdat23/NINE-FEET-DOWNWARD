extends TestCase
## Unit tests for BiomeData and ChunkLoader placement rules and ChunkStack integration.


func _dummy_chunk(units: int = 1) -> PackedScene:
	var root: LevelChunk = LevelChunk.new()
	root.height_units = units
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


func _sample_biome() -> BiomeData:
	var biome: BiomeData = BiomeData.new()
	biome.intro_chunk = _dummy_chunk(1)
	biome.transition_chunk = _dummy_chunk(1)
	biome.regular_chunks = [_dummy_chunk(1)] as Array[PackedScene]
	biome.shop_chunks = [_dummy_chunk(1)] as Array[PackedScene]
	biome.power_up_chunks = [_dummy_chunk(1)] as Array[PackedScene]
	biome.big_gem_chunks = [_dummy_chunk(1)] as Array[PackedScene]
	biome.total_middle_chunks = 12
	biome.min_power_up_gap = 5
	biome.min_big_gem_gap = 4
	biome.max_big_gem_count = 3
	return biome


func test_sequence_has_intro_middle_and_transition() -> void:
	var biome: BiomeData = _sample_biome()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var seq: Array[PackedScene] = ChunkLoader.build_sequence(biome, rng)
	check_eq(seq.size(), 14, "1 intro + 12 middle + 1 transition = 14 chunks")
	check_eq(seq[0], biome.intro_chunk, "first chunk is intro")
	check_eq(seq[-1], biome.transition_chunk, "last chunk is transition")


func test_placement_rules_hold_across_seeds() -> void:
	var biome: BiomeData = _sample_biome()
	var intro: PackedScene = biome.intro_chunk
	var transition: PackedScene = biome.transition_chunk
	var shop: PackedScene = biome.shop_chunks[0]
	var power: PackedScene = biome.power_up_chunks[0]
	var big_gem: PackedScene = biome.big_gem_chunks[0]

	for seed_val: int in range(1, 30):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_val
		var seq: Array[PackedScene] = ChunkLoader.build_sequence(biome, rng)
		var middle: Array[PackedScene] = seq.slice(1, seq.size() - 1)
		check_eq(middle.size(), 12, "seed %d has 12 middle chunks" % seed_val)

		var pu_indices: Array[int] = []
		var shop_indices: Array[int] = []
		var gem_indices: Array[int] = []
		for i: int in middle.size():
			if middle[i] == power:
				pu_indices.append(i)
			elif middle[i] == shop:
				shop_indices.append(i)
			elif middle[i] == big_gem:
				gem_indices.append(i)
			else:
				check(middle[i] != intro and middle[i] != transition, "no intro/transition in middle")

		check(pu_indices.size() >= 1 and pu_indices.size() <= 2, "seed %d has 1-2 power-ups" % seed_val)
		if pu_indices.size() == 2:
			check(pu_indices[1] - pu_indices[0] - 1 >= biome.min_power_up_gap, "seed %d respects power-up gap" % seed_val)

		check_eq(shop_indices.size(), 1, "seed %d has exactly 1 shop" % seed_val)
		if shop_indices.size() == 1:
			check(shop_indices[0] >= 6, "seed %d places shop in second half (idx %d)" % [seed_val, shop_indices[0]])

		check(gem_indices.size() <= biome.max_big_gem_count, "seed %d respects max big gem count" % seed_val)
		for g: int in range(1, gem_indices.size()):
			check(gem_indices[g] - gem_indices[g - 1] - 1 >= biome.min_big_gem_gap, "seed %d respects big gem gap" % seed_val)


func test_populate_stack_builds_chunks_and_updates_camera() -> void:
	var biome: BiomeData = _sample_biome()
	var camera: DescentCamera = DescentCamera.new()
	add_child(camera)
	var stack: ChunkStack = ChunkStack.new()
	stack.camera = camera
	add_child(stack)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	ChunkLoader.populate_stack(stack, biome, rng)

	check_eq(stack.get_child_count(), 14, "ChunkStack instantiated all 14 chunks")
	check_eq(stack.bottom_y(), 14 * 352, "bottom_y equals total height")
	check_eq(camera.limit_bottom, 14 * 352, "camera limit_bottom matches stack bottom")
