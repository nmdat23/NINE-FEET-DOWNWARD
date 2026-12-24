class_name BiomeData
extends Resource
## Configuration and generation rules for one biome's zone-based chunk sequence (VS-15, TDD 7).

## Display name of the biome.
@export var biome_name: String = ""
## Tileset drawn over the grey boxes, laid out as in TDD 7, Terrain art (VS-30).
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

@export_group("Zone Boundaries")
## Fixed starting chunk for each zone (if empty, Zone 1 falls back to begin_chunk).
@export var zone_1_begin_chunk: PackedScene
@export var zone_1_end_chunk: PackedScene
@export var zone_2_begin_chunk: PackedScene
@export var zone_2_end_chunk: PackedScene
@export var zone_3_begin_chunk: PackedScene
## Fixed ending chunk for each zone (if empty, Zone 3 falls back to transition_chunk).
@export var zone_3_end_chunk: PackedScene

@export_group("Generation Rules")
## Target height in units for each zone, excluding special boundary rooms (level_metrics.md 6.7).
@export var zone_height_units: int = 5


@export_group("Mid-Zone Special Room Rules")
## Số phòng đặc biệt tối thiểu và tối đa trong mỗi zone (ghi đè tỉ lệ nếu nằm ngoài khoảng).
@export var min_special_rooms_per_zone: int = 2
@export var max_special_rooms_per_zone: int = 3
## Giới hạn riêng từng loại trong 1 zone.
@export var max_big_gems_per_zone: int = 2
## Xác suất xuất hiện của Shop và mỗi slot BigGem (vẫn có thể bị ghi đè để đủ min).
@export_range(0.0, 1.0, 0.05) var shop_chance: float = 0.5
@export_range(0.0, 1.0, 0.05) var big_gem_chance: float = 0.5

@export_group("Mid-Zone Power-Up Rules")
@export_range(0.0, 1.0, 0.05) var z1_power_up_chance: float = 0.35
@export_range(0.0, 1.0, 0.05) var z2_power_up_chance_missed: float = 0.60
@export_range(0.0, 1.0, 0.05) var z3_power_up_chance_missed: float = 0.85
@export_range(0.0, 1.0, 0.05) var power_up_chance_cooldown: float = 0.05


