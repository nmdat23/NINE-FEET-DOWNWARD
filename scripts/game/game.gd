class_name Game
extends Node2D
## Root of one run (scenes/game/game.tscn, TDD 4).
##
## Orchestrates the launch flow inside a single main scene:
## MainMenu (mounted outside World with its own Camera2D) -> Tutorial (mounted inside
## World/LevelChunks as zone 0 using DescentCamera) -> Zones 1..3 of `biome`.
## Static flags let Retry/Restart reload straight into Zone 1 without returning to the menu.
## The only emitter of Events.run_started and Events.run_ended (TDD 2.4). A run starts when
## entering Zone 1 and ends once: on death, or landing on `World/LevelFloor` in Zone 3 (D-24).

## Emitted once when the player lands on LevelFloor before the final zone (world already paused).
signal zone_completed(zone_index: int)
## Emitted after a zone finishes loading into World/LevelChunks.
signal zone_loaded(zone_index: int)

enum FlowState {
	MAIN_MENU,
	TUTORIAL,
	PLAYING,
}

## Optional surface main menu mounted before the tutorial (outside World).
@export var main_menu_scene: PackedScene
## Optional tutorial LevelChunk mounted inside World/LevelChunks as Zone 0.
@export var tutorial_scene: PackedScene
## Fallback spawn if `tutorial_scene` has no `Markers/PlayerSpawn` node, px.
@export var tutorial_spawn_position: Vector2 = Vector2(56.0, 104.0)
## Fade duration for menu/tutorial/zone transitions, s (0 disables fading).
@export var transition_duration: float = 0.25
## Optional free-fall transition scene played between zones (and after the tutorial).
@export var zone_transition_scene: PackedScene
## Whether zone-to-zone transitions offer a power-up choice during the fall.
@export var offer_power_up_on_zone_transition: bool = true
## Whether leaving the tutorial offers a power-up choice while falling into Zone 1-1.
@export var offer_power_up_after_tutorial: bool = false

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
## Legacy threshold kept for runs launched with neither menu nor tutorial assigned, px (TDD 4.6).
@export var surface_depth: float = 192.0
## Advances straight to the next zone when no cutscene listener or transition scene is wired.
@export var auto_advance_zone: bool = true
## Player spawn inside the safe top rows (0..3) when entering Zones 1..3 after intro, px.
@export var zone_spawn_position: Vector2 = Vector2(112.0, 32.0)

## Active zone index (0 during tutorial, 1..ChunkLoader.ZONE_COUNT during gameplay). Read only.
var current_zone: int = 1

## Survives reload_current_scene() so Retry/Restart skips straight to Zone 1 for this session.
static var _skip_menu_once: bool = false
static var _skip_tutorial_once: bool = false

var _state: FlowState = FlowState.PLAYING
var _active_menu: Node2D = null
var _active_zone_transition: ZoneTransition = null
var _run_over: bool = false
var _in_run: bool = false
## Rolls the class's chance of healing on a kill (RunState.roll_kill_heal).
var _heal_rng: RandomNumberGenerator = RandomNumberGenerator.new()
## True from landing at the bottom until the next zone is playable. The streak waits for as long
## (GDD D-35), so the two can never go out of step.
var _transitioning_zone: bool = false:
	set(value):
		_transitioning_zone = value
		RunState.hold_timers(value)
var _last_chunk: PackedScene = null
var _spawned_mid_power_up: bool = false
## Plays the defeat sound on the `SFX` bus. Owned by the game, not by the enemy: the enemy is
## freed at once and would cut it.
var _defeat_player: AudioStreamPlayer
## The background music: the mouth of the well, the descent, game over (TDD 2.5).
var _music: MusicPlayer

@onready var _world: Node2D = $World
@onready var _player: Player = $World/Player
@onready var _level_chunks: ChunkStack = $World/LevelChunks
@onready var _level_floor: StaticBody2D = $World/LevelFloor
@onready var _projectiles: Node2D = $World/Projectiles
@onready var _pickups: Node2D = $World/Pickups
@onready var _surface_title: CanvasItem = get_node_or_null("World/SurfaceTitle") as CanvasItem
@onready var _well_frame: CanvasLayer = get_node_or_null("WellFrame") as CanvasLayer
@onready var _fade_rect: ColorRect = get_node_or_null("TransitionLayer/FadeRect") as ColorRect
@onready var _hud: Hud = $HUD
@onready var _run_results: RunResults = $RunResults
@onready var _camera: DescentCamera = $DescentCamera
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	# A restart during a freeze must not start the new run frozen.
	_heal_rng.randomize()
	_music = MusicPlayer.new()
	add_child(_music)
	_defeat_player = AudioStreamPlayer.new()
	_defeat_player.bus = &"SFX"
	_defeat_player.max_polyphony = 4
	add_child(_defeat_player)
	HitStop.reset()
	GameSettings.apply()
	if _fade_rect != null:
		_fade_rect.modulate.a = 0.0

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

	if not _skip_menu_once and main_menu_scene != null:
		_show_main_menu()
	elif not _skip_tutorial_once and tutorial_scene != null:
		_start_tutorial()
	else:
		var has_special_intro: bool = (main_menu_scene != null or tutorial_scene != null)
		_start_run(has_special_intro)


