class_name Gem
extends CharacterBody2D
## A gem pickup (FP-10, D-07). Spawned by GemDropper (FP-11) into the node in group `pickups`.
##
## After spawning, call toss() to pop it out. It falls, rests on the ground, and once the
## player has come within `magnet_radius` and `magnet_delay` has passed, it flies to the player
## until picked up. The flight starts slow and speeds up to `magnet_speed`. It never
## disappears by itself (D-07). Picking it up emits `Events.gem_collected` exactly once.
## It does not count gems: RunState does (FP-13). Where it is picked up it leaves `collect_effect`
## (TDD 5.9).
##
## Only this script writes `velocity` of the gem.

@export var tuning: GemTuning
## Effect left where the gem is picked up: a short flash (TDD 5.9).
@export var collect_effect: PackedScene = preload("res://scenes/fx/gem_get.tscn")

## Time of the last pickup sound, msec. Shared by all gems, so the interval holds across gems.
static var _last_sound_msec: int = -1000000

var _collected: bool = false
## The player this gem is flying to. Set once the player is in the magnet area after the delay.
var _target: Player = null
## The player who came into the magnet area during `magnet_delay`. Remembered even if they leave,
## so a cat falling past the gem during the delay is still chased.
var _nearby: Player = null
## Seconds since the gem spawned.
var _age: float = 0.0
## Current speed of the flight to the player, px/s.
var _flight_speed: float = 0.0

@onready var _magnet_shape: CollisionShape2D = $MagnetArea/CollisionShape2D
@onready var _magnet_area: Area2D = $MagnetArea
@onready var _pickup_area: Area2D = $PickupArea


func _ready() -> void:
	# A fresh shape per gem: a sub-resource in the .tscn is shared by every instance.
	_magnet_shape.shape = CircleShape2D.new()
	_refresh_magnet_radius()
	# Gem magnet (extra upgrade): gems already lying around grow their radius when it is taken.
	RunState.upgrades_changed.connect(_refresh_magnet_radius)
	_magnet_area.body_entered.connect(_on_magnet_body_entered)
	_pickup_area.body_entered.connect(_on_pickup_body_entered)


func _refresh_magnet_radius() -> void:
	(_magnet_shape.shape as CircleShape2D).radius = tuning.magnet_radius * RunState.gem_magnet_scale


func _physics_process(delta: float) -> void:
	if _collected:
		return
	_age += delta
	if _target == null and _nearby != null and _age >= tuning.magnet_delay:
		_start_flight(_nearby)
	if _target != null and (not is_instance_valid(_target) or _target.is_dead):
		_target = null
	if _target != null:
		_flight_speed = ramp_speed(_flight_speed, tuning.magnet_acceleration, tuning.magnet_speed, delta)
		velocity = magnet_velocity(global_position, _target.global_position, _flight_speed)
	else:
		velocity.y = fall_speed(velocity.y, tuning.gravity, tuning.max_fall_speed, delta)
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0.0, tuning.ground_friction * delta)
	move_and_slide()


## Pops the gem out: up and a little sideways. `roll` in [-1, 1] picks the sideways direction.
func toss(roll: float = randf_range(-1.0, 1.0)) -> void:
	velocity = toss_velocity(tuning, roll)


## Gives the player the gem. Does nothing after the first call, so `gem_collected` fires once.
func collect() -> void:
	if _collected:
		return
	_collected = true
	Events.gem_collected.emit(tuning.amount)
	_play_collect_sound()
	Effects.spawn(self, collect_effect, global_position)
	queue_free()


## Forgets the last pickup sound, so the next gem always makes one. For tests.
static func reset_sound_throttle() -> void:
	_last_sound_msec = -1000000


## Plays the pickup sound, higher for a longer gem streak. Skipped if the last one was less than
## `collect_sound_interval` ago. Played by OneShotSfx because the gem is freed at once.
## RunState has already counted this gem (the signal above is synchronous), so `streak` includes it.
func _play_collect_sound() -> void:
	if tuning.collect_sound == null:
		return
	var now: int = Time.get_ticks_msec()
	if float(now - _last_sound_msec) / 1000.0 < tuning.collect_sound_interval:
		return
	_last_sound_msec = now
	var steps: int = mini(RunState.streak, tuning.collect_pitch_max_streak)
	var pitch: float = 1.0 + tuning.collect_pitch_step * float(steps)
	OneShotSfx.play(get_tree(), tuning.collect_sound, 0.0, 0.0, pitch)


## Velocity that heads straight from `from` to `to` at `speed`. Zero when already there.
static func magnet_velocity(from: Vector2, to: Vector2, speed: float) -> Vector2:
	var offset: Vector2 = to - from
	if offset.is_zero_approx():
		return Vector2.ZERO
	return offset.normalized() * speed


## Speed after one physics step of speeding up by `acceleration`, capped at `max_speed`.
static func ramp_speed(current: float, acceleration: float, max_speed: float, delta: float) -> float:
	return minf(current + acceleration * delta, max_speed)


## Initial toss velocity. `roll` in [-1, 1] scales the sideways part.
static func toss_velocity(data: GemTuning, roll: float) -> Vector2:
	return Vector2(clampf(roll, -1.0, 1.0) * data.toss_spread, -data.toss_speed)


## Vertical speed after one physics step of gravity, capped at `max_speed`.
static func fall_speed(current: float, gravity: float, max_speed: float, delta: float) -> float:
	return minf(current + gravity * delta, max_speed)


func _start_flight(player: Player) -> void:
	# A gem already flying keeps its speed: the player stepping back into range must not slow it.
	if _target != null or not is_instance_valid(player) or player.is_dead:
		return
	_target = player
	_flight_speed = tuning.magnet_start_speed


func _on_magnet_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null or player.is_dead:
		return
	if _age >= tuning.magnet_delay:
		_start_flight(player)
	else:
		_nearby = player


func _on_pickup_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player != null and not player.is_dead:
		collect()
