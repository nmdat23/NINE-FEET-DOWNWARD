class_name ChunkLoader
extends Node
## Instantiates and stacks LevelChunks vertically for a biome (FP-16, TDD 7).


## Builds the biome inside `container` starting at `start_y`.
## Returns the total height in pixels of all spawned chunks.
func build_biome(biome: BiomeData, container: Node2D, start_y: float = 0.0, rng: RandomNumberGenerator = null) -> float:
	if biome == null or container == null:
		return 0.0
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()

	var sequence: Array[PackedScene] = _pick_sequence(biome, rng)
	var current_y: float = start_y
	for scene: PackedScene in sequence:
		if scene == null:
			continue
		var chunk: LevelChunk = scene.instantiate() as LevelChunk
		if chunk == null:
			push_error("ChunkLoader: scene root is not a LevelChunk")
			continue
		container.add_child(chunk)
		chunk.position = Vector2(0.0, current_y)
		current_y += float(chunk.height_px())
	return current_y - start_y


func _pick_sequence(biome: BiomeData, rng: RandomNumberGenerator) -> Array[PackedScene]:
	var total: int = maxi(biome.total_middle_chunks, 0)
	var slots: Array[PackedScene] = []
	slots.resize(total)

	# 1. Đặt Power-up (Luật 1 & Luật 3: 1–2 phòng, cách nhau ít nhất min_power_up_gap chunk)
	if not biome.power_up_chunks.is_empty() and total > 0:
		var min_step: int = biome.min_power_up_gap + 1
		var max_allowed: int = 2 if (total - 1 >= min_step) else 1
		var pu_count: int = rng.randi_range(1, max_allowed)

		if pu_count == 1:
			var p1: int = rng.randi_range(0, total - 1)
			slots[p1] = _pick_random(biome.power_up_chunks, rng)
		else:
			var p1: int = rng.randi_range(0, total - 1 - min_step)
			var p2: int = rng.randi_range(p1 + min_step, total - 1)
			slots[p1] = _pick_random(biome.power_up_chunks, rng)
			slots[p2] = _pick_random(biome.power_up_chunks, rng)

	# 2. Đặt Shop (Luật 2 & Luật 6: luôn xuất hiện 1 phòng ở nửa sau — từ index total / 2 trở đi)
	if not biome.shop_chunks.is_empty() and total > 0:
		var half_start: int = total >> 1 # Với total = 12, half_start = 6 (tức là sau 6 chunk đầu)
		var shop_candidates: Array[int] = _get_empty_indices(slots, half_start, total)
		if not shop_candidates.is_empty():
			var s_idx: int = shop_candidates[rng.randi_range(0, shop_candidates.size() - 1)]
			slots[s_idx] = _pick_random(biome.shop_chunks, rng)

	# 3. Đặt Big Gem (Luật 5: số lượng ngẫu nhiên, các phòng cách nhau ít nhất min_big_gem_gap chunk)
	if not biome.big_gem_chunks.is_empty() and total > 0:
		var target_gems: int = rng.randi_range(0, maxi(biome.max_big_gem_count, 0))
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
			var chosen: int = valid_slots[rng.randi_range(0, valid_slots.size() - 1)]
			slots[chosen] = _pick_random(biome.big_gem_chunks, rng)
			placed_gem_indices.append(chosen)

	# 4. Lấp đầy toàn bộ ô trống còn lại bằng Normal chunks (Luật 4: tổng phần giữa = 12)
	if not biome.regular_chunks.is_empty():
		for i: int in total:
			if slots[i] == null:
				slots[i] = _pick_random(biome.regular_chunks, rng)

	# 5. Ghép chuỗi hoàn chỉnh: Intro -> 12 chunks giữa -> End
	var out: Array[PackedScene] = []
	if biome.intro_chunk != null:
		out.append(biome.intro_chunk)
	for scene: PackedScene in slots:
		if scene != null:
			out.append(scene)
	if biome.transition_chunk != null:
		out.append(biome.transition_chunk)
	return out


func _pick_random(pool: Array[PackedScene], rng: RandomNumberGenerator) -> PackedScene:
	return pool[rng.randi_range(0, pool.size() - 1)]


func _get_empty_indices(slots: Array[PackedScene], from_idx: int, to_idx: int) -> Array[int]:
	var indices: Array[int] = []
	for i: int in range(from_idx, to_idx):
		if slots[i] == null:
			indices.append(i)
	return indices
