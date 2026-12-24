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
##
## When it breaks it leaves `break_effects` and `debris_count` pieces of rubble (TDD 5.9).

## Every Breakable is in this group, so a breaking block can find its neighbours.
const GROUP: StringName = &"breakable_blocks"
## Centre-to-centre distance of two blocks that touch: one tile (level_metrics.md).
const TILE_SIZE: float = 16.0
const BREAK_FLASH: PackedScene = preload("res://scenes/fx/death_flash.tscn")
const BREAK_SMOKE: PackedScene = preload("res://scenes/fx/death_smoke.tscn")
const DEBRIS: PackedScene = preload("res://scenes/fx/debris.tscn")

## Chain break: seconds between a block breaking and the blocks touching it breaking (GDD 3.9).
@export var chain_delay: float = 0.08

## True on the gem block (`breakable_block.tscn`): ChunkStack may turn it into a block without
## gems when the level is built. Blocks placed by hand as plain, and the huge gem vein, keep false.
@export var random_gems: bool = false
## Art shown after remove_gems(): the sheet of `breakable_block_plain.tscn`, with the same number of
## variants, so the block keeps its variant and only loses the gem.
@export var plain_art: Texture2D
## Effects spawned where the block breaks (TDD 5.9).
@export var break_effects: Array[PackedScene] = [BREAK_FLASH, BREAK_SMOKE]
## One piece of rubble, thrown out when the block breaks.
@export var debris_scene: PackedScene = DEBRIS
## Pieces of rubble one break throws out.
@export var debris_count: int = 4

## Sounds (TDD 2.5). Null = silent. A hit that does not break the block, the break of a block with
## no gems, and the break of a block that drops gems (also the huge gem vein).
@export var hit_sound: AudioStream = preload("res://assets/audio/sfx/block-hit.mp3")
@export var break_sound: AudioStream = preload("res://assets/audio/sfx/block-break.mp3")
@export var gem_break_sound: AudioStream = preload("res://assets/audio/sfx/block-gem-break.mp3")

var _chain_pending: bool = false

@onready var _health: HealthComponent = $Health
## Optional. The huge gem vein draws with an AnimatedSprite2D (GemVeinSprite), which is not a
## Sprite2D, so this stays null for it.
@onready var _sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D


func _ready() -> void:
	add_to_group(GROUP)
	_health.died.connect(_on_died)
	if _sprite != null:
		_sprite.frame = randi() % _sprite.hframes


## Turns this block into one without gems: no GemDropper, and the art of the block without gems
## (`plain_art`). Use it while the level is built, not while the block is in play. Does nothing if
## it has no gems.
func remove_gems() -> void:
	var dropper: Node = get_node_or_null("GemDropper")
	if dropper == null:
		return
	remove_child(dropper)
	dropper.free()
	var sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D
	if sprite != null and plain_art != null:
		sprite.texture = plain_art


## Called by a player bullet. Damage goes through HealthComponent, never straight to queue_free().
func take_hit(damage: int) -> void:
	# A hit that breaks the block makes the break sound (in _on_died), not the hit sound as well.
	if _health.take_damage(damage) and not _health.is_dead():
		OneShotSfx.play(get_tree(), hit_sound)


## Chain break: breaks this block after `chain_delay` seconds. The break goes through Health.kill(),
## so the gems drop like after a shot. Does nothing if the block is already breaking.
func chain_break() -> void:
	if _chain_pending or _health.is_dead():
		return
	_chain_pending = true
	get_tree().create_timer(chain_delay).timeout.connect(_on_chain_timeout)


func _on_died() -> void:
	# The block is freed at once, so the sound is played by a node of its own (OneShotSfx).
	var drops_gems: bool = get_node_or_null("GemDropper") != null
	OneShotSfx.play(get_tree(), gem_break_sound if drops_gems else break_sound)
	for effect: PackedScene in break_effects:
		Effects.spawn(self, effect, global_position)
	for i: int in debris_count:
		Effects.spawn(self, debris_scene, global_position)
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
