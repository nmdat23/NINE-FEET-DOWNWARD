extends TestCase
## FP-04 contract: the game scene tree (TDD 4, 4.1) and its run signals (TDD 2.4).
## Systems Programmer code relies on these paths and signals.

const GAME_PATH: String = "res://scenes/game/game.tscn"
const CHUNK_DIR: String = "res://scenes/levels/upper_caverns/"
const INTRO_PATH: String = "res://scenes/levels/upper_caverns/intro.tscn"
const BIOME_PATH: String = "res://resources/biomes/upper_caverns.tres"
const TERRAIN_PATH: String = "Terrain"


## Counts instead of reloading or quitting: the current scene here is the test runner itself.
class CountingGame extends Game:
	var restarts: int = 0
	var quits: int = 0

	func _restart() -> void:
		restarts += 1

	func _quit() -> void:
		quits += 1

var _run_started: int = 0
var _run_ended: Array[StringName] = []


func _exit_tree() -> void:
	if Events.run_started.is_connected(_on_run_started):
		Events.run_started.disconnect(_on_run_started)
	if Events.run_ended.is_connected(_on_run_ended):
		Events.run_ended.disconnect(_on_run_ended)
	HitStop.reset()
	DescentCamera.shake_enabled = true
	get_tree().paused = false
	Input.action_release("jump")


func _spawn() -> Game:
	Events.run_started.connect(_on_run_started)
	Events.run_ended.connect(_on_run_ended)
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	add_child(game)
	return game


## Chunk list of one fresh game.tscn, freed again at once.
func _level_of_a_new_run() -> Array[PackedScene]:
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	add_child(game)
	var chunks: Array[PackedScene] = (game.get_node("World/LevelChunks") as ChunkStack).chunks.duplicate()
	game.free()
	return chunks


## A game with the player just above LevelFloor. The chunks are removed, so the test does
## not depend on how the last one is drawn.
func _spawn_above_the_bottom() -> Game:
	var game: Game = _spawn()
	for chunk: Node in game.get_node("World/LevelChunks").get_children():
		chunk.free()
	(game.get_node("World/Player") as Player).position = Vector2(112, _bottom_of(game) - 60.0)
	return game


func _bottom_of(game: Game) -> float:
	return float((game.get_node("World/LevelChunks") as ChunkStack).bottom_y())


func _on_run_started() -> void:
	_run_started += 1


func _on_run_ended(cause: StringName) -> void:
	_run_ended.append(cause)


func test_has_the_tdd_scene_tree() -> void:
	var game: Game = _spawn()
	for path: String in ["World/LevelChunks", "World/Player", "World/Enemies", "World/Projectiles",
			"World/Pickups", "World/Effects", "DescentCamera", "WellFrame", "DebugOverlay", "HUD"]:
		check(game.has_node(path), "game.tscn has %s" % path)


func test_level_is_a_chunk_stack_that_starts_with_the_intro() -> void:
	var game: Game = _spawn()
	var stack: ChunkStack = game.get_node("World/LevelChunks") as ChunkStack
	check(stack != null, "World/LevelChunks uses ChunkStack (TDD 7)")
	if stack == null:
		return
	check(stack.chunks.size() >= 2, "the level has the intro and at least one more chunk")
	if stack.chunks.is_empty():
		return
	check_eq(stack.chunks[0].resource_path, INTRO_PATH, "intro.tscn is the first chunk (FP-21)")
	for scene: PackedScene in stack.chunks:
		check(scene.resource_path.begins_with(CHUNK_DIR), "%s is an upper_caverns chunk" % scene.resource_path)
	for child: Node in stack.get_children():
		check(child is LevelChunk, "%s under LevelChunks is a LevelChunk" % child.name)
	check_eq(stack.get_child_count(), stack.chunks.size(), "every listed chunk is built")


