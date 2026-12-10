extends TestCase
## Contract test for the damage scale (GDD 3.4, D-19, FP-07b).
## Level Designer and future enemies rely on it: the basic weapon never kills a common
## enemy in one shot, one shot breaks a block, and enemy health comes in steps of 15
## so Frenzy (D-09) always saves at least one shot.

const BASIC_WEAPON: WeaponData = preload("res://resources/weapons/basic_blaster.tres")
const ENEMY_SCENES: Array[PackedScene] = [
	preload("res://scenes/enemies/patrol_enemy.tscn"),
	preload("res://scenes/enemies/spiked_enemy.tscn"),
]
const BREAKABLE_SCENE: PackedScene = preload("res://scenes/breakables/breakable_block.tscn")
## D-19: enemy health is a multiple of this.
const ENEMY_HEALTH_STEP: int = 15


func _max_health(scene: PackedScene) -> int:
	var node: Node = scene.instantiate()
	var health: int = (node.get_node("Health") as HealthComponent).max_health
	node.free()
	return health


func test_basic_weapon_deals_ten() -> void:
	check_eq(BASIC_WEAPON.damage, 10, "basic weapon damage (D-19)")


func test_common_enemies_take_two_basic_shots() -> void:
	for scene: PackedScene in ENEMY_SCENES:
		var health: int = _max_health(scene)
		check(health > BASIC_WEAPON.damage,
				"%s survives one basic shot (health %d)" % [scene.resource_path, health])
		check(health <= BASIC_WEAPON.damage * 2,
				"%s dies to two basic shots (health %d)" % [scene.resource_path, health])


func test_enemy_health_is_a_multiple_of_fifteen() -> void:
	for scene: PackedScene in ENEMY_SCENES:
		var health: int = _max_health(scene)
		check_eq(health % ENEMY_HEALTH_STEP, 0, "%s health %d is a multiple of 15" % [scene.resource_path, health])


func test_one_basic_shot_breaks_a_block() -> void:
	var health: int = _max_health(BREAKABLE_SCENE)
	check(health > 1, "a block uses the weapon damage scale (health %d)" % health)
	check(health <= BASIC_WEAPON.damage, "one basic shot breaks a block (health %d)" % health)
