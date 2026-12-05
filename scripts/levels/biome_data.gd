class_name BiomeData
extends Resource
## Configuration for one biome's chunk sequence (FP-16, TDD 7).

@export var biome_name: String = ""
@export var intro_chunk: PackedScene
@export var regular_chunks: Array[PackedScene] = []
@export var shop_chunks: Array[PackedScene] = []
@export var power_up_chunks: Array[PackedScene] = []
@export var big_gem_chunks: Array[PackedScene] = []
@export var transition_chunk: PackedScene

@export_group("Generation Rules")
## Tổng số chunk ở giữa (không tính Intro và End) — Luật 4.
@export var total_middle_chunks: int = 12

## Số chunk tối thiểu nằm giữa 2 phòng Power-up (tính cả Shop) — Luật 1.
@export var min_power_up_gap: int = 5

## Số chunk tối thiểu nằm giữa 2 phòng Big Gem — Luật 5.
@export var min_big_gem_gap: int = 4

## Số lượng phòng Big Gem tối đa có thể xuất hiện trong 1 biome — Luật 5.
@export var max_big_gem_count: int = 3
