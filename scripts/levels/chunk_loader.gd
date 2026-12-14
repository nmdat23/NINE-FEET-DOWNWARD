class_name ChunkLoader
extends RefCounted
## Generates an ordered list of chunk scenes for a BiomeData resource following placement rules.
##
## Produces an Array[PackedScene] meant to be assigned to ChunkStack.chunks (TDD 7).


## Picks a complete chunk sequence (intro, middle rules, transition) for `biome`.
static func build_sequence(biome: BiomeData, rng: RandomNumberGenerator = null) -> Array[PackedScene]:
	if biome == null:
		return []
	var generator: RandomNumberGenerator = rng
	if generator == null:
		generator = RandomNumberGenerator.new()
		generator.randomize()

	var total: int = maxi(biome.total_middle_chunks, 0)
	var slots: Array[PackedScene] = []
	slots.resize(total)

	# 1. Place Power-up rooms (Rules 1 & 3: 1-2 rooms, at least min_power_up_gap apart).
	if not biome.power_up_chunks.is_empty() and total > 0:
		var min_step: int = biome.min_power_up_gap + 1
		var max_allowed: int = 2 if (total - 1 >= min_step) else 1
		var pu_count: int = generator.randi_range(1, max_allowed)

		if pu_count == 1:
			var p1: int = generator.randi_range(0, total - 1)
			slots[p1] = _pick_random(biome.power_up_chunks, generator)
		else:
			var p1: int = generator.randi_range(0, total - 1 - min_step)
			var p2: int = generator.randi_range(p1 + min_step, total - 1)
			slots[p1] = _pick_random(biome.power_up_chunks, generator)
			slots[p2] = _pick_random(biome.power_up_chunks, generator)

	# 2. Place Shop room (Rules 2 & 6: always 1 room in the second half, index >= total / 2).
	if not biome.shop_chunks.is_empty() and total > 0:
		var half_start: int = total >> 1
		var shop_candidates: Array[int] = _get_empty_indices(slots, half_start, total)
		if not shop_candidates.is_empty():
			var s_idx: int = shop_candidates[generator.randi_range(0, shop_candidates.size() - 1)]
			slots[s_idx] = _pick_random(biome.shop_chunks, generator)

	# 3. Place Big Gem rooms (Rule 5: 0..max_big_gem_count, at least min_big_gem_gap apart).
	if not biome.big_gem_chunks.is_empty() and total > 0:
		var target_gems: int = generator.randi_range(0, maxi(biome.max_big_gem_count, 0))
		var placed_gem_indices: Array[int] = []
		var gem_min_step: int = biome.min_big_gem_gap + 1

		for _i: int in target_gems:
			var valid_slots: Array[int] = []
			for idx: int in _get_empty_indices(slots, 0, total):
				var far_enough: bool = true
				for prev_idx: int in placed_gem_indices:
					if absi(idx - prev_idx) < gem_min_step:
						far_enough = false
						break
				if far_enough:
					valid_slots.append(idx)
			if valid_slots.is_empty():
				break
			var chosen: int = valid_slots[generator.randi_range(0, valid_slots.size() - 1)]
			slots[chosen] = _pick_random(biome.big_gem_chunks, generator)
			placed_gem_indices.append(chosen)

	# 4. Fill remaining empty slots with regular chunks (Rule 4).
	if not biome.regular_chunks.is_empty():
		for i: int in total:
			if slots[i] == null:
				slots[i] = _pick_random(biome.regular_chunks, generator)

	# 5. Assemble final sequence: Begin -> middle chunks -> Transition.
	var out: Array[PackedScene] = []
	if biome.begin_chunk != null:
		out.append(biome.begin_chunk)
	for scene: PackedScene in slots:
		if scene != null:
			out.append(scene)
	if biome.transition_chunk != null:
		out.append(biome.transition_chunk)
	return out


## Generates a biome sequence and rebuilds `stack` in place.
static func populate_stack(stack: ChunkStack, biome: BiomeData, rng: RandomNumberGenerator = null) -> void:
	if stack == null or biome == null:
		return
	stack.chunks = build_sequence(biome, rng)
	stack.tileset_atlas = biome.tileset_atlas
	stack.build()


static func _pick_random(pool: Array[PackedScene], rng: RandomNumberGenerator) -> PackedScene:
	return pool[rng.randi_range(0, pool.size() - 1)]


static func _get_empty_indices(slots: Array[PackedScene], from_idx: int, to_idx: int) -> Array[int]:
	var indices: Array[int] = []
	for i: int in range(from_idx, to_idx):
		if slots[i] == null:
			indices.append(i)
	return indices
