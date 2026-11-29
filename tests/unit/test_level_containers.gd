extends TestCase
## TDD 4.1 contract: each sandbox level has exactly one container per group,
## so bullets and gems have somewhere to go.

const TEST_LEVEL: String = "res://scenes/levels/test_level.tscn"
const PROTOTYPE_LEVEL: String = "res://scenes/levels/prototype_level.tscn"


func _check_containers(path: String) -> void:
	var level: Node = (load(path) as PackedScene).instantiate()
	add_child(level)
	for group: StringName in [Groups.PROJECTILES, Groups.PICKUPS]:
		var nodes: Array[Node] = get_tree().get_nodes_in_group(group)
		check_eq(nodes.size(), 1, "%s: one node in group %s" % [path, group])
		if nodes.size() == 1:
			check(level.is_ancestor_of(nodes[0]), "%s: the %s container is inside the level" % [path, group])


func test_test_level_has_containers() -> void:
	_check_containers(TEST_LEVEL)


func test_prototype_level_has_containers() -> void:
	_check_containers(PROTOTYPE_LEVEL)
