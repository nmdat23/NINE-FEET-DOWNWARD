extends Node
## Persistent data saved to disk (autoload: SaveData).
##
## Survives death and closing the game (GDD 3.8, 3.11):
## total gem tally, unlocked modes/content, settings (volume, screen shake...).
## Run-only data (health, upgrades) belongs in RunState, NOT here.
##
## On `Events.run_ended` it adds the run's gems (RunState.gems_collected) to the total and writes
## the file at once, before the Run Results screen shows (TDD 9, QA-RESET-01). This autoload
## connects before any scene node, so it runs first. Restarting mid-run emits no `run_ended`,
## so an abandoned run adds nothing (TDD 2.4).

const SAVE_PATH: String = "user://save.cfg"
## Format version written to the file, for migrating old saves later.
const SAVE_VERSION: int = 1

## Where the file lives. Only tests change it, so they never touch the player's real save.
var save_path: String = SAVE_PATH
## Gems banked over all finished runs. Read only from outside.
var total_gems: int = 0


func _ready() -> void:
	load_data()
	Events.run_ended.connect(_on_run_ended)


## Reads the file. A missing, unreadable or nonsensical file means a fresh tally.
func load_data() -> void:
	total_gems = 0
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(save_path)
	if error == ERR_FILE_NOT_FOUND:
		return
	if error != OK:
		push_warning("SaveData: cannot read %s (error %d), starting a fresh tally" % [save_path, error])
		return
	var version: Variant = config.get_value("meta", "version", 0)
	if typeof(version) == TYPE_INT and int(version) > SAVE_VERSION:
		push_warning("SaveData: %s was written by a newer version of the game" % save_path)
	var stored: Variant = config.get_value("progress", "total_gems", 0)
	if typeof(stored) == TYPE_INT and int(stored) > 0:
		total_gems = int(stored)


## Writes the file.
func save_data() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("meta", "version", SAVE_VERSION)
	config.set_value("progress", "total_gems", total_gems)
	var error: Error = config.save(save_path)
	if error != OK:
		push_error("SaveData: cannot write %s (error %d)" % [save_path, error])


func _on_run_ended(_cause: StringName) -> void:
	if RunState.gems_collected <= 0:
		return
	total_gems += RunState.gems_collected
	save_data()
