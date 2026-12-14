extends TestCase
## FP-02 chunk standard (docs/level_metrics.md, mục 6). Every chunk in
## upper_caverns/ and the template must pass. Rules that need someone to play
## the chunk are in the FP-23 checklist instead.

const CHUNK_DIRS: Array[String] = ["res://scenes/levels/upper_caverns/"]
const TEMPLATE_PATH: String = "res://scenes/levels/chunk_template.tscn"
const TILESET: TileSet = preload("res://resources/tilesets/grey_box.tres")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const PATROL_SCENE: PackedScene = preload("res://scenes/enemies/patrol_enemy.tscn")
const SPIKES_SCENE: PackedScene = preload("res://scenes/hazards/terrain_spikes.tscn")
const ROCK: Vector2i = Vector2i(0, 0)
const LEDGE: Vector2i = Vector2i(1, 0)
const MARKER: Vector2i = Vector2i(2, 0)
const GREY_BOX_PATH: String = "res://resources/tilesets/grey_box.tres"


func test_template_and_all_chunks_follow_standard() -> void:
	var paths: PackedStringArray = [TEMPLATE_PATH]
	for dir: String in CHUNK_DIRS:
		if not DirAccess.dir_exists_absolute(dir):
			continue
		for file: String in DirAccess.get_files_at(dir):
			if file.ends_with(".tscn"):
				paths.append(dir + file)
	for path: String in paths:
		var scene: PackedScene = load(path) as PackedScene
		check(scene != null, "%s loads" % path)
		if scene == null:
			continue
		var root: Node = scene.instantiate()
		for violation: String in _violations(root):
			failures.append("%s: %s" % [path.get_file(), violation])
		root.free()


func test_valid_chunks_have_no_violations() -> void:
	for units: int in [1, 2]:
		var chunk: LevelChunk = _valid_chunk(units)
		check_eq(_violations(chunk), [] as Array[String], "valid %d-unit chunk" % units)
		chunk.free()


func test_root_must_be_level_chunk() -> void:
	var root: Node2D = Node2D.new()
	_expect_one(_violations(root), "LevelChunk")
	root.free()


func test_height_units_must_be_positive() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	chunk.height_units = 0
	_expect_one(_violations(chunk), "height_units")
	chunk.free()


func test_children_must_exist() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	chunk.get_node("Breakables").free()
	_expect_one(_violations(chunk), "Breakables")
	chunk.free()


func test_walls_must_be_closed() -> void:
	var chunk: LevelChunk = _valid_chunk(2)
	_terrain(chunk).erase_cell(Vector2i(13, 30))
	_expect_one(_violations(chunk), "row 30 col 13 must be wall")
	chunk.free()


func test_entry_zone_must_be_empty() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_terrain(chunk).set_cell(Vector2i(5, 2), 0, ROCK)
	_expect_one(_violations(chunk), "row 2 col 5 must be empty (entry zone)")
	chunk.free()


func test_tiles_must_stay_inside_chunk() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_terrain(chunk).set_cell(Vector2i(14, 10), 0, ROCK)
	_expect_one(_violations(chunk), "row 10 col 14 is outside the chunk")
	chunk.free()


func test_enemies_must_stay_out_of_entry_zone() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	var enemy: Node2D = Node2D.new()
	enemy.name = "Bat"
	enemy.position = Vector2(100, 40)
	chunk.get_node("Enemies").add_child(enemy)
	_expect_one(_violations(chunk), "Enemies/Bat is inside the entry zone")
	chunk.free()


func test_wall_must_not_use_breakable_marker() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_terrain(chunk).set_cell(Vector2i(0, 5), 0, MARKER)
	_expect_one(_violations(chunk), "row 5 col 0 must be rock or ledge, not breakable_marker")
	chunk.free()


