class_name TerrainSpikes
extends Node2D
## Fixed spikes on the terrain, one tile wide (D-23, VS-03).
##
## Touching them from any side costs health and knocks the player up without a refill,
## through the SpikeTop child (damage and bounce_force are set there). Bullets pass
## through: nothing here is on a layer they detect. Level designers place this scene
## under a chunk's `Hazards` node, at the centre of a tile (level_metrics.md 6.3).
##
## The scene sets process_physics_priority to -1 and makes the SpikeTop area a full tile
## tall. Both are needed: the player falls up to 8 px per frame, and if its feet reach the
## floor before the spikes react, landing refills the ammo.
##
## `Sprite` holds the art variants side by side (`hframes`). Each spike shows one at random,
## so a row of spikes does not repeat the same tile.

@onready var _spike_top: SpikeTop = $SpikeTop
@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	_sprite.frame = randi() % _sprite.hframes


func _physics_process(_delta: float) -> void:
	for body: Node2D in _spike_top.get_overlapping_bodies():
		var player: Player = body as Player
		if player != null and _hurts(player):
			_spike_top.apply_spike(player)


## Not SpikeTop.try_spike(): that only reacts to a falling player (D-17). A player who is
## rising and invulnerable has just been knocked up, so it is left alone. An invulnerable
## player on the floor is still knocked up, or it could stand there and refill.
func _hurts(player: Player) -> bool:
	return player.stomp_speed() >= 0.0 or not player.health.is_invulnerable()