func _physics_process(_delta: float) -> void:
	if _state == FlowState.PLAYING and not _in_run and _player.global_position.y > surface_depth:
		_in_run = true
		_music.play_state(MusicPlayer.State.ZONE)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"pause") or _run_over or _transitioning_zone:
		return
	_pause_menu.open(_in_run)
	get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	HitStop.reset()
	# RunState outlives this scene: a restart must not start with its timers held.
	RunState.hold_timers(false)


## Loads a single biome zone (1..ChunkLoader.ZONE_COUNT) without resetting RunState.
## Pass `start_active = false` when a caller keeps the world frozen until a fade-in lifts.
func load_zone(zone_index: int, reposition_player: bool = true, start_active: bool = true) -> void:
	if zone_index < 1 or zone_index > ChunkLoader.ZONE_COUNT:
		push_error("Game: invalid zone_index %d" % zone_index)
		return
	current_zone = zone_index
	_transitioning_zone = not start_active
	if zone_index == 1:
		_last_chunk = null
		_spawned_mid_power_up = false
	_clear_children(_projectiles)
	_clear_children(_pickups)
	# The class is not run data, so it is safe to read before run_started (TDD 5.9).
	var room_scale: float = RunState.selected_class.room_chance_scale if RunState.selected_class != null else 1.0
	ChunkLoader.populate_zone(
		_level_chunks,
		biome,
		current_zone,
		null,
		_last_chunk,
		_spawned_mid_power_up,
		room_scale
	)
	if not _level_chunks.chunks.is_empty():
		_last_chunk = _level_chunks.chunks[-1]
	if not _spawned_mid_power_up and biome != null:
		for scene: PackedScene in _level_chunks.chunks:
			if biome.power_up_chunks.has(scene):
				_spawned_mid_power_up = true
				break
	_place_level_floor()
	if _surface_title != null:
		var use_legacy_surface: bool = (main_menu_scene == null and tutorial_scene == null)
		_surface_title.visible = (use_legacy_surface and current_zone == 1)
	if reposition_player:
		_player.position = zone_spawn_position
		_player.velocity = Vector2.ZERO
		_camera.snap_to_target()
	_world.process_mode = Node.PROCESS_MODE_INHERIT if start_active else Node.PROCESS_MODE_DISABLED
	zone_loaded.emit(current_zone)


## Advances to the next zone after a transition cutscene or choice panel finishes.
func advance_to_next_zone(start_active: bool = true) -> void:
	if _run_over or _state != FlowState.PLAYING or current_zone >= ChunkLoader.ZONE_COUNT:
		return
	load_zone(current_zone + 1, true, start_active)


## True while a defeat sound is still playing.
func is_defeat_sound_playing() -> bool:
	return _defeat_player != null and _defeat_player.playing


## Resets static launch flags (used by tests that instantiate Game more than once).
static func reset_intro_flags() -> void:
	_skip_menu_once = false
	_skip_tutorial_once = false


func _show_main_menu() -> void:
	_state = FlowState.MAIN_MENU
	current_zone = 0
	_in_run = false
	_transitioning_zone = false
	_set_well_presentation(false)
	_world.process_mode = Node.PROCESS_MODE_DISABLED
	_music.play_state(MusicPlayer.State.START)

	_active_menu = main_menu_scene.instantiate() as Node2D
	add_child(_active_menu)
	if _active_menu.has_signal(&"well_entered"):
		_active_menu.connect(&"well_entered", _on_main_menu_well_entered)
	else:
		push_error("Game: main_menu_scene is missing signal 'well_entered'")


func _enter_from_menu() -> void:
	await _fade_to(1.0)
	if not is_inside_tree():
		return
	_skip_menu_once = true
	_free_active_menu()
	if tutorial_scene != null:
		_start_tutorial(false)
	else:
		_start_run(true, false)
	await _fade_to(0.0)
	if not is_inside_tree():
		return
	_finish_fade_in()


func _free_active_menu() -> void:
	if _active_menu == null:
		return
	var menu: Node2D = _active_menu
	_active_menu = null
	# Remove immediately so SurfaceCamera exits the tree before DescentCamera becomes current.
	if menu.get_parent() == self:
		remove_child(menu)
	menu.queue_free()


