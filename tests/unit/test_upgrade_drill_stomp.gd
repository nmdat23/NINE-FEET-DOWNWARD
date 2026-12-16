extends TestCase
## Drill stomp (extra upgrade): landing on a breakable block breaks it.

const DRILL: UpgradeData = preload("res://resources/upgrades/drill_stomp.tres")
const BLOCK_SCENE: PackedScene = preload("res://scenes/breakables/breakable_block.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var pickups: Node2D


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.reset()
	pickups = add_container(Groups.PICKUPS)


func _exit_tree() -> void:
	RunState.reset()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _alive(node: Variant) -> bool:
	return is_instance_valid(node) and not (node as Node).is_queued_for_deletion()


## A block at the origin and a cat dropping onto it from above.
func _drop_cat() -> Array:
	var block: Breakable = BLOCK_SCENE.instantiate() as Breakable
	add_child(block)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(0, -60)
	add_child(player)
	player.use_run_data(RunState.player_tuning, RunState.weapon)
	return [block, player]


func test_without_the_upgrade_the_block_holds() -> void:
	var pair: Array = _drop_cat()
	await _frames(80)
	check(_alive(pair[0]), "the block is still there")
	check((pair[1] as Player).is_on_floor(), "and the cat stands on it")


func test_landing_breaks_the_block_and_the_cat_falls_on() -> void:
	RunState.add_upgrade(DRILL)
	var pair: Array = _drop_cat()
	await _frames(80)
	check(not _alive(pair[0]), "the block broke")
	check((pair[1] as Player).global_position.y > 0.0, "the cat fell through the hole")


func test_the_broken_block_drops_its_gems() -> void:
	RunState.add_upgrade(DRILL)
	var pair: Array = _drop_cat()
	await _frames(80)
	# The block breaks right under the cat, so most gems are collected within a few frames.
	# Count the ones still lying around and the ones already collected.
	var gems: int = RunState.gems
	for child: Node in pickups.get_children():
		if child is Gem:
			gems += 1
	check(gems > 0, "gems came out, like after a shot (%d)" % gems)


func test_the_landing_still_refills_the_ammo() -> void:
	RunState.add_upgrade(DRILL)
	var pair: Array = _drop_cat()
	var weapon: WeaponMount = (pair[1] as Player).get_node("WeaponMount") as WeaponMount
	weapon.ammo = 1
	await _frames(80)
	check_eq(weapon.ammo, weapon.data.max_ammo, "ammo refilled by the landing")


func test_walking_into_a_block_from_the_side_does_not_break_it() -> void:
	RunState.add_upgrade(DRILL)
	var block: Breakable = BLOCK_SCENE.instantiate() as Breakable
	block.position = Vector2(20, 0)
	add_child(block)
	var floor_body: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(200, 16)
	shape.shape = rect
	floor_body.add_child(shape)
	floor_body.position = Vector2(0, 8)
	add_child(floor_body)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(-30, -10)
	add_child(player)
	player.use_run_data(RunState.player_tuning, RunState.weapon)
	await _frames(20)
	Input.action_press(&"move_right")
	await _frames(40)
	Input.action_release(&"move_right")
	check(_alive(block), "a block hit from the side stays")


func test_the_next_run_starts_without_it() -> void:
	RunState.add_upgrade(DRILL)
	RunState.reset()
	check_eq(RunState.drill_stomp_damage, 0, "no drill in the next run")
