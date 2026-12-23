class_name PlayerVisual
extends Node2D
## Draws the cat: picks the animation, turns it and plays the muzzle flash (TDD 6.3).
##
## Only Player calls these methods. This node never reads input or changes the player.

## Tint of the muzzle flash during Frenzy (D-09): the yellow flash turns orange-red.
@export var frenzy_flash_color: Color = Color(1.0, 0.35, 0.25, 1.0)
## Colour of the sprite after death.
@export var dead_color: Color = Color(0.45, 0.45, 0.45, 1.0)
## The cat walks or runs from this share of its full speed, and idles below it.
@export_range(0.0, 1.0) var run_min_ratio: float = 0.15
## Slowest pace of the walk and run animations, so a slow cat does not look frozen.
@export_range(0.1, 1.0) var run_min_pace: float = 0.5
## Ticks the cat walks on two legs before it runs on four. Only the picture: the speed is the same.
## Moving in the air counts too, so the cat lands running.
@export var walk_ticks: int = 24
## Ticks below `run_min_ratio` before a moving cat idles. Turning around passes through zero
## speed, and must not show idle in between.
@export var run_hold_ticks: int = 4
## Falling speed (px/s) that ends a leap on four legs: the cat stands up to fire downward. Above
## `PlayerTuning.jump_velocity`, so a jump to the same height lands on four legs.
@export var leap_max_fall_speed: float = 350.0
## Landing slower than this (px/s) shows nothing, so a tiny step does not bob the cat.
@export var land_min_speed: float = 120.0
## Landing at least this fast (px/s) squashes the cat and kicks up dust. Above
## `PlayerTuning.jump_velocity`, so a level jump lands softly.
@export var land_hard_speed: float = 350.0

## True from a shot until the shoot pose has played or the player lands.
var _shooting: bool = false
## True from a hit or a stomp until the tumble has played, the cat lands or fires.
var _tumbling: bool = false
## True from a jump out of a run until the cat lands, fires or falls too fast.
var _leaping: bool = false
## True from a landing until its pose has played, or the cat moves or leaves the floor.
var _landing: bool = false
## Ticks since the cat started to move. 0 = standing.
var _move_ticks: int = 0
## Ticks in a row a moving cat has been slower than `run_min_ratio`.
var _slow_ticks: int = 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _flash: AnimatedSprite2D = $MuzzleFlash
## `top_level`: it stays where the cat landed.
@onready var _dust: AnimatedSprite2D = $LandDust
## `top_level`: it stays where the cat was hit. `z_index` -1 draws it under the cat and the enemies.
@onready var _burst: AnimatedSprite2D = $HitBurst


func _ready() -> void:
	_flash.visible = false
	_flash.animation_finished.connect(_on_flash_finished)
	_dust.visible = false
	_dust.animation_finished.connect(_on_dust_finished)
	_burst.visible = false
	_burst.animation_finished.connect(_on_burst_finished)
	Events.frenzy_started.connect(_on_frenzy_started)
	Events.frenzy_ended.connect(_on_frenzy_ended)
	_sprite.play(&"idle")


## Turns the cat. `direction` is the horizontal input: 0 keeps the current side. Ignored during the
## tumble, which keeps the side it started with.
func face(direction: float) -> void:
	if direction != 0.0 and not _tumbling:
		_sprite.flip_h = direction < 0.0


## Picks the pose for this tick. Call it after move_and_slide(), so a wall counts as standing.
## `speed_ratio` is the horizontal speed as a share of the full running speed. `vertical_speed`
## is in px/s, positive down.
func update_pose(on_floor: bool, speed_ratio: float, vertical_speed: float) -> void:
	_count_movement(speed_ratio)
	if not on_floor or _move_ticks > 0 or not _sprite.is_playing():
		_landing = false
	if _tumbling:
		if not on_floor and _sprite.is_playing():
			return
		_tumbling = false
	if not on_floor:
		if _shooting and not _sprite.is_playing():
			_shooting = false
		if not _shooting:
			_play(_air_pose(vertical_speed))
		return
	_shooting = false
	_leaping = false
	if _landing:
		return
	if _move_ticks == 0:
		_play(&"idle")
	else:
		var gait: StringName = &"walk" if _move_ticks <= walk_ticks else &"run"
		_play(gait, clampf(speed_ratio, run_min_pace, 1.0))


