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
	biome.min_special_rooms_per_zone = 2
	biome.max_special_rooms_per_zone = 3
	biome.max_big_gems_per_zone = 2
	biome.shop_chance = 0.5
	biome.big_gem_chance = 0.5
	biome.z1_power_up_chance = 0.35
	biome.z2_power_up_chance_missed = 0.60
	biome.z3_power_up_chance_missed = 0.85
	biome.power_up_chance_cooldown = 0.05
	return biome


func _chunk_units(scene: PackedScene) -> int:
	var node: Node = scene.instantiate()
	var units: int = (node as LevelChunk).height_units
	node.free()
	return units


func _special_type_of(biome: BiomeData, scene: PackedScene) -> StringName:
	if biome.shop_chunks.has(scene):
		return &"shop"
	if biome.power_up_chunks.has(scene):
		return &"power_up"
	if biome.big_gem_chunks.has(scene):
		return &"big_gem"
	return &""


func _count_specials(biome: BiomeData, scenes: Array[PackedScene]) -> Dictionary:
	var counts: Dictionary = {&"power_up": 0, &"shop": 0, &"big_gem": 0}
	for scene: PackedScene in scenes:
		var room_type: StringName = _special_type_of(biome, scene)
		if room_type != &"":
			counts[room_type] = int(counts[room_type]) + 1
	return counts


