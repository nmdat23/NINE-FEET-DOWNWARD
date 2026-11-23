class_name DescentCamera
extends Camera2D
## Follows the target vertically; x stays fixed at the centre of the room.
##
## Look-ahead by falling speed is not built yet (docs/prototype_status.md, 4.4).

@export var target: Node2D
@export var fixed_x: float = 320.0
## Shows more of the area below the player than above it.
@export var look_down_offset: float = 40.0


func _ready() -> void:
	_follow_target()
	reset_smoothing()


func _physics_process(_delta: float) -> void:
	_follow_target()


func _follow_target() -> void:
	if target == null:
		return
	global_position = Vector2(fixed_x, target.global_position.y + look_down_offset)
