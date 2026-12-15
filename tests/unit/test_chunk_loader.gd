extends TestCase
## Unit tests for BiomeData, zone-based ChunkLoader placement rules (VS-15), and ChunkStack integration.


func _dummy_chunk(units: int = 1) -> PackedScene:
	var root: LevelChunk = LevelChunk.new()
	root.height_units = units
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


func _sample_biome() -> BiomeData:
	var biome: BiomeData = BiomeData.new()
	biome.begin_chunk = _dummy_chunk(1)
	biome.transition_chunk = _dummy_chunk(1)
	biome.zone_1_chunks = [_dummy_chunk(1), _dummy_chunk(2)] as Array[PackedScene]
	biome.zone_2_chunks = [_dummy_chunk(1), _dummy_chunk(2)] as Array[PackedScene]
	biome.zone_3_chunks = [_dummy_chunk(1), _dummy_chunk(2)] as Array[PackedScene]
	biome.shop_chunks = [_dummy_chunk(1)] as Array[PackedScene]
	biome.power_up_chunks = [_dummy_chunk(1), _dummy_chunk(1)] as Array[PackedScene]
	biome.big_gem_chunks = [_dummy_chunk(1), _dummy_chunk(1)] as Array[PackedScene]
	biome.zone_height_units = 5
	biome.big_gem_chance = 0.5
	biome.second_power_up_chance = 0.5
	return biome


func _chunk_units(scene: PackedScene) -> int:
	var node: Node = scene.instantiate()
	var units: int = (node as LevelChunk).height_units
	node.free()
	return units


func test_sequence_starts_with_begin_and_ends_with_transition() -> void:
	var biome: BiomeData = _sample_biome()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var seq: Array[PackedScene] = ChunkLoader.build_sequence(biome, rng)
	check(seq.size() >= 7, "sequence contains begin, 3 zones, required boundary rooms, and transition")
	check_eq(seq[0], biome.begin_chunk, "first chunk is begin_chunk")
	check_eq(seq[-1], biome.transition_chunk, "last chunk is transition_chunk")


func test_zone_rules_and_boundaries_hold_across_seeds() -> void:
	var biome: BiomeData = _sample_biome()

	for seed_val: int in range(1, 30):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_val
		var seq: Array[PackedScene] = ChunkLoader.build_sequence(biome, rng)

		# No two identical chunks placed back-to-back.
		for i: int in range(1, seq.size()):
			check(seq[i] != seq[i - 1], "seed %d has no consecutive duplicate chunks at %d" % [seed_val, i])

		var middle: Array[PackedScene] = seq.slice(1, seq.size() - 1)
		var z1_units: int = 0
		var z2_units: int = 0
		var z3_units: int = 0
		var pu_count: int = 0
		var shop_count: int = 0
		var gem_count: int = 0
		var first_pu_idx: int = -1
		var shop_idx: int = -1

		for i: int in middle.size():
			var scene: PackedScene = middle[i]
			if biome.zone_1_chunks.has(scene):
				z1_units += _chunk_units(scene)
				check_eq(pu_count, 0, "seed %d places Zone 1 before first power-up" % seed_val)
			elif biome.zone_2_chunks.has(scene):
				z2_units += _chunk_units(scene)
				check(pu_count >= 1, "seed %d places Zone 2 after first power-up" % seed_val)
				check_eq(shop_count, 0, "seed %d places Zone 2 before shop" % seed_val)
			elif biome.zone_3_chunks.has(scene):
				z3_units += _chunk_units(scene)
				check_eq(shop_count, 1, "seed %d places Zone 3 after shop" % seed_val)
			elif biome.power_up_chunks.has(scene):
				if pu_count == 0:
					first_pu_idx = i
				pu_count += 1
			elif biome.shop_chunks.has(scene):
				shop_idx = i
				shop_count += 1
			elif biome.big_gem_chunks.has(scene):
				gem_count += 1

		check(z1_units >= biome.zone_height_units, "seed %d Zone 1 reaches target height (%d)" % [seed_val, z1_units])
		check(z2_units >= biome.zone_height_units, "seed %d Zone 2 reaches target height (%d)" % [seed_val, z2_units])
		check(z3_units >= biome.zone_height_units, "seed %d Zone 3 reaches target height (%d)" % [seed_val, z3_units])
		check(pu_count >= 1 and pu_count <= 2, "seed %d has 1 or 2 power-up rooms" % seed_val)
		check_eq(shop_count, 1, "seed %d has exactly 1 shop room" % seed_val)
		check(gem_count <= 3, "seed %d has at most 3 big gem rooms" % seed_val)
		check(first_pu_idx < shop_idx, "seed %d places first power-up before shop" % seed_val)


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

	var expected_height: int = 0
	for child: Node in stack.get_children():
		expected_height += (child as LevelChunk).height_px()

	check(stack.get_child_count() > 0, "ChunkStack instantiated chunks")
	check_eq(stack.bottom_y(), expected_height, "bottom_y equals total height")
	check_eq(camera.limit_bottom, expected_height, "camera limit_bottom matches stack bottom")
