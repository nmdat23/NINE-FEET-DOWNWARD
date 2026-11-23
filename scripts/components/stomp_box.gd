class_name StompBox
extends Area2D
## Top of a stompable enemy (TDD 5.1, D-06).
##
## The owner calls try_stomp() every physics frame BEFORE dealing contact
## damage, so a stomp always wins. On true, the owner dies.

@export var rules: StompRules


## Stomps a player who is coming down onto this box. Returns true if it did.
func try_stomp() -> bool:
	for body: Node2D in get_overlapping_bodies():
		var player: Player = body as Player
		if player != null and not player.is_dead and player.stomp_speed() > 0.0:
			apply_stomp(player)
			return true
	return false


## Judges the stomp like a landing, then refills ammo and bounces if still alive.
func apply_stomp(player: Player) -> void:
	player.resolve_impact(player.stomp_speed())
	if player.is_dead:
		return
	player.refill_ammo()
	if rules.bounce_enabled:
		player.bounce(rules.bounce_force)
