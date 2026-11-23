class_name PlayerTuning
extends Resource
## Movement tuning for the player.
##
## Values are prototype placeholders (Design Decisions v1.1, section 4).
## Units: px/s for speeds, px/s² for accelerations. Positive y is down.

@export_group("Run")
@export var run_speed: float = 150.0
@export var ground_accel: float = 1200.0
@export var ground_decel: float = 1600.0
@export var air_accel: float = 900.0

@export_group("Jump and fall")
@export var gravity: float = 980.0
@export var jump_velocity: float = 330.0
## Terminal falling speed (D-01). Keep well below ~960 px/s to avoid tunnelling (TDD 6.1).
@export var max_fall_speed: float = 480.0

@export_group("Weapon")
@export var can_fire_on_ground: bool = false
## Q-05: true = hold fire to keep shooting (limited by WeaponData.fire_rate),
## false = one shot per press.
@export var hold_to_fire: bool = false
