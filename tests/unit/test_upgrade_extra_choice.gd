extends TestCase
## VS-13, Extra choice (GDD 3.9 #13): power-up rooms offer 4 upgrades instead of 3.

const EXTRA_CHOICE: UpgradeData = preload("res://resources/upgrades/extra_choice.tres")
const STATION_SCENE: PackedScene = preload("res://scenes/rooms/power_up_station.tscn")
const PANEL_SCENE: PackedScene = preload("res://scenes/ui/choice_panel.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var station: PowerUpStation
var panel: ChoicePanel
var player: Player


## Stat upgrade for the pool: does nothing, it only has to exist.
class Filler:
	extends UpgradeData


func _exit_tree() -> void:
	get_tree().paused = false
	Input.action_release("jump")
	RunState.reset()


func _pool(count: int) -> UpgradePool:
	var pool: UpgradePool = UpgradePool.new()
	for i: int in count:
		var upgrade: Filler = Filler.new()
		upgrade.id = StringName("filler_%d" % i)
		upgrade.display_name = "Filler %d" % i
		upgrade.description = "Does nothing"
		pool.upgrades.append(upgrade)
	return pool


## Ground, a player standing still on it, the panel and a station right next to the player.
func _setup(pool_size: int) -> void:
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


func test_default_is_one_extra_slot() -> void:
	RunState.reset()
	var upgrade: ExtraChoiceUpgrade = EXTRA_CHOICE as ExtraChoiceUpgrade
	check(upgrade != null, "extra_choice.tres is an ExtraChoiceUpgrade")
	check_eq(upgrade.extra_slots, 1, "one more upgrade: 4 instead of 3 (GDD 3.9)")
	check_eq(RunState.extra_choices, 0, "a run starts with no extra slots")


func test_taking_it_adds_one_slot() -> void:
	RunState.reset()
	check(RunState.add_upgrade(EXTRA_CHOICE), "it can be taken")
	check_eq(RunState.extra_choices, 1, "one extra slot")
	RunState.reset()


func test_it_cannot_stack() -> void:
	RunState.reset()
	RunState.add_upgrade(EXTRA_CHOICE)
	check(not RunState.add_upgrade(EXTRA_CHOICE), "once per run (D-20)")
	check_eq(RunState.extra_choices, 1, "still one extra slot")
	RunState.reset()


func test_the_next_run_starts_without_it() -> void:
	RunState.reset()
	RunState.add_upgrade(EXTRA_CHOICE)
	RunState.reset()
	check_eq(RunState.extra_choices, 0, "the extra slot is gone")
	check(not RunState.has_upgrade(&"extra_choice"), "and so is the upgrade")


func test_without_it_a_room_offers_three() -> void:
	await _setup(8)
	await _press_and_wait()
	check_eq(panel.slot_count(), 3, "three upgrades as before")


func test_with_it_a_room_offers_four() -> void:
	await _setup(8)
	RunState.add_upgrade(EXTRA_CHOICE)
	await _press_and_wait()
	check(panel.is_open, "the panel opened")
	check_eq(panel.slot_count(), 4, "four upgrades")


func test_a_small_pool_still_offers_only_what_is_left() -> void:
	await _setup(3)
	RunState.add_upgrade(EXTRA_CHOICE)
	await _press_and_wait()
	check_eq(panel.slot_count(), 3, "three exist, so three are offered")


func test_four_slots_fit_on_the_screen() -> void:
	# The base resolution is 640 px wide (project.godot). Slots are `slot_width` wide.
	var fresh: ChoicePanel = PANEL_SCENE.instantiate() as ChoicePanel
	check(fresh.slot_width * 4.0 + 40.0 <= 640.0, "four slots and their gaps fit 640 px")
	fresh.free()
