class_name Hud
extends CanvasLayer
## Gameplay HUD (FP-14, VS-32, GDD 8.1, TDD 4.2): health, ammo, gems, gem streak and Frenzy.
##
## The only HUD node that listens to signals. It passes the values down to four widgets that draw.
## Health, ammo and gems sit in the dark strips beside the well (D-15). The streak meter is the one
## part inside the well, at its top, above the cat (D-32).
## Health comes from `Events.player_health_changed`, gems from `RunState.gems_changed`. Ammo has no
## global signal: game.gd connects `player.ammo_changed` to set_ammo().
## It never reads run data from RunState in `_ready()`: the values shown are always the last ones
## announced (TDD 2.4, start-of-run order).
## The streak timer has no per-frame signal, so `_process` reads `RunState.streak_time_left`, but only
## while the last announced streak is above 0.

@onready var _health_bar: HealthBar = $HealthBar
@onready var _gem_counter: GemCounter = $GemCounter
@onready var _ammo_gauge: AmmoGauge = $AmmoGauge
@onready var _streak_meter: StreakMeter = $StreakMeter


func _ready() -> void:
	Events.player_health_changed.connect(_on_health_changed)
	RunState.gems_changed.connect(_on_gems_changed)
	RunState.streak_changed.connect(_on_streak_changed)
	Events.frenzy_started.connect(_on_frenzy_started)
	Events.frenzy_ended.connect(_on_frenzy_ended)
	Events.run_ended.connect(_on_run_ended)


func _process(_delta: float) -> void:
	var streak_time: float = RunState.streak_tuning.streak_time
	if _streak_meter.streak() <= 0 or streak_time <= 0.0:
		return
	_streak_meter.set_time_left(RunState.streak_time_left / streak_time, RunState.streak_time_left)


## Shows the ammo. Connect `Player.ammo_changed` to this.
func set_ammo(current: int, maximum: int) -> void:
	_ammo_gauge.set_ammo(current, maximum)


func _on_health_changed(current: int, maximum: int) -> void:
	_health_bar.set_health(current, maximum)


func _on_gems_changed(total: int) -> void:
	_gem_counter.set_gems(total)


func _on_streak_changed(streak: int) -> void:
	_streak_meter.set_streak(streak, RunState.streak_tuning.frenzy_threshold)


func _on_frenzy_started() -> void:
	_streak_meter.set_frenzy(true)


func _on_frenzy_ended() -> void:
	_streak_meter.set_frenzy(false)


## The streak timer keeps running in RunState, but the meter must not blink behind Run Results.
func _on_run_ended(_cause: StringName) -> void:
	_streak_meter.set_streak(0, RunState.streak_tuning.frenzy_threshold)
