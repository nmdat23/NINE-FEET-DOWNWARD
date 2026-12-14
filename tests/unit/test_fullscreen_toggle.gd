extends TestCase
## F11 switches the game between a window and full screen (TDD 2.2, 4).
## Headless Godot has no real window, so these tests check the key and the choice of mode.

const GAME_PATH: String = "res://scenes/game/game.tscn"


## Counts the toggles instead of touching the window.
class CountingToggle extends FullscreenToggle:
	var count: int = 0

	func toggle() -> void:
		count += 1


func _exit_tree() -> void:
	get_tree().paused = false


func _press(echo: bool = false) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = KEY_F11
	event.pressed = true
	event.echo = echo
	get_viewport().push_input(event)


func test_next_mode_switches_between_window_and_full_screen() -> void:
	check_eq(FullscreenToggle.next_mode(Window.MODE_WINDOWED), Window.MODE_FULLSCREEN, "window goes full screen")
	check_eq(FullscreenToggle.next_mode(Window.MODE_MAXIMIZED), Window.MODE_FULLSCREEN, "maximized goes full screen")
	check_eq(FullscreenToggle.next_mode(Window.MODE_FULLSCREEN), Window.MODE_WINDOWED, "full screen goes back")
	check_eq(FullscreenToggle.next_mode(Window.MODE_EXCLUSIVE_FULLSCREEN), Window.MODE_WINDOWED, "exclusive too")


func test_f11_toggles_once_per_press() -> void:
	var toggle: CountingToggle = CountingToggle.new()
	add_child(toggle)
	_press()
	check_eq(toggle.count, 1, "F11 toggles full screen")
	_press(true)
	check_eq(toggle.count, 1, "holding F11 does not toggle again")


func test_f11_works_while_the_game_is_paused() -> void:
	var toggle: CountingToggle = CountingToggle.new()
	add_child(toggle)
	get_tree().paused = true
	_press()
	check_eq(toggle.count, 1, "F11 works while paused")


func test_game_scene_has_the_toggle() -> void:
	var game: Node = (load(GAME_PATH) as PackedScene).instantiate()
	check(game.get_node_or_null("FullscreenToggle") is FullscreenToggle, "game.tscn has FullscreenToggle (TDD 4)")
	game.free()