func test_terrain_must_be_at_origin() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_terrain(chunk).position = Vector2(16, 0)
	_expect_one(_violations(chunk), "Terrain must be at (0, 0) with scale 1")
	chunk.free()


func test_terrain_must_use_grey_box() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_terrain(chunk).tile_set = TileSet.new()
	_expect_one(_violations(chunk), "Terrain must use grey_box.tres")
	chunk.free()


func test_breakables_must_stay_out_of_entry_zone() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	var crate: Node2D = Node2D.new()
	crate.name = "Crate"
	crate.position = Vector2(100, 40)
	chunk.get_node("Breakables").add_child(crate)
	_expect_one(_violations(chunk), "Breakables/Crate is inside the entry zone")
	chunk.free()


func test_enemy_on_the_floor_is_valid() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_enemy(chunk, Vector2(136, 328), 32.0)
	check_eq(_violations(chunk), [] as Array[String], "enemy patrolling the bottom floor")
	chunk.free()


func test_enemy_must_stand_on_ground() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_enemy(chunk, Vector2(136, 200), 32.0)
	_expect_one(_violations(chunk), "Enemies/Walker walks off rock or ledge at row 13")
	chunk.free()


func test_enemy_must_not_patrol_past_the_edge() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	# x 88 +- 32 sweeps columns 3..7; column 3 is open in _valid_chunk().
	_add_enemy(chunk, Vector2(88, 328), 32.0)
	_expect_one(_violations(chunk), "walks off rock or ledge at row 21 col 3")
	chunk.free()


func test_enemy_must_not_overlap_terrain() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_terrain(chunk).set_cell(Vector2i(9, 20), 0, ROCK)
	_add_enemy(chunk, Vector2(136, 328), 32.0)
	_expect_one(_violations(chunk), "overlaps terrain or a breakable at row 20 col 9")
	chunk.free()


func test_enemy_must_not_stand_on_breakable_marker() -> void:
	var chunk: LevelChunk = _chunk_with_ledge()
	_terrain(chunk).set_cell(Vector2i(7, 12), 0, MARKER)
	_add_enemy(chunk, Vector2(128, 184), 16.0)
	_expect_one(_violations(chunk), "walks off rock or ledge at row 12 col 7")
	chunk.free()


func test_enemy_must_not_stand_on_a_breakable() -> void:
	var chunk: LevelChunk = _chunk_with_ledge()
	_terrain(chunk).erase_cell(Vector2i(7, 12))
	_add_breakable(chunk, Vector2(120, 200))
	_add_enemy(chunk, Vector2(128, 184), 16.0)
	_expect_one(_violations(chunk), "walks off rock or ledge at row 12 col 7")
	chunk.free()


func test_enemy_must_not_overlap_a_breakable() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_breakable(chunk, Vector2(120, 328))
	_add_enemy(chunk, Vector2(136, 328), 32.0)
	_expect_one(_violations(chunk), "overlaps terrain or a breakable at row 20 col 7")
	chunk.free()


func test_enemy_centre_must_be_8_px_above_a_tile_top() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_enemy(chunk, Vector2(136, 330), 32.0)
	_expect_one(_violations(chunk), "centre must be 8 px above a tile top")
	chunk.free()


func test_template_has_a_hazards_node() -> void:
	var root: Node = (load(TEMPLATE_PATH) as PackedScene).instantiate()
	check(root.get_node_or_null("Hazards") is Node2D, "the template has a Node2D named Hazards (VS-03)")
	root.free()


func test_spikes_on_ground_are_valid() -> void:
	var chunk: LevelChunk = _chunk_with_ledge()
	_terrain(chunk).set_cell(Vector2i(5, 12), 0, LEDGE)
	_add_spikes(chunk, Vector2i(5, 11))
	_add_spikes(chunk, Vector2i(6, 11))
	_add_spikes(chunk, Vector2i(12, 20))
	check_eq(_violations(chunk), [] as Array[String], "spikes on ledge and rock")
	chunk.free()


