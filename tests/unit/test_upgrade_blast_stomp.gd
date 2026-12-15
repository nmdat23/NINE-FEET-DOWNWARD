extends TestCase
## VS-13, Blast stomp (GDD 3.9 #1): a stomp sets off a small blast (radius about 24 px, 15 damage),
## enough to kill a common enemy next to the one stomped.

const BLAST_STOMP: UpgradeData = preload("res://resources/upgrades/blast_stomp.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: Player
var stomp_box: StompBox
var enemy_root: Node2D


## Stands in for an enemy hurtbox: layer `enemy`, records the damage it is hit with.
class Target:
	extends Area2D
	var hits: Array[int] = []

	func take_hit(damage: int) -> void:
		hits.append(damage)


func _exit_tree() -> void:
	RunState.reset()


## The stomped enemy at the origin (a Node2D with a StompBox) and the player.
func _setup() -> void:
	RunState.reset()
	player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(0, -200)
	add_child(player)
	enemy_root = Node2D.new()
	add_child(enemy_root)
	stomp_box = StompBox.new()
	stomp_box.rules = StompRules.new()
	enemy_root.add_child(stomp_box)
	player.last_fall_speed = 300.0
	player.velocity.y = 300.0


func _target(at: Vector2, parent: Node = null) -> Target:
	var target: Target = Target.new()
	target.collision_layer = 4
	target.collision_mask = 0
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(16, 16)
	shape.shape = rect
	target.add_child(shape)
	target.position = at
	(parent if parent != null else self).add_child(target)
	return target


func _stomp() -> void:
	# Let the physics server learn about the new areas first.
	await get_tree().physics_frame
	await get_tree().physics_frame
	stomp_box.apply_stomp(player)


func test_default_blast_numbers_follow_the_gdd() -> void:
	var rules: StompRules = load("res://resources/enemies/stomp_rules.tres") as StompRules
	check_eq(rules.blast_radius, 24.0, "radius about 24 px")
	check_eq(rules.blast_damage, 15, "15 damage, enough for a common enemy (D-19)")


func test_a_stomp_with_the_upgrade_hurts_the_enemy_next_to_it() -> void:
	_setup()
	RunState.add_upgrade(BLAST_STOMP)
	var neighbour: Target = _target(Vector2(14, 0))
	await _stomp()
	check_eq(neighbour.hits, [15] as Array[int], "the neighbour took the blast once")


func test_the_blast_kills_a_common_enemy_in_one_go() -> void:
	var rules: StompRules = load("res://resources/enemies/stomp_rules.tres") as StompRules
	var scene: PackedScene = load("res://scenes/enemies/patrol_enemy.tscn") as PackedScene
	var enemy: Node = scene.instantiate()
	var health: int = (enemy.get_node("Health") as HealthComponent).max_health
	enemy.free()
	check(rules.blast_damage >= health, "the blast damage (%d) kills a common enemy (%d health)" % [rules.blast_damage, health])


func test_a_stomp_without_the_upgrade_has_no_blast() -> void:
	_setup()
	var neighbour: Target = _target(Vector2(14, 0))
	await _stomp()
	check_eq(neighbour.hits.size(), 0, "no blast without the upgrade")


func test_enemies_outside_the_radius_are_not_hurt() -> void:
	_setup()
	RunState.add_upgrade(BLAST_STOMP)
	var far: Target = _target(Vector2(60, 0))
	await _stomp()
	check_eq(far.hits.size(), 0, "60 px away is out of the blast")


func test_the_stomped_enemy_is_not_hit_by_its_own_blast() -> void:
	_setup()
	RunState.add_upgrade(BLAST_STOMP)
	var own: Target = _target(Vector2(0, 0), enemy_root)
	await _stomp()
	check_eq(own.hits.size(), 0, "the stomp kills it, the blast skips it")


func test_the_blast_only_reaches_the_enemy_layer() -> void:
	_setup()
	RunState.add_upgrade(BLAST_STOMP)
	var other: Target = _target(Vector2(14, 0))
	other.collision_layer = 8
	await _stomp()
	check_eq(other.hits.size(), 0, "a bullet or another layer is not an enemy")


func test_the_stomp_itself_still_works_with_the_blast() -> void:
	_setup()
	RunState.add_upgrade(BLAST_STOMP)
	await _stomp()
	check_eq(player.velocity.y, -330.0, "the stomp still bounces")
	check_eq(player.health.current, 3, "and never hurts")


func test_the_upgrade_is_gone_in_the_next_run() -> void:
	_setup()
	RunState.add_upgrade(BLAST_STOMP)
	Events.run_started.emit()
	var neighbour: Target = _target(Vector2(14, 0))
	await _stomp()
	check_eq(neighbour.hits.size(), 0, "a new run has no blast")
