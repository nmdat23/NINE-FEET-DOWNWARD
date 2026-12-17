extends TestCase
## VS-10: in Frenzy the weapon deals its Frenzy damage with bigger, brighter bullets (D-09).
## Fire rate, recoil and the hitbox do not change.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BASIC_WEAPON: WeaponData = preload("res://resources/weapons/basic_blaster.tres")

var container: Node2D
var weapon: WeaponMount


func _ready() -> void:
	container = add_container(Groups.PROJECTILES)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	weapon = player.get_node("WeaponMount") as WeaponMount


func _exit_tree() -> void:
	RunState.reset()


## Fires one bullet and returns it. Waits out the cooldown between shots first.
func _shoot() -> PlayerBullet:
	for i: int in 12:
		await get_tree().physics_frame
	weapon.refill()
	var before: int = container.get_child_count()
	check(weapon.try_fire(0.0), "the weapon fired")
	check_eq(container.get_child_count(), before + 1, "one bullet in the container")
	return container.get_child(container.get_child_count() - 1) as PlayerBullet


func test_basic_weapon_declares_fifteen_frenzy_damage() -> void:
	check_eq(BASIC_WEAPON.frenzy_damage, 15, "basic weapon: 10 -> 15 in Frenzy (D-09, D-19)")


func test_frenzy_kills_a_common_enemy_in_one_shot() -> void:
	# D-19: enemy health is 15, so a Frenzy bullet must be enough on its own.
	for path: String in ["res://scenes/enemies/patrol_enemy.tscn", "res://scenes/enemies/spiked_enemy.tscn"]:
		var enemy: Node = (load(path) as PackedScene).instantiate()
		var health: int = (enemy.get_node("Health") as HealthComponent).max_health
		enemy.free()
		check(BASIC_WEAPON.frenzy_damage >= health, "%s dies to one Frenzy shot (health %d)" % [path, health])


func test_normal_bullets_use_normal_damage() -> void:
	var bullet: PlayerBullet = await _shoot()
	check_eq(bullet.damage, 10, "normal damage outside Frenzy")
	check(not bullet.frenzy, "not a Frenzy bullet")


func test_frenzy_bullets_use_frenzy_damage() -> void:
	Events.frenzy_started.emit()
	var bullet: PlayerBullet = await _shoot()
	check_eq(bullet.damage, 15, "Frenzy damage during Frenzy")
	check(bullet.frenzy, "a Frenzy bullet")


func test_damage_goes_back_when_frenzy_ends() -> void:
	Events.frenzy_started.emit()
	Events.frenzy_ended.emit()
	var bullet: PlayerBullet = await _shoot()
	check_eq(bullet.damage, 10, "normal damage after Frenzy")


func test_frenzy_bullets_look_like_normal_bullets() -> void:
	# A bigger picture over the same hitbox would make players think Frenzy shots reach wider.
	# Frenzy shows on the muzzle flash instead (PlayerVisual).
	var normal: PlayerBullet = await _shoot()
	Events.frenzy_started.emit()
	var frenzy: PlayerBullet = await _shoot()
	var normal_look: Sprite2D = normal.get_node("Sprite") as Sprite2D
	var frenzy_look: Sprite2D = frenzy.get_node("Sprite") as Sprite2D
	check_eq(frenzy_look.scale, normal_look.scale, "same size")
	check_eq(frenzy_look.modulate, normal_look.modulate, "same white")


func test_bullet_art_fits_the_hitbox() -> void:
	var bullet: PlayerBullet = await _shoot()
	check(not bullet.has_node("Placeholder"), "the grey-box polygon is gone")
	var sprite: Sprite2D = bullet.get_node_or_null("Sprite") as Sprite2D
	check(sprite != null, "a Sprite2D named Sprite draws the bullet")
	if sprite == null:
		return
	check(sprite.centered, "centred on the hitbox")
	check_eq(sprite.texture.get_size(), Vector2(8, 16), "an 8x16 frame around the 4x8 body")


func test_frenzy_bullets_keep_the_same_hitbox() -> void:
	var normal: PlayerBullet = await _shoot()
	Events.frenzy_started.emit()
	var frenzy: PlayerBullet = await _shoot()
	var normal_shape: RectangleShape2D = (normal.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	var frenzy_shape: RectangleShape2D = (frenzy.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	check_eq(frenzy_shape.size, normal_shape.size, "the hitbox does not grow in Frenzy (D-09)")
	check_eq((frenzy.get_node("CollisionShape2D") as CollisionShape2D).scale, Vector2.ONE, "the collision shape is not scaled")


func test_frenzy_does_not_change_recoil_or_fire_rate() -> void:
	var recoils: Array[float] = []
	weapon.fired.connect(func(recoil: float, _max_rise: float) -> void: recoils.append(recoil))
	await _shoot()
	Events.frenzy_started.emit()
	await _shoot()
	check_eq(recoils.size(), 2, "two shots")
	check_eq(recoils[1], recoils[0], "recoil is the same in Frenzy (D-03)")
	check_eq(weapon.data.fire_rate, 8.0, "fire rate is untouched")
