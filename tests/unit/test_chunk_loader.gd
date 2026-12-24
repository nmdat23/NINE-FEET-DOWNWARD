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

func test_build_zone_sequence_splits_biome_into_three_zones() -> void:
	var biome: BiomeData = _sample_biome()

	for seed_val: int in range(1, 20):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_val

		var z1: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 1, rng)
		check_eq(z1[0], biome.begin_chunk, "seed %d zone 1 starts with begin_chunk" % seed_val)
		check(biome.power_up_chunks.has(z1[-1]), "seed %d zone 1 ends with power-up" % seed_val)
		var z1_units: int = 0
		for scene: PackedScene in z1:
			check(not biome.zone_2_chunks.has(scene) and not biome.zone_3_chunks.has(scene), "seed %d zone 1 excludes later zones" % seed_val)
			check(not biome.shop_chunks.has(scene) and scene != biome.transition_chunk, "seed %d zone 1 excludes shop and transition" % seed_val)
			if biome.zone_1_chunks.has(scene):
				z1_units += _chunk_units(scene)
		check(z1_units >= biome.zone_height_units, "seed %d zone 1 meets target height" % seed_val)

		var z2: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 2, rng, z1[-1])
		var z2_units: int = 0
		var shop_count: int = 0
		var pu_count: int = 0
		for scene: PackedScene in z2:
			check(scene != biome.begin_chunk and scene != biome.transition_chunk, "seed %d zone 2 excludes begin and transition" % seed_val)
			check(not biome.zone_1_chunks.has(scene) and not biome.zone_3_chunks.has(scene), "seed %d zone 2 excludes other zones" % seed_val)
			if biome.zone_2_chunks.has(scene):
				z2_units += _chunk_units(scene)
			elif biome.shop_chunks.has(scene):
				shop_count += 1
			elif biome.power_up_chunks.has(scene):
				pu_count += 1
		check(z2_units >= biome.zone_height_units, "seed %d zone 2 meets target height" % seed_val)
		check_eq(shop_count, 1, "seed %d zone 2 has exactly 1 shop" % seed_val)
		check(pu_count <= 1, "seed %d zone 2 has at most 1 optional power-up" % seed_val)

		var z3: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 3, rng, z2[-1])
		check_eq(z3[-1], biome.transition_chunk, "seed %d zone 3 ends with transition_chunk" % seed_val)
		var z3_units: int = 0
		for scene: PackedScene in z3:
			check(not biome.zone_1_chunks.has(scene) and not biome.zone_2_chunks.has(scene), "seed %d zone 3 excludes earlier zones" % seed_val)
			check(not biome.shop_chunks.has(scene) and not biome.power_up_chunks.has(scene), "seed %d zone 3 excludes shop and power-up" % seed_val)
			if biome.zone_3_chunks.has(scene):
				z3_units += _chunk_units(scene)
		check(z3_units >= biome.zone_height_units, "seed %d zone 3 meets target height" % seed_val)


func test_populate_zone_rebuilds_stack_for_single_zone() -> void:
	var biome: BiomeData = _sample_biome()
	var camera: DescentCamera = DescentCamera.new()
	add_child(camera)
	var stack: ChunkStack = ChunkStack.new()
	stack.camera = camera
	add_child(stack)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	ChunkLoader.populate_zone(stack, biome, 2, rng)

	var expected_height: int = 0
	for child: Node in stack.get_children():
		expected_height += (child as LevelChunk).height_px()

	check(stack.get_child_count() > 0, "ChunkStack built zone 2")
	check_eq(stack.bottom_y(), expected_height, "zone 2 bottom_y matches height")
	check_eq(camera.limit_bottom, expected_height, "camera limit_bottom matches zone 2")

func test_each_zone_uses_its_own_begin_and_end_chunks() -> void:
	var biome: BiomeData = _sample_biome()
	biome.zone_1_begin_chunk = _dummy_chunk(1)
	biome.zone_1_end_chunk = _dummy_chunk(1)
	biome.zone_2_begin_chunk = _dummy_chunk(1)
	biome.zone_2_end_chunk = _dummy_chunk(1)
	biome.zone_3_begin_chunk = _dummy_chunk(1)
	biome.zone_3_end_chunk = _dummy_chunk(1)

	for seed_val: int in range(1, 20):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_val

		var z1: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 1, rng)
		check_eq(z1[0], biome.zone_1_begin_chunk, "seed %d Z1 starts with z1_begin" % seed_val)
		check_eq(z1[-1], biome.zone_1_end_chunk, "seed %d Z1 ends with z1_end" % seed_val)

		var z2: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 2, rng, z1[-1])
		check_eq(z2[0], biome.zone_2_begin_chunk, "seed %d Z2 starts with z2_begin" % seed_val)
		check_eq(z2[-1], biome.zone_2_end_chunk, "seed %d Z2 ends with z2_end" % seed_val)

		var z3: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 3, rng, z2[-1])
		check_eq(z3[0], biome.zone_3_begin_chunk, "seed %d Z3 starts with z3_begin" % seed_val)
		check_eq(z3[-1], biome.zone_3_end_chunk, "seed %d Z3 ends with z3_end" % seed_val)

	var seq_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	seq_rng.seed = 99
	var full: Array[PackedScene] = ChunkLoader.build_sequence(biome, seq_rng)
	check_eq(full[0], biome.zone_1_begin_chunk, "full sequence starts with z1_begin")
	check_eq(full[-1], biome.zone_3_end_chunk, "full sequence ends with z3_end")
	check(full.has(biome.zone_1_end_chunk) and full.has(biome.zone_2_begin_chunk), "full sequence includes Z1->Z2 join")
	check(full.has(biome.zone_2_end_chunk) and full.has(biome.zone_3_begin_chunk), "full sequence includes Z2->Z3 join")
	check(not full.has(biome.begin_chunk) and not full.has(biome.transition_chunk), "zone fields override legacy begin/transition")


func test_zone_boundaries_fall_back_to_legacy_begin_and_transition() -> void:
	var biome: BiomeData = _sample_biome()
	biome.zone_1_begin_chunk = null
	biome.zone_1_end_chunk = null
	biome.zone_2_begin_chunk = null
	biome.zone_2_end_chunk = null
	biome.zone_3_begin_chunk = null
	biome.zone_3_end_chunk = null

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var z1: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 1, rng)
	var z2: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 2, rng, z1[-1])
	var z3: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 3, rng, z2[-1])

	check_eq(z1[0], biome.begin_chunk, "Z1 falls back to begin_chunk")
	check(z1[-1] != biome.transition_chunk, "Z1 does not append transition_chunk")
	check(z2[0] != biome.begin_chunk and z2[-1] != biome.transition_chunk, "Z2 has no legacy boundary")
	check(z3[0] != biome.begin_chunk, "Z3 does not prepend begin_chunk")
	check_eq(z3[-1], biome.transition_chunk, "Z3 falls back to transition_chunk")
