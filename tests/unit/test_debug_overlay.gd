extends TestCase

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const OVERLAY_SCENE: PackedScene = preload("res://scenes/ui/debug_overlay.tscn")


func _spawn() -> Array[Node]:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	var overlay: DebugOverlay = OVERLAY_SCENE.instantiate() as DebugOverlay
	overlay.player = player
	overlay.stomp_rules = load("res://resources/enemies/stomp_rules.tres") as StompRules
	add_child(overlay)
	var nodes: Array[Node] = [player, overlay]
	return nodes


func _text(overlay: DebugOverlay) -> String:
	return (overlay.get_node("Label") as Label).text


func test_shows_tuning() -> void:
	var nodes: Array[Node] = _spawn()
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	await get_tree().process_frame
	await get_tree().process_frame
	var text: String = _text(overlay)
	check(text.contains("hp: 3/3"), "health shown: " + text)
	check(text.contains("jump cut: 0.50"), "jump cut shown: " + text)
	check(text.contains("bounce: 330"), "bounce shown: " + text)
	check(not text.contains("critical"), "no landing rules any more: " + text)


func test_health_updates_after_damage() -> void:
	var nodes: Array[Node] = _spawn()
	var player: Player = nodes[0] as Player
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	await get_tree().process_frame
	player.take_damage(1)
	await get_tree().process_frame
	check(_text(overlay).contains("hp: 2/3"), "health after damage: " + _text(overlay))


func test_gem_count_follows_run_state() -> void:
	RunState.reset()
	var nodes: Array[Node] = _spawn()
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	Events.gem_collected.emit(2)
	await get_tree().process_frame
	check(_text(overlay).contains("gems: 2"), "gems shown after a pickup: " + _text(overlay))
	RunState.reset()
	await get_tree().process_frame
	check(_text(overlay).contains("gems: 0"), "gems back to 0 on a new run: " + _text(overlay))


func test_overlay_does_not_read_run_state_in_ready() -> void:
	# TDD 2.4: on a restart RunState still holds the previous run until run_started.
	Events.gem_collected.emit(7)
	var nodes: Array[Node] = _spawn()
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	await get_tree().process_frame
	check(not _text(overlay).contains("gems: 7"), "no stale gem count at start: " + _text(overlay))
	RunState.reset()


func test_toggle_hides_and_shows_the_overlay() -> void:
	var nodes: Array[Node] = _spawn()
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	check(overlay.visible, "shown by default")
	overlay.toggle()
	check(not overlay.visible, "one toggle hides it")
	overlay.toggle()
	check(overlay.visible, "the next toggle shows it again")


func _press(overlay: DebugOverlay, key: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = key
	event.pressed = true
	overlay._unhandled_input(event)


func test_add_heart_key_raises_max_health_and_heals() -> void:
	var nodes: Array[Node] = _spawn()
	var player: Player = nodes[0] as Player
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	player.take_damage(1)
	_press(overlay, DebugOverlay.ADD_HEART_KEY)
	check_eq(player.health.max_health, 4, "one more heart")
	check_eq(player.health.current, 4, "full health")


func test_god_mode_key_toggles_invincibility() -> void:
	var nodes: Array[Node] = _spawn()
	var player: Player = nodes[0] as Player
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	_press(overlay, DebugOverlay.GOD_MODE_KEY)
	check(not player.take_damage(1), "no damage in god mode")
	await get_tree().process_frame
	check(_text(overlay).contains("GOD"), "the overlay says so: " + _text(overlay))
	_press(overlay, DebugOverlay.GOD_MODE_KEY)
	check(player.take_damage(1), "damage again")
