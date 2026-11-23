class_name DangerIndicator
extends Node2D
## Shows above the player what would happen if it touched down right now (4.3).
##
## HURT: one marker, slow blink. LETHAL: two markers, fast blink. Count and
## blink rate carry the meaning, not only colour (GDD 7.3, 8.6).

const HURT_COLOR: Color = Color(1.0, 0.8, 0.2, 1.0)
const LETHAL_COLOR: Color = Color(1.0, 0.25, 0.2, 1.0)
const HURT_BLINK_HZ: float = 4.0
const LETHAL_BLINK_HZ: float = 10.0
const MARKER_SPACING: float = 8.0

var level: LandingCheck.Result = LandingCheck.Result.SAFE
var _time: float = 0.0
var _blink_on: bool = true


func _ready() -> void:
	visible = false


func _process(delta: float) -> void:
	if level == LandingCheck.Result.SAFE:
		return
	_time += delta
	var hz: float = LETHAL_BLINK_HZ if level == LandingCheck.Result.LETHAL else HURT_BLINK_HZ
	var on: bool = fmod(_time * hz, 1.0) < 0.5
	if on != _blink_on:
		_blink_on = on
		queue_redraw()


func set_level(value: LandingCheck.Result) -> void:
	if value == level:
		return
	level = value
	_time = 0.0
	_blink_on = true
	visible = level != LandingCheck.Result.SAFE
	queue_redraw()


func marker_count() -> int:
	match level:
		LandingCheck.Result.HURT:
			return 1
		LandingCheck.Result.LETHAL:
			return 2
	return 0


func _draw() -> void:
	if not _blink_on:
		return
	var count: int = marker_count()
	var color: Color = LETHAL_COLOR if level == LandingCheck.Result.LETHAL else HURT_COLOR
	var start_x: float = -MARKER_SPACING * (count - 1) / 2.0
	for i: int in count:
		var x: float = start_x + MARKER_SPACING * i
		# A small triangle pointing down, towards the ground.
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 3.0, -3.0), Vector2(x + 3.0, -3.0), Vector2(x, 2.0),
		]), color)
