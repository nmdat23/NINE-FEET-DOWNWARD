class_name WellFrame
extends CanvasLayer
## Covers the screen outside the 224 px well and shows health and ammo in the
## side strips (spec 3.6). The well fills screen x 208..432.

@export var player: Player

@onready var _health_label: Label = $Left/HealthLabel
@onready var _ammo_label: Label = $Right/AmmoLabel


func _ready() -> void:
	Events.player_health_changed.connect(_on_health_changed)
	player.ammo_changed.connect(_on_ammo_changed)


func _on_health_changed(current: int, maximum: int) -> void:
	_health_label.text = "HP %d/%d" % [current, maximum]


func _on_ammo_changed(current: int, maximum: int) -> void:
	_ammo_label.text = "AMMO %d/%d" % [current, maximum]
