class_name LevelChunk
extends Node2D
## Root of a hand-made level chunk (FP-02, docs/level_metrics.md).
##
## Children: `Terrain` (TileMapLayer, grey_box tileset), `Enemies` and
## `Breakables` (Node2D). The origin is the chunk's top-left corner. The chunk
## loader (FP-16) stacks chunks by `height_px()`. This script holds no logic:
## the geometry rules are checked by tests/unit/test_chunk_standard.gd.

## Rows of 16 px tiles in one height unit (352 px).
const ROWS_PER_UNIT: int = 22
## Tile size, px.
const TILE: int = 16
## Columns across the well. Columns 0 and COLUMNS - 1 are walls.
const COLUMNS: int = 14
## Rows at the top that stay empty so any chunk can follow any other.
const ENTRY_ROWS: int = 4
## First and last column (inclusive) of the hole in the bottom row.
const EXIT_COLUMNS: Vector2i = Vector2i(1, 3)

## Height of this chunk in units of ROWS_PER_UNIT rows. Regular chunks use 1 or 2.
@export var height_units: int = 1


## Height of this chunk, px.
func height_px() -> int:
	return height_units * ROWS_PER_UNIT * TILE
