class_name RunResults
extends CanvasLayer
## Run Results screen (FP-15, VS-32, GDD 8.2, TDD 4.3): shown when the run ends.
##
## Says whether the run was lost or won (D-24), then the gems of this run, then the total counting up
## from what it was before, then Retry. A press during the sequence shows everything at once, and a
## short lock keeps that press from also retrying. All of it runs on real time, because losing the
## last health freezes the game (HitStop).
## It listens to `Events.run_ended`, which only game.gd emits (TDD 2.4). It does not reload the scene
## itself: it emits `retry_requested` and game.gd restarts. Gems are banked into SaveData before this
## screen reads the total (TDD 9, FP-17).

## The player pressed the retry button. The owner of the run starts a new one.
signal retry_requested

const TITLE_GAME_OVER: Texture2D = preload("res://assets/sprites/ui/panels/title_game_over.png")
const TITLE_CLEARED: Texture2D = preload("res://assets/sprites/ui/panels/title_cleared.png")
## Titles for the causes of `Events.run_ended` that are not a plain loss.
const CAUSE_TITLE: Dictionary[StringName, Texture2D] = {
	&"biome_cleared": TITLE_CLEARED,
}

## Seconds after the run ends during which a press does nothing. Space fires and also presses the
## focused button, so without this a braking player would skip the screen.
@export var input_lock_time: float = 0.5
## Seconds between a press that skips the sequence and Retry working.
@export var skip_lock_time: float = 0.35
## Seconds from one part of the sequence to the next.
@export var step_time: float = 0.2
## Seconds the total takes to count up.
@export var count_time: float = 0.6
## Each part appears this far below its place, px, and takes this long to rise, s.
@export var pop_height: float = 4.0
@export var pop_time: float = 0.07

var _sequence: Tween
var _finished: bool = false
var _total: int = 0
var _shown_total: int = 0
## Final y of each part that pops in.
var _rest_y: Dictionary[Control, float] = {}

@onready var _title: TextureRect = $Title
@onready var _gems_row: Control = $GemsRow
@onready var _gems_value: Label = $GemsRow/Value
@onready var _total_row: Control = $TotalRow
@onready var _total_value: Label = $TotalRow/Value
@onready var _cursor: Label = $Cursor
@onready var _retry_button: Button = $RetryButton
## Runs on real time, like the sequence.
@onready var _input_lock: Timer = $InputLock


func _ready() -> void:
	for part: Control in _parts():
		_rest_y[part] = part.position.y
	Events.run_ended.connect(_on_run_ended)
	_retry_button.pressed.connect(_on_retry_pressed)
	_input_lock.timeout.connect(_on_input_lock_timeout)


## Title for a cause passed to `Events.run_ended`. Any unknown cause is a loss: the screen does not
## say why the run was lost.
static func title_for(cause: StringName) -> Texture2D:
	return CAUSE_TITLE.get(cause, TITLE_GAME_OVER) as Texture2D


## True once everything is on screen.
func is_finished() -> bool:
	return _finished


## The total on screen right now.
func shown_total() -> int:
	return _shown_total


## Shows everything at once. Retry starts working after `skip_lock_time`.
func skip() -> void:
	if _finished:
		return
	_finish()
	_input_lock.start(skip_lock_time)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _finished or event.is_echo() or not _input_lock.is_stopped():
		return
	if event.is_action_pressed(&"jump") or event.is_action_pressed(&"ui_accept"):
		skip()
		get_viewport().set_input_as_handled()


func _parts() -> Array[Control]:
	return [_title, _gems_row, _total_row]


func _on_run_ended(cause: StringName) -> void:
	_finished = false
	_title.texture = title_for(cause)
	_gems_value.text = str(RunState.gems_collected)
	_total = SaveData.total_gems
	var old_total: int = maxi(_total - RunState.gems_collected, 0)
	_show_total(old_total)
	for part: Control in _parts():
		part.hide()
	_cursor.hide()
	_retry_button.hide()
	_retry_button.disabled = true
	_input_lock.start(input_lock_time)
	show()
	_play(old_total)


func _play(old_total: int) -> void:
	if _sequence != null:
		_sequence.kill()
	_sequence = create_tween().set_ignore_time_scale(true)
	for part: Control in _parts():
		_sequence.tween_callback(part.show)
		_sequence.tween_method(_pop.bind(part), pop_height, 0.0, pop_time)
		_sequence.tween_interval(maxf(step_time - pop_time, 0.0))
	if _total > old_total:
		_sequence.tween_method(_show_total, old_total, _total, count_time)
	_sequence.tween_callback(_on_sequence_over)


func _pop(offset: float, part: Control) -> void:
	part.position.y = _rest_y[part] + roundf(offset)


func _show_total(value: int) -> void:
	_shown_total = value
	_total_value.text = str(value)


func _on_sequence_over() -> void:
	_finish()
	if _input_lock.is_stopped():
		_unlock()


func _finish() -> void:
	_finished = true
	_sequence.kill()
	for part: Control in _parts():
		part.show()
		_pop(0.0, part)
	_show_total(_total)
	_cursor.show()
	_retry_button.show()


func _on_input_lock_timeout() -> void:
	if _finished:
		_unlock()


func _unlock() -> void:
	_retry_button.disabled = false
	_retry_button.grab_focus()


func _on_retry_pressed() -> void:
	retry_requested.emit()
