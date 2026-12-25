class_name ChunkLoader
extends RefCounted
## Generates an ordered list of chunk scenes for a BiomeData resource by zone (VS-15, TDD 7).

const ZONE_COUNT: int = 3


## Returns the configured begin chunk for `zone_index` (Zone 1 falls back to `biome.begin_chunk`).
static func begin_chunk_for_zone(biome: BiomeData, zone_index: int) -> PackedScene:
	if biome == null:
		return null
	match zone_index:
		1:
			return biome.zone_1_begin_chunk if biome.zone_1_begin_chunk != null else biome.begin_chunk
		2:
			return biome.zone_2_begin_chunk
		3:
			return biome.zone_3_begin_chunk
	return null


## Returns the configured end chunk for `zone_index` (Zone 3 falls back to `biome.transition_chunk`).
static func end_chunk_for_zone(biome: BiomeData, zone_index: int) -> PackedScene:
	if biome == null:
		return null
	match zone_index:
		1:
			return biome.zone_1_end_chunk
		2:
			return biome.zone_2_end_chunk
		3:
			return biome.zone_3_end_chunk if biome.zone_3_end_chunk != null else biome.transition_chunk
	return null


## Generates the chunk sequence for a single zone (1..ZONE_COUNT).
## Pass `spawned_mid_power_up_in_run` to apply the dynamic PowerUp chance across zones.
## `room_chance_scale` multiplies the chance of power-up rooms and shops (big gem rooms are not scaled).
static func build_zone_sequence(
	biome: BiomeData,
	zone_index: int,
	rng: RandomNumberGenerator = null,
	previous_chunk: PackedScene = null,
	spawned_mid_power_up_in_run: bool = false,
	room_chance_scale: float = 1.0
) -> Array[PackedScene]:
	if biome == null:
		return []
	if zone_index < 1 or zone_index > ZONE_COUNT:
		push_error("ChunkLoader: invalid zone_index %d (expected 1..%d)" % [zone_index, ZONE_COUNT])
		return []

	var generator: RandomNumberGenerator = rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		generator.randomize()

	var zone_begin: PackedScene = begin_chunk_for_zone(biome, zone_index)
	var zone_end: PackedScene = end_chunk_for_zone(biome, zone_index)
	var effective_previous: PackedScene = zone_begin if zone_begin != null else previous_chunk

	var pool: Array[PackedScene] = _pool_for_zone(biome, zone_index)
	var working: Array[Dictionary] = []
	var last_picked: PackedScene = effective_previous
	var current_units: int = 0

	# 1. Pick regular chunks until target zone height is reached (no consecutive duplicate scenes).
	if _has_valid_scene(pool) and biome.zone_height_units > 0:
		while current_units < biome.zone_height_units:
			var chosen: PackedScene = _pick_no_repeat(pool, generator, last_picked)
			if chosen == null:
				break
			working.append({"type": &"regular", "scene": chosen})
			last_picked = chosen
			current_units += _get_chunk_units(chosen)

	# 2. Roll special rooms and clamp count into [min_special, max_special].
	var specials: Array[Dictionary] = _build_special_plan(
		biome, generator, spawned_mid_power_up_in_run, zone_index, room_chance_scale
	)

	# 3. Insert special rooms respecting preferred range and no adjacent duplicate type/scene.
	_insert_specials(working, specials, effective_previous, zone_end, generator)

	# 4. Assemble final sequence for this zone.
	var out: Array[PackedScene] = []
	if zone_begin != null:
		out.append(zone_begin)
	for entry: Dictionary in working:
		var scene: PackedScene = entry["scene"] as PackedScene
		if scene != null:
			out.append(scene)
	if zone_end != null:
		out.append(zone_end)
	return out


## Builds all zones in order (each zone wrapped by its own begin/end chunks).
## `room_chance_scale` multiplies the chance of power-up rooms and shops (a class that finds them
## rarely passes less than 1.0). Big gem rooms are not scaled.
static func build_sequence(
	biome: BiomeData,
	rng: RandomNumberGenerator = null,
	room_chance_scale: float = 1.0
) -> Array[PackedScene]:
	if biome == null:
		return []
	var generator: RandomNumberGenerator = rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		generator.randomize()

	var out: Array[PackedScene] = []
	var last_picked: PackedScene = null
	var spawned_mid_power_up: bool = false

	for zone_index: int in range(1, ZONE_COUNT + 1):
		var zone_chunks: Array[PackedScene] = build_zone_sequence(
			biome, zone_index, generator, last_picked, spawned_mid_power_up, room_chance_scale
		)
		if zone_chunks.is_empty():
			continue
		if not spawned_mid_power_up:
			for scene: PackedScene in zone_chunks:
				if biome.power_up_chunks.has(scene):
					spawned_mid_power_up = true
					break
		out.append_array(zone_chunks)
		last_picked = zone_chunks[-1]
	return out


