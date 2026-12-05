extends TestCase
## FP-14: the HUD shows health, ammo and the gems of the run in the dark strips beside
## the well, so it never covers the playfield (GDD 8.1, D-15).

const HUD_SCENE: PackedScene = preload("res://scenes/ui/hud.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
## The well fills screen x 208..432 (D-15).
const WELL_RECT: Rect2 = Rect2(208, 0, 224, 360)
## WellFrame is layer 5, DebugOverlay layer 10.
const WELL_FRAME_LAYER: int = 5
const DEBUG_OVERLAY_LAYER: int = 10


func _exit_tree() -> void:
	RunState.reset()


func _spawn() -> Hud:
	var hud: Hud = HUD_SCENE.instantiate() as Hud
	add_child(hud)
	return hud


func _text(hud: Hud, path: String) -> String:
	return (hud.get_node(path) as Label).text


func test_hud_draws_above_the_frame_and_below_the_debug_overlay() -> void:
	var hud: Hud = _spawn()
	check(hud.layer > WELL_FRAME_LAYER, "HUD is drawn over WellFrame")
	check(hud.layer < DEBUG_OVERLAY_LAYER, "debug overlay still draws on top")


func test_shows_health_from_the_global_signal() -> void:
	var hud: Hud = _spawn()
	Events.player_health_changed.emit(2, 3)
	check_eq(_text(hud, "HealthLabel"), "HP 2/3", "health label follows player_health_changed")


func test_shows_ammo_through_set_ammo() -> void:
	var hud: Hud = _spawn()
	hud.set_ammo(5, 8)
	check_eq(_text(hud, "AmmoLabel"), "AMMO 5/8", "ammo label follows set_ammo")


func test_ammo_follows_a_player_wired_like_game_gd() -> void:
	add_container(Groups.PROJECTILES)
	var hud: Hud = _spawn()
	var player: Player = PLAYER_SCENE.instantiate() as Player
	# The same connection game.gd makes (production plan FP-14).
	player.ammo_changed.connect(hud.set_ammo)
	add_child(player)
	await get_tree().process_frame
	check_eq(_text(hud, "AmmoLabel"), "AMMO 8/8", "full ammo at the start")
	(player.get_node("WeaponMount") as WeaponMount).try_fire(0.0)
	check_eq(_text(hud, "AmmoLabel"), "AMMO 7/8", "one shot fewer")


func test_gems_start_at_zero_and_follow_run_state() -> void:
	RunState.reset()
	var hud: Hud = _spawn()
	check_eq(_text(hud, "GemLabel"), "GEMS 0", "a fresh HUD shows 0 gems")
	Events.gem_collected.emit(2)
	check_eq(_text(hud, "GemLabel"), "GEMS 2", "gems follow a pickup")
	RunState.reset()
	check_eq(_text(hud, "GemLabel"), "GEMS 0", "gems back to 0 on a new run")


func test_hud_does_not_read_run_state_in_ready() -> void:
	# TDD 2.4: on a restart RunState still holds the previous run until run_started.
	Events.gem_collected.emit(7)
	var hud: Hud = _spawn()
	check(not _text(hud, "GemLabel").contains("7"), "no stale gem count at start: " + _text(hud, "GemLabel"))
	RunState.reset()


func test_hud_stays_out_of_the_well() -> void:
	var hud: Hud = _spawn()
	await get_tree().process_frame
	var controls: Array[Node] = hud.find_children("*", "Control", true, false)
	check(controls.size() >= 3, "health, ammo and gems are there")
	for node: Node in controls:
		var control: Control = node as Control
		check(not control.get_global_rect().intersects(WELL_RECT), "%s does not cover the well" % control.name)
