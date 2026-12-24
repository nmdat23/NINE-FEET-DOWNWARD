class_name StompBox
extends Area2D
## Top of a stompable enemy (TDD 5.1, D-06).
##
## The owner calls try_stomp() every physics frame BEFORE dealing contact
## damage, so a stomp always wins. On true, the owner dies.

## Physics layer `enemy` as a mask value (TDD 2.3). The blast only hurts what bullets can hurt.
const ENEMY_MASK: int = 4
## Most enemies one blast can reach.
const BLAST_MAX_HITS: int = 16

@export var rules: StompRules


## Stomps a player who is coming down onto this box. Returns true if it did.
func try_stomp() -> bool:
	for body: Node2D in get_overlapping_bodies():
		var player: Player = body as Player
		if player != null and not player.is_dead and player.stomp_speed() > 0.0:
			apply_stomp(player)
			return true
	return false


## A stomp never hurts the player, at any speed: it refills ammo and bounces.
func apply_stomp(player: Player) -> void:
	if player.is_dead:
		return
	player.refill_ammo()
	player.bounce(rules.bounce_force)
	# Through the player: the enemy dies at once and would cut a sound that belongs to it.
	player.play_sfx(rules.sound)
	if RunState.has_upgrade(&"blast_stomp"):
		_blast()


## Blast stomp upgrade (GDD 3.9): hurts every other enemy within `rules.blast_radius` of this box
## through `take_hit()`, like a bullet. The enemy that owns this box is skipped: the stomp kills it.
func _blast() -> void:
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = rules.blast_radius
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = ENEMY_MASK
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var owner_node: Node = get_parent()
	for hit: Dictionary in get_world_2d().direct_space_state.intersect_shape(query, BLAST_MAX_HITS):
		var target: Node = hit["collider"] as Node
		if target == null or target == owner_node or owner_node.is_ancestor_of(target):
			continue
		if target.has_method("take_hit"):
			target.call("take_hit", rules.blast_damage)
