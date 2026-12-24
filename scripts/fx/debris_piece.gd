class_name DebrisPiece
extends Sprite2D
## One piece of rubble thrown out of a breaking block (TDD 5.9).
##
## It flies up and out at a random angle, falls, and frees itself after `lifetime`. It never
## collides. The sheet's frames (`hframes`) are the piece at different angles: it turns through
## them as it flies.

## Slowest and fastest throw, in px/s.
@export var speed_min: float = 60.0
@export var speed_max: float = 140.0
## Pull down, in px/s².
@export var gravity: float = 500.0
## Seconds before the piece disappears.
@export var lifetime: float = 0.6
## Frames per second it turns through its angles.
@export var spin_fps: float = 12.0

## Current speed, in px/s. Set in _ready(), always upward at first.
var velocity: Vector2 = Vector2.ZERO
var _age: float = 0.0
var _first_frame: int = 0


func _ready() -> void:
	# An upward fan, never straight up or sideways, so pieces spread out.
	var angle: float = randf_range(-PI * 0.85, -PI * 0.15)
	velocity = Vector2.from_angle(angle) * randf_range(speed_min, speed_max)
	_first_frame = randi() % maxi(hframes, 1)
	frame = _first_frame


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	velocity.y += gravity * delta
	position += velocity * delta
	frame = (_first_frame + int(_age * spin_fps)) % maxi(hframes, 1)
