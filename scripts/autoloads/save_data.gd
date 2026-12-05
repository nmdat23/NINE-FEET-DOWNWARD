extends Node
## Persistent data saved to disk (autoload: SaveData).
##
## Survives death and closing the game (GDD 3.8, 3.11):
## total gem tally, unlocked modes/content, settings (volume, screen shake...).
## Run-only data (health, upgrades) belongs in RunState, NOT here.

const SAVE_PATH: String = "user://save.cfg"

## Gems banked over all finished runs. The Run Results screen shows it (FP-15).
## FP-17 adds this run's gems on `run_ended` and saves it to disk.
var total_gems: int = 0


func load_data() -> void:
	## TODO: read SAVE_PATH (e.g. with ConfigFile) when the unlock system is designed.
	pass


func save_data() -> void:
	## TODO: write SAVE_PATH.
	pass