## Rebuilds `stack` with a single zone sequence.
static func populate_zone(
	stack: ChunkStack,
	biome: BiomeData,
	zone_index: int,
	rng: RandomNumberGenerator = null,
	previous_chunk: PackedScene = null,
	spawned_mid_power_up_in_run: bool = false,
	room_chance_scale: float = 1.0
) -> void:
	if stack == null or biome == null:
		return
	stack.chunks = build_zone_sequence(
		biome, zone_index, rng, previous_chunk, spawned_mid_power_up_in_run, room_chance_scale
	)
	stack.tileset_atlas = biome.tileset_atlas
	stack.build()


## Rebuilds `stack` with a complete multi-zone biome sequence.
static func populate_stack(
	stack: ChunkStack,
	biome: BiomeData,
	rng: RandomNumberGenerator = null,
	room_chance_scale: float = 1.0
) -> void:
	if stack == null or biome == null:
		return
	stack.chunks = build_sequence(biome, rng, room_chance_scale)
	stack.tileset_atlas = biome.tileset_atlas
	stack.build()


static func _pool_for_zone(biome: BiomeData, zone_index: int) -> Array[PackedScene]:
	match zone_index:
		1:
			return biome.zone_1_chunks
		2:
			return biome.zone_2_chunks
		3:
			return biome.zone_3_chunks
	return []


static func _build_special_plan(
	biome: BiomeData,
	rng: RandomNumberGenerator,
	spawned_mid_power_up_in_run: bool,
	zone_index: int,
	room_chance_scale: float = 1.0
) -> Array[Dictionary]:
	var selected: Array[Dictionary] = []
	var counts: Dictionary = {&"power_up": 0, &"shop": 0, &"big_gem": 0}
	var max_gems: int = maxi(biome.max_big_gems_per_zone, 0)

	# PowerUp (max 1)
	var pu_scene: PackedScene = _pick_random(biome.power_up_chunks, rng)
	if pu_scene != null:
		var pu_chance: float = _power_up_chance_for_zone(biome, zone_index, spawned_mid_power_up_in_run) * room_chance_scale
		if rng.randf() < pu_chance:
			selected.append({"type": &"power_up", "scene": pu_scene})
			counts[&"power_up"] = 1

	# Shop (max 1)
	var shop_scene: PackedScene = _pick_random(biome.shop_chunks, rng)
	if shop_scene != null and rng.randf() < biome.shop_chance * room_chance_scale:
		selected.append({"type": &"shop", "scene": shop_scene})
		counts[&"shop"] = 1

	# BigGem (max max_big_gems_per_zone; not scaled by room_chance_scale)
	if _has_valid_scene(biome.big_gem_chunks):
		var last_gem: PackedScene = null
		for _i: int in max_gems:
			if rng.randf() < biome.big_gem_chance:
				var gem_scene: PackedScene = _pick_no_repeat(biome.big_gem_chunks, rng, last_gem)
				if gem_scene != null:
					selected.append({"type": &"big_gem", "scene": gem_scene})
					counts[&"big_gem"] = int(counts[&"big_gem"]) + 1
					last_gem = gem_scene

	var min_special: int = maxi(biome.min_special_rooms_per_zone, 0)
	var max_special: int = maxi(biome.max_special_rooms_per_zone, min_special)

	# Over max -> randomly drop until count equals max_special.
	while selected.size() > max_special:
		var drop_idx: int = rng.randi_range(0, selected.size() - 1)
		var dropped_type: StringName = selected[drop_idx]["type"] as StringName
		counts[dropped_type] = int(counts[dropped_type]) - 1
		selected.remove_at(drop_idx)

	# Under min -> override and add from remaining available types.
	var safety: int = 0
	while selected.size() < min_special and safety < 16:
		safety += 1
		var candidates: Array[StringName] = []
		if _has_valid_scene(biome.shop_chunks) and int(counts[&"shop"]) < 1:
			candidates.append(&"shop")
		if _has_valid_scene(biome.big_gem_chunks) and int(counts[&"big_gem"]) < max_gems:
			candidates.append(&"big_gem")
		# Only force PowerUp when Shop/BigGem slots are exhausted (preserves PowerUp cooldown).
		if (
			candidates.is_empty()
			and _has_valid_scene(biome.power_up_chunks)
			and int(counts[&"power_up"]) < 1
		):
			candidates.append(&"power_up")
		if candidates.is_empty():
			break

		var chosen_type: StringName = candidates[rng.randi_range(0, candidates.size() - 1)]
		var scene: PackedScene = _pick_scene_for_type(biome, chosen_type, selected, rng)
		if scene == null:
			break
		selected.append({"type": chosen_type, "scene": scene})
		counts[chosen_type] = int(counts[chosen_type]) + 1

	return selected


