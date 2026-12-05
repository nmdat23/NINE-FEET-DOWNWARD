class_name Hud
extends CanvasLayer
## Gameplay HUD (FP-14, GDD 8.1): health, ammo and gems of the run.
##
## Everything sits in the dark strips beside the well (D-15), so it never hides the
## playfield, and no element is added below the screen. Health comes from
## `Events.player_health_changed`, gems from `RunState.gems_changed`. Ammo has no global
## signal: game.gd connects `player.ammo_changed` to set_ammo().
## It never reads RunState in `_ready()`: the count shown is always the last one announced
## (TDD 2.4, start-of-run order).

@onready var _health_label: Label = $HealthLabel
@onready var _ammo_label: Label = $AmmoLabel
@onready var _gem_label: Label = $GemLabel


func _ready() -> void:
	Events.player_health_changed.connect(_on_health_changed)
	RunState.gems_changed.connect(_on_gems_changed)


## Shows the ammo. Connect `Player.ammo_changed` to this.
func set_ammo(current: int, maximum: int) -> void:
	_ammo_label.text = "AMMO %d/%d" % [current, maximum]


func _on_health_changed(current: int, maximum: int) -> void:
	_health_label.text = "HP %d/%d" % [current, maximum]


func _on_gems_changed(total: int) -> void:
	_gem_label.text = "GEMS %d" % total
