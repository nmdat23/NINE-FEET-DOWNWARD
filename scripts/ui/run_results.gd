class_name RunResults
extends CanvasLayer
## Run Results screen (FP-15, GDD 8.2): shown when the run ends.
##
## Says whether the run was lost or won (D-24), how many gems this run gave, the total, and
## offers a retry. It listens to `Events.run_ended`, which only game.gd emits (TDD 2.4).
## It does not reload the scene itself: it emits `retry_requested` and game.gd restarts.
## Gems are banked into SaveData before this screen reads the total (TDD 9, FP-17).

## The player pressed the retry button. The owner of the run starts a new one.
signal retry_requested

## Text for the causes of `Events.run_ended` that are not a plain loss.
const CAUSE_TEXT: Dictionary[StringName, String] = {
	&"biome_cleared": "Biome cleared!",
}
## Shown for every other cause, e.g. `&"health"`: the screen does not say why the run was lost.
const GAME_OVER_TEXT: String = "Game over"

## Seconds before the retry button works. Space fires and also presses the focused button,
## so without this a braking player would skip the screen.
@export var input_lock_time: float = 0.5

@onready var _cause_label: Label = $Center/Box/CauseLabel
@onready var _run_gems_label: Label = $Center/Box/RunGemsLabel
@onready var _total_gems_label: Label = $Center/Box/TotalGemsLabel
@onready var _retry_button: Button = $Center/Box/RetryButton
## Runs on real time: losing the last health also freezes the game (HitStop).
@onready var _input_lock: Timer = $InputLock


func _ready() -> void:
	Events.run_ended.connect(_on_run_ended)
	_retry_button.pressed.connect(_on_retry_pressed)
	_input_lock.timeout.connect(_on_input_lock_timeout)


## Headline for a cause passed to `Events.run_ended`.
static func cause_text(cause: StringName) -> String:
	return CAUSE_TEXT.get(cause, GAME_OVER_TEXT) as String


func _on_run_ended(cause: StringName) -> void:
	_cause_label.text = cause_text(cause)
	_run_gems_label.text = "Gems this run: %d" % RunState.gems_collected
	_total_gems_label.text = "Total gems: %d" % SaveData.total_gems
	_retry_button.disabled = true
	_input_lock.start(input_lock_time)
	show()


func _on_input_lock_timeout() -> void:
	_retry_button.disabled = false
	_retry_button.grab_focus()


func _on_retry_pressed() -> void:
	retry_requested.emit()
