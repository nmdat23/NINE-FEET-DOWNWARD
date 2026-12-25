extends TestCase
## VS-04: pause menu with its settings and the Restart and Quit questions (TDD 4.6).

const MENU_SCENE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")
const MOVE: AudioStream = preload("res://assets/audio/sfx/menu-select.mp3")

var menu: PauseMenu
var restarts: int = 0
var quits: int = 0
## Whether the game was still paused when a signal arrived.
var paused_at_signal: bool = false


func _ready() -> void:
	_clear_sounds()
	SaveData.reset_settings()
	menu = MENU_SCENE.instantiate() as PauseMenu
	add_child(menu)
	menu.restart_requested.connect(_on_restart)
	menu.quit_requested.connect(_on_quit)


func _exit_tree() -> void:
	_clear_sounds()
	get_tree().paused = false
	Input.action_release("jump")
	SaveData.reset_settings()
	GameSettings.apply()


func _on_restart() -> void:
	restarts += 1
	paused_at_signal = get_tree().paused


func _on_quit() -> void:
	quits += 1
	paused_at_signal = get_tree().paused


## Presses a real key, as the keyboard would send it.
func _key(key: Key, echo: bool = false) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	event.echo = echo
	get_viewport().push_input(event)


## Moves to an item of the current page and takes it.
func _take(id: StringName) -> void:
	for i: int in menu.item_ids().size():
		if menu.selected_id() == id:
			break
		menu.move_selection(1)
	check_eq(menu.selected_id(), id, "the page has this item")
	menu.select()


func _title() -> String:
	return (menu.get_node("Center/Box/TitleLabel") as Label).text


func _warning_shown() -> bool:
	return (menu.get_node("Center/Box/WarningLabel") as Label).visible


## Text in the value column of an item, e.g. "ON".
func _value_of(id: StringName) -> String:
	var row: Node = menu.get_node("Center/Box/Items").get_child(menu.item_ids().find(id))
	return (row.get_node("Value") as Label).text


func test_hidden_until_opened_and_works_while_paused() -> void:
	check(not menu.visible, "hidden")
	check(not menu.is_open, "closed")
	check_eq(menu.process_mode, Node.PROCESS_MODE_ALWAYS, "it must work while the game is paused")
	check_eq(menu.layer, 15, "above the HUD and the choice panel, below Run Results")


func test_open_pauses_and_close_resumes() -> void:
	menu.open(true)
	check(menu.visible and menu.is_open, "shown")
	check(get_tree().paused, "the game stands still")
	check_eq(_title(), "Paused", "first page")
	check_eq(menu.selected_id(), PauseMenu.ITEM_RESUME, "on Resume")
	Input.action_press("jump")
	menu.close()
	check(not menu.visible and not menu.is_open, "hidden again")
	check(not get_tree().paused, "the game goes on")
	check(not Input.is_action_pressed("jump"), "the press that chose Resume does not make the cat jump")


func test_does_not_open_over_another_pause() -> void:
	get_tree().paused = true
	menu.open(true)
	check(not menu.is_open, "the choice panel owns the pause")
	menu.close()
	check(get_tree().paused, "and closing a closed menu does not resume the game")


func test_restart_is_offered_only_in_a_run() -> void:
	menu.open(false)
	check_eq(menu.item_ids(), [PauseMenu.ITEM_RESUME, PauseMenu.ITEM_SETTINGS, PauseMenu.ITEM_QUIT] as Array[StringName],
			"at the mouth of the well")
	menu.close()
	menu.open(true)
	check_eq(menu.item_ids(), [PauseMenu.ITEM_RESUME, PauseMenu.ITEM_RESTART, PauseMenu.ITEM_SETTINGS,
			PauseMenu.ITEM_QUIT] as Array[StringName], "in a run")


func test_total_gems_is_on_the_first_page_only() -> void:
	var saved_total: int = SaveData.total_gems
	SaveData.total_gems = 2048
	menu.open(true)
	var label: Label = menu.get_node("Center/Box/TotalGemsLabel") as Label
	check(label.visible, "shown on Paused")
	check_eq(label.text, "Total gems: 2048", "banked gems")
	_take(PauseMenu.ITEM_SETTINGS)
	check(not label.visible, "not on Settings")
	SaveData.total_gems = saved_total


func test_both_key_sets_move_and_wrap() -> void:
	menu.open(true)
	_key(KEY_A)
	check_eq(menu.selected_id(), PauseMenu.ITEM_QUIT, "left from the first item wraps to the last")
	_key(KEY_RIGHT)
	check_eq(menu.selected_id(), PauseMenu.ITEM_RESUME, "right wraps back")
	_key(KEY_DOWN)
	check_eq(menu.selected_id(), PauseMenu.ITEM_RESTART, "down is next")
	_key(KEY_UP)
	_key(KEY_UP)
	check_eq(menu.selected_id(), PauseMenu.ITEM_QUIT, "up is previous and wraps")


func test_a_held_key_counts_once() -> void:
	menu.open(true)
	_key(KEY_RIGHT)
	_key(KEY_RIGHT, true)
	check_eq(menu.selected_id(), PauseMenu.ITEM_RESTART, "key repeat is ignored")


