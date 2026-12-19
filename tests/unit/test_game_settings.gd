extends TestCase
## VS-04: GameSettings changes a setting, applies it and saves it (TDD 4.6).

const TEST_PATH: String = "user://test_game_settings.cfg"

var _saved_path: String = ""


func _ready() -> void:
	_saved_path = SaveData.save_path
	SaveData.save_path = TEST_PATH
	_delete_file()
	SaveData.reset_settings()
	GameSettings.apply()


func _exit_tree() -> void:
	_delete_file()
	SaveData.save_path = _saved_path
	SaveData.reset_settings()
	GameSettings.apply()


func _delete_file() -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))


## Forgets the settings in memory and reads them back from the file.
func _reload() -> void:
	SaveData.reset_settings()
	SaveData.load_data()


func _sfx_bus() -> int:
	return AudioServer.get_bus_index(&"SFX")


func test_screen_shake_is_applied_and_saved() -> void:
	GameSettings.set_screen_shake(false)
	check(not DescentCamera.shake_enabled, "the camera stops shaking")
	_reload()
	check(not SaveData.screen_shake, "still off after loading the file")
	GameSettings.set_screen_shake(true)
	check(DescentCamera.shake_enabled, "and can be turned back on")


func test_sfx_volume_sets_the_bus_and_is_saved() -> void:
	GameSettings.set_sfx_volume(50)
	check(absf(AudioServer.get_bus_volume_db(_sfx_bus()) - linear_to_db(0.5)) < 0.01, "the SFX bus is at half volume")
	check(not AudioServer.is_bus_mute(_sfx_bus()), "and can be heard")
	_reload()
	check_eq(SaveData.sfx_volume, 50, "kept in the file")


func test_zero_volume_mutes_the_bus() -> void:
	GameSettings.set_sfx_volume(0)
	check(AudioServer.is_bus_mute(_sfx_bus()), "0% is silent")
	GameSettings.set_sfx_volume(100)
	check(not AudioServer.is_bus_mute(_sfx_bus()), "100% can be heard again")
	check(absf(AudioServer.get_bus_volume_db(_sfx_bus())) < 0.01, "at the normal level")


func test_volume_is_clamped() -> void:
	GameSettings.set_sfx_volume(250)
	check_eq(SaveData.sfx_volume, 100, "not above 100")
	GameSettings.set_sfx_volume(-5)
	check_eq(SaveData.sfx_volume, 0, "not below 0")


func test_next_volume_goes_down_and_wraps() -> void:
	check_eq(GameSettings.next_volume(100), 90, "one step down")
	check_eq(GameSettings.next_volume(10), 0, "down to silent")
	check_eq(GameSettings.next_volume(0), 100, "then back to full")
	check_eq(GameSettings.next_volume(5), 0, "an odd value from the file never goes below 0")


func test_fullscreen_is_saved() -> void:
	GameSettings.set_fullscreen(true)
	_reload()
	check(SaveData.fullscreen, "kept in the file")
	GameSettings.set_fullscreen(false)
	_reload()
	check(not SaveData.fullscreen, "and off again")


func test_window_mode_follows_the_setting() -> void:
	# The headless window cannot change mode, so this checks the decision only.
	check_eq(GameSettings.window_mode(Window.MODE_WINDOWED, true), Window.MODE_FULLSCREEN, "window goes full screen")
	check_eq(GameSettings.window_mode(Window.MODE_MAXIMIZED, true), Window.MODE_FULLSCREEN, "maximized too")
	check_eq(GameSettings.window_mode(Window.MODE_FULLSCREEN, false), Window.MODE_WINDOWED, "full screen goes back")
	check_eq(GameSettings.window_mode(Window.MODE_EXCLUSIVE_FULLSCREEN, false), Window.MODE_WINDOWED, "exclusive too")


func test_window_mode_is_kept_when_it_already_matches() -> void:
	check_eq(GameSettings.window_mode(Window.MODE_MAXIMIZED, false), Window.MODE_MAXIMIZED,
			"a restart must not shrink a maximized window")
	check_eq(GameSettings.window_mode(Window.MODE_EXCLUSIVE_FULLSCREEN, true), Window.MODE_EXCLUSIVE_FULLSCREEN,
			"already full screen")


func test_apply_uses_what_the_file_holds() -> void:
	SaveData.screen_shake = false
	SaveData.sfx_volume = 0
	GameSettings.apply()
	check(not DescentCamera.shake_enabled, "shake")
	check(AudioServer.is_bus_mute(_sfx_bus()), "volume")
