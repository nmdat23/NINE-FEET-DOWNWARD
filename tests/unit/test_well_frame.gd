extends TestCase
## D-15: dark strips outside the well, health on the left, ammo on the right.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FRAME_PATH: String = "res://scenes/ui/well_frame.tscn"

var player: Player
var frame: WellFrame


func _spawn() -> void:
	add_container(Groups.PROJECTILES)
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	var scene: PackedScene = load(FRAME_PATH) as PackedScene
	frame = scene.instantiate() as WellFrame
	frame.player = player
	add_child(frame)
	await get_tree().process_frame
	await get_tree().process_frame


func _label(path: String) -> String:
	return (frame.get_node(path) as Label).text


func test_side_strips_cover_outside_the_well() -> void:
	await _spawn()
	var left: ColorRect = frame.get_node("Left") as ColorRect
	var right: ColorRect = frame.get_node("Right") as ColorRect
	check_eq(left.get_rect(), Rect2(0, 0, 208, 360), "left strip")
	check_eq(right.get_rect(), Rect2(432, 0, 208, 360), "right strip")
	check(frame.layer < 10, "debug overlay (layer 10) draws on top")


func test_shows_health_and_ammo() -> void:
	await _spawn()
	check_eq(_label("Left/HealthLabel"), "HP 3/3")
	check_eq(_label("Right/AmmoLabel"), "AMMO 8/8")


func test_updates_after_damage_and_shot() -> void:
	await _spawn()
	player.take_damage(1)
	(player.get_node("WeaponMount") as WeaponMount).try_fire(0.0)
	check_eq(_label("Left/HealthLabel"), "HP 2/3")
	check_eq(_label("Right/AmmoLabel"), "AMMO 7/8")