func _check_zone_invariants(
	biome: BiomeData,
	zone_seq: Array[PackedScene],
	pool: Array[PackedScene],
	label: String
) -> void:
	var units: int = 0
	for i: int in range(1, zone_seq.size()):
		check(zone_seq[i] != zone_seq[i - 1], "%s has no consecutive duplicate scene at %d" % [label, i])
		var curr_type: StringName = _special_type_of(biome, zone_seq[i])
		var prev_type: StringName = _special_type_of(biome, zone_seq[i - 1])
		if curr_type != &"":
			check(curr_type != prev_type, "%s has no adjacent %s rooms at %d" % [label, curr_type, i])

	for scene: PackedScene in zone_seq:
		if pool.has(scene):
			units += _chunk_units(scene)

	var counts: Dictionary = _count_specials(biome, zone_seq)
	var pu_count: int = int(counts[&"power_up"])
	var shop_count: int = int(counts[&"shop"])
	var gem_count: int = int(counts[&"big_gem"])
	var total_special: int = pu_count + shop_count + gem_count

	check(units >= biome.zone_height_units, "%s reaches target height (%d)" % [label, units])
	check(pu_count <= 1, "%s has at most 1 power-up room" % label)
	check(shop_count <= 1, "%s has at most 1 shop room" % label)
	check(gem_count <= biome.max_big_gems_per_zone, "%s respects max_big_gems_per_zone" % label)
	check(
		total_special >= biome.min_special_rooms_per_zone and total_special <= biome.max_special_rooms_per_zone,
		"%s special room count (%d) is in [%d, %d]" % [
			label, total_special, biome.min_special_rooms_per_zone, biome.max_special_rooms_per_zone
		]
	)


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

		check_eq(seq[0], biome.begin_chunk, "seed %d starts with begin_chunk" % seed_val)
		check_eq(seq[-1], biome.transition_chunk, "seed %d ends with transition_chunk" % seed_val)

		# No two identical chunks placed back-to-back across the whole sequence.
		for i: int in range(1, seq.size()):
			check(seq[i] != seq[i - 1], "seed %d has no consecutive duplicate chunks at %d" % [seed_val, i])

		var middle: Array[PackedScene] = seq.slice(1, seq.size() - 1)
		var zone_phase: int = 1
		var z1_units: int = 0
		var z2_units: int = 0
		var z3_units: int = 0

		for scene: PackedScene in middle:
			check(scene != biome.begin_chunk and scene != biome.transition_chunk, "seed %d keeps begin/transition out of middle" % seed_val)
			if biome.zone_1_chunks.has(scene):
				check_eq(zone_phase, 1, "seed %d keeps Zone 1 chunks before Zone 2/3" % seed_val)
				z1_units += _chunk_units(scene)
			elif biome.zone_2_chunks.has(scene):
				check(zone_phase <= 2, "seed %d keeps Zone 2 chunks before Zone 3" % seed_val)
				zone_phase = 2
				z2_units += _chunk_units(scene)
			elif biome.zone_3_chunks.has(scene):
				zone_phase = 3
				z3_units += _chunk_units(scene)

		var counts: Dictionary = _count_specials(biome, middle)
		var pu_count: int = int(counts[&"power_up"])
		var shop_count: int = int(counts[&"shop"])
		var gem_count: int = int(counts[&"big_gem"])
		var total_special: int = pu_count + shop_count + gem_count
		var min_total: int = biome.min_special_rooms_per_zone * ChunkLoader.ZONE_COUNT
		var max_total: int = biome.max_special_rooms_per_zone * ChunkLoader.ZONE_COUNT

		check(z1_units >= biome.zone_height_units, "seed %d Zone 1 reaches target height (%d)" % [seed_val, z1_units])
		check(z2_units >= biome.zone_height_units, "seed %d Zone 2 reaches target height (%d)" % [seed_val, z2_units])
		check(z3_units >= biome.zone_height_units, "seed %d Zone 3 reaches target height (%d)" % [seed_val, z3_units])
		check(pu_count <= ChunkLoader.ZONE_COUNT, "seed %d has at most 1 power-up per zone" % seed_val)
		check(shop_count <= ChunkLoader.ZONE_COUNT, "seed %d has at most 1 shop per zone" % seed_val)
		check(gem_count <= biome.max_big_gems_per_zone * ChunkLoader.ZONE_COUNT, "seed %d respects big gem cap across zones" % seed_val)
		check(
			total_special >= min_total and total_special <= max_total,
			"seed %d total special rooms (%d) in [%d, %d]" % [seed_val, total_special, min_total, max_total]
		)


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
		var spawned_pu: bool = false

		var z1: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 1, rng, null, spawned_pu)
		check_eq(z1[0], biome.begin_chunk, "seed %d zone 1 starts with begin_chunk" % seed_val)
		for scene: PackedScene in z1:
			check(not biome.zone_2_chunks.has(scene) and not biome.zone_3_chunks.has(scene), "seed %d zone 1 excludes later zones" % seed_val)
			check(scene != biome.transition_chunk, "seed %d zone 1 excludes transition" % seed_val)
			if biome.power_up_chunks.has(scene):
				spawned_pu = true
		_check_zone_invariants(biome, z1, biome.zone_1_chunks, "seed %d zone 1" % seed_val)

		var z2: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 2, rng, z1[-1], spawned_pu)
		check(z2[0] != z1[-1], "seed %d zone 2 does not repeat last chunk of zone 1" % seed_val)
		for scene: PackedScene in z2:
			check(scene != biome.begin_chunk and scene != biome.transition_chunk, "seed %d zone 2 excludes begin and transition" % seed_val)
			check(not biome.zone_1_chunks.has(scene) and not biome.zone_3_chunks.has(scene), "seed %d zone 2 excludes other zones" % seed_val)
			if biome.power_up_chunks.has(scene):
				spawned_pu = true
		_check_zone_invariants(biome, z2, biome.zone_2_chunks, "seed %d zone 2" % seed_val)

		var z3: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 3, rng, z2[-1], spawned_pu)
		check(z3[0] != z2[-1], "seed %d zone 3 does not repeat last chunk of zone 2" % seed_val)
		check_eq(z3[-1], biome.transition_chunk, "seed %d zone 3 ends with transition_chunk" % seed_val)
		for scene: PackedScene in z3:
			check(not biome.zone_1_chunks.has(scene) and not biome.zone_2_chunks.has(scene), "seed %d zone 3 excludes earlier zones" % seed_val)
			check(scene != biome.begin_chunk, "seed %d zone 3 excludes begin_chunk" % seed_val)
		_check_zone_invariants(biome, z3, biome.zone_3_chunks, "seed %d zone 3" % seed_val)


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


