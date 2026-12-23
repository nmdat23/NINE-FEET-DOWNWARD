class_name Hitbox
extends Area2D
## Deals contact damage to the bodies it overlaps (TDD 5.1), e.g. the player.
##
## The owner calls hit_overlapping() every physics frame, after its stomp check,
## so a stomp always wins over contact damage. The target's own invulnerability
## (HealthComponent.invulnerable_time) stops the damage repeating every frame.
## The target gets this hitbox's position too, so the player is pushed away from it (D-33).

@export var damage: int = 1


func hit_overlapping() -> void:
	for body: Node2D in get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
