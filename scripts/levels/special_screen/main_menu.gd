class_name MainMenu
extends Node2D
## Standalone surface main menu scene (scenes/levels/special_screen/main_menu.tscn).
##
## Allows free player movement across up to two camera-framed surface rooms until the cat
## falls into the well, then emits `well_entered` so the parent scene takes over.

## Emitted once when the player falls into the well trigger.
signal well_entered

## Freezes the player immediately upon entering the well (useful when a fade starts at once).
@export var freeze_player_on_enter: bool = false
## When running this scene standalone (F6), reloads after entering the well after this delay (s).
@export var standalone_reload_delay: float = 0.6

## Optional 4x5 tileset atlas (same layout as TDD 7) drawn over the grey_box Terrain layer.
@export var tileset_atlas: Texture2D

## Fallback X divider when no `RoomSplit` Marker2D is present, px.
@export var room_split_x: float = 0.0
## Hysteresis margin so standing on the room boundary does not oscillate the camera, px.
@export var room_switch_margin: float = 16.0
## Camera slide duration between rooms, s (0 snaps instantly).
@export var camera_transition_time: float = 0.35
## Pauses player physics while the camera slides between rooms.
@export var freeze_player_during_transition: bool = false

## Distance the camera pans upward (px) after entering the well. 0 skips the pan.
@export var well_camera_rise: float = 220.0
## Duration of the upward camera pan (s) before fading out.
@export var well_camera_rise_time: float = 1.1
## Brief hold at the top (s) before emitting `well_entered` to start the fade.
@export var well_hold_before_fade: float = 0.15
## Unlocks `SurfaceCamera.limit_top` during the rise so the camera is not clamped early.
@export var unlock_limit_top_on_enter: bool = true
## Fade-to-dark duration (s) used only when running main_menu.tscn standalone (F6).
@export var standalone_fade_time: float = 0.6

const _UNLOCKED_LIMIT_TOP: int = -10000000

var _entered: bool = false
var _current_room: int = 1
var _cam_tween: Tween = null
var _initial_limit_top: int = 0
var _initial_smoothing: bool = false

@onready var _terrain: TileMapLayer = get_node_or_null("Terrain") as TileMapLayer
@onready var _player: Player = $Player
@onready var _player_spawn: Marker2D = $PlayerSpawn
@onready var _well_trigger: Area2D = $WellTrigger
@onready var _camera: Camera2D = $SurfaceCamera
@onready var _room1_cam_pos: Marker2D = get_node_or_null("Room1CameraPos") as Marker2D
@onready var _room2_cam_pos: Marker2D = get_node_or_null("Room2CameraPos") as Marker2D
@onready var _room_split: Marker2D = get_node_or_null("RoomSplit") as Marker2D


func _ready() -> void:
	_build_terrain_art()
	_player.can_fire = false
	# Prevent Camera2D built-in smoothing from fighting the room-transition tween.
	if _has_two_rooms():
		_camera.position_smoothing_enabled = false
	_initial_limit_top = _camera.limit_top
	_initial_smoothing = _camera.position_smoothing_enabled
	if _player_spawn != null:
		_player.position = _player_spawn.position
	_current_room = _room_for_x(_player.global_position.x)
	_move_camera_to_room(_current_room, true)
	_well_trigger.body_entered.connect(_on_well_trigger_body_entered)


func _physics_process(_delta: float) -> void:
	if _entered or not _has_two_rooms():
		return
	var split_x: float = _get_split_x()
	var px: float = _player.global_position.x
	if _current_room == 1 and px > split_x + room_switch_margin:
		_move_camera_to_room(2, false)
	elif _current_room == 2 and px < split_x - room_switch_margin:
		_move_camera_to_room(1, false)


## Resets the trigger, returns the player to PlayerSpawn, and snaps the camera back.
func reset_menu() -> void:
	_entered = false
	_kill_cam_tween()
	_camera.limit_top = _initial_limit_top
	_camera.position_smoothing_enabled = _initial_smoothing
	_well_trigger.set_deferred("monitoring", true)
	if _player_spawn != null:
		_player.position = _player_spawn.position
	_player.velocity = Vector2.ZERO
	_player.set_physics_process(true)
	_current_room = _room_for_x(_player.global_position.x)
	_move_camera_to_room(_current_room, true)


func _build_terrain_art() -> void:
	if tileset_atlas == null or _terrain == null:
		return
	var solids: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in _terrain.get_used_cells():
		var atlas_coords: Vector2i = _terrain.get_cell_atlas_coords(cell)
		# Match TerrainArt: rock (0,0) and ledge (1,0) are solid; breakable_marker (2,0) is skipped.
		if atlas_coords == Vector2i(0, 0) or atlas_coords == Vector2i(1, 0):
			solids[cell] = true
	var art: _SurfaceArt = _SurfaceArt.new()
	art.name = "TerrainArt"
	art.position = _terrain.position
	art.atlas = tileset_atlas
	art.solids = solids
	add_child(art)
	move_child(art, _terrain.get_index() + 1)
	_terrain.visible = false


func _has_two_rooms() -> bool:
	return _room1_cam_pos != null and _room2_cam_pos != null


func _get_split_x() -> float:
	if _room_split != null:
		return _room_split.global_position.x
	return room_split_x


func _room_for_x(world_x: float) -> int:
	if not _has_two_rooms():
		return 1
	return 2 if world_x >= _get_split_x() else 1