func test_min_and_max_special_rooms_are_enforced() -> void:
	# Case 1: all rolls succeed (1 PU + 1 Shop + 2 BigGem = 4) -> clamped down to max (3).
	var full_biome: BiomeData = _sample_biome()
	full_biome.min_special_rooms_per_zone = 2
	full_biome.max_special_rooms_per_zone = 3
	full_biome.max_big_gems_per_zone = 2
	full_biome.z1_power_up_chance = 1.0
	full_biome.shop_chance = 1.0
	full_biome.big_gem_chance = 1.0

	# Case 2: all rolls fail (0) -> overridden up to min (2) without forcing PowerUp.
	var empty_biome: BiomeData = _sample_biome()
	empty_biome.min_special_rooms_per_zone = 2
	empty_biome.max_special_rooms_per_zone = 3
	empty_biome.max_big_gems_per_zone = 2
	empty_biome.z1_power_up_chance = 0.0
	empty_biome.shop_chance = 0.0
	empty_biome.big_gem_chance = 0.0

	for seed_val: int in range(1, 30):
		var rng_full: RandomNumberGenerator = RandomNumberGenerator.new()
		rng_full.seed = seed_val
		var seq_full: Array[PackedScene] = ChunkLoader.build_zone_sequence(full_biome, 1, rng_full)
		var c_full: Dictionary = _count_specials(full_biome, seq_full)
		var total_full: int = int(c_full[&"power_up"]) + int(c_full[&"shop"]) + int(c_full[&"big_gem"])
		check_eq(total_full, 3, "seed %d clamps 4 rolled specials down to max (3)" % seed_val)

		var rng_empty: RandomNumberGenerator = RandomNumberGenerator.new()
		rng_empty.seed = seed_val
		var seq_empty: Array[PackedScene] = ChunkLoader.build_zone_sequence(empty_biome, 1, rng_empty)
		var c_empty: Dictionary = _count_specials(empty_biome, seq_empty)
		var total_empty: int = int(c_empty[&"power_up"]) + int(c_empty[&"shop"]) + int(c_empty[&"big_gem"])
		check_eq(total_empty, 2, "seed %d overrides 0 rolled specials up to min (2)" % seed_val)
		check_eq(int(c_empty[&"power_up"]), 0, "seed %d fills min from Shop/BigGem without forcing PowerUp" % seed_val)


func test_special_rooms_of_same_type_are_not_adjacent() -> void:
	var biome: BiomeData = _sample_biome()
	biome.z1_power_up_chance = 0.0
	biome.shop_chance = 1.0
	biome.big_gem_chance = 1.0
	biome.max_big_gems_per_zone = 2
	biome.min_special_rooms_per_zone = 2
	biome.max_special_rooms_per_zone = 3

	for seed_val: int in range(1, 40):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_val
		var z1: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 1, rng)
		var counts: Dictionary = _count_specials(biome, z1)
		check_eq(int(counts[&"big_gem"]), 2, "seed %d spawns 2 distinct big gem rooms" % seed_val)

		for i: int in range(1, z1.size()):
			check(z1[i] != z1[i - 1], "seed %d has no duplicate scene at %d" % [seed_val, i])
			var curr_type: StringName = _special_type_of(biome, z1[i])
			var prev_type: StringName = _special_type_of(biome, z1[i - 1])
			if curr_type != &"":
				check(curr_type != prev_type, "seed %d separates adjacent %s rooms at %d" % [seed_val, curr_type, i])


func test_special_room_does_not_repeat_zone_end_scene() -> void:
	var biome: BiomeData = _sample_biome()
	var shared_shop: PackedScene = biome.shop_chunks[0]
	var shared_gem: PackedScene = biome.big_gem_chunks[0]
	biome.zone_1_begin_chunk = _dummy_chunk(1)
	biome.zone_1_end_chunk = shared_shop
	biome.zone_2_end_chunk = shared_gem
	biome.big_gem_chunks = [shared_gem] as Array[PackedScene]
	biome.shop_chance = 1.0
	biome.big_gem_chance = 1.0
	biome.z1_power_up_chance = 0.0
	biome.z2_power_up_chance_missed = 0.0
	biome.min_special_rooms_per_zone = 2
	biome.max_special_rooms_per_zone = 3
	biome.max_big_gems_per_zone = 2

	for seed_val: int in range(1, 30):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_val

		var z1: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 1, rng)
		var z1_interior: Array[PackedScene] = z1.slice(1, z1.size() - 1)
		check_eq(z1[-1], shared_shop, "seed %d Z1 ends with zone_1_end_chunk" % seed_val)
		check(z1_interior.has(shared_shop), "seed %d Z1 actually spawned the shop room" % seed_val)
		check(z1[-2] != z1[-1], "seed %d Z1 shop does not sit directly before identical zone_1_end_chunk" % seed_val)

		var z2: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 2, rng)
		var z2_interior: Array[PackedScene] = z2.slice(0, z2.size() - 1)
		check_eq(z2[-1], shared_gem, "seed %d Z2 ends with zone_2_end_chunk" % seed_val)
		check(z2_interior.has(shared_gem), "seed %d Z2 actually spawned big gem rooms" % seed_val)
		check(z2[-2] != z2[-1], "seed %d Z2 big gem does not sit directly before identical zone_2_end_chunk" % seed_val)


