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


func test_firing_plays_the_shot_sound_on_the_sfx_bus() -> void:
	add_container(Groups.PROJECTILES)
	var weapon: WeaponMount = _spawn_weapon()
	check(weapon.data.shot_sound != null, "the basic blaster has a shot sound")
	check(not weapon.is_shot_sound_playing(), "silent before the first shot")
	check(weapon.try_fire(0.0), "fires")
	check(weapon.is_shot_sound_playing(), "the shot sound plays")
	var players: Array[Node] = weapon.find_children("*", "AudioStreamPlayer", false, false)
	check_eq(players.size(), 1, "one player on the mount")
	check_eq((players[0] as AudioStreamPlayer).bus, &"SFX", "on the SFX bus, so the volume setting works")


func test_a_dry_or_cooling_down_gun_makes_no_sound() -> void:
	add_container(Groups.PROJECTILES)
	var weapon: WeaponMount = _spawn_weapon()
	weapon.ammo = 0
	check(not weapon.try_fire(0.0), "empty: no shot")
	check(not weapon.is_shot_sound_playing(), "and no sound")


func test_a_weapon_without_a_sound_is_silent_and_still_fires() -> void:
	var container: Node2D = add_container(Groups.PROJECTILES)
	var weapon: WeaponMount = _spawn_weapon()
	var silent: WeaponData = weapon.data.duplicate() as WeaponData
	silent.shot_sound = null
	weapon.set_data(silent)
	check(weapon.try_fire(0.0), "fires")
	check_eq(container.get_child_count(), 1, "the bullet is there")
	check(not weapon.is_shot_sound_playing(), "no sound")
