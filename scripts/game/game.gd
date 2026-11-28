class_name Game
extends Node2D
## Root of one run (scenes/game/game.tscn, TDD 4).
##
## The only emitter of Events.run_started and Events.run_ended (TDD 2.4).
## Handles the `restart` action until main.tscn exists (Phase 2).

@onready var _player: Player = $World/Player


func _ready() -> void:
	_player.died.connect(_on_player_died)
	Events.run_started.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _on_player_died(cause: StringName) -> void:
	# Player.die() ignores repeat calls, so this runs once per run.
	Events.run_ended.emit(cause)