func test_one_press_of_space_selects_once() -> void:
	# Space is both jump and ui_accept. Taken twice it would open Settings and leave it again.
	menu.open(false)
	menu.move_selection(1)
	_key(KEY_SPACE)
	check_eq(_title(), "Settings", "one press, one selection")


func test_enter_selects() -> void:
	menu.open(false)
	_key(KEY_ENTER)
	check(not menu.is_open, "Enter on Resume closes the menu")


func test_esc_goes_back_one_step() -> void:
	menu.open(true)
	_take(PauseMenu.ITEM_SETTINGS)
	_key(KEY_ESCAPE)
	check_eq(_title(), "Paused", "Settings goes back to Paused")
	check_eq(menu.selected_id(), PauseMenu.ITEM_SETTINGS, "on the item it came from")
	_take(PauseMenu.ITEM_QUIT)
	_key(KEY_ESCAPE)
	check_eq(menu.selected_id(), PauseMenu.ITEM_QUIT, "the question does the same")
	_key(KEY_ESCAPE)
	check(not menu.is_open, "Esc on Paused closes the menu")
	check_eq(quits, 0, "and nothing was quit")


func test_back_and_no_return_to_their_item() -> void:
	menu.open(true)
	_take(PauseMenu.ITEM_SETTINGS)
	check_eq(menu.selected_id(), PauseMenu.ITEM_BACK, "Settings starts on Back")
	menu.select()
	check_eq(menu.selected_id(), PauseMenu.ITEM_SETTINGS, "Back")
	_take(PauseMenu.ITEM_RESTART)
	_take(PauseMenu.ITEM_NO)
	check_eq(menu.selected_id(), PauseMenu.ITEM_RESTART, "No")
	check_eq(restarts, 0, "nothing restarted")
	check(get_tree().paused, "still paused")


func test_yes_restarts_once_with_the_game_running() -> void:
	menu.open(true)
	_take(PauseMenu.ITEM_RESTART)
	check_eq(_title(), "Restart?", "asks first")
	check_eq(menu.selected_id(), PauseMenu.ITEM_YES, "on Yes")
	menu.select()
	check_eq([restarts, quits], [1, 0], "only restart, once")
	check(not paused_at_signal, "the new run must not start paused")
	check(not menu.is_open, "menu closed")


func test_yes_quits_once() -> void:
	menu.open(true)
	_take(PauseMenu.ITEM_QUIT)
	check_eq(_title(), "Quit?", "asks first")
	menu.select()
	check_eq([restarts, quits], [0, 1], "only quit, once")


func test_the_gem_warning_shows_only_in_a_run() -> void:
	menu.open(true)
	check(not _warning_shown(), "not on Paused")
	_take(PauseMenu.ITEM_QUIT)
	check(_warning_shown(), "quitting a run loses its gems")
	menu.back()
	menu.close()
	menu.open(false)
	_take(PauseMenu.ITEM_QUIT)
	check(not _warning_shown(), "nothing to lose at the mouth of the well")


func test_settings_change_in_place() -> void:
	menu.open(true)
	_take(PauseMenu.ITEM_SETTINGS)
	_take(PauseMenu.ITEM_SHAKE)
	check(not SaveData.screen_shake, "shake off")
	check_eq(_value_of(PauseMenu.ITEM_SHAKE), "OFF", "and shown")
	check_eq(menu.selected_id(), PauseMenu.ITEM_SHAKE, "the cursor stays")
	_take(PauseMenu.ITEM_SOUND)
	check_eq(SaveData.sfx_volume, 90, "one step down")
	check_eq(_value_of(PauseMenu.ITEM_SOUND), "90%", "and shown")
	_take(PauseMenu.ITEM_FULLSCREEN)
	check(SaveData.fullscreen, "full screen on")
	check_eq(_value_of(PauseMenu.ITEM_FULLSCREEN), "ON", "and shown")


func test_freeing_the_open_menu_resumes_the_game() -> void:
	menu.open(true)
	menu.free()
	check(not get_tree().paused, "a scene reload must not start paused")

func _clear_sounds() -> void:
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		node.free()


## The one-shot sounds that play `stream` now.
func _sounds_of(stream: AudioStream) -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		if (node as AudioStreamPlayer).stream == stream:
			found.append(node)
	return found


func test_moving_the_cursor_plays_the_move_sound() -> void:
	menu.open(true)
	check(menu.move_sound == MOVE, "the menu has the menu-select sound")
	menu.move_selection(1)
	await get_tree().process_frame
	check_eq(_sounds_of(MOVE).size(), 1, "one sound for one move")
	menu.move_selection(-1)
	await get_tree().process_frame
	check_eq(_sounds_of(MOVE).size(), 2, "and one for the next")


func test_a_closed_menu_makes_no_move_sound() -> void:
	menu.move_selection(1)
	await get_tree().process_frame
	check_eq(_sounds_of(MOVE).size(), 0, "a closed menu does not move")