func test_power_up_cooldown_applies_across_zones() -> void:
	var biome: BiomeData = _sample_biome()
	biome.z1_power_up_chance = 0.0
	biome.z2_power_up_chance_missed = 1.0
	biome.z3_power_up_chance_missed = 1.0
	biome.power_up_chance_cooldown = 0.0
	biome.shop_chance = 0.0
	biome.big_gem_chance = 0.0
	biome.min_special_rooms_per_zone = 2
	biome.max_special_rooms_per_zone = 3
	biome.max_big_gems_per_zone = 2

	for seed_val: int in range(1, 20):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_val

		var z2_missed: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 2, rng, null, false)
		check_eq(int(_count_specials(biome, z2_missed)[&"power_up"]), 1, "seed %d Z2 uses missed chance when none spawned" % seed_val)

		var z2_cooldown: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 2, rng, null, true)
		check_eq(int(_count_specials(biome, z2_cooldown)[&"power_up"]), 0, "seed %d Z2 respects cooldown chance" % seed_val)

		var z3_cooldown: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 3, rng, null, true)
		check_eq(int(_count_specials(biome, z3_cooldown)[&"power_up"]), 0, "seed %d Z3 respects cooldown chance" % seed_val)

		var full: Array[PackedScene] = ChunkLoader.build_sequence(biome, rng)
		check_eq(int(_count_specials(biome, full)[&"power_up"]), 1, "seed %d full sequence spawns PowerUp in Z2 then cools down in Z3" % seed_val)


func test_room_chance_scale_scales_power_up_and_shop_only() -> void:
	var biome: BiomeData = _sample_biome()
	# Disable min/max clamping so raw roll scaling is isolated.
	biome.min_special_rooms_per_zone = 0
	biome.max_special_rooms_per_zone = 4
	biome.max_big_gems_per_zone = 2
	biome.z1_power_up_chance = 1.0
	biome.shop_chance = 1.0
	biome.big_gem_chance = 1.0

	for seed_val: int in range(1, 20):
		var rng_zero: RandomNumberGenerator = RandomNumberGenerator.new()
		rng_zero.seed = seed_val
		var z1_zero: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 1, rng_zero, null, false, 0.0)
		var c_zero: Dictionary = _count_specials(biome, z1_zero)
		check_eq(int(c_zero[&"power_up"]), 0, "seed %d scale 0.0 removes power-up" % seed_val)
		check_eq(int(c_zero[&"shop"]), 0, "seed %d scale 0.0 removes shop" % seed_val)
		check_eq(int(c_zero[&"big_gem"]), 2, "seed %d scale 0.0 keeps big gem chance unscaled" % seed_val)

	var pu_hits: int = 0
	var shop_hits: int = 0
	var gem_hits: int = 0
	var trials: int = 200
	for seed_val: int in range(1, trials + 1):
		var rng_half: RandomNumberGenerator = RandomNumberGenerator.new()
		rng_half.seed = seed_val
		var z1_half: Array[PackedScene] = ChunkLoader.build_zone_sequence(biome, 1, rng_half, null, false, 0.5)
		var c_half: Dictionary = _count_specials(biome, z1_half)
		pu_hits += int(c_half[&"power_up"])
		shop_hits += int(c_half[&"shop"])
		gem_hits += int(c_half[&"big_gem"])

	check(pu_hits > 0 and pu_hits < trials, "scale 0.5 reduces power-up frequency (%d/%d)" % [pu_hits, trials])
	check(shop_hits > 0 and shop_hits < trials, "scale 0.5 reduces shop frequency (%d/%d)" % [shop_hits, trials])
	check_eq(gem_hits, trials * 2, "scale 0.5 leaves big gem rooms unscaled")

	var seq_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	seq_rng.seed = 77
	var full_zero: Array[PackedScene] = ChunkLoader.build_sequence(biome, seq_rng, 0.0)
	var c_full_zero: Dictionary = _count_specials(biome, full_zero)
	check_eq(int(c_full_zero[&"power_up"]), 0, "build_sequence forwards scale 0.0 to power-up")
	check_eq(int(c_full_zero[&"shop"]), 0, "build_sequence forwards scale 0.0 to shop")
	check_eq(int(c_full_zero[&"big_gem"]), 6, "build_sequence leaves all 3 zones of big gems unscaled")
