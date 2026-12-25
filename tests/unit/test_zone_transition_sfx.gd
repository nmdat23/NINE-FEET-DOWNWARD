extends TestCase
## The upgrade chosen during the fall between two zones makes the upgrade sound (TDD 2.5), like the
## one taken in a power-up room.

const TRANSITION_SCENE: PackedScene = preload("res://scenes/game/zone_transition.tscn")
const UPGRADE: AudioStream = preload("res://assets/audio/sfx/upgrade.mp3")

var transition: ZoneTransition


func _ready() -> void:
	_clear_sounds()
	RunState.reset()
	transition = TRANSITION_SCENE.instantiate() as ZoneTransition
	add_child(transition)


func _exit_tree() -> void:
	_clear_sounds()
	RunState.reset()


func _clear_sounds() -> void:
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		node.free()


func _sounds() -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		if (node as AudioStreamPlayer).stream == UPGRADE:
			found.append(node)
	return found


func _upgrade(id: StringName) -> UpgradeData:
	var data: UpgradeData = UpgradeData.new()
	data.id = id
	data.display_name = String(id)
	return data


func test_the_transition_has_the_upgrade_sound() -> void:
	check(transition.take_sound == UPGRADE, "the default is upgrade.mp3")


func test_taking_the_chosen_upgrade_plays_the_sound_on_the_sfx_bus() -> void:
	var data: UpgradeData = _upgrade(&"test_pick")
	transition._offered_upgrades = [data] as Array[UpgradeData]
	transition._chosen_index = 0
	transition._take_chosen_upgrade()
	await get_tree().process_frame
	check(RunState.has_upgrade(&"test_pick"), "the run has the upgrade")
	var sounds: Array[Node] = _sounds()
	check_eq(sounds.size(), 1, "one sound for one upgrade")
	if not sounds.is_empty():
		check_eq((sounds[0] as AudioStreamPlayer).bus, &"SFX", "on the SFX bus")
	check(transition._offered_upgrades.is_empty(), "the offer is forgotten")


func test_a_panel_closed_with_no_choice_is_silent() -> void:
	transition._offered_upgrades = [_upgrade(&"test_pick")] as Array[UpgradeData]
	transition._chosen_index = -1
	transition._take_chosen_upgrade()
	await get_tree().process_frame
	check(not RunState.has_upgrade(&"test_pick"), "nothing taken")
	check_eq(_sounds().size(), 0, "no sound")


func test_an_upgrade_the_run_already_has_is_silent() -> void:
	var data: UpgradeData = _upgrade(&"test_pick")
	RunState.add_upgrade(data)
	transition._offered_upgrades = [data] as Array[UpgradeData]
	transition._chosen_index = 0
	transition._take_chosen_upgrade()
	await get_tree().process_frame
	check_eq(_sounds().size(), 0, "no second sound")


func test_a_transition_without_a_sound_still_gives_the_upgrade() -> void:
	transition.take_sound = null
	transition._offered_upgrades = [_upgrade(&"test_pick")] as Array[UpgradeData]
	transition._chosen_index = 0
	transition._take_chosen_upgrade()
	await get_tree().process_frame
	check(RunState.has_upgrade(&"test_pick"), "taken")
	check_eq(_sounds().size(), 0, "silent")
