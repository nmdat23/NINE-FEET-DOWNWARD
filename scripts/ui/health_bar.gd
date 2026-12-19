class_name HealthBar
extends Control
## Health on the HUD (VS-32, TDD 4.2): a heart, a bar divided into one part per health, and the
## number on top. The heart blinks at the last health. `Hud` calls set_health(); nothing else.

const HEART: Texture2D = preload("res://assets/sprites/ui/hud/heart.png")
const FRAME: Texture2D = preload("res://assets/sprites/ui/hud/health_frame.png")
const FILL: Texture2D = preload("res://assets/sprites/ui/hud/health_fill.png")
const DIVIDER: Texture2D = preload("res://assets/sprites/ui/hud/health_divider.png")
const HEART_SIZE: int = 16
## Left edge of the frame, and of the part inside its border, px.
const FRAME_X: int = 20
const FILL_X: int = 22
const FILL_Y: int = 2
const FILL_WIDTH: int = 92
const FILL_HEIGHT: int = 12
## Colours from the table in TDD 4.5.
const TEXT_COLOR: Color = Color("faf9fa")
const OUTLINE_COLOR: Color = Color("0d0b14")

## How often the heart changes its picture at the last health, times per second.
@export var blink_rate: float = 4.0

var _current: int = 0
var _maximum: int = 0
var _blink_time: float = 0.0


func _process(delta: float) -> void:
	if is_low():
		_blink_time += delta
		queue_redraw()


## Shows `current` of `maximum` health.
func set_health(current: int, maximum: int) -> void:
	_current = current
	_maximum = maximum
	_blink_time = 0.0
	queue_redraw()


## Width of the red part, px.
func fill_width() -> int:
	return divider_x(_current)


## Distance from the left end of the bar to the end of health number `index`, px.
func divider_x(index: int) -> int:
	if _maximum <= 0:
		return 0
	return roundi(float(FILL_WIDTH * clampi(index, 0, _maximum)) / _maximum)


## The number on the bar.
func text() -> String:
	return "%d/%d" % [_current, _maximum]


## True at the last health, while the heart blinks.
func is_low() -> bool:
	return _current == 1


func _draw() -> void:
	var heart_frame: int = int(_blink_time * blink_rate) % 2
	draw_texture_rect_region(HEART, Rect2(0, 0, HEART_SIZE, HEART_SIZE),
			Rect2(heart_frame * HEART_SIZE, 0, HEART_SIZE, HEART_SIZE))
	if _maximum <= 0:
		draw_texture(FRAME, Vector2(FRAME_X, 0))
		return
	var width: int = fill_width()
	if width > 0:
		draw_texture_rect_region(FILL, Rect2(FILL_X, FILL_Y, width, FILL_HEIGHT),
				Rect2(0, 0, width, FILL_HEIGHT))
	for i: int in range(1, _maximum):
		draw_texture(DIVIDER, Vector2(FILL_X + divider_x(i) - 1, FILL_Y))
	draw_texture(FRAME, Vector2(FRAME_X, 0))
	_draw_number()


## White number with a 1 px dark outline, so it reads on the red and on the empty part.
func _draw_number() -> void:
	var font: Font = get_theme_default_font()
	var font_size: int = get_theme_default_font_size()
	var width: float = font.get_string_size(text(), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var origin: Vector2 = Vector2(floorf(FILL_X + (FILL_WIDTH - width) * 0.5), 4.0 + font.get_ascent(font_size))
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			if x != 0 or y != 0:
				draw_string(font, origin + Vector2(x, y), text(), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, OUTLINE_COLOR)
	draw_string(font, origin, text(), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, TEXT_COLOR)