func test_hazards_must_be_a_node2d() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	var hazards: Node = Node.new()
	hazards.name = "Hazards"
	chunk.add_child(hazards)
	_expect_one(_violations(chunk), "Hazards must be a Node2D")
	chunk.free()


func test_hazards_must_stay_out_of_entry_zone() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	var hazard: Node2D = Node2D.new()
	hazard.name = "Trap"
	hazard.position = Vector2(100, 40)
	_hazards(chunk).add_child(hazard)
	_expect_one(_violations(chunk), "Hazards/Trap is inside the entry zone")
	chunk.free()


func test_spikes_must_be_centred_on_a_tile() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_spikes(chunk, Vector2i(6, 20)).position.x += 3.0
	_expect_one(_violations(chunk), "Hazards/Spikes must be at the centre of a tile")
	chunk.free()


func test_spikes_must_not_be_rotated_or_scaled() -> void:
	for change: String in ["rotation", "scale"]:
		var chunk: LevelChunk = _valid_chunk(1)
		var spikes: TerrainSpikes = _add_spikes(chunk, Vector2i(6, 20))
		if change == "rotation":
			spikes.rotation_degrees = 90.0
		else:
			spikes.scale = Vector2(2, 1)
		_expect_one(_violations(chunk), "Hazards/Spikes must not be rotated or scaled")
		chunk.free()


func test_spikes_must_not_float() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_spikes(chunk, Vector2i(6, 10))
	_expect_one(_violations(chunk), "Hazards/Spikes is not on rock or ledge at row 11 col 6")
	chunk.free()


func test_spikes_must_not_stand_on_breakable_marker() -> void:
	var chunk: LevelChunk = _chunk_with_ledge()
	_terrain(chunk).set_cell(Vector2i(7, 12), 0, MARKER)
	_add_spikes(chunk, Vector2i(7, 11))
	_expect_one(_violations(chunk), "Hazards/Spikes is not on rock or ledge at row 12 col 7")
	chunk.free()


func test_spikes_must_not_stand_on_a_breakable() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_breakable(chunk, Vector2(120, 200))
	_add_spikes(chunk, Vector2i(7, 11))
	_expect_one(_violations(chunk), "Hazards/Spikes is not on rock or ledge at row 12 col 7")
	chunk.free()


func test_spikes_must_not_overlap_terrain() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_terrain(chunk).set_cell(Vector2i(6, 20), 0, ROCK)
	_add_spikes(chunk, Vector2i(6, 20))
	_expect_one(_violations(chunk), "Hazards/Spikes overlaps terrain, a breakable or other spikes at row 20 col 6")
	chunk.free()


func test_spikes_must_not_overlap_a_breakable() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_breakable(chunk, Vector2(120, 328))
	_add_spikes(chunk, Vector2i(7, 20))
	_expect_one(_violations(chunk), "overlaps terrain, a breakable or other spikes at row 20 col 7")
	chunk.free()


func test_spikes_must_not_overlap_other_spikes() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_spikes(chunk, Vector2i(7, 20))
	_add_spikes(chunk, Vector2i(7, 20))
	_expect_one(_violations(chunk), "overlaps terrain, a breakable or other spikes at row 20 col 7")
	chunk.free()


func test_enemy_must_not_patrol_through_spikes() -> void:
	var chunk: LevelChunk = _valid_chunk(1)
	_add_spikes(chunk, Vector2i(9, 20))
	_add_enemy(chunk, Vector2(136, 328), 32.0)
	_expect_one(_violations(chunk), "Enemies/Walker walks through spikes at row 20 col 9")
	chunk.free()


