extends TestCase
## Gem blocks are random (GDD 3.5): when the level is built, each gem block keeps its gems with a
## chance, and the rest become blocks without gems. Hand-placed plain blocks, the huge gem vein
## and reward rooms with a BigGem marker are never changed.

const GEM_BLOCK: PackedScene = preload("res://scenes/breakables/breakable_block.tscn")
const PLAIN_BLOCK: PackedScene = preload("res://scenes/breakables/breakable_block_plain.tscn")
const BIG_GEM: PackedScene = preload("res://scenes/breakables/big_gem.tscn")
const NORMAL_CHUNK: PackedScene = preload("res://scenes/levels/upper_caverns/chunk_z1_1_normal_1.tscn")
const BIG_GEM_CHUNK: PackedScene = preload("res://scenes/levels/upper_caverns/big_gem_1.tscn")

var pickups: Node2D


func _ready() -> void:
	pickups = add_container(Groups.PICKUPS)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _stack(chunk: PackedScene, chance: float, seed_value: int = 7) -> ChunkStack:
	var stack: ChunkStack = ChunkStack.new()
	stack.chunks = [chunk] as Array[PackedScene]
	stack.gem_block_chance = chance
	stack.rng = RandomNumberGenerator.new()
	stack.rng.seed = seed_value
	add_child(stack)
	return stack


## For each block of the first chunk: true if it still has gems.
func _gem_pattern(stack: ChunkStack) -> Array[bool]:
	var pattern: Array[bool] = []
	var holder: Node = stack.get_child(0).get_node("Breakables")
	for child: Node in holder.get_children():
		pattern.append(child.get_node_or_null("GemDropper") != null)
	return pattern


func _gems() -> int:
	var gems: int = 0
	for child: Node in pickups.get_children():
		if child is Gem:
			gems += 1
	return gems


func test_the_default_chance_is_sixty_percent() -> void:
	check_eq(ChunkStack.new().gem_block_chance, 0.6, "a proposal for the Lead")


func test_only_the_gem_block_scene_is_random() -> void:
	check((GEM_BLOCK.instantiate() as Breakable).random_gems, "the gem block may lose its gems")
	check(not (PLAIN_BLOCK.instantiate() as Breakable).random_gems, "the plain block stays plain")
	check(not (BIG_GEM.instantiate() as Breakable).random_gems, "the huge gem vein always keeps its gems")


func test_a_block_without_gems_looks_plain_and_drops_nothing() -> void:
	var block: Breakable = GEM_BLOCK.instantiate() as Breakable
	add_child(block)
	block.remove_gems()
	check(block.get_node_or_null("GemDropper") == null, "no GemDropper")
	var plain: Breakable = PLAIN_BLOCK.instantiate() as Breakable
	var plain_art: Texture2D = (plain.get_node("Sprite") as Sprite2D).texture
	plain.free()
	var sprite: Sprite2D = block.get_node("Sprite") as Sprite2D
	check_eq(sprite.texture, plain_art, "it shows the art of the block without gems, no gem in it")
	check(sprite.frame >= 0 and sprite.frame < sprite.hframes, "still one of the variants")
	block.remove_gems()
	block.take_hit(100)
	await _frames(3)
	check(not is_instance_valid(block) or block.is_queued_for_deletion(), "it still breaks")
	check_eq(_gems(), 0, "and drops no gems")


func test_chance_zero_turns_every_gem_block_plain() -> void:
	var pattern: Array[bool] = _gem_pattern(_stack(NORMAL_CHUNK, 0.0))
	check(pattern.size() > 0, "the chunk has blocks")
	check(not pattern.has(true), "no block keeps its gems")


func test_chance_one_keeps_every_gem() -> void:
	var pattern: Array[bool] = _gem_pattern(_stack(NORMAL_CHUNK, 1.0))
	check(not pattern.has(false), "every block keeps its gems")


func test_a_middle_chance_gives_a_mix() -> void:
	var pattern: Array[bool] = _gem_pattern(_stack(NORMAL_CHUNK, 0.5))
	check(pattern.has(true) and pattern.has(false), "some blocks with gems and some without")


func test_the_same_seed_gives_the_same_level() -> void:
	var first: Array[bool] = _gem_pattern(_stack(NORMAL_CHUNK, 0.5, 11))
	var second: Array[bool] = _gem_pattern(_stack(NORMAL_CHUNK, 0.5, 11))
	check_eq(first, second, "same seed, same blocks")


func test_every_big_gem_room_is_a_reward_room() -> void:
	# big_gem_1 has two veins (BigGem1, BigGem2): the marker must be found whatever its number.
	for path: String in ["big_gem_1", "big_gem_2"]:
		var chunk: LevelChunk = (load("res://scenes/levels/upper_caverns/%s.tscn" % path) as PackedScene).instantiate() as LevelChunk
		check(ChunkStack.is_reward_room(chunk), "%s is a reward room" % path)
		chunk.free()
	var plain: LevelChunk = NORMAL_CHUNK.instantiate() as LevelChunk
	check(not ChunkStack.is_reward_room(plain), "a normal chunk is not")
	plain.free()


func test_a_reward_room_keeps_all_its_blocks() -> void:
	var pattern: Array[bool] = _gem_pattern(_stack(BIG_GEM_CHUNK, 0.0))
	check(pattern.size() > 0, "the chunk has blocks")
	check(not pattern.has(false), "the BigGem chunk is never thinned out")
