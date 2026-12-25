class_name StreakMeter
extends Control
## Gem streak and Frenzy at the top of the well (VS-32, GDD 3.8, D-32, TDD 4.2).
##
## Before Frenzy two bars grow outwards from the gem count as the streak nears the threshold. During
## Frenzy they shrink towards the text as the time runs out. The whole meter blinks when the streak
## is about to end. `Hud` passes the values in; this node knows nothing about RunState.

const STREAK_BAR: Texture2D = preload("res://assets/sprites/ui/hud/streak_bar.png")
const FRENZY_BAR: Texture2D = preload("res://assets/sprites/ui/hud/frenzy_bar.png")
const FRENZY_TEXT: Texture2D = preload("res://assets/sprites/ui/hud/frenzy_text.png")
const GEM: Texture2D = preload("res://assets/sprites/ui/hud/streak_gem.png")
## Half the width of the meter, so also the x of its centre, px.
const MAX_HALF: int = 91
## A bar sheet is a left tip, a middle and a right tip, 8 px each.
const TIP: int = 8
const BAR_WIDTH: int = 24
const BAR_HEIGHT: int = 12
const BAR_Y: int = 1
const BAR_FRAMES: int = 3
const TEXT_SIZE: Vector2i = Vector2i(80, 16)
const TEXT_FRAMES: int = 8
## Half the width of the hole the Frenzy text needs between the bars, px.
const FRENZY_GAP: int = 38
## Width of the gem and the space after it, and of one digit, px.
const GEM_ADVANCE: int = 14
const DIGIT_WIDTH: int = 8
## Space between the count and each bar, px.
const COUNT_MARGIN: int = 2
## Length of a bar before the first gem is added, px. Makes a streak of 1 readable.
const MIN_LENGTH: float = 5.0

## Time left below which the meter blinks, s.
@export var blink_below: float = 1.0
## How often it goes on or off while blinking, times per second.
@export var blink_rate: float = 8.0
## Speed of the waving Frenzy text and of the glitter on its bar, frames per second.
@export var frenzy_fps: float = 12.0

var _streak: int = 0
var _threshold: int = 1
var _frenzy: bool = false
var _time_ratio: float = 0.0
var _seconds: float = 0.0
var _blink_time: float = 0.0
var _frenzy_time: float = 0.0

@onready var _count: Label = $Count


func _ready() -> void:
	_refresh()


func _process(delta: float) -> void:
	if not visible:
		return
	if is_blinking():
		_blink_time += delta
		modulate.a = 1.0 if int(_blink_time * blink_rate) % 2 == 0 else 0.0
	if _frenzy:
		_frenzy_time += delta
		queue_redraw()


## Shows a streak of `new_streak` gems out of the `threshold` that starts Frenzy. 0 hides the meter.
func set_streak(new_streak: int, threshold: int) -> void:
	_streak = new_streak
	_threshold = maxi(threshold, 1)
	_refresh()


## Switches between the progress bar and the Frenzy bar.
func set_frenzy(active: bool) -> void:
	_frenzy = active
	_frenzy_time = 0.0
	_refresh()


## Time before the streak ends: `ratio` of the full time (0..1) and in seconds.
func set_time_left(ratio: float, seconds: float) -> void:
	_time_ratio = clampf(ratio, 0.0, 1.0)
	_seconds = seconds
	if not is_blinking():
		_blink_time = 0.0
		modulate.a = 1.0
	queue_redraw()


func streak() -> int:
	return _streak


func is_frenzy() -> bool:
	return _frenzy


## True while the streak is about to end.
func is_blinking() -> bool:
	return _streak > 0 and _seconds < blink_below


## Distance from the centre to the inner end of each bar, px.
func gap() -> int:
	if _frenzy:
		return FRENZY_GAP
	return ceili(_count_width() / 2.0) + COUNT_MARGIN


## Length of each bar, px.
func bar_length() -> int:
	var longest: float = MAX_HALF - gap()
	if _frenzy:
		return roundi(longest * _time_ratio)
	return roundi(lerpf(MIN_LENGTH, longest, clampf(float(_streak) / _threshold, 0.0, 1.0)))


func _count_width() -> int:
	return GEM_ADVANCE + DIGIT_WIDTH * str(_streak).length()


func _refresh() -> void:
	visible = _streak > 0
	_count.visible = not _frenzy
	_count.text = str(_streak)
	_count.position = Vector2(MAX_HALF - floori(_count_width() / 2.0) + GEM_ADVANCE, 2.0)
	queue_redraw()


func _draw() -> void:
	var frame: int = int(_frenzy_time * frenzy_fps)
	if _frenzy:
		_draw_bars(FRENZY_BAR, frame % BAR_FRAMES)
		draw_texture_rect_region(FRENZY_TEXT, Rect2(Vector2(MAX_HALF - TEXT_SIZE.x / 2, 0), TEXT_SIZE),
				Rect2(Vector2(frame % TEXT_FRAMES * TEXT_SIZE.x, 0), TEXT_SIZE))
	else:
		_draw_bars(STREAK_BAR, 0)
		draw_texture(GEM, Vector2(MAX_HALF - floori(_count_width() / 2.0), 0))


## Both bars, mirrored around the centre. A bar shorter than its tip loses the end near the centre.
func _draw_bars(sheet: Texture2D, frame: int) -> void:
	var length: int = bar_length()
	if length <= 0:
		return
	var tip: int = mini(length, TIP)
	var middle: int = length - tip
	var source_x: int = frame * BAR_WIDTH
	var left: int = MAX_HALF - gap() - length
	var right: int = MAX_HALF + gap()
	draw_texture_rect_region(sheet, Rect2(left, BAR_Y, tip, BAR_HEIGHT), Rect2(source_x, 0, tip, BAR_HEIGHT))
	draw_texture_rect_region(sheet, Rect2(right + middle, BAR_Y, tip, BAR_HEIGHT),
			Rect2(source_x + BAR_WIDTH - tip, 0, tip, BAR_HEIGHT))
	if middle > 0:
		# Every column of the middle is the same, so one of them is stretched.
		var column: Rect2 = Rect2(source_x + TIP + 3, 0, 1, BAR_HEIGHT)
		draw_texture_rect_region(sheet, Rect2(left + tip, BAR_Y, middle, BAR_HEIGHT), column)
		draw_texture_rect_region(sheet, Rect2(right, BAR_Y, middle, BAR_HEIGHT), column)
