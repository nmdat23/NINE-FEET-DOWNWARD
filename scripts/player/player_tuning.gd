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
## Multiplies the upward speed of a stomp bounce (D-06). 1 = normal. Spring legs raises it.
@export var bounce_scale: float = 1.0
## Letting go of the button while rising from a jump or a stomp bounce
## multiplies the upward speed by this once (D-14). 1 = no cut.
@export var jump_cut: float = 0.5

@export_group("Dry brake")
## With no ammo, an in-air press (held: repeated) brakes a little instead of firing (D-16).
## Upward push per brake, px/s, subtracted from the falling speed.
@export var dry_brake: float = 240.0
## A brake never pushes the player upward faster than this (px/s).
@export var dry_brake_max_rise: float = 60.0
## Seconds between two brakes while the button is held. The first press after
## the last bullet brakes at once.
@export var dry_brake_cooldown: float = 0.35

@export_group("Hurt")
## A contact hit pushes the cat away from the enemy at this sideways speed, px/s (D-33). Air
## acceleration (900 px/s²) takes it back in about 0.13 s, so holding a direction wins quickly.
@export var hurt_knockback: float = 120.0
## A contact hit also knocks the cat up at this speed, px/s, so the tumble plays in the air (D-33).
## 200 keeps a cat hit on the floor in the air for about 0.4 s, as long as the tumble.
@export var hurt_hop: float = 200.0

@export_group("Interaction")
## The button opens a power-up room or shop panel instead of jumping only while the cat stands
## this still, px/s (D-26). Wide enough to ignore the last bit of sliding after the cat lets go
## of the run keys, narrow enough that a running cat still jumps past the room.
@export var interact_max_speed: float = 10.0

@export_group("Jet brake")
## Jet brake upgrade (GDD 3.9): with no ammo, the held button slows a fall by this much every
## second, px/s². Above `gravity` (980), so it wins against gravity while it brakes. Proposed 1500.
@export var jet_brake_decel: float = 1500.0
## The jet brake slows the fall down to this speed and no further, px/s: the cat keeps falling,
## it does not hover. Proposed 60 (an eighth of `max_fall_speed`; it was 120 and felt too fast). A cat
## that is rising is not touched.
@export var jet_brake_fall_speed: float = 60.0
## The first jet brake in a fall kicks the cat up at this speed, px/s, before it floats down. Gravity
## then takes the cat over the top: 200 rises about 20 px. Proposed. A faster rise is not cut.
@export var jet_brake_lift_speed: float = 200.0