func _move_camera_to_room(room_index: int, instant: bool) -> void:
	_current_room = room_index
	if not _has_two_rooms():
		_camera.reset_smoothing()
		return
	_kill_cam_tween()
	var target_marker: Marker2D = _room1_cam_pos if room_index == 1 else _room2_cam_pos
	var target_pos: Vector2 = target_marker.global_position
	if instant or camera_transition_time <= 0.0:
		_camera.global_position = target_pos
		_camera.reset_smoothing()
		return
	_cam_tween = create_tween()
	_cam_tween.tween_property(_camera, "global_position", target_pos, camera_transition_time) \
		.set_trans(Tween.TRANS_CUBIC) \
		.set_ease(Tween.EASE_OUT)
	if freeze_player_during_transition:
		_player.set_physics_process(false)
		_cam_tween.finished.connect(_on_camera_transition_finished)


func _kill_cam_tween() -> void:
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	_cam_tween = null


func _on_camera_transition_finished() -> void:
	if not _entered:
		_player.set_physics_process(true)


func _on_well_trigger_body_entered(body: Node2D) -> void:
	if _entered or not (body is Player):
		return
	_entered = true
	_well_trigger.set_deferred("monitoring", false)
	_kill_cam_tween()
	if freeze_player_on_enter:
		_player.set_physics_process(false)
		_player.velocity = Vector2.ZERO
	_play_well_exit_sequence.call_deferred()


func _play_well_exit_sequence() -> void:
	if well_camera_rise > 0.0 and well_camera_rise_time > 0.0:
		_camera.position_smoothing_enabled = false
		# Start from the rendered center so a clamped camera begins moving immediately.
		var start_pos: Vector2 = _camera.get_screen_center_position()
		_camera.global_position = start_pos
		if unlock_limit_top_on_enter:
			_camera.limit_top = _UNLOCKED_LIMIT_TOP
		var target_pos: Vector2 = Vector2(start_pos.x, start_pos.y - well_camera_rise)
		_cam_tween = create_tween()
		_cam_tween.tween_property(_camera, "global_position", target_pos, well_camera_rise_time) \
			.set_trans(Tween.TRANS_CUBIC) \
			.set_ease(Tween.EASE_IN_OUT)
		await _cam_tween.finished
		if not _entered or not is_inside_tree():
			return
	if well_hold_before_fade > 0.0:
		await get_tree().create_timer(well_hold_before_fade, false).timeout
		if not _entered or not is_inside_tree():
			return
	well_entered.emit()
	# Standalone F6 test fallback; ignored once mounted under Game or a transition manager.
	if get_tree().current_scene == self:
		print("[MainMenu] well_entered emitted")
		await _fade_out_standalone()
		if not is_inside_tree():
			return
		_reload_after_delay()


func _fade_out_standalone() -> void:
	if standalone_fade_time <= 0.0:
		return
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	var rect: ColorRect = ColorRect.new()
	var fade_color: Color = Color("0d0b14")
	fade_color.a = 0.0
	rect.color = fade_color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)
	add_child(layer)
	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(rect, "color:a", 1.0, standalone_fade_time)
	await fade_tween.finished


func _reload_after_delay() -> void:
	await get_tree().create_timer(standalone_reload_delay).timeout
	if is_inside_tree():
		get_tree().reload_current_scene()


class _SurfaceArt extends Node2D:
	const TILE_SIZE: int = 16
	const INNER_CORNER_ROW: int = 4

	var atlas: Texture2D = null
	var solids: Dictionary[Vector2i, bool] = {}

	func _draw() -> void:
		if atlas == null:
			return
		var tile_vec: Vector2 = Vector2(TILE_SIZE, TILE_SIZE)
		for cell: Vector2i in solids:
			var up: bool = solids.has(cell + Vector2i.UP)
			var down: bool = solids.has(cell + Vector2i.DOWN)
			var left: bool = solids.has(cell + Vector2i.LEFT)
			var right: bool = solids.has(cell + Vector2i.RIGHT)
			var dst_rect: Rect2 = Rect2(Vector2(cell) * TILE_SIZE, tile_vec)
			var src_cell: Vector2i = _edge_tile(up, down, left, right)
			draw_texture_rect_region(atlas, dst_rect, Rect2(Vector2(src_cell) * TILE_SIZE, tile_vec))
			for corner_col: int in _inner_corners(cell, up, down, left, right):
				var corner_src: Rect2 = Rect2(Vector2(corner_col, INNER_CORNER_ROW) * TILE_SIZE, tile_vec)
				draw_texture_rect_region(atlas, dst_rect, corner_src)

	func _edge_tile(up: bool, down: bool, left: bool, right: bool) -> Vector2i:
		var col: int = 1
		if not left and not right:
			col = 3
		elif not left:
			col = 0
		elif not right:
			col = 2
		var row: int = 1
		if not up and not down:
			row = 3
		elif not up:
			row = 0
		elif not down:
			row = 2
		return Vector2i(col, row)

	func _inner_corners(cell: Vector2i, up: bool, down: bool, left: bool, right: bool) -> Array[int]:
		var out: Array[int] = []
		if up and left and not solids.has(cell + Vector2i(-1, -1)):
			out.append(0)
		if up and right and not solids.has(cell + Vector2i(1, -1)):
			out.append(1)
		if down and left and not solids.has(cell + Vector2i(-1, 1)):
			out.append(2)
		if down and right and not solids.has(cell + Vector2i(1, 1)):
			out.append(3)
		return out