func test_player_stands_on_template_floor() -> void:
	var chunk: LevelChunk = (load(TEMPLATE_PATH) as PackedScene).instantiate() as LevelChunk
	add_child(chunk)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(150, 32)
	add_child(player)
	for i: int in 180:
		await get_tree().physics_frame
		if player.is_on_floor():
			break
	check(player.is_on_floor(), "player lands on the template floor")
	# Floor top is row 21 (y 336); the player's feet are 8 px below its origin.
	check(absf(player.position.y - 328.0) < 1.0, "player stands on row 21, y = %f" % player.position.y)


## Returns every rule of the chunk standard that `root` breaks, as readable text.
static func _violations(root: Node) -> Array[String]:
	var out: Array[String] = []
	var chunk: LevelChunk = root as LevelChunk
	if chunk == null:
		out.append("root must use the LevelChunk script")
		return out
	if chunk.height_units < 1:
		out.append("height_units must be at least 1, got %d" % chunk.height_units)
		return out
	var terrain: TileMapLayer = chunk.get_node_or_null("Terrain") as TileMapLayer
	if terrain == null:
		out.append("needs a TileMapLayer child named Terrain")
	for child_name: String in ["Enemies", "Breakables"]:
		if not chunk.get_node_or_null(child_name) is Node2D:
			out.append("needs a Node2D child named %s" % child_name)
	# Optional (VS-03): only chunks with hazards have this node.
	var hazards_node: Node = chunk.get_node_or_null("Hazards")
	var hazards: Node2D = hazards_node as Node2D
	if hazards_node != null and hazards == null:
		out.append("Hazards must be a Node2D")
	if not out.is_empty():
		return out

	if terrain.position != Vector2.ZERO or terrain.scale != Vector2.ONE:
		out.append("Terrain must be at (0, 0) with scale 1")
	if terrain.tile_set == null or terrain.tile_set.resource_path != GREY_BOX_PATH:
		out.append("Terrain must use grey_box.tres")

	var rows: int = chunk.height_units * LevelChunk.ROWS_PER_UNIT
	var last_col: int = LevelChunk.COLUMNS - 1
	for row: int in rows:
		for col: int in [0, last_col]:
			if not _solid(terrain, col, row):
				out.append("row %d col %d must be wall" % [row, col])
			elif _is_marker(terrain, col, row):
				out.append("row %d col %d must be rock or ledge, not breakable_marker" % [row, col])
	for row: int in LevelChunk.ENTRY_ROWS:
		for col: int in range(1, last_col):
			if _solid(terrain, col, row):
				out.append("row %d col %d must be empty (entry zone)" % [row, col])
	for cell: Vector2i in terrain.get_used_cells():
		if cell.x < 0 or cell.x > last_col or cell.y < 0 or cell.y >= rows:
			out.append("row %d col %d is outside the chunk" % [cell.y, cell.x])

	var entry_bottom: float = float(LevelChunk.ENTRY_ROWS * LevelChunk.TILE)
	for child_name: String in ["Enemies", "Breakables", "Hazards"]:
		var container: Node2D = chunk.get_node_or_null(child_name) as Node2D
		if container == null:
			continue
		for child: Node in container.get_children():
			var item: Node2D = child as Node2D
			if item != null and container.position.y + item.position.y < entry_bottom:
				out.append("%s/%s is inside the entry zone (y < %d)" % [child_name, item.name, int(entry_bottom)])

	var breakables: Node2D = chunk.get_node("Breakables") as Node2D
	var breakable_cells: Dictionary[Vector2i, bool] = {}
	for child: Node in breakables.get_children():
		var block: Node2D = child as Node2D
		if block != null:
			breakable_cells[_cell_at(breakables.position + block.position)] = true
	var spike_cells: Dictionary[Vector2i, bool] = {}
	if hazards != null:
		for child: Node in hazards.get_children():
			var spikes: TerrainSpikes = child as TerrainSpikes
			if spikes != null:
				out.append_array(_spikes_violations(terrain, breakable_cells, spike_cells, spikes,
						hazards.position + spikes.position))
				spike_cells[_cell_at(hazards.position + spikes.position)] = true
	var enemies: Node2D = chunk.get_node("Enemies") as Node2D
	for child: Node in enemies.get_children():
		var enemy: PatrolEnemy = child as PatrolEnemy
		if enemy != null:
			out.append_array(_enemy_violations(terrain, breakable_cells, spike_cells, enemy.name,
					enemies.position + enemy.position, enemy.patrol_distance))
	return out