func _start_tutorial(start_active: bool = true) -> void:
	_state = FlowState.TUTORIAL
	current_zone = 0
	_in_run = false
	_clear_children(_projectiles)
	_clear_children(_pickups)
	_set_well_presentation(true)
	if _surface_title != null:
		_surface_title.visible = false

	# Keep tutorial breakable blocks deterministic (no random gem replacement).
	var prev_gem_chance: float = _level_chunks.gem_block_chance
	_level_chunks.gem_block_chance = 0.0
	_level_chunks.chunks = [tutorial_scene]
	_level_chunks.tileset_atlas = biome.tileset_atlas if biome != null else null
	_level_chunks.build()
	_level_chunks.gem_block_chance = prev_gem_chance
	_place_level_floor()

	_player.position = _find_tutorial_spawn()
	_player.velocity = Vector2.ZERO
	_transitioning_zone = not start_active
	_world.process_mode = Node.PROCESS_MODE_INHERIT if start_active else Node.PROCESS_MODE_DISABLED
	_camera.snap_to_target()
	# Change to MusicPlayer.State.ZONE if the tutorial should play descent music.
	_music.play_state(MusicPlayer.State.START)


func _finish_tutorial() -> void:
	await _fade_to(1.0)
	if not is_inside_tree():
		return
	_skip_tutorial_once = true
	if zone_transition_scene == null:
		_start_run(true, false)
		await _fade_to(0.0)
		if not is_inside_tree():
			return
		_finish_fade_in()
		return

	# Clear early so stray tutorial bullets/pickups cannot show around the transition layer.
	_clear_children(_projectiles)
	_clear_children(_pickups)
	_state = FlowState.PLAYING
	_run_over = false
	_in_run = true
	current_zone = 1
	_set_well_presentation(true)
	# Reset RunState, HP, and music before ZoneTransition so any upgrade picked here
	# is not wiped out when Zone 1-1 loads, and the side HUD resets cleanly right away.
	_init_run_state()

	var completed: bool = await _play_zone_transition(1, offer_power_up_after_tutorial)
	if not completed or not is_inside_tree() or _run_over:
		return
	load_zone(1, true, false)
	await _fade_to(0.0)
	if not is_inside_tree():
		return
	_finish_fade_in()


func _start_run(reposition_player: bool, start_active: bool = true) -> void:
	_state = FlowState.PLAYING
	_run_over = false
	_in_run = (main_menu_scene != null or tutorial_scene != null)
	_set_well_presentation(true)
	load_zone(1, reposition_player, start_active)
	_init_run_state()


func _init_run_state() -> void:
	# RunState copies the player's resources on run_started; the player and the weapon then use
	# the copies, so upgrades never change the .tres files (TDD 8).
	RunState.set_bases(_player.tuning, _player.weapon_data())
	Events.run_started.emit()
	_player.use_run_data(RunState.player_tuning, RunState.weapon)
	_player.health.start_run(RunState.max_health)
	_music.play_state(MusicPlayer.State.ZONE if _in_run else MusicPlayer.State.START)


func _run_zone_transition(finished_zone: int) -> void:
	await _fade_to(1.0)
	if not is_inside_tree() or _run_over:
		return

	var completed: bool = await _play_zone_transition(finished_zone + 1, offer_power_up_on_zone_transition)
	if not completed or not is_inside_tree() or _run_over:
		return
	advance_to_next_zone(false)
	await _fade_to(0.0)
	if not is_inside_tree():
		return
	_finish_fade_in()


## Runs ZoneTransition under an already-opaque fade, then fades back to black.
## Returns false if the scene tree exited or the run ended mid-transition.
func _play_zone_transition(next_zone: int, offer_power_up: bool) -> bool:
	var instance: Node = zone_transition_scene.instantiate()
	_active_zone_transition = instance as ZoneTransition
	if _active_zone_transition == null:
		if instance != null:
			instance.queue_free()
		push_error("Game: zone_transition_scene root is not a ZoneTransition")
		return true

	add_child(_active_zone_transition)
	var atlas: Texture2D = biome.tileset_atlas if biome != null else null
	_active_zone_transition.setup(next_zone, atlas)

	await _fade_to(0.0)
	if not is_inside_tree() or _run_over:
		_free_active_zone_transition()
		return false

	var finished_signal: Signal = _active_zone_transition.transition_finished
	_active_zone_transition.play(offer_power_up)
	await finished_signal
	if not is_inside_tree() or _run_over:
		_free_active_zone_transition()
		return false

	await _fade_to(1.0)
	if not is_inside_tree() or _run_over:
		_free_active_zone_transition()
		return false
	_free_active_zone_transition()
	return true


