class_name Game
extends Node2D
## Root of one run (scenes/game/game.tscn, TDD 4).
##
## The only emitter of Events.run_started and Events.run_ended (TDD 2.4).
## Handles the `restart` action until main.tscn exists (Phase 2).

@onready var _player: Player = $World/Player
@onready var _hud: Hud = $HUD
@onready var _run_results: RunResults = $RunResults


func _ready() -> void:
	_player.died.connect(_on_player_died)
	# Ammo has no global signal (TDD 4.2). WeaponMount sends its first update
	# deferred, so connecting here still catches the starting ammo.
	_player.ammo_changed.connect(_hud.set_ammo)
	_run_results.retry_requested.connect(_restart)
	Events.run_started.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_restart()


## Retry from Run Results does the same as the restart key (TDD 4.3).
func _restart() -> void:
	get_tree().reload_current_scene()


func _on_player_died(cause: StringName) -> void:
	# Player.die() ignores repeat calls, so this runs once per run.
	Events.run_ended.emit(cause)
