class_name Hud
extends CanvasLayer
## Gameplay HUD (FP-14, GDD 8.1): health, ammo, gems, gem streak and Frenzy of the run.
##
## Everything sits in the dark strips beside the well (D-15), so it never hides the
## playfield, and no element is added below the screen. Health comes from
## `Events.player_health_changed`, gems from `RunState.gems_changed`. Ammo has no global
## signal: game.gd connects `player.ammo_changed` to set_ammo().
## It never reads run data from RunState in `_ready()`: the count shown is always the last one announced
## (TDD 2.4, start-of-run order).
## The gem streak comes from `RunState.streak_changed`, Frenzy from `Events.frenzy_started` and
## `frenzy_ended` (VS-05, D-09). The streak timer has no per-frame signal, so `_process` reads
## `RunState.streak_time_left` (TDD 2.4), but only while the last announced streak is above 0.
## Placeholder text and bar until the final HUD (VS-32).

## Last streak announced by RunState. Gates the timer bar, so a stale timer from the previous
## run is never drawn before `run_started` (TDD 2.4).
var _streak: int = 0

@onready var _health_label: Label = $HealthLabel
@onready var _ammo_label: Label = $AmmoLabel
@onready var _gem_label: Label = $GemLabel
@onready var _streak_label: Label = $StreakLabel
@onready var _streak_time_bar: ProgressBar = $StreakTimeBar
@onready var _frenzy_label: Label = $FrenzyLabel


func _ready() -> void:
	Events.player_health_changed.connect(_on_health_changed)
	RunState.gems_changed.connect(_on_gems_changed)
	RunState.streak_changed.connect(_on_streak_changed)
	Events.frenzy_started.connect(_on_frenzy_started)
	Events.frenzy_ended.connect(_on_frenzy_ended)
	# Only the threshold is read here: it is tuning, not run data (TDD 2.4).
	_show_streak(0)


func _process(_delta: float) -> void:
	var streak_time: float = RunState.streak_tuning.streak_time
	if _streak <= 0 or streak_time <= 0.0:
		_streak_time_bar.value = 0.0
		return
	_streak_time_bar.value = clampf(RunState.streak_time_left / streak_time, 0.0, 1.0)


## Shows the ammo. Connect `Player.ammo_changed` to this.
func set_ammo(current: int, maximum: int) -> void:
	_ammo_label.text = "AMMO %d/%d" % [current, maximum]


func _on_health_changed(current: int, maximum: int) -> void:
	_health_label.text = "HP %d/%d" % [current, maximum]


func _on_gems_changed(total: int) -> void:
	_gem_label.text = "GEMS %d" % total


func _show_streak(streak: int) -> void:
	_streak = streak
	_streak_label.text = "STREAK %d/%d" % [streak, RunState.streak_tuning.frenzy_threshold]


func _on_streak_changed(streak: int) -> void:
	_show_streak(streak)


func _on_frenzy_started() -> void:
	_frenzy_label.visible = true


func _on_frenzy_ended() -> void:
	_frenzy_label.visible = false