## PatrolEnemy does not collide with the world (level_metrics.md 5): its centre
## must sit 8 px above a tile top, and over its whole patrol (x ± patrol_distance,
## body 16 px wide) it must stand on rock or ledge and its body must not overlap a
## tile, a breakable or spikes. A breakable is not ground: once shot, the enemy would float.
static func _enemy_violations(terrain: TileMapLayer, breakable_cells: Dictionary[Vector2i, bool],
		spike_cells: Dictionary[Vector2i, bool], enemy_name: String, pos: Vector2, patrol_distance: float) -> Array[String]:
	var out: Array[String] = []
	var tile: float = float(LevelChunk.TILE)
	var feet: float = pos.y + tile / 2.0
	if not is_zero_approx(fposmod(feet, tile)):
		out.append("Enemies/%s centre must be 8 px above a tile top (y = 16 * row - 8), got y = %s"
				% [enemy_name, str(pos.y)])
		return out
	var ground_row: int = roundi(feet / tile)
	var first_col: int = floori((pos.x - patrol_distance - tile / 2.0) / tile)
	var last_col: int = ceili((pos.x + patrol_distance + tile / 2.0) / tile) - 1
	for col: int in range(first_col, last_col + 1):
		var ground: Vector2i = Vector2i(col, ground_row)
		if not _solid(terrain, col, ground_row) or _is_marker(terrain, col, ground_row) \
				or breakable_cells.has(ground):
			out.append("Enemies/%s walks off rock or ledge at row %d col %d" % [enemy_name, ground_row, col])
			break
	for col: int in range(first_col, last_col + 1):
		var body: Vector2i = Vector2i(col, ground_row - 1)
		if _solid(terrain, col, ground_row - 1) or breakable_cells.has(body):
			out.append("Enemies/%s overlaps terrain or a breakable at row %d col %d"
					% [enemy_name, ground_row - 1, col])
			break
	for col: int in range(first_col, last_col + 1):
		if spike_cells.has(Vector2i(col, ground_row - 1)):
			out.append("Enemies/%s walks through spikes at row %d col %d" % [enemy_name, ground_row - 1, col])
			break
	return out


## Terrain spikes (VS-03) fill one tile and stand on rock or ledge. Not on a breakable:
## once shot, the spikes would float.
static func _spikes_violations(terrain: TileMapLayer, breakable_cells: Dictionary[Vector2i, bool],
		spike_cells: Dictionary[Vector2i, bool], spikes: TerrainSpikes, pos: Vector2) -> Array[String]:
	var out: Array[String] = []
	if not is_zero_approx(spikes.rotation) or not spikes.scale.is_equal_approx(Vector2.ONE):
		out.append("Hazards/%s must not be rotated or scaled" % spikes.name)
	var cell: Vector2i = _cell_at(pos)
	var centre: Vector2 = (Vector2(cell) + Vector2(0.5, 0.5)) * LevelChunk.TILE
	if not pos.is_equal_approx(centre):
		out.append("Hazards/%s must be at the centre of a tile (16 * n + 8), got %s" % [spikes.name, str(pos)])
		return out
	if _solid(terrain, cell.x, cell.y) or breakable_cells.has(cell) or spike_cells.has(cell):
		out.append("Hazards/%s overlaps terrain, a breakable or other spikes at row %d col %d"
				% [spikes.name, cell.y, cell.x])
	var ground: Vector2i = cell + Vector2i.DOWN
	if not _solid(terrain, ground.x, ground.y) or _is_marker(terrain, ground.x, ground.y) \
			or breakable_cells.has(ground):
		out.append("Hazards/%s is not on rock or ledge at row %d col %d" % [spikes.name, ground.y, ground.x])
	return out


