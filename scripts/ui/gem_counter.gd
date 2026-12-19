class_name GemCounter
extends Control
## Gems held, on the HUD (VS-32, TDD 4.2). The number rolls to the new total, up after a pickup
## and down after a purchase. It keeps rolling while the game is paused (process_mode Always in
## hud.tscn), so an open shop never shows a half-way number. `Hud` calls set_gems(); nothing else.
## Child: the label `Count`.

const FRAME: Texture2D = preload("res://assets/sprites/ui/hud/gem_frame.png")

## Longest time the number takes to reach a new total, s.
@export var roll_time: float = 0.3

var _from: int = 0
var _target: int = 0
var _shown: int = 0
var _elapsed: float = 0.0

@onready var _count: Label = $Count


func _ready() -> void:
	_show(0)


func _process(delta: float) -> void:
	if _shown == _target:
		return
	_elapsed += delta
	var weight: float = 1.0 if roll_time <= 0.0 else minf(_elapsed / roll_time, 1.0)
	_show(roundi(lerpf(_from, _target, weight)))


## Rolls to `total`. Zero is a new run and shows at once.
func set_gems(total: int) -> void:
	_from = _shown
	_target = total
	_elapsed = 0.0
	if total == 0 or roll_time <= 0.0:
		_show(total)


## The number on screen right now.
func shown() -> int:
	return _shown


func _show(value: int) -> void:
	_shown = value
	_count.text = str(value)


func _draw() -> void:
	draw_texture(FRAME, Vector2.ZERO)
