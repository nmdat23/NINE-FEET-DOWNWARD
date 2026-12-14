class_name BiomeData
extends Resource
## Configuration and generation rules for one biome's chunk sequence (FP-16, TDD 7).

## Display name of the biome.
@export var biome_name: String = ""
## Tileset drawn over the grey boxes, laid out as in docs/art/style_guide.md section 5 (VS-30).
@export var tileset_atlas: Texture2D
## Fixed starting chunk placed at the top of the biome.
@export var begin_chunk: PackedScene
## Pool of standard gameplay chunks filling the middle slots.
@export var regular_chunks: Array[PackedScene] = []
## Pool of shop chunks (guaranteed once in the second half).
@export var shop_chunks: Array[PackedScene] = []
## Pool of power-up chunks (1 to 2 per biome, spaced apart).
@export var power_up_chunks: Array[PackedScene] = []
## Pool of big gem vein chunks (0 to max_big_gem_count, spaced apart).
@export var big_gem_chunks: Array[PackedScene] = []
## Fixed exit/transition chunk placed at the bottom of the biome.
@export var transition_chunk: PackedScene

@export_group("Generation Rules")
## Number of middle chunks between intro and transition (Rule 4).
@export var total_middle_chunks: int = 12
## Minimum regular/other chunks between two power-up chunks (Rule 1).
@export var min_power_up_gap: int = 5
## Minimum regular/other chunks between two big gem chunks (Rule 5).
@export var min_big_gem_gap: int = 4
## Maximum number of big gem chunks spawned in one biome (Rule 5).
@export var max_big_gem_count: int = 3
