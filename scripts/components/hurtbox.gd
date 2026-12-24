class_name Hurtbox
extends Area2D
## Receives player bullets (TDD 5.1) and forwards the damage to a HealthComponent.
## Put it on layer `enemy`: player bullets call take_hit() on contact.

@export var health: HealthComponent
## True on an enemy bullets cannot hurt: the turtle (D-29). take_hit() then does nothing, and a
## player bullet that touches it breaks with a spark, even a piercing one (TDD 5.1).
@export var bullet_proof: bool = false


func take_hit(damage: int) -> void:
	if bullet_proof:
		return
	health.take_damage(damage)