static func _cell_at(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / LevelChunk.TILE), floori(pos.y / LevelChunk.TILE))


static func _solid(terrain: TileMapLayer, col: int, row: int) -> bool:
	return terrain.get_cell_source_id(Vector2i(col, row)) != -1


static func _is_marker(terrain: TileMapLayer, col: int, row: int) -> bool:
	return terrain.get_cell_atlas_coords(Vector2i(col, row)) == MARKER


## A chunk built in code that follows every rule. Its bottom row is open at columns 1..3;
## where a real chunk opens is up to the Level Designer (level_metrics.md 6.3).
func _valid_chunk(units: int) -> LevelChunk:
	var chunk: LevelChunk = LevelChunk.new()
	chunk.height_units = units
	var terrain: TileMapLayer = TileMapLayer.new()
	terrain.name = "Terrain"
	terrain.tile_set = TILESET
	chunk.add_child(terrain)
	for child_name: String in ["Enemies", "Breakables"]:
		var container: Node2D = Node2D.new()
		container.name = child_name
		chunk.add_child(container)
	var rows: int = units * LevelChunk.ROWS_PER_UNIT
	for row: int in rows:
		terrain.set_cell(Vector2i(0, row), 0, ROCK)
		terrain.set_cell(Vector2i(LevelChunk.COLUMNS - 1, row), 0, ROCK)
	for col: int in range(4, LevelChunk.COLUMNS - 1):
		terrain.set_cell(Vector2i(col, rows - 1), 0, ROCK)
	return chunk


## A valid 1-unit chunk with a rock ledge on row 12, columns 5..10.
func _chunk_with_ledge() -> LevelChunk:
	var chunk: LevelChunk = _valid_chunk(1)
	for col: int in range(5, 11):
		_terrain(chunk).set_cell(Vector2i(col, 12), 0, ROCK)
	return chunk


func _add_enemy(chunk: LevelChunk, pos: Vector2, patrol_distance: float) -> void:
	var enemy: PatrolEnemy = PATROL_SCENE.instantiate() as PatrolEnemy
	enemy.name = "Walker"
	enemy.position = pos
	enemy.patrol_distance = patrol_distance
	chunk.get_node("Enemies").add_child(enemy)


func _add_breakable(chunk: LevelChunk, pos: Vector2) -> void:
	var block: Node2D = Node2D.new()
	block.name = "Crate"
	block.position = pos
	chunk.get_node("Breakables").add_child(block)


## Puts spikes in the middle of `cell`, adding the optional Hazards node if needed.
func _add_spikes(chunk: LevelChunk, cell: Vector2i) -> TerrainSpikes:
	var spikes: TerrainSpikes = SPIKES_SCENE.instantiate() as TerrainSpikes
	spikes.name = "Spikes"
	spikes.position = Vector2(cell * LevelChunk.TILE) + Vector2.ONE * (LevelChunk.TILE / 2.0)
	_hazards(chunk).add_child(spikes)
	return spikes


func _hazards(chunk: LevelChunk) -> Node2D:
	var hazards: Node2D = chunk.get_node_or_null("Hazards") as Node2D
	if hazards == null:
		hazards = Node2D.new()
		hazards.name = "Hazards"
		chunk.add_child(hazards)
	return hazards


func _terrain(chunk: LevelChunk) -> TileMapLayer:
	return chunk.get_node("Terrain") as TileMapLayer


func _expect_one(violations: Array[String], expected: String) -> void:
	check_eq(violations.size(), 1, "exactly one violation, got %s" % str(violations))
	if violations.size() == 1:
		check(violations[0].contains(expected), "'%s' mentions '%s'" % [violations[0], expected])
