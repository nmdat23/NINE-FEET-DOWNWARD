class_name AmmoGauge
extends Control
## Ammo on the HUD (VS-32, TDD 4.2): a column next to the well that empties from the top, with one
## part per bullet and the number below. The height is fixed, so a bigger magazine has thinner parts.
## A shot bursts the spent part, a reload flashes the column. `Hud` calls set_ammo(); nothing else.

const FRAME: Texture2D = preload("res://assets/sprites/ui/hud/ammo_frame.png")
const FILL: Texture2D = preload("res://assets/sprites/ui/hud/ammo_fill.png")
const FILL_FLASH: Texture2D = preload("res://assets/sprites/ui/hud/ammo_fill_flash.png")
const DIVIDER: Texture2D = preload("res://assets/sprites/ui/hud/ammo_divider.png")
const BURST: Texture2D = preload("res://assets/sprites/ui/hud/ammo_burst.png")
## Top left corner of the fill inside the frame, and its height without the slant, px.
const FILL_X: int = 4
const FILL_Y: int = 5
const FILL_HEIGHT: int = 216
## The art drops 1 px every 4 px to the right, so the fill is cut in 4 strips to keep the slant.
const STRIP_WIDTH: int = 4
const STRIPS: int = 4
const BURST_SIZE: Vector2i = Vector2i(16, 17)
const BURST_FRAMES: int = 3
## Colour of the number at 0 (TDD 4.5, danger).
const EMPTY_COLOR: Color = Color("ff3b4e")

## The column jumps this far down on a shot and up on a reload, px.
@export var fire_shift: float = 2.0
@export var reload_shift: float = 4.0
## How fast it moves back, px/s.
@export var shift_return: float = 60.0
## How long a reload flashes, s.
@export var flash_time: float = 0.1
## Speed of the burst, frames per second.
@export var burst_fps: float = 20.0

var _current: int = 0
var _maximum: int = 0
var _shift: float = 0.0
var _flash_left: float = 0.0
## Time since the last shot, s. Negative when no burst plays.
var _burst_time: float = -1.0

@onready var _count: Label = $Count


func _process(delta: float) -> void:
	if _shift == 0.0 and not is_flashing() and not is_bursting():
		return
	_shift = move_toward(_shift, 0.0, shift_return * delta)
	_flash_left = maxf(_flash_left - delta, 0.0)
	if is_bursting():
		_burst_time += delta
		if int(_burst_time * burst_fps) >= BURST_FRAMES:
			_burst_time = -1.0
	queue_redraw()


## Shows `new_current` of `new_maximum` bullets. The first value and a new magazine size play no effect.
func set_ammo(new_current: int, new_maximum: int) -> void:
	if new_maximum != _maximum:
		_shift = 0.0
		_flash_left = 0.0
		_burst_time = -1.0
	elif new_current < _current:
		_shift = fire_shift
		_flash_left = 0.0
		_burst_time = 0.0
	elif new_current > _current:
		_shift = -reload_shift
		_flash_left = flash_time
		_burst_time = -1.0
	_current = new_current
	_maximum = new_maximum
	_count.text = str(_current)
	if _current == 0:
		_count.add_theme_color_override(&"font_color", EMPTY_COLOR)
	else:
		_count.remove_theme_color_override(&"font_color")
	queue_redraw()


func current() -> int:
	return _current


func maximum() -> int:
	return _maximum


## Distance from the top of the column to the top of bullet number `count`, px.
func fill_top(count: int) -> int:
	if _maximum <= 0:
		return FILL_HEIGHT
	return FILL_HEIGHT - roundi(float(FILL_HEIGHT * clampi(count, 0, _maximum)) / _maximum)


## True while the spent bullet bursts.
func is_bursting() -> bool:
	return _burst_time >= 0.0


## True while a reload flashes.
func is_flashing() -> bool:
	return _flash_left > 0.0


func _draw() -> void:
	draw_set_transform(Vector2(0.0, roundf(_shift)))
	var top: int = fill_top(_current)
	var fill: Texture2D = FILL_FLASH if is_flashing() else FILL
	if top < FILL_HEIGHT:
		for i: int in STRIPS:
			var x: int = i * STRIP_WIDTH
			var strip: Vector2 = Vector2(STRIP_WIDTH, FILL_HEIGHT - top)
			draw_texture_rect_region(fill, Rect2(Vector2(FILL_X + x, FILL_Y + top + i), strip),
					Rect2(Vector2(x, top + i), strip))
	for i: int in range(1, _maximum):
		draw_texture(DIVIDER, Vector2(FILL_X, FILL_Y + fill_top(i) - 1))
	draw_texture(FRAME, Vector2.ZERO)
	if is_bursting():
		# Centred on the part that was just spent.
		var middle: int = (fill_top(_current + 1) + top) / 2
		var frame: int = mini(int(_burst_time * burst_fps), BURST_FRAMES - 1)
		draw_texture_rect_region(BURST, Rect2(Vector2(FILL_X, FILL_Y + middle - BURST_SIZE.y / 2), BURST_SIZE),
				Rect2(Vector2(frame * BURST_SIZE.x, 0), BURST_SIZE))
