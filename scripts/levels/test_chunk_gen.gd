extends Node2D
## Sandbox scene for playtesting procedural biome generation through ChunkStack.

## Biome configuration to generate on startup.
@export var biome: BiomeData

@onready var _chunk_stack: ChunkStack = $LevelChunks


func _ready() -> void:
	if biome != null:
		ChunkLoader.populate_stack(_chunk_stack, biome)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
