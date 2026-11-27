extends TestCase
## FP-02: LevelChunk holds the chunk standard numbers and its own height.


func test_height_px_is_units_times_352() -> void:
	var chunk: LevelChunk = LevelChunk.new()
	add_child(chunk)
	check_eq(chunk.height_px(), 352, "one unit is 22 rows of 16 px")
	chunk.height_units = 2
	check_eq(chunk.height_px(), 704, "two units")


func test_standard_constants() -> void:
	check_eq(LevelChunk.ROWS_PER_UNIT, 22, "rows per unit")
	check_eq(LevelChunk.TILE, 16, "tile size")
	check_eq(LevelChunk.COLUMNS, 14, "well is 14 columns, walls at 0 and 13")
	check_eq(LevelChunk.ENTRY_ROWS, 4, "entry zone is 4 rows")
	check_eq(LevelChunk.EXIT_COLUMNS, Vector2i(1, 3), "exit hole is columns 1..3")
