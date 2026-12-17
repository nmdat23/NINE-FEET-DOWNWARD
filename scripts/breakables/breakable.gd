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

## Every Breakable is in this group, so a breaking block can find its neighbours.
const GROUP: StringName = &"breakable_blocks"
## Centre-to-centre distance of two blocks that touch: one tile (level_metrics.md).
const TILE_SIZE: float = 16.0
## Look of a block that lost its gems. The same colours as `breakable_block_plain.tscn`.
const PLAIN_COLOR: Color = Color(0.55, 0.42, 0.32, 1.0)
const PLAIN_CRACKS_COLOR: Color = Color(0.2, 0.12, 0.08, 1.0)

## Chain break: seconds between a block breaking and the blocks touching it breaking (GDD 3.9).
@export var chain_delay: float = 0.08

## True on the gem block (`breakable_block.tscn`): ChunkStack may turn it into a block without
## gems when the level is built. Blocks placed by hand as plain, and the huge gem vein, keep false.
@export var random_gems: bool = false

var _chain_pending: bool = false

@onready var _health: HealthComponent = $Health


func _ready() -> void:
	add_to_group(GROUP)
	_health.died.connect(_on_died)


## Turns this block into one without gems: no GemDropper, no gem mark, the plain colours. Use it
## while the level is built, not while the block is in play. Does nothing if it has no gems.
func remove_gems() -> void:
	var dropper: Node = get_node_or_null("GemDropper")
	if dropper == null:
		return
	remove_child(dropper)
	dropper.free()
	var mark: CanvasItem = get_node_or_null("GemMark") as CanvasItem
	if mark != null:
		mark.visible = false
	var body: Polygon2D = get_node_or_null("Placeholder") as Polygon2D
	if body != null:
		body.color = PLAIN_COLOR
	var cracks: Line2D = get_node_or_null("Cracks") as Line2D
	if cracks != null:
		cracks.default_color = PLAIN_CRACKS_COLOR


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