func test_level_is_generated_from_the_upper_caverns_biome() -> void:
	var game: Game = _spawn()
	check(game.biome != null, "game.tscn has a biome (VS-01)")
	if game.biome == null:
		return
	check_eq(game.biome.resource_path, BIOME_PATH, "the biome is Upper Caverns")
	var stack: ChunkStack = game.get_node("World/LevelChunks") as ChunkStack
	check(stack.chunks.size() >= 7, "begin, 3 zones, required boundary rooms and transition")
	check_eq(stack.chunks[0], game.biome.begin_chunk, "the first chunk is the biome's begin chunk")
	check_eq(stack.chunks[-1], game.biome.transition_chunk, "the last chunk is the biome's transition chunk")


func test_runs_get_different_levels() -> void:
	var first: Array[PackedScene] = _level_of_a_new_run()
	var differs: bool = false
	# Two random levels can match by chance, so try a few before failing.
	for i: int in 5:
		if _level_of_a_new_run() != first:
			differs = true
			break
	check(differs, "a new run does not repeat the same chunk order")


func test_camera_stops_at_the_bottom_of_the_last_chunk() -> void:
	var game: Game = _spawn()
	var stack: ChunkStack = game.get_node("World/LevelChunks") as ChunkStack
	if stack == null:
		check(false, "World/LevelChunks uses ChunkStack")
		return
	var camera: Camera2D = game.get_node("DescentCamera") as Camera2D
	check(stack.bottom_y() > 0, "the stack has a bottom")
	check_eq(camera.limit_bottom, stack.bottom_y(), "camera limit_bottom is the bottom of the stack")


func test_floor_closes_the_bottom_of_the_last_chunk() -> void:
	# The last chunk may be open at the bottom like any other (level_metrics.md 6.3), so game.gd
	# puts a floor under the stack: the player stops at the bottom instead of falling forever.
	var game: Game = _spawn()
	var stack: ChunkStack = game.get_node("World/LevelChunks") as ChunkStack
	var floor_body: StaticBody2D = game.get_node_or_null("World/LevelFloor") as StaticBody2D
	check(floor_body != null, "game.tscn has a StaticBody2D at World/LevelFloor")
	if stack == null or floor_body == null:
		return
	check_eq(floor_body.collision_layer, 1, "the floor is on the world layer only (TDD 5.3)")
	var shape_node: CollisionShape2D = floor_body.get_node_or_null("CollisionShape2D") as CollisionShape2D
	check(shape_node != null and shape_node.shape is RectangleShape2D, "the floor has a rectangle shape")
	if shape_node == null or not shape_node.shape is RectangleShape2D:
		return
	var size: Vector2 = (shape_node.shape as RectangleShape2D).size
	var center: Vector2 = shape_node.global_position
	var well_width: float = float(LevelChunk.COLUMNS * LevelChunk.TILE)
	check_eq(center.y - size.y / 2.0, float(stack.bottom_y()), "the floor's top edge is the bottom of the stack")
	check(center.x - size.x / 2.0 <= 0.0 and center.x + size.x / 2.0 >= well_width,
			"the floor spans the whole well, x 0..%d" % int(well_width))
	check(size.y > 0.0, "the floor has a thickness")


func test_player_starts_inside_the_intro() -> void:
	var game: Game = _spawn()
	var player: Player = game.get_node("World/Player") as Player
	var intro: LevelChunk = (load(INTRO_PATH) as PackedScene).instantiate() as LevelChunk
	var height: int = intro.height_px()
	intro.free()
	check(player.position.y > 0.0 and player.position.y < float(height),
			"player starts inside the intro, y = %f" % player.position.y)
	check(player.position.x > 16.0 and player.position.x < 208.0,
			"player starts between the well walls, x = %f" % player.position.x)


