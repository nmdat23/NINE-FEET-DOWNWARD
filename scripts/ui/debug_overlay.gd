class_name DebugOverlay
extends CanvasLayer
## Prototype debug readout: speed, ammo, health, gems of this run, last landing speed and the
## tuning in use, so playtest notes can say what was tested.
##
## In a debug build two keys help testing, shown or hidden: F5 god mode, F6 one more heart.
## They are plain keys, not input actions, so an exported game never has them.

## Input action that shows or hides the overlay. The Lead adds it to project.godot (TDD 2.2);
## until it exists the key does nothing, toggle() still works.
const TOGGLE_ACTION: StringName = &"toggle_debug"
## Debug build only: turns god mode on or off (the player ignores damage).
const GOD_MODE_KEY: Key = KEY_F5
## Debug build only: one more heart, then full health.
const ADD_HEART_KEY: Key = KEY_F6

@export var player: Player
## Same resource the enemies use.
@export var stomp_rules: StompRules

var _ammo_text: String = "-"
var _health_text: String = "-"
## Shown only from RunState.gems_changed, never read in _ready() (TDD 2.4).
var _gems_text: String = "-"
var _last_landing: float = 0.0
var _death_text: String = ""

@onready var _label: Label = $Label


func _ready() -> void:
	player.ammo_changed.connect(_on_ammo_changed)
	player.landed.connect(_on_landed)
	player.died.connect(_on_died)
	Events.player_health_changed.connect(_on_health_changed)
	RunState.gems_changed.connect(_on_gems_changed)


func _unhandled_input(event: InputEvent) -> void:
	if InputMap.has_action(TOGGLE_ACTION) and event.is_action_pressed(TOGGLE_ACTION):
		toggle()
		return
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo or not OS.is_debug_build():
		return
	if key.keycode == GOD_MODE_KEY:
		toggle_god_mode()
	elif key.keycode == ADD_HEART_KEY:
		add_heart()


func _process(_delta: float) -> void:
	var floor_text: String = "yes" if player.is_on_floor() else "no"
	_label.text = "\n".join([
		"vy: %d   floor: %s" % [roundi(player.velocity.y), floor_text],
		"ammo: %s   hp: %s   gems: %s" % [_ammo_text, _health_text, _gems_text],
		"last landing: %d" % roundi(_last_landing),
		"jump cut: %.2f   bounce: %d" % [player.tuning.jump_cut, roundi(stomp_rules.bounce_force)],
	]) + ("\nGOD (F5)" if player.health.invincible else "") + _death_text


## Turns god mode on or off: the player ignores damage, but can still die from kill().
func toggle_god_mode() -> void:
	player.health.invincible = not player.health.invincible


## Gives the player one more heart and fills its health.
func add_heart() -> void:
	player.health.raise_max(1)
	player.health.heal(player.health.max_health)


## Shows the overlay if it is hidden and hides it if it is shown.
func toggle() -> void:
	visible = not visible


func _on_ammo_changed(current: int, maximum: int) -> void:
	_ammo_text = "%d/%d" % [current, maximum]


func _on_health_changed(current: int, maximum: int) -> void:
	_health_text = "%d/%d" % [current, maximum]


func _on_gems_changed(total: int) -> void:
	_gems_text = str(total)


func _on_landed(impact_speed: float) -> void:
	_last_landing = impact_speed


func _on_died(cause: StringName) -> void:
	_death_text = "\nDEAD (%s)" % cause
