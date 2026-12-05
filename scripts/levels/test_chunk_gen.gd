extends Node2D

@export var biome: BiomeData

@onready var _chunks: Node2D = $LevelChunks
@onready var _camera: Camera2D = $DescentCamera


func _ready() -> void:
	var loader: ChunkLoader = ChunkLoader.new()
	add_child(loader)
	if biome != null:
		var total_height: float = loader.build_biome(biome, _chunks)
		_camera.limit_bottom = int(total_height)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
