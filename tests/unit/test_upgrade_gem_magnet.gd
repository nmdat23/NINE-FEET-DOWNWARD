extends TestCase
## Gem magnet (extra upgrade): gems are pulled in from twice as far away.

const GEM_MAGNET: UpgradeData = preload("res://resources/upgrades/gem_magnet.tres")
const GEM_SCENE: PackedScene = preload("res://scenes/pickups/gem.tscn")


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.reset()


func _exit_tree() -> void:
	RunState.reset()


func _gem() -> Gem:
	var gem: Gem = GEM_SCENE.instantiate() as Gem
	add_child(gem)
	return gem


func _shape(gem: Gem) -> CircleShape2D:
	var area: Area2D = gem.get_node("MagnetArea") as Area2D
	return (area.get_node("CollisionShape2D") as CollisionShape2D).shape as CircleShape2D


func _radius(gem: Gem) -> float:
	return _shape(gem).radius


func test_the_default_radius_is_the_tuning_value() -> void:
	var gem: Gem = _gem()
	check_eq(_radius(gem), gem.tuning.magnet_radius, "unchanged without the upgrade")
	check_eq(RunState.gem_magnet_scale, 1.0, "scale is 1 by default")


func test_a_new_gem_gets_the_bigger_radius() -> void:
	RunState.add_upgrade(GEM_MAGNET)
	var gem: Gem = _gem()
	check_eq(_radius(gem), gem.tuning.magnet_radius * 2.0, "twice the radius")


func test_a_gem_already_on_the_ground_grows_too() -> void:
	var gem: Gem = _gem()
	var before: float = _radius(gem)
	RunState.add_upgrade(GEM_MAGNET)
	check_eq(_radius(gem), before * 2.0, "it grew when the upgrade was taken")


func test_gems_do_not_share_one_shape() -> void:
	var first: Gem = _gem()
	RunState.add_upgrade(GEM_MAGNET)
	var second: Gem = _gem()
	check_eq(_radius(first), _radius(second), "both have the bigger radius")
	check(_shape(first) != _shape(second), "each gem has its own shape")


func test_a_far_gem_flies_to_the_player_only_with_the_upgrade() -> void:
	var gem: Gem = _gem()
	var far: float = gem.tuning.magnet_radius * 1.6
	check(far > _radius(gem), "the player is outside the normal radius")
	RunState.add_upgrade(GEM_MAGNET)
	check(far < _radius(gem), "and inside the radius with the upgrade")


func test_the_amount_of_gems_is_unchanged() -> void:
	var gem: Gem = _gem()
	var amount: int = gem.tuning.amount
	RunState.add_upgrade(GEM_MAGNET)
	check_eq(gem.tuning.amount, amount, "a gem is still worth the same")


func test_the_next_run_starts_with_the_normal_radius() -> void:
	RunState.add_upgrade(GEM_MAGNET)
	RunState.reset()
	check_eq(RunState.gem_magnet_scale, 1.0, "scale is back to 1")