func test_containers_are_the_only_nodes_in_their_groups() -> void:
	var game: Game = _spawn()
	var expected: Dictionary[StringName, String] = {
		Groups.PROJECTILES: "World/Projectiles",
		Groups.PICKUPS: "World/Pickups",
		Groups.EFFECTS: "World/Effects",
	}
	for group: StringName in expected:
		var nodes: Array[Node] = get_tree().get_nodes_in_group(group)
		check_eq(nodes.size(), 1, "one node in group %s" % group)
		if nodes.size() == 1:
			check_eq(nodes[0], game.get_node(expected[group]), "group %s is %s" % [group, expected[group]])


func test_run_started_is_emitted_once_on_ready() -> void:
	_spawn()
	check_eq(_run_started, 1, "run_started once")


func test_player_death_ends_the_run_once() -> void:
	var game: Game = _spawn()
	var player: Player = game.get_node("World/Player") as Player
	player.take_damage(3)
	player.die(&"health")
	check_eq(_run_ended.size(), 1, "run_ended once")
	check_eq(_run_ended[0] if _run_ended.size() > 0 else &"", &"health", "cause is health")


func test_landing_at_the_bottom_wins_once_and_stops_the_world() -> void:
	var game: Game = _spawn_above_the_bottom()
	var player: Player = game.get_node("World/Player") as Player
	for frame: int in 30:
		await get_tree().physics_frame
	check_eq(_run_ended, [&"biome_cleared"] as Array[StringName], "landing on LevelFloor wins once (D-24)")
	check((game.get_node("RunResults") as RunResults).visible, "Run Results shows")
	check(not player.can_process(), "the world stops behind the results")


func test_landing_above_the_bottom_does_not_win() -> void:
	var game: Game = _spawn_above_the_bottom()
	var ledge: Block = Block.new()
	ledge.size = Vector2(224, 16)
	# One tile above the floor: the closest a player can stand without being at the bottom.
	ledge.position = Vector2(112, _bottom_of(game) - 8.0)
	game.get_node("World").add_child(ledge)
	var player: Player = game.get_node("World/Player") as Player
	for frame: int in 30:
		await get_tree().physics_frame
	check(player.is_on_floor(), "the player landed on the ledge")
	check(_run_ended.is_empty(), "the run goes on until the very bottom")


func test_a_won_run_cannot_end_again() -> void:
	var saved_total: int = SaveData.total_gems
	var game: Game = _spawn_above_the_bottom()
	var player: Player = game.get_node("World/Player") as Player
	Events.gem_collected.emit(3)
	for frame: int in 30:
		await get_tree().physics_frame
	player.die(&"health")
	check_eq(_run_ended, [&"biome_cleared"] as Array[StringName], "dying after the win changes nothing")
	check_eq(SaveData.total_gems, saved_total + 3, "gems are banked once")
	SaveData.total_gems = saved_total
	RunState.reset()


func test_a_dead_player_cannot_win() -> void:
	var game: Game = _spawn_above_the_bottom()
	(game.get_node("World/Player") as Player).die(&"health")
	for frame: int in 30:
		await get_tree().physics_frame
	check_eq(_run_ended, [&"health"] as Array[StringName], "death came first")


func test_shot_lands_in_world_projectiles() -> void:
	var game: Game = _spawn()
	var weapon: WeaponMount = game.get_node("World/Player/WeaponMount") as WeaponMount
	check(weapon.try_fire(0.0), "fires inside game.tscn")
	check_eq(game.get_node("World/Projectiles").get_child_count(), 1, "bullet under World/Projectiles")


func test_game_is_the_main_scene() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	# The editor may store the scene as a uid:// path.
	check_eq(ResourceUID.ensure_path(main_scene), GAME_PATH, "game.tscn is the main scene")


func test_starting_a_run_clears_the_previous_gems() -> void:
	Events.gem_collected.emit(4)
	_spawn()
	check_eq(RunState.gems, 0, "game.tscn starts every run from 0 gems (FP-13)")


func test_hud_is_the_fp14_hud() -> void:
	var game: Game = _spawn()
	check(game.get_node("HUD") is Hud, "HUD is an instance of hud.tscn (TDD 4.2)")