static func _insert_specials(
	working: Array[Dictionary],
	specials: Array[Dictionary],
	previous_chunk: PackedScene,
	next_chunk: PackedScene,
	rng: RandomNumberGenerator
) -> void:
	# Insertion order: Shop (second half) -> PowerUp (middle) -> BigGem (anywhere).
	var ordered: Array[Dictionary] = []
	for t: StringName in [&"shop", &"power_up", &"big_gem"]:
		for item: Dictionary in specials:
			if item["type"] == t:
				ordered.append(item)

	for item: Dictionary in ordered:
		var item_type: StringName = item["type"] as StringName
		var item_scene: PackedScene = item["scene"] as PackedScene
		var size: int = working.size()
		var min_idx: int = 0
		var max_idx: int = size

		if item_type == &"shop":
			min_idx = int(ceil(float(size) / 2.0))
		elif item_type == &"power_up" and size >= 2:
			min_idx = 1
			max_idx = size - 1

		var idx: int = _find_valid_insert_index(
			working, item_type, item_scene, min_idx, max_idx, previous_chunk, next_chunk, rng
		)
		if idx == -1:
			idx = _find_valid_insert_index(
				working, item_type, item_scene, 0, size, previous_chunk, next_chunk, rng
			)
		if idx == -1:
			idx = _find_valid_insert_index(
				working, &"", item_scene, 0, size, previous_chunk, next_chunk, rng
			)
		if idx == -1:
			idx = size
		working.insert(idx, item)


static func _find_valid_insert_index(
	working: Array[Dictionary],
	item_type: StringName,
	item_scene: PackedScene,
	min_idx: int,
	max_idx: int,
	previous_chunk: PackedScene,
	next_chunk: PackedScene,
	rng: RandomNumberGenerator
) -> int:
	var candidates: Array[int] = []
	for idx: int in range(min_idx, max_idx + 1):
		var left_scene: PackedScene = previous_chunk if idx == 0 else (working[idx - 1]["scene"] as PackedScene)
		var left_type: StringName = &"" if idx == 0 else (working[idx - 1]["type"] as StringName)
		var right_scene: PackedScene = next_chunk if idx >= working.size() else (working[idx]["scene"] as PackedScene)
		var right_type: StringName = &"" if idx >= working.size() else (working[idx]["type"] as StringName)

		if item_scene != null and (left_scene == item_scene or right_scene == item_scene):
			continue
		if item_type != &"" and (left_type == item_type or right_type == item_type):
			continue
		candidates.append(idx)

	if candidates.is_empty():
		return -1
	return candidates[rng.randi_range(0, candidates.size() - 1)]


static func _power_up_chance_for_zone(biome: BiomeData, zone_index: int, already_spawned: bool) -> float:
	if already_spawned:
		return biome.power_up_chance_cooldown
	match zone_index:
		1:
			return biome.z1_power_up_chance
		2:
			return biome.z2_power_up_chance_missed
		_:
			return biome.z3_power_up_chance_missed


static func _pick_scene_for_type(
	biome: BiomeData,
	room_type: StringName,
	existing: Array[Dictionary],
	rng: RandomNumberGenerator
) -> PackedScene:
	match room_type:
		&"shop":
			return _pick_random(biome.shop_chunks, rng)
		&"power_up":
			return _pick_random(biome.power_up_chunks, rng)
		&"big_gem":
			var last_gem: PackedScene = null
			for entry: Dictionary in existing:
				if entry["type"] == &"big_gem":
					last_gem = entry["scene"] as PackedScene
			return _pick_no_repeat(biome.big_gem_chunks, rng, last_gem)
	return null


static func _has_valid_scene(pool: Array[PackedScene]) -> bool:
	for scene: PackedScene in pool:
		if scene != null:
			return true
	return false


static func _pick_random(pool: Array[PackedScene], rng: RandomNumberGenerator) -> PackedScene:
	var valid: Array[PackedScene] = []
	for scene: PackedScene in pool:
		if scene != null:
			valid.append(scene)
	if valid.is_empty():
		return null
	return valid[rng.randi_range(0, valid.size() - 1)]


static func _pick_no_repeat(
	pool: Array[PackedScene],
	rng: RandomNumberGenerator,
	forbidden: PackedScene
) -> PackedScene:
	var valid: Array[PackedScene] = []
	var candidates: Array[PackedScene] = []
	for scene: PackedScene in pool:
		if scene == null:
			continue
		valid.append(scene)
		if scene != forbidden:
			candidates.append(scene)
	if not candidates.is_empty():
		return candidates[rng.randi_range(0, candidates.size() - 1)]
	if not valid.is_empty():
		return valid[rng.randi_range(0, valid.size() - 1)]
	return null


static func _get_chunk_units(scene: PackedScene) -> int:
	if scene == null:
		return 1
	var instance: Node = scene.instantiate()
	var units: int = 1
	if instance is LevelChunk:
		units = maxi((instance as LevelChunk).height_units, 1)
	instance.free()
	return units
