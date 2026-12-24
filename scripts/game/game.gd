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
## Opens the pause menu and carries out its Restart and Quit (VS-04, TDD 4.6). The run begins at
## the mouth of the well, which is also the start screen (GDD D-31).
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
## Sound of an enemy dying, from a shot or a stomp. Null = silent.
@export var enemy_defeat_sound: AudioStream = preload("res://assets/audio/sfx/enemy-defeat.mp3")
## Each defeat sound is played at a pitch between 1 - this and 1 + this, so the same sound does not
## repeat exactly (0 = always the same).
@export_range(0.0, 0.3, 0.01) var defeat_pitch_range: float = 0.05
## The cat is in a run once it has been below this y, px (TDD 4.6). Above it is the mouth of the
## well: nothing to restart, no gem to lose.
@export var surface_depth: float = 192.0

var _run_over: bool = false
var _in_run: bool = false
## Rolls the class's chance of healing on a kill (RunState.roll_kill_heal).
var _heal_rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Plays the defeat sound on the `SFX` bus. Owned by the game, not by the enemy: the enemy is
## freed at once and would cut it.
var _defeat_player: AudioStreamPlayer
## The background music: the mouth of the well, the descent, game over (TDD 2.5).
var _music: MusicPlayer

@onready var _world: Node2D = $World
@onready var _player: Player = $World/Player
@onready var _level_chunks: ChunkStack = $World/LevelChunks
@onready var _level_floor: StaticBody2D = $World/LevelFloor
@onready var _hud: Hud = $HUD
@onready var _run_results: RunResults = $RunResults
@onready var _camera: DescentCamera = $DescentCamera
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	# A restart during a freeze must not start the new run frozen.
	_heal_rng.randomize()
	_music = MusicPlayer.new()
	add_child(_music)
	_music.play_state(MusicPlayer.State.START)
	_defeat_player = AudioStreamPlayer.new()
	_defeat_player.bus = &"SFX"
	_defeat_player.max_polyphony = 4
	add_child(_defeat_player)
	HitStop.reset()
	GameSettings.apply()
	# Before the floor: it sits under the last chunk.
	# The class is not run data, so it is safe to read before run_started (TDD 5.9).
	ChunkLoader.populate_stack(_level_chunks, biome, null, RunState.selected_class.room_chance_scale)
	_place_level_floor()
	_player.died.connect(_on_player_died)
	_player.landed.connect(_on_player_landed)
	# Ammo has no global signal (TDD 4.2). WeaponMount sends its first update
	# deferred, so connecting here still catches the starting ammo.
	_player.ammo_changed.connect(_hud.set_ammo)
	_run_results.retry_requested.connect(_restart)
	_pause_menu.restart_requested.connect(_restart)
	_pause_menu.quit_requested.connect(_quit)
	_player.health.damaged.connect(_on_player_damaged)
	Events.enemy_killed.connect(_on_enemy_killed)
	# RunState copies the player's resources on run_started; the player and the weapon then use
	# the copies, so upgrades never change the .tres files (TDD 8).
	RunState.set_bases(_player.tuning, _player.weapon_data())
	Events.run_started.emit()
	_player.use_run_data(RunState.player_tuning, RunState.weapon)
	_player.health.start_run(RunState.max_health)


func _physics_process(_delta: float) -> void:
	if not _in_run and _player.global_position.y > surface_depth:
		_in_run = true
		_music.play_state(MusicPlayer.State.ZONE)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"pause") or _run_over:
		return
	_pause_menu.open(_in_run)
	get_viewport().set_input_as_handled()


## Starts a new run. Emits no run_ended, so an abandoned run banks no gems (TDD 2.4).
func _restart() -> void:
	get_tree().reload_current_scene()


func _quit() -> void:
	get_tree().quit()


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
	# Game over starts almost at once; a cleared biome lets the music fade out.
	if cause == &"biome_cleared":
		_music.play_state(MusicPlayer.State.NONE)
	else:
		_music.play_state(MusicPlayer.State.GAME_OVER, 0.2)


func _exit_tree() -> void:
	HitStop.reset()


func _on_player_damaged(_amount: int) -> void:
	HitStop.freeze(get_tree(), hurt_hitstop)
	_camera.shake(hurt_shake)


## True while a defeat sound is still playing.
func is_defeat_sound_playing() -> bool:
	return _defeat_player != null and _defeat_player.playing


func _on_enemy_killed(_position: Vector2) -> void:
	_camera.shake(kill_shake)
	_play_defeat_sound()
	var healed: int = RunState.roll_kill_heal(_heal_rng)
	if healed > 0:
		_player.health.heal(healed)


func _play_defeat_sound() -> void:
	if enemy_defeat_sound == null:
		return
	_defeat_player.stream = enemy_defeat_sound
	_defeat_player.pitch_scale = 1.0 + _heal_rng.randf_range(-defeat_pitch_range, defeat_pitch_range)
	_defeat_player.play()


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
