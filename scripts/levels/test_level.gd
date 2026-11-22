extends Node2D
## Sandbox room for the core skeleton. Press R (action `restart`) to reload at any time.


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
