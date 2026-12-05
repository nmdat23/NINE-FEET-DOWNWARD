extends TestCase
## FP-04 contract: the game scene tree (TDD 4, 4.1) and its run signals (TDD 2.4).
## Systems Programmer code relies on these paths and signals.

const GAME_PATH: String = "res://scenes/game/game.tscn"

var _run_started: int = 0
var _run_ended: Array[StringName] = []


func _exit_tree() -> void:
	if Events.run_started.is_connected(_on_run_started):
		Events.run_started.disconnect(_on_run_started)
	if Events.run_ended.is_connected(_on_run_ended):
		Events.run_ended.disconnect(_on_run_ended)


func _spawn() -> Game:
	Events.run_started.connect(_on_run_started)
	Events.run_ended.connect(_on_run_ended)
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	add_child(game)
	return game


func _on_run_started() -> void:
	_run_started += 1


func _on_run_ended(cause: StringName) -> void:
	_run_ended.append(cause)


func test_has_the_tdd_scene_tree() -> void:
	var game: Game = _spawn()
	for path: String in ["World/LevelChunks", "World/Player", "World/Enemies", "World/Projectiles",
			"World/Pickups", "DescentCamera", "WellFrame", "DebugOverlay", "HUD"]:
		check(game.has_node(path), "game.tscn has %s" % path)


func test_containers_are_the_only_nodes_in_their_groups() -> void:
	var game: Game = _spawn()
	var expected: Dictionary[StringName, String] = {
		Groups.PROJECTILES: "World/Projectiles",
		Groups.PICKUPS: "World/Pickups",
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
