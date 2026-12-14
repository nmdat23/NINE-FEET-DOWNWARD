class_name FullscreenToggle
extends Node
## Switches the game between a window and full screen on F11 (TDD 2.2).
## The settings screen replaces this key in Phase 2.

const TOGGLE_ACTION: StringName = &"toggle_fullscreen"


func _ready() -> void:
	# The key must also work while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(TOGGLE_ACTION):
		toggle()


## Window mode to switch to from `current`.
static func next_mode(current: Window.Mode) -> Window.Mode:
	if current == Window.MODE_FULLSCREEN or current == Window.MODE_EXCLUSIVE_FULLSCREEN:
		return Window.MODE_WINDOWED
	return Window.MODE_FULLSCREEN


## Switches the game window to the other mode.
func toggle() -> void:
	var window: Window = get_window()
	window.mode = next_mode(window.mode)
