extends Node
## State of the CURRENT run (autoload: RunState).
##
## Everything here is temporary and is cleared when the run ends (GDD 3.6, 3.11):
## health, run upgrades, current weapon, gems collected this run, etc.
## Persistent data (total gems, unlocks, settings) belongs in SaveData, NOT here.
##
## Values are placeholders until the design is tuned in the prototype.


func reset() -> void:
	## Called when a new run starts. Clear all run-only state here.
	pass
