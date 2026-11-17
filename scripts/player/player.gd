extends CharacterBody2D

const SPEED: float = 120.0
const JUMP_VELOCITY: float = -300.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")


func _physics_process(delta: float) -> void:
	# Trọng lực
	if not is_on_floor():
		velocity.y += gravity * delta

	# Nhảy
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Di chuyển trái/phải
	var direction: float = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * SPEED

	move_and_slide()
