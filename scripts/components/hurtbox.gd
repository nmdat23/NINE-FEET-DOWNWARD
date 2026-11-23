class_name Hurtbox
extends Area2D
## Receives player bullets (TDD 5.1) and forwards the damage to a HealthComponent.
## Put it on layer `enemy`: player bullets call take_hit() on contact.

@export var health: HealthComponent


func take_hit(damage: int) -> void:
	health.take_damage(damage)
