extends TestCase
## TDD 4.1: bullets go into the container in group `projectiles`; with no
## container the weapon does not fire at all.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")


func _spawn_weapon() -> WeaponMount:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	return player.get_node("WeaponMount") as WeaponMount


func test_bullet_goes_into_projectiles_container() -> void:
	var container: Node2D = add_container(Groups.PROJECTILES)
	var weapon: WeaponMount = _spawn_weapon()
	check(weapon.try_fire(0.0), "fires with a container")
	check_eq(container.get_child_count(), 1, "one bullet in the container")
	check(container.get_child_count() == 1 and container.get_child(0) is PlayerBullet, "the child is a PlayerBullet")


func test_no_container_does_not_fire() -> void:
	var weapon: WeaponMount = _spawn_weapon()
	# Let the deferred first ammo_changed from _ready() pass.
	await get_tree().process_frame
	var emitted: Array[int] = [0]
	weapon.fired.connect(func(_recoil: float, _max_rise: float) -> void: emitted[0] += 1)
	weapon.ammo_changed.connect(func(_current: int, _maximum: int) -> void: emitted[0] += 1)
	var ammo_before: int = weapon.ammo
	expect_error("no node in group 'projectiles'")
	check(not weapon.try_fire(0.0), "does not fire without a container")
	check_eq(weapon.ammo, ammo_before, "no ammo spent")
	check_eq(emitted[0], 0, "no fired or ammo_changed")
