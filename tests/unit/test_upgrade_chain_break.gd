extends TestCase
## VS-13, Chain break (GDD 3.9 #2): breaking a block also breaks the blocks touching it,
## one after another (0.08 s apart).

const CHAIN_BREAK: UpgradeData = preload("res://resources/upgrades/chain_break.tres")
const GEM_BLOCK: PackedScene = preload("res://scenes/breakables/breakable_block.tscn")
const PLAIN_BLOCK: PackedScene = preload("res://scenes/breakables/breakable_block_plain.tscn")

var container: Node2D


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.reset()
	container = add_container(Groups.PICKUPS)


func _exit_tree() -> void:
	RunState.reset()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _block(scene: PackedScene, tile: Vector2i) -> Breakable:
	var block: Breakable = scene.instantiate() as Breakable
	block.position = Vector2(tile) * Breakable.TILE_SIZE
	add_child(block)
	return block


func _alive(block: Breakable) -> bool:
	return is_instance_valid(block) and not block.is_queued_for_deletion()


func test_without_the_upgrade_only_the_hit_block_breaks() -> void:
	var first: Breakable = _block(GEM_BLOCK, Vector2i(0, 0))
	var second: Breakable = _block(GEM_BLOCK, Vector2i(1, 0))
	first.take_hit(100)
	await _frames(30)
	check(not _alive(first), "the hit block broke")
	check(_alive(second), "its neighbour did not")


func test_the_neighbour_breaks_after_the_delay_not_at_once() -> void:
	RunState.add_upgrade(CHAIN_BREAK)
	var first: Breakable = _block(GEM_BLOCK, Vector2i(0, 0))
	var second: Breakable = _block(GEM_BLOCK, Vector2i(1, 0))
	first.take_hit(100)
	await _frames(2)
	check(_alive(second), "still there a moment after the first one broke")
	await _frames(20)
	check(not _alive(second), "gone after about 0.08 s")


func test_a_row_breaks_one_after_another() -> void:
	RunState.add_upgrade(CHAIN_BREAK)
	var row: Array[Breakable] = []
	for x: int in 4:
		row.append(_block(GEM_BLOCK, Vector2i(x, 0)))
	row[0].take_hit(100)
	await _frames(2)
	check(_alive(row[2]), "the third block waits its turn")
	await _frames(40)
	for block: Breakable in row:
		check(not _alive(block), "every block in the row broke")


func test_it_spreads_up_and_down_too() -> void:
	RunState.add_upgrade(CHAIN_BREAK)
	var middle: Breakable = _block(GEM_BLOCK, Vector2i(0, 0))
	var above: Breakable = _block(GEM_BLOCK, Vector2i(0, -1))
	var below: Breakable = _block(GEM_BLOCK, Vector2i(0, 1))
	middle.take_hit(100)
	await _frames(30)
	check(not _alive(above), "the block above broke")
	check(not _alive(below), "the block below broke")


func test_diagonal_and_far_blocks_stay() -> void:
	RunState.add_upgrade(CHAIN_BREAK)
	var hit: Breakable = _block(GEM_BLOCK, Vector2i(0, 0))
	var diagonal: Breakable = _block(GEM_BLOCK, Vector2i(1, 1))
	var far: Breakable = _block(GEM_BLOCK, Vector2i(3, 0))
	hit.take_hit(100)
	await _frames(60)
	check(_alive(diagonal), "a block touching only at a corner stays")
	check(_alive(far), "a block with a gap stays")


func test_both_kinds_chain_and_only_gem_blocks_drop_gems() -> void:
	RunState.add_upgrade(CHAIN_BREAK)
	var gem_block: Breakable = _block(GEM_BLOCK, Vector2i(0, 0))
	var plain: Breakable = _block(PLAIN_BLOCK, Vector2i(1, 0))
	var dropper: GemDropper = gem_block.get_node("GemDropper") as GemDropper
	var expected: int = dropper.count
	plain.take_hit(100)
	await _frames(30)
	check(not _alive(gem_block), "the plain block's chain reached the gem block")
	var gems: int = 0
	for child: Node in container.get_children():
		if child is Gem:
			gems += 1
	check_eq(gems, expected, "only the gem block dropped gems")


func test_a_block_in_a_square_breaks_once() -> void:
	RunState.add_upgrade(CHAIN_BREAK)
	var blocks: Array[Breakable] = []
	for tile: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		blocks.append(_block(PLAIN_BLOCK, tile))
	blocks[0].take_hit(100)
	await _frames(40)
	for block: Breakable in blocks:
		check(not _alive(block), "all four broke, no error from a double kill")


func test_the_next_run_has_no_chain() -> void:
	RunState.add_upgrade(CHAIN_BREAK)
	RunState.reset()
	var first: Breakable = _block(GEM_BLOCK, Vector2i(0, 0))
	var second: Breakable = _block(GEM_BLOCK, Vector2i(1, 0))
	first.take_hit(100)
	await _frames(30)
	check(_alive(second), "the upgrade is gone after reset")
