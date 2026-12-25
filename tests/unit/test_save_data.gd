extends TestCase
## FP-17: SaveData keeps the gem total on disk (user://save.cfg, with a version field).
## A finished run adds its gems and saves BEFORE the results screen shows (TDD 9, QA-RESET-01);
## restarting mid-run adds nothing (TDD 2.4). Tests use their own file, never the real save.

const TEST_PATH: String = "user://test_save_data.cfg"
const RESULTS_SCENE: PackedScene = preload("res://scenes/ui/run_results.tscn")
const GAME_PATH: String = "res://scenes/game/game.tscn"

var _saved_path: String = ""
var _saved_total: int = 0


func _ready() -> void:
	# SaveData and RunState are autoloads shared by all tests: point them at a scratch file.
	_saved_path = SaveData.save_path
	_saved_total = SaveData.total_gems
	SaveData.save_path = TEST_PATH
	_delete_file()
	SaveData.total_gems = 0
	RunState.reset()
	SaveData.reset_settings()


func _exit_tree() -> void:
	Game.reset_intro_flags()
	_delete_file()
	SaveData.save_path = _saved_path
	SaveData.total_gems = _saved_total
	RunState.reset()
	SaveData.reset_settings()


func _delete_file() -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))


## Total stored in the file on disk, or -1 if there is no readable file.
func _total_on_disk() -> int:
	var config: ConfigFile = ConfigFile.new()
	if config.load(TEST_PATH) != OK:
		return -1
	return int(config.get_value("progress", "total_gems", -1))


func _write_config(total: Variant) -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("meta", "version", SaveData.SAVE_VERSION)
	config.set_value("progress", "total_gems", total)
	config.save(TEST_PATH)


func test_first_launch_without_a_file_starts_at_zero() -> void:
	SaveData.total_gems = 9
	SaveData.load_data()
	check_eq(SaveData.total_gems, 0, "no save file means no gems")


func test_total_survives_save_and_load() -> void:
	SaveData.total_gems = 7
	SaveData.save_data()
	SaveData.total_gems = 0
	SaveData.load_data()
	check_eq(SaveData.total_gems, 7, "the total comes back from disk")


func test_save_file_carries_a_version() -> void:
	SaveData.save_data()
	var config: ConfigFile = ConfigFile.new()
	check_eq(config.load(TEST_PATH), OK, "the file was written")
	check_eq(config.get_value("meta", "version", -1), SaveData.SAVE_VERSION, "version field for future migrations")


func test_finished_run_adds_its_gems_and_saves() -> void:
	Events.gem_collected.emit(4)
	Events.run_ended.emit(&"health")
	check_eq(SaveData.total_gems, 4, "the run's gems join the total")
	check_eq(_total_on_disk(), 4, "and are already on disk")


func test_gems_add_up_over_several_runs() -> void:
	Events.gem_collected.emit(4)
	Events.run_ended.emit(&"health")
	Events.run_started.emit()
	Events.gem_collected.emit(3)
	Events.run_ended.emit(&"health")
	check_eq(SaveData.total_gems, 7, "two runs add up")
	check_eq(_total_on_disk(), 7, "on disk too")


func test_restart_mid_run_adds_nothing() -> void:
	Events.gem_collected.emit(4)
	# Restart in the pause menu reloads game.tscn: run_started again, no run_ended (TDD 2.4).
	Events.run_started.emit()
	check_eq(SaveData.total_gems, 0, "an abandoned run adds no gems")
	check(not FileAccess.file_exists(TEST_PATH), "and writes nothing")


func test_run_without_gems_writes_nothing() -> void:
	Events.run_ended.emit(&"health")
	check_eq(SaveData.total_gems, 0, "still zero")
	check(not FileAccess.file_exists(TEST_PATH), "nothing to save, no file")


func test_total_is_banked_before_the_results_screen_reads_it() -> void:
	var results: RunResults = RESULTS_SCENE.instantiate() as RunResults
	add_child(results)
	SaveData.total_gems = 10
	Events.gem_collected.emit(5)
	Events.run_ended.emit(&"health")
	results.skip()
	check_eq(results.shown_total(), 15, "results show 10 + 5")


func test_dying_in_the_game_banks_the_run() -> void:
	# Straight into zone 1, as Retry does: the main menu would not start a run.
	Game._skip_menu_once = true
	Game._skip_tutorial_once = true
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	add_child(game)
	Events.gem_collected.emit(3)
	(game.get_node("World/Player") as Player).die(&"health")
	check_eq(SaveData.total_gems, 3, "death in game.tscn banks the gems")
	check_eq(_total_on_disk(), 3, "and saves them")


func test_corrupt_file_falls_back_to_zero() -> void:
	var file: FileAccess = FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string("[[[ not a config file")
	file.close()
	SaveData.total_gems = 5
	# ConfigFile logs the parse error itself.
	expect_error("ConfigFile parse error")
	SaveData.load_data()
	check_eq(SaveData.total_gems, 0, "an unreadable file starts a fresh tally")


func test_nonsense_totals_are_ignored() -> void:
	_write_config(-5)
	SaveData.load_data()
	check_eq(SaveData.total_gems, 0, "a negative total is ignored")
	_write_config("many")
	SaveData.load_data()
	check_eq(SaveData.total_gems, 0, "a text total is ignored")


func test_an_old_file_without_settings_uses_the_defaults() -> void:
	_write_config(12)
	SaveData.screen_shake = false
	SaveData.sfx_volume = 30
	SaveData.fullscreen = true
	SaveData.load_data()
	check_eq(SaveData.total_gems, 12, "the gem total is kept")
	check_eq([SaveData.screen_shake, SaveData.sfx_volume, SaveData.fullscreen], [true, 100, false], "default settings")


func test_settings_survive_save_and_load() -> void:
	SaveData.total_gems = 7
	SaveData.screen_shake = false
	SaveData.sfx_volume = 40
	SaveData.fullscreen = true
	SaveData.save_data()
	SaveData.reset_settings()
	SaveData.load_data()
	check_eq([SaveData.screen_shake, SaveData.sfx_volume, SaveData.fullscreen], [false, 40, true], "settings come back")
	check_eq(SaveData.total_gems, 7, "next to the gem total")


func test_nonsense_settings_are_ignored() -> void:
	_write_settings("yes", "loud", 3)
	SaveData.load_data()
	check_eq([SaveData.screen_shake, SaveData.sfx_volume, SaveData.fullscreen], [true, 100, false], "wrong types")
	_write_settings(false, 900, true)
	SaveData.load_data()
	check_eq([SaveData.screen_shake, SaveData.sfx_volume, SaveData.fullscreen], [false, 100, true], "volume is clamped")
	_write_settings(false, -20, true)
	SaveData.load_data()
	check_eq(SaveData.sfx_volume, 0, "from below too")


func test_reset_settings_writes_nothing() -> void:
	SaveData.sfx_volume = 10
	SaveData.reset_settings()
	check_eq(SaveData.sfx_volume, 100, "back to the default")
	check(not FileAccess.file_exists(TEST_PATH), "no file written")


func _write_settings(shake: Variant, volume: Variant, fullscreen: Variant) -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("settings", "screen_shake", shake)
	config.set_value("settings", "sfx_volume", volume)
	config.set_value("settings", "fullscreen", fullscreen)
	config.save(TEST_PATH)
