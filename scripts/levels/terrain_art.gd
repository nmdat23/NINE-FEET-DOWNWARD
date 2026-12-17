class_name TerrainArt
extends Node2D
## Draws the biome's rock over one chunk's `Terrain` (VS-30, atlas layout in TDD 7, Terrain art).
##
## Level Designers only paint `rock`. ChunkStack creates this node when it builds the level
## and passes it the solid cells of the whole stack, so edges also match where two chunks meet.
## It only draws: `Terrain` is hidden but keeps the collision.
## Breakables and spikes are not in `solid`, so the rock next to them already has its edge
## when they are gone.

## Atlas row with the four inner corner pieces, in the order of DIAGONALS.
const INNER_CORNER_ROW: int = 4
const DIAGONALS: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]

## Chunk cell -> atlas cell of its tile.
var tiles: Dictionary[Vector2i, Vector2i] = {}
## Chunk cell -> atlas cells of the inner corners drawn on top of its tile.
var inner_corners: Dictionary[Vector2i, Array] = {}

var _atlas: Texture2D


## Picks the tiles for `cells` (chunk coordinates). `solid` uses stack coordinates, and
## `first_row` is the stack row of this chunk's top row.
func setup(atlas: Texture2D, cells: Array[Vector2i], solid: Dictionary[Vector2i, bool], first_row: int) -> void:
	_atlas = atlas
	tiles.clear()
	inner_corners.clear()
	for cell: Vector2i in cells:
		var stack_cell: Vector2i = cell + Vector2i(0, first_row)
		tiles[cell] = tile_for(solid, stack_cell)
		var corners: Array[Vector2i] = inner_corners_for(solid, stack_cell)
		if not corners.is_empty():
			inner_corners[cell] = corners
	queue_redraw()


func _draw() -> void:
	for cell: Vector2i in tiles:
		_draw_tile(cell, tiles[cell])
		for corner: Vector2i in inner_corners.get(cell, []):
			_draw_tile(cell, corner)


## Atlas cell for a solid cell. The column depends on the left and right neighbours,
## the row on the ones above and below.
static func tile_for(solid: Dictionary[Vector2i, bool], cell: Vector2i) -> Vector2i:
	return Vector2i(
		_edge_index(_is_solid(solid, cell + Vector2i.LEFT), _is_solid(solid, cell + Vector2i.RIGHT)),
		_edge_index(_is_solid(solid, cell + Vector2i.UP), _is_solid(solid, cell + Vector2i.DOWN)))


## Atlas cells of the inner corners of a solid cell: one for each open diagonal whose
## two neighbouring sides are solid.
static func inner_corners_for(solid: Dictionary[Vector2i, bool], cell: Vector2i) -> Array[Vector2i]:
	var corners: Array[Vector2i] = []
	for i: int in DIAGONALS.size():
		var diagonal: Vector2i = DIAGONALS[i]
		if _is_solid(solid, cell + diagonal):
			continue
		if _is_solid(solid, cell + Vector2i(diagonal.x, 0)) and _is_solid(solid, cell + Vector2i(0, diagonal.y)):
			corners.append(Vector2i(i, INNER_CORNER_ROW))
	return corners


## 0: open before, 1: solid on both sides, 2: open after, 3: open on both sides.
static func _edge_index(before: bool, after: bool) -> int:
	if before:
		return 1 if after else 2
	return 0 if after else 3


## Everything left and right of the well counts as rock, so the walls have no outer edge.
static func _is_solid(solid: Dictionary[Vector2i, bool], cell: Vector2i) -> bool:
	return cell.x < 0 or cell.x >= LevelChunk.COLUMNS or solid.has(cell)


func _draw_tile(cell: Vector2i, atlas_cell: Vector2i) -> void:
	var size: Vector2 = Vector2(LevelChunk.TILE, LevelChunk.TILE)
	draw_texture_rect_region(_atlas, Rect2(Vector2(cell) * size, size), Rect2(Vector2(atlas_cell) * size, size))