func test_hud_shows_the_starting_ammo() -> void:
	var game: Game = _spawn()
	# WeaponMount emits its first ammo_changed deferred, so wait for it.
	await get_tree().process_frame
	var gauge: AmmoGauge = game.get_node("HUD/AmmoGauge") as AmmoGauge
	check(gauge.maximum() > 0, "game.gd connects player.ammo_changed to the HUD before the first ammo update")


func test_run_results_is_hidden_until_the_run_ends() -> void:
	var game: Game = _spawn()
	var results: RunResults = game.get_node("RunResults") as RunResults
	check(results != null, "game.tscn has RunResults (TDD 4.3)")
	if results == null:
		return
	check(not results.visible, "RunResults is hidden during the run")
	game.get_node("World/Player").die(&"health")
	check(results.visible, "RunResults shows when the run ends")


func test_retry_is_handled_by_the_game() -> void:
	var game: Game = _spawn()
	var results: RunResults = game.get_node("RunResults") as RunResults
	if results == null:
		check(false, "game.tscn has RunResults")
		return
	var targets: Array[Object] = []
	for connection: Dictionary in results.retry_requested.get_connections():
		targets.append((connection["callable"] as Callable).get_object())
	check(targets.has(game), "game.gd reloads the run on RunResults.retry_requested")


func test_toggle_debug_is_f3() -> void:
	check(InputMap.has_action(&"toggle_debug"), "project.godot has the toggle_debug action (TDD 4.2)")
	if not InputMap.has_action(&"toggle_debug"):
		return
	var keys: Array[Key] = []
	for event: InputEvent in InputMap.action_get_events(&"toggle_debug"):
		if event is InputEventKey:
			keys.append((event as InputEventKey).physical_keycode)
	check(keys.has(KEY_F3), "toggle_debug is bound to F3")


func test_player_damage_freezes_the_game_and_shakes_hard() -> void:
	var game: Game = _spawn()
	var camera: DescentCamera = game.get_node("DescentCamera") as DescentCamera
	(game.get_node("World/Player") as Player).take_damage(1)
	check(HitStop.is_frozen(), "losing health freezes the game (FP-05)")
	check_eq(Engine.time_scale, 0.0, "time scale is 0 during the freeze")
	check_eq(camera.trauma(), game.hurt_shake, "and shakes the camera hard")


func test_enemy_killed_shakes_lightly() -> void:
	var game: Game = _spawn()
	var camera: DescentCamera = game.get_node("DescentCamera") as DescentCamera
	Events.enemy_killed.emit(Vector2.ZERO)
	check_eq(camera.trauma(), game.kill_shake, "a kill shakes the camera lightly (FP-05)")
	check(not HitStop.is_frozen(), "a kill never freezes the game")


func test_a_kill_plays_the_defeat_sound_on_the_sfx_bus() -> void:
	var game: Game = _spawn()
	check(game.enemy_defeat_sound != null, "the game has a defeat sound")
	check(not game.is_defeat_sound_playing(), "silent before a kill")
	Events.enemy_killed.emit(Vector2.ZERO)
	check(game.is_defeat_sound_playing(), "a kill plays the defeat sound")
	var on_sfx: int = 0
	for node: Node in game.find_children("*", "AudioStreamPlayer", false, false):
		if (node as AudioStreamPlayer).bus == &"SFX":
			on_sfx += 1
	check_eq(on_sfx, 1, "its player is on the SFX bus, so the volume setting works")


func test_the_defeat_sound_pitch_stays_inside_its_range() -> void:
	var game: Game = _spawn()
	game.defeat_pitch_range = 0.05
	for i: int in 30:
		Events.enemy_killed.emit(Vector2.ZERO)
		var pitch: float = (game.find_children("*", "AudioStreamPlayer", false, false)[0] as AudioStreamPlayer).pitch_scale
		check(pitch >= 0.95 and pitch <= 1.05, "pitch %f is inside 0.95 to 1.05" % pitch)


