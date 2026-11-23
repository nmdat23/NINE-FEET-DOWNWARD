class_name DebugOverlay
extends CanvasLayer
## Prototype debug readout: vertical speed, ammo, floor state, last impact speed.
##
## Health, landing thresholds and toggle states are not shown yet (docs/prototype_status.md, 4.9).

@export var player: Player

var _ammo_text: String = "-"
var _last_impact: float = 0.0
var _death_text: String = ""

@onready var _label: Label = $Label


func _ready() -> void:
	player.ammo_changed.connect(_on_ammo_changed)
	player.landed.connect(_on_landed)
	player.died.connect(_on_died)


func _process(_delta: float) -> void:
	var floor_text: String = "yes" if player.is_on_floor() else "no"
	_label.text = "vy: %d   ammo: %s   floor: %s\nlast impact: %d%s" % [
		roundi(player.velocity.y), _ammo_text, floor_text, roundi(_last_impact), _death_text,
	]


func _on_ammo_changed(current: int, maximum: int) -> void:
	_ammo_text = "%d/%d" % [current, maximum]


func _on_landed(impact_speed: float) -> void:
	_last_impact = impact_speed


func _on_died(cause: StringName) -> void:
	_death_text = "\nDEAD (%s) - press R" % cause
