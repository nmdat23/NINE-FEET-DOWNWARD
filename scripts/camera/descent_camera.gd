class_name DescentCamera
extends Camera2D
## Follows the target up and down, like Downwell; x stays fixed at the centre of
## the well. The centre sits look_down_offset below the target whatever its speed,
## so a shot that cancels the fall does not jerk the view (TDD 10, GDD 5.3).
## Position smoothing lets the camera lag a little while falling fast.
##
## shake() adds a short screen shake through `offset`, so it never fights the
## following above. The action toggle_screen_shake (F4) turns shake off (GDD 8.6).

const TOGGLE_SHAKE_ACTION: StringName = &"toggle_screen_shake"

## Shared by every camera and kept through a restart (R), lost when the game closes.
## The Phase 2 settings screen sets it and saves it.
static var shake_enabled: bool = true

@export var target: CharacterBody2D
@export var fixed_x: float = 320.0
## How far below the target the centre of the screen sits, px.
@export var look_down_offset: float = 40.0
## Largest shake offset in px, at full trauma (FP-05).
@export var max_shake_offset: float = 6.0
## Trauma lost per second: a full shake dies out after 1 / shake_decay s.
@export var shake_decay: float = 2.5

var _trauma: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	if target != null:
		_place()
	reset_smoothing()


func _physics_process(_delta: float) -> void:
	if target == null:
		return
	_place()


func _process(delta: float) -> void:
	_update_shake(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(TOGGLE_SHAKE_ACTION):
		toggle_shake()


## Starts a shake of `strength` 0..1. A weaker shake never cuts a stronger one.
## Does nothing while shake_enabled is false.
func shake(strength: float) -> void:
	if not shake_enabled:
		return
	_trauma = maxf(_trauma, clampf(strength, 0.0, 1.0))


## Turns screen shake on or off for every camera. Turning it off stops a running shake.
func toggle_shake() -> void:
	shake_enabled = not shake_enabled
	if not shake_enabled:
		_trauma = 0.0
		offset = Vector2.ZERO


## Current shake strength 0..1. Read only.
func trauma() -> float:
	return _trauma


func _place() -> void:
	global_position = Vector2(fixed_x, target.global_position.y + look_down_offset)


func _update_shake(delta: float) -> void:
	# Turned off in the settings while a shake was running.
	if not shake_enabled:
		_trauma = 0.0
	if _trauma <= 0.0:
		if offset != Vector2.ZERO:
			offset = Vector2.ZERO
		return
	_trauma = maxf(_trauma - shake_decay * delta, 0.0)
	# Squared, so a light shake barely nudges and a full one kicks.
	var amount: float = max_shake_offset * _trauma * _trauma
	offset = Vector2(roundf(_rng.randf_range(-amount, amount)), roundf(_rng.randf_range(-amount, amount)))
