class_name DescentCamera
extends Camera2D
## Follows the target downward; x stays fixed at the centre of the well.
## Looks further down the faster the target falls (TDD 10, GDD 5.3).
##
## It never moves up when the target rises a little (a shot's recoil, a bounce):
## only when the target gets closer than top_margin to the top edge (FP-05).
##
## shake() adds a short screen shake through `offset`, so it never fights the
## following above. The action toggle_screen_shake (F4) turns shake off (GDD 8.6).

const TOGGLE_SHAKE_ACTION: StringName = &"toggle_screen_shake"

## Shared by every camera and kept through a restart (R), lost when the game closes.
## The Phase 2 settings screen sets it and saves it.
static var shake_enabled: bool = true

@export var target: CharacterBody2D
@export var fixed_x: float = 320.0
## Offset below the target when it is not falling.
@export var look_down_offset: float = 40.0
## Extra offset per px/s of falling speed, in seconds. Also makes up for the lag
## of position smoothing (about fall speed / smoothing speed): at 480 px/s the
## player sits about 100 px above the centre of the screen.
@export var look_ahead_time: float = 0.25
## Closest the target may come to the top edge of the screen, px, measured on the
## screen as shown (after position smoothing). At max fall speed the smoothing lag
## keeps the player about 70–80 px below the top edge, so shots there never pull the view up.
@export var top_margin: float = 32.0
## px/s the centre moves up toward the normal view while the target stands on the
## floor (FP-05, Lead 08-12-2026; initial value, pending playtest).
@export var floor_recenter_speed: float = 240.0
## Largest shake offset in px, at full trauma (FP-05).
@export var max_shake_offset: float = 6.0
## Trauma lost per second: a full shake dies out after 1 / shake_decay s.
@export var shake_decay: float = 2.5

## Centre y the camera aims at before smoothing. Only grows, except on the floor and for top_margin.
var _center_y: float = 0.0
var _trauma: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	if target != null:
		_center_y = _desired_y()
		_place()
	reset_smoothing()


func _physics_process(delta: float) -> void:
	if target == null:
		return
	_center_y = next_center_y(_center_y, _desired_y(), target.global_position.y,
			get_screen_center_position().y, _half_height(), top_margin,
			target.is_on_floor(), floor_recenter_speed * delta)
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


static func vertical_offset(fall_speed: float, base: float, look_ahead: float) -> float:
	return base + maxf(fall_speed, 0.0) * look_ahead


## Next centre y: never above `current` (the camera only goes down), except:
## - while `on_floor`, it moves up toward `desired` by at most `recenter_step` px
##   (floor_recenter_speed * delta) and never past `desired`;
## - when the player is closer than `top_margin` to the top edge of the screen as
##   shown (`screen_center_y`, after smoothing): then the centre moves up to keep that margin.
static func next_center_y(current: float, desired: float, player_y: float,
		screen_center_y: float, half_height: float, top_margin: float,
		on_floor: bool, recenter_step: float) -> float:
	var y: float = maxf(current, desired)
	if on_floor and current > desired:
		y = move_toward(current, desired, recenter_step)
	if player_y - (screen_center_y - half_height) < top_margin:
		y = minf(y, player_y + half_height - top_margin)
	return y


func _desired_y() -> float:
	return target.global_position.y + vertical_offset(target.velocity.y, look_down_offset, look_ahead_time)


func _half_height() -> float:
	return get_viewport_rect().size.y / 2.0 / zoom.y


func _place() -> void:
	global_position = Vector2(fixed_x, _center_y)


func _update_shake(delta: float) -> void:
	if _trauma <= 0.0:
		if offset != Vector2.ZERO:
			offset = Vector2.ZERO
		return
	_trauma = maxf(_trauma - shake_decay * delta, 0.0)
	# Squared, so a light shake barely nudges and a full one kicks.
	var amount: float = max_shake_offset * _trauma * _trauma
	offset = Vector2(roundf(_rng.randf_range(-amount, amount)), roundf(_rng.randf_range(-amount, amount)))
