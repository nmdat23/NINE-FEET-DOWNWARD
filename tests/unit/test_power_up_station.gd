extends TestCase
## VS-12: the power-up room object (GDD 3.9, D-20, D-26). Standing still next to it and pressing the
## button opens the choice panel with 3 free upgrades; taking one applies it and spends the room.

const STATION_SCENE: PackedScene = preload("res://scenes/rooms/power_up_station.tscn")
const PANEL_SCENE: PackedScene = preload("res://scenes/ui/choice_panel.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const UPGRADE: AudioStream = preload("res://assets/audio/sfx/upgrade.mp3")

var station: PowerUpStation
var panel: ChoicePanel
var player: Player


## Stat upgrade for the tests: only counts how often it was applied.
class Counted:
	extends UpgradeData
	var applied: int = 0

	func apply(_run_state: Node) -> void:
		applied += 1


func _exit_tree() -> void:
	_clear_sounds()
	get_tree().paused = false
	Input.action_release("jump")
	RunState.reset()


func _pool(count: int) -> UpgradePool:
	var pool: UpgradePool = UpgradePool.new()
	for i: int in count:
		var upgrade: Counted = Counted.new()
		upgrade.id = StringName("test_%d" % i)
		upgrade.display_name = "Test %d" % i
		upgrade.description = "Does %d" % i
		pool.upgrades.append(upgrade)
	return pool


## Ground, player standing still on it, the panel, and a station right next to the player.
func _setup(pool_size: int = 5, with_panel: bool = true) -> void:
	RunState.reset()
	add_container(Groups.PROJECTILES)
	var ground: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(400, 16)
	shape.shape = rect
	ground.add_child(shape)
	ground.position = Vector2(0, 40)
	add_child(ground)
	if with_panel:
		panel = PANEL_SCENE.instantiate() as ChoicePanel
		panel.confirm_lock = 0.0
		add_child(panel)
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	station = STATION_SCENE.instantiate() as PowerUpStation
	station.pool = _pool(pool_size)
	station.position = Vector2(20, 24)
	add_child(station)
	for i: int in 60:
		await get_tree().physics_frame
		if player.is_on_floor():
			break
	# Let the station's Area2D notice the player.
	await get_tree().physics_frame
	await get_tree().physics_frame


func _press_and_wait() -> void:
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")


func test_the_scene_comes_with_an_upgrade_pool() -> void:
	var fresh: PowerUpStation = STATION_SCENE.instantiate() as PowerUpStation
	check(fresh.pool != null, "the scene comes with an upgrade pool")
	check_eq(fresh.choice_count, 3, "a power-up room offers 3 upgrades (GDD 3.9)")
	fresh.free()


func test_standing_next_to_it_makes_the_button_an_open_button() -> void:
	await _setup()
	check(player.can_interact(), "the cat can interact next to the station")
	await _press_and_wait()
	check(panel.is_open, "the panel opened")
	check(get_tree().paused, "the game is paused while choosing")
	check_eq(panel.slot_count(), 3, "three upgrades offered")
	check(player.velocity.y > -50.0, "the cat did not jump")


func test_taking_an_upgrade_applies_it_and_spends_the_room() -> void:
	await _setup()
	await _press_and_wait()
	var offered: Array[UpgradeData] = station._offered.duplicate()
	panel.move_selection(1)
	panel.confirm()
	check_eq(RunState.upgrades.size(), 1, "the run has one upgrade")
	check(RunState.upgrades[0] == offered[1], "it is the selected one")
	check_eq((offered[1] as Counted).applied, 1, "applied once")
	check(station.is_spent, "the room is spent")
	check(not get_tree().paused, "the game runs again")


func test_a_spent_room_does_not_open_again_and_the_cat_jumps() -> void:
	await _setup()
	await _press_and_wait()
	panel.confirm()
	await get_tree().physics_frame
	await _press_and_wait()
	check(not panel.is_open, "a spent room stays closed")
	check_eq(RunState.upgrades.size(), 1, "no second upgrade")
	check(not player.can_interact(), "the cat is free to jump again")


func test_it_never_offers_an_upgrade_the_run_already_has() -> void:
	await _setup(4)
	var taken: Counted = station.pool.upgrades[0] as Counted
	RunState.add_upgrade(taken)
	await _press_and_wait()
	for upgrade: UpgradeData in station._offered:
		check(upgrade != taken, "the taken upgrade is not offered")
	check_eq(station._offered.size(), 3, "three of the three left")


func test_a_pool_with_fewer_left_offers_fewer() -> void:
	await _setup(2)
	await _press_and_wait()
	check_eq(panel.slot_count(), 2, "only two upgrades exist")


func test_an_empty_pool_does_not_open_the_panel() -> void:
	await _setup(0)
	await _press_and_wait()
	check(not panel.is_open, "nothing to offer")
	check(not get_tree().paused, "the game keeps running")


func test_without_a_panel_it_logs_an_error_and_does_nothing() -> void:
	await _setup(5, false)
	expect_error("no node in group 'choice_panel'")
	await _press_and_wait()
	check_eq(RunState.upgrades.size(), 0, "nothing taken")
	check(not get_tree().paused, "the game keeps running")


func test_walking_away_returns_the_jump() -> void:
	await _setup()
	player.global_position = Vector2(300, 24)
	for i: int in 4:
		await get_tree().physics_frame
	check(not player.can_interact(), "far from the room the button jumps")


func _sprite(of: PowerUpStation) -> AnimatedSprite2D:
	return of.get_node("Sprite") as AnimatedSprite2D


func test_it_shows_the_bubble_standing_on_the_floor_below_its_centre() -> void:
	var fresh: PowerUpStation = STATION_SCENE.instantiate() as PowerUpStation
	add_child(fresh)
	var sprite: AnimatedSprite2D = _sprite(fresh)
	check(sprite != null, "the art is an AnimatedSprite2D named Sprite (VS-31b)")
	check_eq(sprite.animation, &"idle", "it rests in its bubble")
	var bottom: float = sprite.position.y + sprite.sprite_frames.get_frame_texture(&"idle", 0).get_height() / 2.0
	# The PowerUp marker is the centre of the old 16 px body, 8 px above the floor (level_metrics.md 5).
	check_eq(bottom, 8.0, "the art stands on the floor 8 px below the centre")
	fresh.queue_free()


func test_taking_an_upgrade_pops_the_bubble() -> void:
	await _setup()
	await _press_and_wait()
	panel.confirm()
	var sprite: AnimatedSprite2D = _sprite(station)
	check_eq(sprite.animation, &"pop", "the bubble flashes and pops")
	check(sprite.is_playing(), "the pop plays")


func test_after_the_pop_only_the_base_is_left() -> void:
	await _setup()
	await _press_and_wait()
	panel.confirm()
	var sprite: AnimatedSprite2D = _sprite(station)
	for i: int in 180:
		if sprite.animation == &"spent":
			break
		await get_tree().process_frame
	check_eq(sprite.animation, &"spent", "a spent station shows the empty base")

func _clear_sounds() -> void:
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		node.free()


## The one-shot sounds that play `stream` now.
func _sounds_of(stream: AudioStream) -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		if (node as AudioStreamPlayer).stream == stream:
			found.append(node)
	return found


func test_taking_an_upgrade_plays_the_upgrade_sound() -> void:
	await _setup()
	_clear_sounds()
	check(station.take_sound == UPGRADE, "the room has the upgrade sound")
	await _press_and_wait()
	panel.confirm()
	await get_tree().process_frame
	var sounds: Array[Node] = _sounds_of(UPGRADE)
	check_eq(sounds.size(), 1, "one sound for one upgrade")
	if not sounds.is_empty():
		check_eq((sounds[0] as AudioStreamPlayer).bus, &"SFX", "on the SFX bus")


func test_an_upgrade_the_run_cannot_take_is_silent() -> void:
	await _setup()
	_clear_sounds()
	await _press_and_wait()
	var offered: Array[UpgradeData] = station._offered.duplicate()
	RunState.add_upgrade(offered[0])
	panel.confirm()
	await get_tree().process_frame
	check_eq(_sounds_of(UPGRADE).size(), 0, "the run already had it: no sound")
