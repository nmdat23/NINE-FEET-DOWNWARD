extends TestCase
## D-17: landing on spikes hurts and bounces the player a little, without a refill.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var weapon: WeaponMount
var spikes: SpikeTop


func _exit_tree() -> void:
	Input.action_release("jump")


func _setup(fall_speed: float) -> void:
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	player.health.invulnerable_time = 0.0
	weapon = player.get_node("WeaponMount") as WeaponMount
	weapon.ammo = 0
	spikes = SpikeTop.new()
	spikes.bounce_force = 165.0
	add_child(spikes)
	player.last_fall_speed = fall_speed
	player.velocity.y = fall_speed


func test_falling_onto_spikes_hurts_and_bounces_without_refill() -> void:
	_setup(300.0)
	spikes.apply_spike(player)
	check_eq(player.health.current, 2, "one damage")
	check_eq(player.velocity.y, -165.0, "bounced up a little")
	check_eq(weapon.ammo, 0, "spikes never refill ammo")
	check(not player.is_dead, "one hit does not kill at 3 health")


func test_dead_player_is_not_bounced() -> void:
	_setup(300.0)
	player.die(&"test")
	spikes.apply_spike(player)
	check_eq(player.velocity.y, 0.0, "dead player does not bounce")


func test_hurt_bounce_is_not_cut_by_letting_go() -> void:
	_setup(0.0)
	await get_tree().physics_frame
	player.hurt_bounce(165.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	# Not held: a jump would be cut to about -74; a hurt bounce keeps about -133.
	check(player.velocity.y < -120.0, "hurt bounce is not cut, vy = %f" % player.velocity.y)


func test_hurt_bounce_disarms_firing() -> void:
	_setup(0.0)
	await get_tree().physics_frame
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var shots: Array[int] = [0]
	player.shot_fired.connect(func() -> void: shots[0] += 1)
	weapon.refill()
	player.hurt_bounce(165.0)
	for i: int in 10:
		await get_tree().physics_frame
	check_eq(shots[0], 0, "after a hurt bounce, firing needs a new press")
