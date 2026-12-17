class_name Breakable
extends StaticBody2D
## A solid block the player can stand on and shoot to pieces (FP-12, GDD 3.5, D-07).
##
## Built from components: `Health` (HealthComponent) and `GemDropper` do the work.
## Player bullets call take_hit() on this body (PlayerBullet contract). When Health says it
## died, the block removes itself, and GemDropper has already queued the gems.
## It does not move and never hurts the player.
##
## With the Chain break upgrade (GDD 3.9) a block that breaks also breaks the blocks touching it,
## one after another. Blocks find each other through the `breakable_blocks` group.
##
## `Sprite` holds the art variants side by side (`hframes`). Each block shows one at random, so
## a row of blocks does not repeat the same tile.

## Every Breakable is in this group, so a breaking block can find its neighbours.
const GROUP: StringName = &"breakable_blocks"
## Centre-to-centre distance of two blocks that touch: one tile (level_metrics.md).
const TILE_SIZE: float = 16.0

## Chain break: seconds between a block breaking and the blocks touching it breaking (GDD 3.9).
@export var chain_delay: float = 0.08

var _chain_pending: bool = false

@onready var _health: HealthComponent = $Health
@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group(GROUP)
	_health.died.connect(_on_died)
	_sprite.frame = randi() % _sprite.hframes


## Called by a player bullet. Damage goes through HealthComponent, never straight to queue_free().
func take_hit(damage: int) -> void:
	_health.take_damage(damage)


## Chain break: breaks this block after `chain_delay` seconds. The break goes through Health.kill(),
## so the gems drop like after a shot. Does nothing if the block is already breaking.
func chain_break() -> void:
	if _chain_pending or _health.is_dead():
		return
	_chain_pending = true
	get_tree().create_timer(chain_delay).timeout.connect(_on_chain_timeout)


func _on_died() -> void:
	if RunState.has_upgrade(&"chain_break"):
		_start_chain()
	if _chain_pending:
		# Killed by a chain, from a timer: GemDropper has queued its gems with call_deferred, and
		# freeing now would delete it first. Deferred, the free runs after the drop.
		queue_free.call_deferred()
	else:
		queue_free()


## Asks the blocks that touch this one (up, down, left, right; not diagonals) to break next.
func _start_chain() -> void:
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var other: Breakable = node as Breakable
		if other == null or other == self:
			continue
		var distance: float = global_position.distance_to(other.global_position)
		if absf(distance - TILE_SIZE) < 1.0:
			other.chain_break()


func _on_chain_timeout() -> void:
	_health.kill()
