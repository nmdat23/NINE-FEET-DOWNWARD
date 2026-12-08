class_name DescentCamera
extends Camera2D
## Follows the target downward; x stays fixed at the centre of the well.
## Looks further down the faster the target falls (TDD 10, GDD 5.3).
##
## It never moves up when the target rises a little (a shot's recoil, a bounce):
## only when the target gets closer than top_margin to the top edge (FP-05).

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
## keeps the player about 80 px below the top edge, so shots there never pull the view up.
@export var top_margin: float = 32.0

## Centre y the camera aims at before smoothing. Only grows, except for top_margin.
var _center_y: float = 0.0


func _ready() -> void:
	if target != null:
		_center_y = _desired_y()
		_place()
	reset_smoothing()


func _physics_process(_delta: float) -> void:
	if target == null:
		return
	_center_y = next_center_y(_center_y, _desired_y(), target.global_position.y,
			get_screen_center_position().y, _half_height(), top_margin)
	_place()


static func vertical_offset(fall_speed: float, base: float, look_ahead: float) -> float:
	return base + maxf(fall_speed, 0.0) * look_ahead


## Next centre y: never above `current` (the camera only goes down), except when the
## player is closer than `top_margin` to the top edge of the screen as shown
## (`screen_center_y`, after smoothing): then the centre moves up to keep that margin.
static func next_center_y(current: float, desired: float, player_y: float,
		screen_center_y: float, half_height: float, top_margin: float) -> float:
	var y: float = maxf(current, desired)
	if player_y - (screen_center_y - half_height) < top_margin:
		y = minf(y, player_y + half_height - top_margin)
	return y


func _desired_y() -> float:
	return target.global_position.y + vertical_offset(target.velocity.y, look_down_offset, look_ahead_time)


func _half_height() -> float:
	return get_viewport_rect().size.y / 2.0 / zoom.y


func _place() -> void:
	global_position = Vector2(fixed_x, _center_y)
