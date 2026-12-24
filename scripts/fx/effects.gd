class_name Effects
extends RefCounted
## Spawns visual effects into the container in group `effects` (TDD 4.1, 5.9).
##
## Effects only show what happened: no game rule depends on them. So, unlike bullets and gems,
## a missing container is not an error: nothing is spawned and spawn() returns null. Tests that
## do not look at effects need no container.


## Instantiates `scene` into the effects container at the global point `at` and returns it.
## Returns null when `scene` is null, `source` is outside the tree, or there is no container.
static func spawn(source: Node, scene: PackedScene, at: Vector2) -> Node2D:
	if scene == null or not source.is_inside_tree():
		return null
	var container: Node = source.get_tree().get_first_node_in_group(Groups.EFFECTS)
	if container == null:
		return null
	var effect: Node2D = scene.instantiate() as Node2D
	container.add_child(effect)
	effect.global_position = at
	return effect