func test_a_game_without_a_defeat_sound_stays_silent() -> void:
	var game: Game = _spawn()
	game.enemy_defeat_sound = null
	Events.enemy_killed.emit(Vector2.ZERO)
	check(not game.is_defeat_sound_playing(), "no sound set: silent")


func test_a_new_run_is_never_frozen() -> void:
	HitStop.freeze(get_tree(), 5.0)
	_spawn()
	check(not HitStop.is_frozen(), "restarting during a freeze does not keep it")
	check_eq(Engine.time_scale, 1.0, "time scale is back to 1")


func test_the_player_and_the_weapon_use_the_runs_copies() -> void:
	var game: Game = _spawn()
	var player: Player = game.get_node("World/Player") as Player
	var base_tuning: PlayerTuning = load("res://resources/player/player_tuning.tres") as PlayerTuning
	var base_weapon: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	check(player.tuning == RunState.player_tuning, "the player uses RunState's tuning copy (VS-11)")
	check(player.tuning != base_tuning, "the player does not use the .tres directly")
	check(player.weapon_data() == RunState.weapon, "the weapon uses RunState's weapon copy")
	check(player.weapon_data() != base_weapon, "the weapon does not use the .tres directly")


func test_an_upgrade_taken_in_a_run_never_changes_the_resource_files() -> void:
	var game: Game = _spawn()
	var player: Player = game.get_node("World/Player") as Player
	var base_tuning: PlayerTuning = load("res://resources/player/player_tuning.tres") as PlayerTuning
	var jump: float = base_tuning.jump_velocity
	# What a stat upgrade does: it edits the run's copy.
	RunState.player_tuning.jump_velocity *= 3.0
	check_eq(player.tuning.jump_velocity, jump * 3.0, "the player sees the change in its run copy")
	check_eq(base_tuning.jump_velocity, jump, "the .tres keeps its value (TDD 8)")


func test_the_game_has_one_choice_panel_in_its_group() -> void:
	# Power-up rooms and shops find the panel by group (TDD 4.1, 4.4).
	_spawn()
	var panels: Array[Node] = get_tree().get_nodes_in_group(Groups.CHOICE_PANEL)
	check_eq(panels.size(), 1, "exactly one node in group choice_panel")
	check(panels.size() == 1 and panels[0] is ChoicePanel, "it is the ChoicePanel")
	check(panels.size() == 1 and not (panels[0] as ChoicePanel).visible, "closed at the start of a run")


func _spawn_counting() -> CountingGame:
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	var biome: BiomeData = game.biome
	# Changing the script clears the exported values set in the scene.
	game.set_script(CountingGame)
	game.set("biome", biome)
	add_child(game)
	return game as CountingGame


