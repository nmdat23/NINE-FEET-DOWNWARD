class_name SpringLegsUpgrade
extends UpgradeData
## Spring legs (GDD 3.9, #8): jumps and stomp bounces are about 15% higher.
##
## A stat upgrade: it changes the run's copy of PlayerTuning. Jump height grows with the square of
## the launch speed, so the speeds are multiplied by sqrt(height_scale).

## How much higher jumps and bounces reach. 1.15 = 15% higher (GDD 3.9).
@export var height_scale: float = 1.15


func apply(run_state: Node) -> void:
	var tuning: PlayerTuning = run_state.get("player_tuning") as PlayerTuning
	if tuning == null:
		return
	var speed_scale: float = sqrt(height_scale)
	tuning.jump_velocity *= speed_scale
	tuning.bounce_scale *= speed_scale
