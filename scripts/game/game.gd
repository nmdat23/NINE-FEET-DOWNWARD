class_name Game
extends Node2D
## Root of one run (scenes/game/game.tscn, TDD 4).
##
## Builds a new random level from `biome` on every run (VS-01, TDD 7).
## Wires the hit feedback (FP-05): losing health freezes the game (HitStop) and
## shakes the camera hard, an enemy kill shakes it lightly.
## Hands the run's copies of the player tuning and weapon stats to the player (VS-11, TDD 8).
## The only emitter of Events.run_started and Events.run_ended (TDD 2.4). A run ends once:
## when the player dies, or wins by landing on `World/LevelFloor` (D-24), whichever is first.
## Handles the `restart` action until main.tscn exists (Phase 2).
## Closes the bottom of the level with `World/LevelFloor`, because the last chunk
## may be open at the bottom like any other (level_metrics.md 6.3).

## Biome whose chunks make up the level, in a new random order each run.
@export var biome: BiomeData
## Seconds the game freezes when the player loses health (FP-05).
@export var hurt_hitstop: float = 0.1
## Camera shake 0..1 when the player loses health (FP-05).
@export var hurt_shake: float = 1.0
## Camera shake 0..1 when an enemy dies (FP-05).
@export var kill_shake: float = 0.35

var _run_over: bool = false

@onready var _world: Node2D = $World
@onready var _player: Player = $World/Player
@onready var _level_chunks: ChunkStack = $World/LevelChunks
@onready var _level_floor: StaticBody2D = $World/LevelFloor
@onready var _hud: Hud = $HUD
@onready var _run_results: RunResults = $RunResults
@onready var _camera: DescentCamera = $DescentCamera


func _ready() -> void:
	# A restart (R) during a freeze must not start the new run frozen.
	HitStop.reset()
	# Before the floor: it sits under the last chunk.
	ChunkLoader.populate_stack(_level_chunks, biome)
	_place_level_floor()
	_player.died.connect(_on_player_died)
	_player.landed.connect(_on_player_landed)
	# Ammo has no global signal (TDD 4.2). WeaponMount sends its first update
	# deferred, so connecting here still catches the starting ammo.
	_player.ammo_changed.connect(_hud.set_ammo)
	_run_results.retry_requested.connect(_restart)
	_player.health.damaged.connect(_on_player_damaged)
	Events.enemy_killed.connect(_on_enemy_killed)
	# RunState copies the player's resources on run_started; the player and the weapon then use
	# the copies, so upgrades never change the .tres files (TDD 8).
	RunState.set_bases(_player.tuning, _player.weapon_data())
	Events.run_started.emit()
	_player.use_run_data(RunState.player_tuning, RunState.weapon)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_restart()


## Retry from Run Results does the same as the restart key (TDD 4.3).
func _restart() -> void:
	get_tree().reload_current_scene()


## Puts the floor under the last chunk, one tile thick and as wide as the well.
func _place_level_floor() -> void:
	var width: float = float(LevelChunk.COLUMNS * LevelChunk.TILE)
	var thickness: float = float(LevelChunk.TILE)
	var shape: RectangleShape2D = ($World/LevelFloor/CollisionShape2D as CollisionShape2D).shape as RectangleShape2D
	shape.size = Vector2(width, thickness)
	_level_floor.position = Vector2(width / 2.0, float(_level_chunks.bottom_y()) + thickness / 2.0)


## SaveData banks the gems on every run_ended, so a second one would count them twice.
func _end_run(cause: StringName) -> void:
	if _run_over:
		return
	_run_over = true
	Events.run_ended.emit(cause)


func _exit_tree() -> void:
	HitStop.reset()


func _on_player_damaged(_amount: int) -> void:
	HitStop.freeze(get_tree(), hurt_hitstop)
	_camera.shake(hurt_shake)


func _on_enemy_killed(_position: Vector2) -> void:
	_camera.shake(kill_shake)


func _on_player_died(cause: StringName) -> void:
	_end_run(cause)


func _on_player_landed(_impact_speed: float) -> void:
	# Only LevelFloor is this low: anything else the player can stand on is a tile higher.
	if _player.global_position.y < float(_level_chunks.bottom_y() - LevelChunk.TILE):
		return
	_end_run(&"biome_cleared")
	# The player is still alive, so stop it and everything else behind Run Results.
	# Deferred: this runs inside the player's physics step.
	_world.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