func _key(key: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	get_viewport().push_input(event)


func _menu_of(game: Game) -> PauseMenu:
	return game.get_node_or_null("PauseMenu") as PauseMenu


func test_esc_opens_and_closes_the_pause_menu() -> void:
	var menu: PauseMenu = _menu_of(_spawn())
	check(menu != null, "game.tscn has PauseMenu (TDD 4)")
	if menu == null:
		return
	check(not menu.is_open, "closed at the start")
	_key(KEY_ESCAPE)
	check(menu.is_open, "Esc opens it, and the same press does not close it again")
	_key(KEY_ESCAPE)
	check(not menu.is_open, "Esc closes it, and the same press does not open it again")


func test_esc_does_nothing_while_a_choice_panel_is_open() -> void:
	var game: Game = _spawn()
	var panel: ChoicePanel = game.get_node("ChoicePanel") as ChoicePanel
	panel.open("Choose", [ChoiceEntry.make("Item", "")] as Array[ChoiceEntry])
	_key(KEY_ESCAPE)
	check(not _menu_of(game).is_open, "the choice panel owns the pause (TDD 4.4)")
	check(panel.is_open, "and stays open")


func test_esc_does_nothing_after_the_run_has_ended() -> void:
	var game: Game = _spawn()
	(game.get_node("World/Player") as Player).die(&"health")
	_key(KEY_ESCAPE)
	check(not _menu_of(game).is_open, "Run Results is on screen")


func test_the_run_begins_below_the_mouth_of_the_well() -> void:
	var game: Game = _spawn()
	var menu: PauseMenu = _menu_of(game)
	var player: Player = game.get_node("World/Player") as Player
	var start: Vector2 = player.position
	await get_tree().physics_frame
	await get_tree().physics_frame
	_key(KEY_ESCAPE)
	check(not menu.item_ids().has(PauseMenu.ITEM_RESTART), "nothing to restart at the mouth of the well")
	_key(KEY_ESCAPE)
	player.position = Vector2(112.0, game.surface_depth + 8.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	player.position = start
	_key(KEY_ESCAPE)
	check(menu.item_ids().has(PauseMenu.ITEM_RESTART), "once below it, the run goes on even if the cat climbs back")


func test_restart_and_quit_from_the_menu_reach_the_game() -> void:
	var game: CountingGame = _spawn_counting()
	_menu_of(game).restart_requested.emit()
	check_eq([game.restarts, game.quits], [1, 0], "restart")
	_menu_of(game).quit_requested.emit()
	check_eq([game.restarts, game.quits], [1, 1], "quit")


func test_r_no_longer_restarts() -> void:
	var game: CountingGame = _spawn_counting()
	_key(KEY_R)
	check_eq(game.restarts, 0, "one key must not throw a run away (D-31)")


func test_the_old_toggle_keys_are_gone() -> void:
	check(not InputMap.has_action(&"toggle_screen_shake"), "F4 is in the settings now")
	check(not InputMap.has_action(&"toggle_fullscreen"), "F11 too")


func test_settings_are_applied_when_a_run_starts() -> void:
	SaveData.screen_shake = false
	DescentCamera.shake_enabled = true
	_spawn()
	check(not DescentCamera.shake_enabled, "game.gd applies the saved settings")
	SaveData.reset_settings()
	GameSettings.apply()


func test_the_debug_overlay_starts_hidden() -> void:
	var game: Game = _spawn()
	var overlay: DebugOverlay = game.get_node("DebugOverlay") as DebugOverlay
	check(not overlay.visible, "players do not see debug text")
	_key(KEY_F3)
	check(overlay.visible, "F3 still shows it")


func test_the_title_covers_no_terrain() -> void:
	# Contract with intro.tscn: the mouth of the well leaves room for the game title (TDD 4.6).
	var game: Game = _spawn()
	var title: Node = game.get_node_or_null("World/SurfaceTitle")
	check(title != null, "game.tscn has World/SurfaceTitle")
	if title == null:
		return
	var terrain: TileMapLayer = game.get_node("World/LevelChunks").get_child(0).get_node(TERRAIN_PATH) as TileMapLayer
	var tile: float = float(LevelChunk.TILE)
	for label: Node in title.get_children():
		var area: Rect2 = (label as Label).get_global_rect()
		check(area.size.x > 0.0 and area.position.y >= 0.0, "%s is inside the level" % label.name)
		for x: int in range(floori(area.position.x / tile), ceili(area.end.x / tile)):
			for y: int in range(floori(area.position.y / tile), ceili(area.end.y / tile)):
				check_eq(terrain.get_cell_source_id(Vector2i(x, y)), -1, "%s covers the terrain at %d, %d" % [label.name, x, y])


func test_the_cat_starts_above_the_surface_depth() -> void:
	# Contract with intro.tscn: the cat rests at the mouth of the well before the run begins.
	var game: Game = _spawn()
	var player: Player = game.get_node("World/Player") as Player
	for frame: int in 60:
		await get_tree().physics_frame
	check(player.is_on_floor(), "the cat stands on the first ledge")
	check(player.global_position.y < game.surface_depth, "above surface_depth, y = %f" % player.global_position.y)
