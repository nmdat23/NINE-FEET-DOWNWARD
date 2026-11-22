class_name Player
extends CharacterBody2D
## The cat in its mech suit (owner: A). Public API: see docs/skeleton_notes.md.
##
## Only this script writes `velocity`. Other nodes change it through the
## public methods below (bounce, die).

signal landed(impact_speed: float)
signal died(cause: StringName)

const DEAD_COLOR: Color = Color(0.45, 0.45, 0.45, 1.0)

@export var tuning: PlayerTuning

var is_dead: bool = false

@onready var _placeholder: Polygon2D = $Placeholder


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	var was_on_floor: bool = is_on_floor()
	_apply_horizontal(delta, was_on_floor)

	if not was_on_floor:
		velocity.y += tuning.gravity * delta

	if was_on_floor and Input.is_action_just_pressed("jump"):
		velocity.y = -tuning.jump_velocity

	velocity.y = minf(velocity.y, tuning.max_fall_speed)

	# Must be read BEFORE move_and_slide(): it zeroes velocity.y on landing (TDD 6.1).
	var pre_landing_vy: float = velocity.y
	move_and_slide()

	if not was_on_floor and is_on_floor():
		landed.emit(pre_landing_vy)


## Sets an upward speed, e.g. after stomping an enemy. Not limited by the recoil cap.
func bounce(force: float) -> void:
	velocity.y = -force


## Ends the run for this player. Safe to call more than once.
func die(cause: StringName) -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	_placeholder.color = DEAD_COLOR
	died.emit(cause)
	Events.run_ended.emit(cause)


func _apply_horizontal(delta: float, on_floor: bool) -> void:
	var direction: float = Input.get_axis("move_left", "move_right")
	var target_speed: float = direction * tuning.run_speed
	var accel: float = tuning.air_accel
	if on_floor:
		accel = tuning.ground_accel if direction != 0.0 else tuning.ground_decel
	velocity.x = move_toward(velocity.x, target_speed, accel * delta)
