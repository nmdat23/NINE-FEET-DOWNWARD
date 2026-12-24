class_name PatrolEnemy
extends Node2D
## Prototype enemy: walks back and forth around
## where it was placed. Two basic shots kill it (D-19), and so does a stomp if it has a StompBox.
## Touching it otherwise hurts the player. Used by both the stompable enemy and the
## spiked one (D-17), which has a SpikeTop instead of a StompBox.
##
## A hit that does not kill makes it flash and pause its walk for hit_flash_time (GDD 3.4).
## On death it stops, turns off its areas, flashes for death_flash_time and emits
## Events.enemy_killed, then frees itself (FP-05). Gems drop at once (GemDropper).
## It also leaves `death_effects` where it died and, if set, a `corpse_scene` that takes its place:
## the turtle leaves its shell (D-34, TDD 5.9).
##
## It does not collide with the world: place it on a platform by hand, with its
## centre 8 px above the platform top, and keep patrol_distance inside the platform.
##
## An optional AnimatedSprite2D child named Sprite plays "walk" and faces the way the
## enemy walks. The art is drawn facing right.

## Walk frame shown while the enemy stands still: legs together (VS-31).
const STANDING_FRAME: int = 1
const DEATH_FLASH: PackedScene = preload("res://scenes/fx/death_flash.tscn")
const DEATH_SMOKE: PackedScene = preload("res://scenes/fx/death_smoke.tscn")

@export var speed: float = 40.0
## Distance in px it walks to each side of its start position.
@export var patrol_distance: float = 32.0
## Seconds the dead enemy stays, frozen and flashing, before it disappears (FP-05).
@export var death_flash_time: float = 0.08
## Colour of the dead enemy while it flashes. Values above 1 draw it white (FP-05).
@export var death_flash_color: Color = Color(4.0, 4.0, 4.0, 1.0)
## Seconds the enemy flashes and stops walking after a hit that does not kill it (GDD 3.4).
@export var hit_flash_time: float = 0.06
## Colour of the enemy while it flashes from a hit that does not kill it.
@export var hit_flash_color: Color = Color(4.0, 4.0, 4.0, 1.0)
## Effects spawned where the enemy dies (TDD 5.9).
@export var death_effects: Array[PackedScene] = [DEATH_FLASH, DEATH_SMOKE]
## Optional picture left where the enemy died, in its place: the turtle's shell (D-34).
## A FadingCorpse; it faces the way the enemy faced. Null leaves nothing.
@export var corpse_scene: PackedScene

var _origin_x: float = 0.0
var _direction: float = 1.0
var _dead: bool = false
var _hit_flash_left: float = 0.0
var _normal_modulate: Color = Color.WHITE

@onready var _health: HealthComponent = $Health
@onready var _hitbox: Hitbox = $Hitbox
@onready var _stomp_box: StompBox = get_node_or_null("StompBox") as StompBox
@onready var _spike_top: SpikeTop = get_node_or_null("SpikeTop") as SpikeTop
@onready var _sprite: AnimatedSprite2D = get_node_or_null("Sprite") as AnimatedSprite2D


func _ready() -> void:
	_origin_x = position.x
	_normal_modulate = modulate
	_health.damaged.connect(_on_damaged)
	_health.died.connect(die)
	if _sprite != null:
		_sprite.play(&"walk")


func _physics_process(delta: float) -> void:
	if _dead:
		return
	# Stomp first, so a player landing on top is never hurt by the body.
	# Kill through Health so every death emits Health.died (gem drops, FP-11).
	if _stomp_box != null and _stomp_box.try_stomp():
		_health.kill()
		return
	# Spikes next: a player landing on them gets the spike reaction instead of a plain hit.
	if _spike_top == null or not _spike_top.try_spike():
		_hitbox.hit_overlapping()
	# Slow moment (GDD 3.9): the world runs slower, the cat does not.
	var world_delta: float = delta * RunState.world_speed
	if _sprite != null:
		_sprite.speed_scale = RunState.world_speed
	if _hit_flash_left > 0.0:
		_hit_flash_left -= world_delta
		if _hit_flash_left <= 0.0:
			modulate = _normal_modulate
		return
	_patrol(world_delta)


## Runs on Health.died. Kill the enemy through its HealthComponent, never by calling this.
func die() -> void:
	if _dead:
		return
	_dead = true
	for child: Node in get_children():
		var area: Area2D = child as Area2D
		if area != null:
			area.set_deferred("monitoring", false)
			area.set_deferred("monitorable", false)
	modulate = death_flash_color
	Events.enemy_killed.emit(global_position)
	_leave_remains()
	if death_flash_time <= 0.0:
		queue_free()
		return
	# A child Timer is freed with the enemy, so nothing fires after a restart.
	var timer: Timer = Timer.new()
	timer.one_shot = true
	timer.wait_time = death_flash_time
	timer.timeout.connect(queue_free)
	add_child(timer)
	timer.start()


func _leave_remains() -> void:
	for effect: PackedScene in death_effects:
		Effects.spawn(self, effect, global_position)
	var corpse: Sprite2D = Effects.spawn(self, corpse_scene, global_position) as Sprite2D
	if corpse == null:
		return
	if _sprite != null:
		corpse.flip_h = _sprite.flip_h
	# The corpse takes the body's place; the enemy only waits out its flash, unseen.
	visible = false


func _on_damaged(_amount: int) -> void:
	# A killing hit gets the death flash from die() instead.
	if _health.is_dead():
		return
	_hit_flash_left = hit_flash_time
	modulate = hit_flash_color


func _patrol(delta: float) -> void:
	# patrol_distance 0 (or speed 0) means the enemy guards one spot: it stands
	# still and keeps facing one way, instead of turning around every tick.
	if patrol_distance <= 0.0 or speed <= 0.0:
		if _sprite != null and _sprite.is_playing():
			_sprite.stop()
			_sprite.frame = STANDING_FRAME
		return
	position.x += _direction * speed * delta
	var offset: float = position.x - _origin_x
	if absf(offset) >= patrol_distance:
		position.x = _origin_x + signf(offset) * patrol_distance
		_direction = -_direction
	if _sprite != null:
		_sprite.flip_h = _direction < 0.0
