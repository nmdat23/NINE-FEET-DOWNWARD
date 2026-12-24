class_name OneShotEffect
extends AnimatedSprite2D
## Plays its animation once where it was spawned, then frees itself (TDD 5.9).
## Its SpriteFrames animation must not loop, or it never ends.


func _ready() -> void:
	animation_finished.connect(queue_free)
	play()
