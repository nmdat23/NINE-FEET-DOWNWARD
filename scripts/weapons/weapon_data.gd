class_name WeaponData
extends Resource
## Stats of one weapon (TDD 8). Recoil and ammo follow GDD decisions D-03 and D-04 (GDD 15.4).

@export var damage: int = 1
## Damage per bullet during Frenzy (GDD 3.8, D-09). Each weapon declares its own.
@export var frenzy_damage: int = 1
## Shots per second. The cooldown between shots is 1 / fire_rate.
@export var fire_rate: float = 8.0
## Base bullet speed in px/s. The shooter's falling speed is added on top.
@export var projectile_speed: float = 600.0
@export var projectile_scene: PackedScene

@export_group("Recoil")
## Upward push per shot, in px/s, subtracted from the falling speed.
@export var recoil: float = 1000.0
## Recoil can never push the player upward faster than this (px/s).
@export var max_recoil_rise: float = 40.0

@export_group("Ammo")
@export var max_ammo: int = 8
