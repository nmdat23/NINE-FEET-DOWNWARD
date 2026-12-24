class_name HealthComponent
extends Node
## Holds hit points (TDD 5.1). Used by the player and by enemies.
##
## After each hit the owner is invulnerable for `invulnerable_time` seconds,
## so contact damage cannot drain several points in a few frames.

signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal died

@export var max_health: int = 3
## Seconds of invulnerability after taking damage. Enemies use 0.
@export var invulnerable_time: float = 1.0

## Debug only (god mode of DebugOverlay): take_damage() is ignored. kill() still works.
var invincible: bool = false
var current: int = 0
var _invulnerable_left: float = 0.0


func _ready() -> void:
	current = max_health
	# Deferred so listeners that connect in their own _ready() get the first value.
	health_changed.emit.call_deferred(current, max_health)


func _physics_process(delta: float) -> void:
	_invulnerable_left = maxf(_invulnerable_left - delta, 0.0)


## Returns true if the damage was applied. Ignored while invulnerable or dead.
func take_damage(amount: int) -> bool:
	if amount <= 0 or invincible or is_dead() or is_invulnerable():
		return false
	current = maxi(current - amount, 0)
	_invulnerable_left = invulnerable_time
	damaged.emit(amount)
	health_changed.emit(current, max_health)
	if current == 0:
		died.emit()
	return true


## Drops health to 0 at once, ignoring invulnerability (e.g. a stomp kill).
## Emits `died` like any other death, so listeners such as GemDropper still run.
func kill() -> void:
	if is_dead():
		return
	current = 0
	health_changed.emit(current, max_health)
	died.emit()


## Starts a run with this maximum, full health, and tells the listeners. A character class sets it
## (RunState.max_health); the invulnerability of an earlier life does not carry over.
func start_run(maximum: int) -> void:
	max_health = maxi(maximum, 1)
	current = max_health
	_invulnerable_left = 0.0
	health_changed.emit(current, max_health)


## Gives back up to `amount` health, never above the maximum. Returns true if anything changed.
## A dead holder stays dead (shops, VS-14).
func heal(amount: int) -> bool:
	if amount <= 0 or is_dead() or current >= max_health:
		return false
	current = mini(current + amount, max_health)
	health_changed.emit(current, max_health)
	return true


## Raises the maximum by `amount`. The new slot starts empty: heal() fills it (Armour plate, VS-14).
func raise_max(amount: int) -> void:
	if amount <= 0:
		return
	max_health += amount
	health_changed.emit(current, max_health)


func is_invulnerable() -> bool:
	return _invulnerable_left > 0.0


func is_dead() -> bool:
	return current <= 0
