class_name WeaponData
extends Resource
## Stats of one weapon (TDD 8). Recoil and ammo follow GDD decisions D-03 and D-04 (GDD 15.4).

@export var damage: int = 1
## Damage per bullet during Frenzy (GDD 3.8, D-09). Each weapon declares its own.
@export var frenzy_damage: int = 1
## Size of a Frenzy bullet, picture and hitbox together (D-35). 1 = same as a normal bullet. Keep
## the hitbox no wider than the cat (10 px), or bullets break on the wall she slides along.
@export var frenzy_bullet_scale: float = 1.0
## Shots per second. The cooldown between shots is 1 / fire_rate.
@export var fire_rate: float = 8.0
## Base bullet speed in px/s. The shooter's falling speed is added on top.
@export var projectile_speed: float = 600.0
@export var projectile_scene: PackedScene
## Sound played when the weapon fires. Null = silent (a weapon without a sound still works).
@export var shot_sound: AudioStream

@export_group("Recoil")
## Upward push per shot, in px/s, subtracted from the falling speed.
@export var recoil: float = 1000.0
## Recoil can never push the player upward faster than this (px/s).
@export var max_recoil_rise: float = 40.0

@export_group("Ammo")
@export var max_ammo: int = 8

@export_group("Piercing rounds")
## Enemies a bullet passes through before it is spent. 0 = none. The Piercing rounds upgrade
## (GDD 3.9) adds 1. Blocks and walls still stop the bullet.
@export var pierce: int = 0

@export_group("Gem shot")
## Damage of the extra bullet each gem collected fires downward. 0 = gems fire nothing. The Gem
## shot upgrade (GDD 3.9) sets it to 10. These bullets use no ammo.
@export var gem_shot_damage: int = 0

@export_group("Gem reload")
## Ammo refilled per gem collected. 0 = gems do not refill ammo. The Gem reload upgrade (GDD 3.9)
## sets it to 0.5, so 2 gems give back 1 shot.
@export var gem_reload_ratio: float = 0.0
