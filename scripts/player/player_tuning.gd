class_name PlayerTuning
extends Resource
## Movement tuning for the player.
##
## Values are prototype placeholders (GDD 12.6).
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
## Letting go of the button while rising from a jump or a stomp bounce
## multiplies the upward speed by this once (spec 3.2). 1 = no cut.
@export var jump_cut: float = 0.5
