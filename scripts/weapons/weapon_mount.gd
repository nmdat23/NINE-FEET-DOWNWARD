class_name WeaponMount
extends Node2D
## Fires the current weapon downward and tracks ammo (D-03, D-04).
##
## The player calls try_fire() and refill(). This node never touches the
## player's velocity: it reports recoil through the `fired` signal.

signal fired(recoil: float, max_rise: float)
signal ammo_changed(current: int, maximum: int)

@export var data: WeaponData

var ammo: int = 0
var _cooldown: float = 0.0
## True from `Events.frenzy_started` to `Events.frenzy_ended` (D-09). Bullets fired now hit harder.
var _frenzy: bool = false


func _ready() -> void:
	ammo = data.max_ammo
	Events.frenzy_started.connect(_on_frenzy_started)
	Events.frenzy_ended.connect(_on_frenzy_ended)
	# Deferred so listeners that connect in their own _ready() get the first value.
	ammo_changed.emit.call_deferred(ammo, data.max_ammo)


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


## Returns true if a shot was fired. shooter_vy is the shooter's vertical speed.
## Without a node in group Groups.PROJECTILES it logs an error and does nothing (TDD 4.1).
func try_fire(shooter_vy: float) -> bool:
	if _cooldown > 0.0 or ammo <= 0:
		return false
	var container: Node = get_tree().get_first_node_in_group(Groups.PROJECTILES)
	if container == null:
		push_error("WeaponMount: no node in group 'projectiles' (TDD 4.1)")
		return false
	ammo -= 1
	_cooldown = 1.0 / data.fire_rate
	_spawn_bullet(container, shooter_vy)
	ammo_changed.emit(ammo, data.max_ammo)
	fired.emit(data.recoil, data.max_recoil_rise)
	return true


## Switches to another set of weapon stats (this run's copy, TDD 8) and fills the magazine.
func set_data(new_data: WeaponData) -> void:
	data = new_data
	ammo = data.max_ammo
	ammo_changed.emit(ammo, data.max_ammo)


func refill() -> void:
	if ammo == data.max_ammo:
		return
	ammo = data.max_ammo
	ammo_changed.emit(ammo, data.max_ammo)


## True when there is no ammo left to fire.
func is_empty() -> bool:
	return ammo <= 0


func _spawn_bullet(container: Node, shooter_vy: float) -> void:
	var bullet: PlayerBullet = data.projectile_scene.instantiate() as PlayerBullet
	# Inherit the fall speed so bullets stay ahead of a fast-falling player.
	bullet.speed = data.projectile_speed + maxf(shooter_vy, 0.0)
	# Frenzy changes damage and looks only: fire rate and recoil stay the same (D-09, D-03).
	bullet.damage = data.frenzy_damage if _frenzy else data.damage
	bullet.frenzy = _frenzy
	# Bullets live in the world container, not under the player (TDD 4.1).
	container.add_child(bullet)
	bullet.global_position = global_position


func _on_frenzy_started() -> void:
	_frenzy = true


func _on_frenzy_ended() -> void:
	_frenzy = false
