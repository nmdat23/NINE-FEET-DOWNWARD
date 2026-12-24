class_name GemDropper
extends Node2D
## Drops gems when its HealthComponent dies (TDD 5.1, D-07).
##
## Put it as a child of an enemy or a breakable, at the point the gems should come from,
## and set `health` in the scene. Gems go into the node in group `pickups` (TDD 4.1),
## never under the dying node, so they outlive it. Without such a container it logs an
## error and drops nothing (it never falls back to the current scene).
## It does not count or collect gems: Gem and RunState do.

## The health this dropper listens to. A sibling, so the parent scene assigns it.
@export var health: HealthComponent
## Scene of one gem.
@export var gem_scene: PackedScene = preload("res://scenes/pickups/gem.tscn")
## How many gems one death drops. To be balanced in playtesting (GDD 6).
@export var count: int = 1


func _ready() -> void:
	if health == null:
		push_error("GemDropper: health is not set")
		return
	health.died.connect(_on_died)


func _on_died() -> void:
	# Deferred: died is often emitted from a physics callback (a bullet hit), where adding
	# collision nodes is not allowed. The position is taken now, before the owner is freed.
	_drop_gems.call_deferred(global_position)


## How many gems one death drops: `count` times the class's `RunState.gem_drop_scale`, rounded.
func drop_count() -> int:
	return maxi(roundi(float(count) * RunState.gem_drop_scale), 0)


func _drop_gems(at: Vector2) -> void:
	var amount: int = drop_count()
	if amount <= 0:
		return
	var container: Node = get_tree().get_first_node_in_group(Groups.PICKUPS)
	if container == null:
		push_error("GemDropper: no node in group 'pickups' (TDD 4.1)")
		return
	for i: int in amount:
		var gem: Gem = gem_scene.instantiate() as Gem
		container.add_child(gem)
		gem.global_position = at
		gem.toss()
