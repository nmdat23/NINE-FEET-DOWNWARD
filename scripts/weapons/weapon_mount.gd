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
## True from `Events.frenzy_started` to `Events.frenzy_ended` (D-09). Bullets fired now hit harder
## and are bigger (D-35).
var _frenzy: bool = false
## Part of a refilled shot carried over between gems (Gem reload, GDD 3.9).
var _gem_ammo: float = 0.0
## The magazine size the ammo count was last adjusted for. A stat upgrade that changes `max_ammo`
## (a shop's Extra Magazine) is noticed through `RunState.upgrades_changed`.
var _known_max: int = 0
## Plays the shot sound on the `SFX` bus (TDD 2.5). Several shots may overlap, so fast fire is not
## cut off by its own sound.
var _shot_player: AudioStreamPlayer


func _ready() -> void:
	_shot_player = AudioStreamPlayer.new()
	_shot_player.bus = &"SFX"
	_shot_player.max_polyphony = 4
	add_child(_shot_player)
	ammo = data.max_ammo
	_known_max = data.max_ammo
	RunState.upgrades_changed.connect(_on_upgrades_changed)
	Events.frenzy_started.connect(_on_frenzy_started)
	Events.frenzy_ended.connect(_on_frenzy_ended)
	Events.gem_collected.connect(_on_gem_collected)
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
	_play_shot_sound()
	fired.emit(data.recoil, data.max_recoil_rise)
	return true


## True while a shot sound is still playing.
func is_shot_sound_playing() -> bool:
	return _shot_player != null and _shot_player.playing


func _play_shot_sound() -> void:
	if data.shot_sound == null:
		return
	_shot_player.stream = data.shot_sound
	_shot_player.play()


## Switches to another set of weapon stats (this run's copy, TDD 8) and fills the magazine.
func set_data(new_data: WeaponData) -> void:
	data = new_data
	ammo = data.max_ammo
	_known_max = data.max_ammo
	_gem_ammo = 0.0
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
	# Frenzy changes damage and bullet size only: fire rate and recoil stay the same (D-09, D-03).
	bullet.damage = data.frenzy_damage if _frenzy else data.damage
	bullet.frenzy = _frenzy
	bullet.size_scale = data.frenzy_bullet_scale if _frenzy else 1.0
	bullet.pierce = data.pierce
	# Bullets live in the world container, not under the player (TDD 4.1).
	container.add_child(bullet)
	bullet.global_position = global_position


## A bigger magazine comes filled: the new slots hold bullets (shop magazine). A smaller one trims.
func _on_upgrades_changed() -> void:
	if data == null or data.max_ammo == _known_max:
		return
	ammo = clampi(ammo + data.max_ammo - _known_max, 0, data.max_ammo)
	_known_max = data.max_ammo
	ammo_changed.emit(ammo, data.max_ammo)


func _on_frenzy_started() -> void:
	_frenzy = true


func _on_frenzy_ended() -> void:
	_frenzy = false


## Gem shot upgrade (GDD 3.9): each gem fires one extra bullet downward, using no ammo. Deferred,
## because gems are collected inside a physics callback, where nodes cannot be added.
func _fire_gem_shots(count: int) -> void:
	var container: Node = get_tree().get_first_node_in_group(Groups.PROJECTILES)
	if container == null:
		push_error("WeaponMount: no node in group 'projectiles' (TDD 4.1)")
		return
	for i: int in count:
		var bullet: PlayerBullet = data.projectile_scene.instantiate() as PlayerBullet
		bullet.speed = data.projectile_speed
		bullet.damage = data.gem_shot_damage
		bullet.pierce = data.pierce
		container.add_child(bullet)
		bullet.global_position = global_position


## Gem reload upgrade (GDD 3.9): gems refill ammo by `gem_reload_ratio` shots each. Parts of a shot
## are carried over, so 3 gems at 0.5 give 1 shot and then 2 on the next 3. A full magazine
## banks nothing.
func _on_gem_collected(amount: int) -> void:
	if data.gem_shot_damage > 0 and amount > 0:
		_fire_gem_shots.call_deferred(amount)
	if data.gem_reload_ratio <= 0.0 or amount <= 0:
		return
	if ammo >= data.max_ammo:
		_gem_ammo = 0.0
		return
	_gem_ammo += float(amount) * data.gem_reload_ratio
	var whole: int = int(_gem_ammo)
	if whole <= 0:
		return
	_gem_ammo -= float(whole)
	ammo = mini(ammo + whole, data.max_ammo)
	ammo_changed.emit(ammo, data.max_ammo)
