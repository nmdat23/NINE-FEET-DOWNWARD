extends Node
## State of the CURRENT run (autoload: RunState).
##
## Everything here is temporary and is cleared when a new run starts (GDD 3.6, 3.11):
## gems collected this run, and later health, run upgrades, current weapon, etc.
## Persistent data (total gems, unlocks, settings) belongs in SaveData, NOT here.
##
## RunState is the only writer of the run's gem count (TDD 2.4). It listens to
## `Events.gem_collected` and `Events.run_started`. UI listens to `gems_changed`,
## never to `gem_collected`, so it cannot read the count before it has been updated.
## Nodes inside game.tscn must not read RunState in `_ready()`: it still holds the
## previous run until `run_started` (TDD 2.4, start-of-run order).

## Emitted after every change of `gems`, including the reset to 0.
signal gems_changed(total: int)

## Gems collected in this run. Read only from outside.
var gems: int = 0


func _ready() -> void:
	Events.run_started.connect(reset)
	Events.gem_collected.connect(_on_gem_collected)


## Clears all run-only state. Called on `Events.run_started` (new run, including after R or death).
func reset() -> void:
	gems = 0
	gems_changed.emit(gems)


func _on_gem_collected(amount: int) -> void:
	if amount <= 0:
		return
	gems += amount
	gems_changed.emit(gems)
