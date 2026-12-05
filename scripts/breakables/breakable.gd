class_name Breakable
extends StaticBody2D
## A solid block the player can stand on and shoot to pieces (FP-12, GDD 3.5, D-07).
##
## Built from components: `Health` (HealthComponent) and `GemDropper` do the work.
## Player bullets call take_hit() on this body (PlayerBullet contract). When Health says it
## died, the block removes itself, and GemDropper has already queued the gems.
## It does not move and never hurts the player.

@onready var _health: HealthComponent = $Health


func _ready() -> void:
	_health.died.connect(_on_died)


## Called by a player bullet. Damage goes through HealthComponent, never straight to queue_free().
func take_hit(damage: int) -> void:
	_health.take_damage(damage)


func _on_died() -> void:
	queue_free()
