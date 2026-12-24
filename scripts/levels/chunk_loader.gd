class_name ChunkLoader
extends RefCounted
## Generates an ordered list of chunk scenes for a BiomeData resource by zone (VS-15, TDD 7).


## Picks a complete chunk sequence (begin, 3 height-measured zones with boundary rooms, transition).
## `room_chance_scale` multiplies the chance of power-up rooms and shops (a class that finds them
## rarely passes less than 1.0). Big gem rooms are not scaled.
static func build_sequence(biome: BiomeData, rng: RandomNumberGenerator = null,
		room_chance_scale: float = 1.0) -> Array[PackedScene]:
	if biome == null:
		return []
	var generator: RandomNumberGenerator = rng
	if generator == null:
		generator = RandomNumberGenerator.new()
		generator.randomize()

	var out: Array[PackedScene] = []
	var last_picked: PackedScene = null

	# 0. Begin chunk (intro)
	if biome.begin_chunk != null:
		out.append(biome.begin_chunk)
		last_picked = biome.begin_chunk

	# Boundary after intro: Big Gem (50%)
	last_picked = _maybe_append_special(out, biome.big_gem_chunks, biome.big_gem_chance, generator, last_picked)

	# 1. Zone 1
	last_picked = _append_zone(out, biome.zone_1_chunks, biome.zone_height_units, generator, last_picked)

	# Boundary after Zone 1: Big Gem (50%) -> Power-up (100%)
	last_picked = _maybe_append_special(out, biome.big_gem_chunks, biome.big_gem_chance, generator, last_picked)
	last_picked = _maybe_append_special(out, biome.power_up_chunks, 1.0 * room_chance_scale, generator, last_picked)

	# 2. Zone 2
	last_picked = _append_zone(out, biome.zone_2_chunks, biome.zone_height_units, generator, last_picked)

	# Boundary after Zone 2: Big Gem (50%) -> Shop (100%) -> Second Power-up (50%)
	last_picked = _maybe_append_special(out, biome.big_gem_chunks, biome.big_gem_chance, generator, last_picked)
	last_picked = _maybe_append_special(out, biome.shop_chunks, 1.0 * room_chance_scale, generator, last_picked)
	last_picked = _maybe_append_special(out, biome.power_up_chunks, biome.second_power_up_chance * room_chance_scale, generator, last_picked)

	# 3. Zone 3
	last_picked = _append_zone(out, biome.zone_3_chunks, biome.zone_height_units, generator, last_picked)

	# 4. Transition chunk (end)
	if biome.transition_chunk != null:
		out.append(biome.transition_chunk)

	return out


## Generates a biome sequence and rebuilds `stack` in place.
static func populate_stack(stack: ChunkStack, biome: BiomeData, rng: RandomNumberGenerator = null,
		room_chance_scale: float = 1.0) -> void:
	if stack == null or biome == null:
		return
	stack.chunks = build_sequence(biome, rng, room_chance_scale)
	stack.tileset_atlas = biome.tileset_atlas
	stack.build()


static func _append_zone(
	out: Array[PackedScene],
	pool: Array[PackedScene],
	target_units: int,
	rng: RandomNumberGenerator,
	last_picked: PackedScene
) -> PackedScene:
	if pool.is_empty() or target_units <= 0:
		return last_picked

	var current_units: int = 0
	var previous: PackedScene = last_picked
	while current_units < target_units:
		var chosen: PackedScene = _pick_no_repeat(pool, rng, previous)
		if chosen == null:
			break
		out.append(chosen)
		previous = chosen
		current_units += _get_chunk_units(chosen)
	return previous


static func _maybe_append_special(
	out: Array[PackedScene],
	pool: Array[PackedScene],
	chance: float,
	rng: RandomNumberGenerator,
	last_picked: PackedScene
) -> PackedScene:
	if pool.is_empty() or chance <= 0.0:
		return last_picked
	if chance >= 1.0 or rng.randf() < chance:
		var chosen: PackedScene = _pick_no_repeat(pool, rng, last_picked)
		if chosen != null:
			out.append(chosen)
			return chosen
	return last_picked


static func _pick_no_repeat(
	pool: Array[PackedScene],
	rng: RandomNumberGenerator,
	forbidden: PackedScene
) -> PackedScene:
	if pool.is_empty():
		return null
	if pool.size() == 1:
		return pool[0]
	var candidates: Array[PackedScene] = []
	for scene: PackedScene in pool:
		if scene != null and scene != forbidden:
			candidates.append(scene)
	if candidates.is_empty():
		return pool[rng.randi_range(0, pool.size() - 1)]
	return candidates[rng.randi_range(0, candidates.size() - 1)]


static func _get_chunk_units(scene: PackedScene) -> int:
	if scene == null:
		return 1
	var instance: Node = scene.instantiate()
	var units: int = 1
	if instance is LevelChunk:
		units = maxi((instance as LevelChunk).height_units, 1)
	instance.free()
	return units
