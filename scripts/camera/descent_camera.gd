class_name DescentCamera
extends Camera2D
## Follows the target vertically; x stays fixed at the centre of the room.
## Looks further down the faster the target falls (TDD 10, GDD 5.3).

@export var target: CharacterBody2D
@export var fixed_x: float = 320.0
## Offset below the target when it is not falling.
@export var look_down_offset: float = 40.0
## Extra offset per px/s of falling speed, in seconds. Also makes up for the lag
## of position smoothing (about fall speed / smoothing speed): at 480 px/s the
## player sits about 100 px above the centre of the screen.
@export var look_ahead_time: float = 0.25


func _ready() -> void:
	_follow_target()
	reset_smoothing()


func _physics_process(_delta: float) -> void:
	_follow_target()


static func vertical_offset(fall_speed: float, base: float, look_ahead: float) -> float:
	return base + maxf(fall_speed, 0.0) * look_ahead


func _follow_target() -> void:
	if target == null:
		return
	var offset: float = vertical_offset(target.velocity.y, look_down_offset, look_ahead_time)
	global_position = Vector2(fixed_x, target.global_position.y + offset)
