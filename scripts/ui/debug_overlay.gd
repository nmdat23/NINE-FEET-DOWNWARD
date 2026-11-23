class_name DebugOverlay
extends CanvasLayer
## Prototype debug readout: speed, ammo, health, last impact, and the rules and
## toggles in use (Q-01, Q-05, Q-08) so playtest notes can say what was tested.

@export var player: Player
## Same resources the player and the enemies use.
@export var landing_rules: LandingRules
@export var stomp_rules: StompRules

var _ammo_text: String = "-"
var _health_text: String = "-"
var _last_impact: float = 0.0
var _death_text: String = ""

@onready var _label: Label = $Label


func _ready() -> void:
	player.ammo_changed.connect(_on_ammo_changed)
	player.landed.connect(_on_landed)
	player.died.connect(_on_died)
	Events.player_health_changed.connect(_on_health_changed)


func _process(_delta: float) -> void:
	var floor_text: String = "yes" if player.is_on_floor() else "no"
	var mode_name: String = LandingRules.LandingMode.keys()[landing_rules.mode]
	var fire_text: String = "hold" if player.tuning.hold_to_fire else "tap"
	var bounce_text: String = "on %d" % roundi(stomp_rules.bounce_force) if stomp_rules.bounce_enabled else "off"
	_label.text = "\n".join([
		"vy: %d   ammo: %s   hp: %s   floor: %s" % [
			roundi(player.velocity.y), _ammo_text, _health_text, floor_text,
		],
		"last impact: %d" % roundi(_last_impact),
		"landing: %s (safe %d / critical %d)" % [
			mode_name, roundi(landing_rules.safe_speed), roundi(landing_rules.critical_speed),
		],
		"fire: %s   bounce: %s" % [fire_text, bounce_text],
	]) + _death_text


func _on_ammo_changed(current: int, maximum: int) -> void:
	_ammo_text = "%d/%d" % [current, maximum]


func _on_health_changed(current: int, maximum: int) -> void:
	_health_text = "%d/%d" % [current, maximum]


func _on_landed(impact_speed: float) -> void:
	_last_impact = impact_speed


func _on_died(cause: StringName) -> void:
	_death_text = "\nDEAD (%s) - press R" % cause
