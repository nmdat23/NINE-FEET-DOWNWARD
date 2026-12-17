class_name PlayerVisual
extends Node2D
## Draws the cat: picks the animation, turns it and plays the muzzle flash (TDD 6.3).
##
## Only Player calls these methods. This node never reads input or changes the player.

## Tint of the muzzle flash during Frenzy (D-09): the yellow flash turns orange-red.
@export var frenzy_flash_color: Color = Color(1.0, 0.35, 0.25, 1.0)
## Colour of the sprite after death.
@export var dead_color: Color = Color(0.45, 0.45, 0.45, 1.0)

## True from a shot until the player lands: the shoot pose holds its last frame.
var _shooting: bool = false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _flash: AnimatedSprite2D = $MuzzleFlash


func _ready() -> void:
	_flash.visible = false
	_flash.animation_finished.connect(_on_flash_finished)
	Events.frenzy_started.connect(_on_frenzy_started)
	Events.frenzy_ended.connect(_on_frenzy_ended)
	_sprite.play(&"idle")


## Turns the cat. `direction` is the horizontal input: 0 keeps the current side.
func face(direction: float) -> void:
	if direction != 0.0:
		_sprite.flip_h = direction < 0.0


## Picks the pose for this tick. Call it after move_and_slide().
func update_pose(on_floor: bool) -> void:
	if on_floor:
		_shooting = false
		_sprite.play(&"idle")
	elif not _shooting:
		_sprite.play(&"fall")


## Starts the shoot pose and the flash over from their first frame, once per shot.
func play_shoot() -> void:
	_shooting = true
	_restart(_sprite, &"shoot")
	_flash.visible = true
	_restart(_flash, &"flash")


## Freezes and darkens the cat.
func show_dead() -> void:
	visible = true
	_flash.visible = false
	_sprite.pause()
	_sprite.modulate = dead_color


## play() alone would not restart an animation that is already playing.
func _restart(sprite: AnimatedSprite2D, animation: StringName) -> void:
	sprite.stop()
	sprite.play(animation)


func _on_flash_finished() -> void:
	_flash.visible = false


func _on_frenzy_started() -> void:
	_flash.modulate = frenzy_flash_color


func _on_frenzy_ended() -> void:
	_flash.modulate = Color.WHITE