func _free_active_zone_transition() -> void:
	if _active_zone_transition == null:
		return
	var transition: ZoneTransition = _active_zone_transition
	_active_zone_transition = null
	if transition.get_parent() == self:
		remove_child(transition)
	transition.queue_free()


func _finish_fade_in() -> void:
	if not _run_over:
		_world.process_mode = Node.PROCESS_MODE_INHERIT
	_transitioning_zone = false


func _set_well_presentation(active: bool) -> void:
	_world.visible = active
	_hud.visible = active
	if _well_frame != null:
		_well_frame.visible = active
	_camera.enabled = active
	if active:
		_camera.make_current()


func _find_tutorial_spawn() -> Vector2:
	for child: Node in _level_chunks.get_children():
		var marker: Marker2D = child.get_node_or_null("Markers/PlayerSpawn") as Marker2D
		if marker != null:
			return child.position + marker.position
	return tutorial_spawn_position


func _fade_to(target_alpha: float) -> void:
	if _fade_rect == null or transition_duration <= 0.0:
		if _fade_rect != null:
			_fade_rect.modulate.a = target_alpha
		return
	var tween: Tween = create_tween()
	# Keep fading even when ChoicePanel pauses the tree or HitStop slows time_scale (TDD 2.5).
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_ignore_time_scale(true)
	tween.tween_property(_fade_rect, "modulate:a", target_alpha, transition_duration)
	await tween.finished


## Starts a new run straight at Zone 1. Emits no run_ended, so no gems are banked (TDD 2.4).
func _restart() -> void:
	_skip_menu_once = true
	_skip_tutorial_once = true
	get_tree().reload_current_scene()


func _quit() -> void:
	get_tree().quit()


## Puts the floor under the last chunk, one tile thick and as wide as the well.
func _place_level_floor() -> void:
	var width: float = float(LevelChunk.COLUMNS * LevelChunk.TILE)
	var thickness: float = float(LevelChunk.TILE)
	var shape: RectangleShape2D = (_level_floor.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	shape.size = Vector2(width, thickness)
	_level_floor.position = Vector2(width / 2.0, float(_level_chunks.bottom_y()) + thickness / 2.0)


func _clear_children(container: Node) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _complete_zone(finished_zone: int) -> void:
	if _run_over:
		return
	zone_completed.emit(finished_zone)
	# Check _transitioning_zone so a listener calling advance_to_next_zone() does not skip a zone.
	if not _transitioning_zone:
		return
	if zone_transition_scene != null:
		_run_zone_transition(finished_zone)
	elif auto_advance_zone:
		advance_to_next_zone()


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


func _play_defeat_sound() -> void:
	if enemy_defeat_sound == null:
		return
	_defeat_player.stream = enemy_defeat_sound
	_defeat_player.pitch_scale = 1.0 + _heal_rng.randf_range(-defeat_pitch_range, defeat_pitch_range)
	_defeat_player.play()


func _on_main_menu_well_entered() -> void:
	if _transitioning_zone or _state != FlowState.MAIN_MENU:
		return
	_transitioning_zone = true
	_enter_from_menu.call_deferred()


func _on_player_damaged(_amount: int) -> void:
	if _state == FlowState.MAIN_MENU:
		return
	HitStop.freeze(get_tree(), hurt_hitstop)
	_camera.shake(hurt_shake)


func _on_enemy_killed(_position: Vector2) -> void:
	if _state == FlowState.MAIN_MENU:
		return
	_camera.shake(kill_shake)
	_play_defeat_sound()
	var healed: int = RunState.roll_kill_heal(_heal_rng)
	if healed > 0:
		_player.health.heal(healed)


func _on_player_died(cause: StringName) -> void:
	if _state == FlowState.MAIN_MENU:
		return
	if _state == FlowState.TUTORIAL:
		_skip_menu_once = true
		_skip_tutorial_once = false
		get_tree().call_deferred("reload_current_scene")
		return
	_end_run(cause)


func _on_player_landed(_impact_speed: float) -> void:
	if _state == FlowState.MAIN_MENU or _run_over or _transitioning_zone:
		return
	# Only LevelFloor is this low: anything else the player can stand on is a tile higher.
	if _player.global_position.y < float(_level_chunks.bottom_y() - LevelChunk.TILE):
		return
	if _state == FlowState.TUTORIAL:
		_transitioning_zone = true
		_world.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
		_finish_tutorial.call_deferred()
		return
	if current_zone < ChunkLoader.ZONE_COUNT:
		_transitioning_zone = true
		_world.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
		_complete_zone.call_deferred(current_zone)
		return
	_end_run(&"biome_cleared")
	# Deferred: this runs inside the player's physics step.
	_world.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
