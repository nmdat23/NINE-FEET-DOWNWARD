class_name SpikeTop
extends Area2D
## Spiked top of an enemy that cannot be stomped (D-17).
##
## The owner calls try_spike() every physics frame BEFORE dealing contact
## damage, so a player landing on top gets the spike reaction, not a plain hit.
## A child CPUParticles2D named Sparks, if there is one, plays when the player
## lands on the spikes (FP-05), so the spikes read as the thing that hurt.

@export var damage: int = 1
## Upward speed after landing on the spikes, px/s. About half of jump_velocity.
@export var bounce_force: float = 165.0


## Reacts to a player who is coming down onto the spikes. Returns true if it did.
func try_spike() -> bool:
	for body: Node2D in get_overlapping_bodies():
		var player: Player = body as Player
		if player != null and not player.is_dead and player.stomp_speed() > 0.0:
			apply_spike(player)
			return true
	return false


## Hurts the player and knocks it up a little. No ammo refill, the enemy lives.
func apply_spike(player: Player) -> void:
	if player.is_dead:
		return
	player.take_damage(damage)
	player.hurt_bounce(bounce_force)
	_play_sparks()


func _play_sparks() -> void:
	var sparks: CPUParticles2D = get_node_or_null("Sparks") as CPUParticles2D
	if sparks != null:
		sparks.restart()
