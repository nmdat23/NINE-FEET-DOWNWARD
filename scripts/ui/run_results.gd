class_name RunResults
extends CanvasLayer
## Run Results screen (FP-15, GDD 8.2): shown when the run ends.
##
## Says why the run ended in plain words, how many gems this run gave, the total, and
## offers a retry. It listens to `Events.run_ended`, which only game.gd emits (TDD 2.4).
## It does not reload the scene itself: it emits `retry_requested` and game.gd restarts.
## Gems are banked into SaveData before this screen reads the total (TDD 9, FP-17).

## The player pressed the retry button. The owner of the run starts a new one.
signal retry_requested

## Text for each cause passed to `Events.run_ended`.
const CAUSE_TEXT: Dictionary[StringName, String] = {
	&"health": "Hết máu",
}
## Shown for a cause that has no text yet, so the raw id never reaches the player.
const UNKNOWN_CAUSE_TEXT: String = "Hết lượt chơi"

@onready var _cause_label: Label = $Center/Box/CauseLabel
@onready var _run_gems_label: Label = $Center/Box/RunGemsLabel
@onready var _total_gems_label: Label = $Center/Box/TotalGemsLabel
@onready var _retry_button: Button = $Center/Box/RetryButton


func _ready() -> void:
	Events.run_ended.connect(_on_run_ended)
	_retry_button.pressed.connect(_on_retry_pressed)


## Plain-words reason for a cause of death.
static func cause_text(cause: StringName) -> String:
	return CAUSE_TEXT.get(cause, UNKNOWN_CAUSE_TEXT) as String


func _on_run_ended(cause: StringName) -> void:
	_cause_label.text = cause_text(cause)
	_run_gems_label.text = "Gem run này: %d" % RunState.gems
	_total_gems_label.text = "Tổng gem: %d" % SaveData.total_gems
	show()
	_retry_button.grab_focus()


func _on_retry_pressed() -> void:
	retry_requested.emit()