## Starts the shoot pose and the flash over from their first frame, once per shot.
func play_shoot() -> void:
	_tumbling = false
	_shooting = true
	_leaping = false
	_sprite.speed_scale = 1.0
	_restart(_sprite, &"shoot")
	_flash.visible = true
	_restart(_flash, &"flash")


## Starts the landing pose, and the dust if the cat came down hard. `fall_speed` is in px/s. Call
## it before update_pose(), which drops the pose again if the cat is moving.
func play_land(fall_speed: float) -> void:
	if fall_speed < land_min_speed:
		return
	var hard: bool = fall_speed >= land_hard_speed
	_landing = true
	_sprite.speed_scale = 1.0
	_restart(_sprite, &"land")
	if not hard:
		_sprite.frame = 1
		return
	_dust.global_position = global_position
	_dust.visible = true
	_restart(_dust, &"dust")


## Starts one tumble in the air: after a stomp, and in play_hurt() (D-33). It lasts until it has
## played, the cat lands or fires. `direction` is the way the cat flies (-1 left, 1 right): the
## drawing rolls clockwise, so it is mirrored for a cat flying left. 0 keeps the current side.
func play_tumble(direction: float = 0.0) -> void:
	if direction != 0.0:
		_sprite.flip_h = direction < 0.0
	_tumbling = true
	_shooting = false
	_leaping = false
	_landing = false
	_sprite.speed_scale = 1.0
	_restart(_sprite, &"tumble")


## Starts the tumble and the burst where the cat is (D-33). Call it for a hit that does not kill.
## `direction` is the way the cat is knocked, as in play_tumble().
func play_hurt(direction: float = 0.0) -> void:
	play_tumble(direction)
	_burst.global_position = global_position
	_burst.visible = true
	_restart(_burst, &"burst")


## Shows or hides the cat for the blink after a hit. Only the cat: the burst and the dust stay.
func blink(shown: bool) -> void:
	_sprite.visible = shown


## Freezes and darkens the cat.
func show_dead() -> void:
	visible = true
	_sprite.visible = true
	_flash.visible = false
	_dust.visible = false
	_burst.visible = false
	_sprite.pause()
	_sprite.modulate = dead_color


func _air_pose(vertical_speed: float) -> StringName:
	var rising: bool = vertical_speed < 0.0
	# The run animation is still on only in the first tick after the floor.
	if rising and _sprite.animation == &"run":
		_leaping = true
	elif vertical_speed > leap_max_fall_speed:
		_leaping = false
	if _leaping:
		return &"leap_up" if rising else &"leap_down"
	return &"jump" if rising else &"fall"


func _count_movement(speed_ratio: float) -> void:
	if speed_ratio >= run_min_ratio:
		_slow_ticks = 0
		_move_ticks += 1
	elif _move_ticks > 0:
		_slow_ticks += 1
		if _slow_ticks > run_hold_ticks:
			_move_ticks = 0


func _play(animation: StringName, pace: float = 1.0) -> void:
	_sprite.speed_scale = pace
	_sprite.play(animation)


## play() alone would not restart an animation that is already playing.
func _restart(sprite: AnimatedSprite2D, animation: StringName) -> void:
	sprite.stop()
	sprite.play(animation)


func _on_flash_finished() -> void:
	_flash.visible = false


func _on_dust_finished() -> void:
	_dust.visible = false


func _on_burst_finished() -> void:
	_burst.visible = false


func _on_frenzy_started() -> void:
	_flash.modulate = frenzy_flash_color


func _on_frenzy_ended() -> void:
	_flash.modulate = Color.WHITE
