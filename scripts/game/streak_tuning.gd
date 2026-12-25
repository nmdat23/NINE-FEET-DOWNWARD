class_name StreakTuning
extends Resource
## Tuning of the gem streak and Frenzy (GDD 3.8, D-09, D-35). Read by RunState.
##
## Starting values, tuned in playtests (prototype_parameters.md).

## Gems in a row that start Frenzy.
@export var frenzy_threshold: int = 50
## Seconds a gem keeps the streak alive. Every gem collected restarts it.
@export var streak_time: float = 4.0
