extends TestCase

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const OVERLAY_SCENE: PackedScene = preload("res://scenes/ui/debug_overlay.tscn")


func _spawn() -> Array[Node]:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	var overlay: DebugOverlay = OVERLAY_SCENE.instantiate() as DebugOverlay
	overlay.player = player
	overlay.landing_rules = load("res://resources/player/landing_rules.tres") as LandingRules
	overlay.stomp_rules = load("res://resources/enemies/stomp_rules.tres") as StompRules
	add_child(overlay)
	var nodes: Array[Node] = [player, overlay]
	return nodes


func _text(overlay: DebugOverlay) -> String:
	return (overlay.get_node("Label") as Label).text


func test_shows_rules_and_toggles() -> void:
	var nodes: Array[Node] = _spawn()
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	await get_tree().process_frame
	await get_tree().process_frame
	var text: String = _text(overlay)
	check(text.contains("hp: 3/3"), "health shown: " + text)
	check(text.contains("TIERED (safe 400 / critical 460)"), "landing rules shown: " + text)
	check(text.contains("jump cut: 0.50"), "jump cut shown: " + text)
	check(text.contains("bounce: on 165"), "bounce shown: " + text)


func test_health_updates_after_damage() -> void:
	var nodes: Array[Node] = _spawn()
	var player: Player = nodes[0] as Player
	var overlay: DebugOverlay = nodes[1] as DebugOverlay
	await get_tree().process_frame
	player.take_damage(1)
	await get_tree().process_frame
	check(_text(overlay).contains("hp: 2/3"), "health after damage: " + _text(overlay))
