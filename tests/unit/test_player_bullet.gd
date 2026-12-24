extends TestCase
## A player bullet leaves an impact where it breaks on a wall or the floor (TDD 5.9), and nothing
## extra where it hits an enemy or a block: their own effects show those hits.

const BULLET_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")
const IMPACT_PATH: String = "res://scenes/fx/bullet_impact.tscn"


## Stands in for the level's terrain: a body without take_hit().
class FakeWall:
	extends StaticBody2D


## Stands in for an enemy Hurtbox that bullets can hurt.
class FakeEnemy:
	extends Area2D

	func take_hit(_damage: int) -> void:
		pass


## Stands in for a breakable block: a body with take_hit().
class FakeBlock:
	extends StaticBody2D

	func take_hit(_damage: int) -> void:
		pass


func _bullet() -> PlayerBullet:
	var bullet: PlayerBullet = BULLET_SCENE.instantiate() as PlayerBullet
	bullet.position = Vector2(30, 80)
	add_child(bullet)
	return bullet


func _impacts(container: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child: Node in container.get_children():
		if child.scene_file_path == IMPACT_PATH:
			found.append(child)
	return found


func test_a_bullet_that_hits_the_terrain_leaves_an_impact() -> void:
	var effects: Node2D = add_container(Groups.EFFECTS)
	var bullet: PlayerBullet = _bullet()
	var wall: FakeWall = FakeWall.new()
	bullet._on_hit(wall)
	check(bullet.is_queued_for_deletion(), "the bullet breaks on the terrain")
	var impacts: Array[Node] = _impacts(effects)
	check_eq(impacts.size(), 1, "one impact")
	if impacts.size() == 1:
		check_eq((impacts[0] as Node2D).global_position, Vector2(30, 80), "the impact is where the bullet was")
	wall.free()


func test_the_impact_sits_on_the_surface_not_inside_the_ground() -> void:
	# A bullet moves several pixels per tick, so it is already inside the ground when it touches
	# it. The impact must still sit on the top of the ground.
	var effects: Node2D = add_container(Groups.EFFECTS)
	var ground: StaticBody2D = StaticBody2D.new()
	ground.collision_layer = 1
	ground.position = Vector2(30, 216)
	var box: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(200, 32)
	box.shape = rect
	ground.add_child(box)
	add_child(ground)
	var bullet: PlayerBullet = _bullet()
	bullet.speed = 900.0
	# 15 px a tick from y = 87: the bullet first overlaps the ground with its centre at y = 207.
	bullet.position.y = 87.0
	for i: int in 30:
		await get_tree().physics_frame
		if _impacts(effects).size() > 0:
			break
	var impacts: Array[Node] = _impacts(effects)
	check_eq(impacts.size(), 1, "one impact")
	if impacts.size() == 1:
		var at: Vector2 = (impacts[0] as Node2D).global_position
		check(absf(at.y - 200.0) < 0.5, "the impact is on the top of the ground (y = 200), got %s" % at)
		check_eq(at.x, 30.0, "the impact is under the bullet")
	if is_instance_valid(bullet):
		bullet.free()
	ground.free()


func test_a_bullet_that_hits_an_enemy_or_a_block_leaves_no_impact() -> void:
	var effects: Node2D = add_container(Groups.EFFECTS)
	var enemy: FakeEnemy = FakeEnemy.new()
	var block: FakeBlock = FakeBlock.new()
	_bullet()._on_hit(enemy)
	_bullet()._on_hit(block)
	check_eq(_impacts(effects).size(), 0, "enemies and blocks show their own effects")
	enemy.free()
	block.free()


func test_a_bullet_needs_no_effects_container() -> void:
	var bullet: PlayerBullet = _bullet()
	var wall: FakeWall = FakeWall.new()
	bullet._on_hit(wall)
	check(bullet.is_queued_for_deletion(), "without a container the bullet still breaks, with no error")
	wall.free()
