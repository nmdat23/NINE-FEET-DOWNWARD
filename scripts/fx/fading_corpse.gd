class_name FadingCorpse
extends Sprite2D
## What a dead enemy leaves behind: the turtle's shell (D-34, TDD 5.9).
##
## Only a picture: no collision, it gives nothing and hurts no one. The gems drop when the enemy
## dies, as before. It stays where the enemy died for `hold_time`, fades out over `fade_time`,
## then frees itself. It also frees itself if it leaves the screen first.

## Seconds the shell stays fully shown.
@export var hold_time: float = 1.0
## Seconds it takes to fade out.
@export var fade_time: float = 1.0


func _ready() -> void:
	var tween: Tween = create_tween()
	tween.tween_interval(hold_time)
	tween.tween_property(self, "modulate:a", 0.0, fade_time)
	tween.tween_callback(queue_free)
	var notifier: VisibleOnScreenNotifier2D = get_node_or_null("VisibleOnScreenNotifier2D") as VisibleOnScreenNotifier2D
	if notifier != null:
		notifier.screen_exited.connect(queue_free)
