class_name BiomeData
extends Resource
## Configuration and generation rules for one biome's zone-based chunk sequence (VS-15, TDD 7).

## Display name of the biome.
@export var biome_name: String = ""
## Tileset drawn over the grey boxes, laid out as in docs/art/style_guide.md section 5 (VS-30).
@export var tileset_atlas: Texture2D
## Fixed starting chunk placed at the top of the biome.
@export var begin_chunk: PackedScene
## Pool of Zone 1 gameplay chunks (shared across biomes in Phase 3).
@export var zone_1_chunks: Array[PackedScene] = []
## Pool of Zone 2 gameplay chunks.
@export var zone_2_chunks: Array[PackedScene] = []
## Pool of Zone 3 gameplay chunks.
@export var zone_3_chunks: Array[PackedScene] = []
## Pool of shop chunks (guaranteed once after Zone 2).
@export var shop_chunks: Array[PackedScene] = []
## Pool of power-up chunks (guaranteed after Zone 1, optional after Zone 2).
@export var power_up_chunks: Array[PackedScene] = []
## Pool of big gem vein chunks (optional at zone boundaries).
@export var big_gem_chunks: Array[PackedScene] = []
## Fixed exit/transition chunk placed at the bottom of the biome.
@export var transition_chunk: PackedScene

@export_group("Generation Rules")
## Target height in units for each zone, excluding special boundary rooms (level_metrics.md 6.7).
@export var zone_height_units: int = 5
## Probability (0.0 to 1.0) of spawning a big gem room at each eligible boundary.
@export_range(0.0, 1.0, 0.05) var big_gem_chance: float = 0.5
## Probability (0.0 to 1.0) of spawning a second power-up room after Zone 2.
@export_range(0.0, 1.0, 0.05) var second_power_up_chance: float = 0.5
