extends Node
## Global signal bus (autoload: Events).
##
## Systems that do not know about each other communicate through these signals,
## e.g. a gem emits `Events.gem_collected` and the HUD listens to it.
## Usage:
##   Events.gem_collected.emit(1)
##   Events.gem_collected.connect(_on_gem_collected)
##
## Add new global signals here. Keep signals that only one scene uses inside that scene.

@warning_ignore("unused_signal")
signal run_started

@warning_ignore("unused_signal")
signal run_ended(cause: StringName)

@warning_ignore("unused_signal")
signal gem_collected(amount: int)

@warning_ignore("unused_signal")
signal player_health_changed(current: int, maximum: int)
