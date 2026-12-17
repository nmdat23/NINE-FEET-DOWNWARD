class_name GemVeinSprite
extends AnimatedSprite2D
## The art of the huge gem vein (`big_gem.tscn`, VS-31b): a pile of gems.
##
## It rests on the first `shimmer` frame and plays the shimmer once every few seconds, so the vein
## catches the eye. A hit that does not break the vein shows the white `flash` frame for a moment,
## so the player sees the shot land on something that needs three. Breaking it is the job of
## Breakable; this node only listens to `health`.

## The vein's HealthComponent. Its `damaged` signal starts the flash.
@export var health: HealthComponent
## Shortest wait, in seconds, between two shimmers.
@export var shimmer_wait_min: float = 3.0
## Longest wait, in seconds, between two shimmers. Each wait is picked at random in between.
@export var shimmer_wait_max: float = 6.0
## Seconds the white frame stays after a hit.
@export var flash_time: float = 0.07

var _wait_left: float = 0.0
var _flash_left: float = 0.0


func _ready() -> void:
	animation_finished.connect(_rest)
	if health != null:
		health.damaged.connect(_on_damaged)
	else:
		push_error("GemVeinSprite: health is not set")
	_rest()
	restart_wait()


## Picks a new random wait before the next shimmer.
func restart_wait() -> void:
	_wait_left = randf_range(shimmer_wait_min, shimmer_wait_max)


func _process(delta: float) -> void:
	# Slow moment (GDD 3.9): the world, this vein included, runs slower.
	var world_delta: float = delta * RunState.world_speed
	speed_scale = RunState.world_speed
	if _flash_left > 0.0:
		_flash_left -= world_delta
		if _flash_left <= 0.0:
			_rest()
		return
	if is_playing():
		return
	_wait_left -= world_delta
	if _wait_left <= 0.0:
		play(&"shimmer")
		restart_wait()


## Shows the first shimmer frame, standing still.
func _rest() -> void:
	stop()
	animation = &"shimmer"
	frame = 0


func _on_damaged(_amount: int) -> void:
	# The breaking hit frees the vein, so there is nothing to flash.
	if health.is_dead():
		return
	stop()
	animation = &"flash"
	_flash_left = flash_time
