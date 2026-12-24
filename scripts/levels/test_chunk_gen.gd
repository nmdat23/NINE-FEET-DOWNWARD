extends Node2D
## Sandbox scene for playtesting procedural biome generation zone by zone like game.gd.

## Biome configuration to generate on startup.
@export var biome: BiomeData
## 0 runs all 3 zones sequentially; 1..3 previews a single zone.
@export_range(0, 3) var preview_zone: int = 0
## Player spawn inside the safe top rows (0..3) when entering zones 2 and 3, px.
@export var zone_spawn_position: Vector2 = Vector2(112.0, 32.0)

var current_zone: int = 1
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _last_chunk: PackedScene = null
var _spawned_mid_power_up: bool = false
var _transitioning_zone: bool = false
var _run_over: bool = false

@onready var _chunk_stack: ChunkStack = $LevelChunks
@onready var _level_floor: StaticBody2D = $LevelFloor
@onready var _projectiles: Node2D = $Projectiles
@onready var _pickups: Node2D = $Pickups
@onready var _player: Player = $Player
@onready var _camera: DescentCamera = $DescentCamera


func _ready() -> void:
	if biome == null:
		return
	_rng.randomize()
	_player.landed.connect(_on_player_landed)
	var start_zone: int = 1 if preview_zone == 0 else preview_zone
	_load_zone(start_zone, false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _load_zone(zone_index: int, reposition_player: bool) -> void:
	current_zone = zone_index
	_transitioning_zone = false
	_clear_children(_projectiles)
	_clear_children(_pickups)

	var pu_already_spawned: bool = _spawned_mid_power_up
	ChunkLoader.populate_zone(
		_chunk_stack,
		biome,
		current_zone,
		_rng,
		_last_chunk,
		pu_already_spawned
	)
	_place_level_floor()

	if not _chunk_stack.chunks.is_empty():
		_last_chunk = _chunk_stack.chunks[-1]
	if not _spawned_mid_power_up:
		for scene: PackedScene in _chunk_stack.chunks:
			if biome.power_up_chunks.has(scene):
				_spawned_mid_power_up = true
				break

	if reposition_player:
		_player.position = zone_spawn_position
		_player.velocity = Vector2.ZERO
		_camera.reset_smoothing()

	_log_zone_chunks(pu_already_spawned)


func _place_level_floor() -> void:
	var width: float = float(LevelChunk.COLUMNS * LevelChunk.TILE)
	var thickness: float = float(LevelChunk.TILE)
	var shape: RectangleShape2D = (_level_floor.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	shape.size = Vector2(width, thickness)
	_level_floor.position = Vector2(width / 2.0, float(_chunk_stack.bottom_y()) + thickness / 2.0)


func _clear_children(container: Node) -> void:
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _on_player_landed(_impact_speed: float) -> void:
	if _run_over or _transitioning_zone:
		return
	if _player.global_position.y < float(_chunk_stack.bottom_y() - LevelChunk.TILE):
		return

	if preview_zone != 0:
		_run_over = true
		print("=== PREVIEW ZONE %d FINISHED (press R to re-roll) ===" % current_zone)
		return

	if current_zone < ChunkLoader.ZONE_COUNT:
		_transitioning_zone = true
		_load_zone.call_deferred(current_zone + 1, true)
		return

	_run_over = true
	_player.set_physics_process(false)
	_player.velocity = Vector2.ZERO
	print("=== BIOME CLEARED (press R for a new run) ===")


func _log_zone_chunks(pu_was_spawned_before: bool) -> void:
	print(
		"--- ZONE %d / %d (pu_in_run_before=%s, after=%s) ---"
		% [current_zone, ChunkLoader.ZONE_COUNT, pu_was_spawned_before, _spawned_mid_power_up]
	)
	for i: int in _chunk_stack.chunks.size():
		var scene: PackedScene = _chunk_stack.chunks[i]
		var tag: String = _chunk_tag(scene)
		var label: String = scene.resource_path.get_file() if scene != null else "NULL"
		print("  %02d [%-7s]: %s" % [i, tag, label])


func _chunk_tag(scene: PackedScene) -> String:
	if scene == null:
		return "NULL"
	if scene == ChunkLoader.begin_chunk_for_zone(biome, current_zone):
		return "BEGIN"
	if scene == ChunkLoader.end_chunk_for_zone(biome, current_zone):
		return "END"
	if biome.shop_chunks.has(scene):
		return "SHOP"
	if biome.power_up_chunks.has(scene):
		return "POWER"
	if biome.big_gem_chunks.has(scene):
		return "BIG_GEM"
	return "REG"
