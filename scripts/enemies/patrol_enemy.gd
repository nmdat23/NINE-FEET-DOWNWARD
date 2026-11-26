class_name PatrolEnemy
extends Node2D
## Prototype enemy: walks back and forth around
## where it was placed. One bullet kills it, and so does a stomp if it has a StompBox.
## Touching it otherwise hurts the player. Used by both the stompable enemy and the
## spiked one (D-17), which has a SpikeTop instead of a StompBox.
##
## It does not collide with the world: place it on a platform by hand, with its
## centre 8 px above the platform top, and keep patrol_distance inside the platform.

@export var speed: float = 40.0
## Distance in px it walks to each side of its start position.
@export var patrol_distance: float = 32.0

var _origin_x: float = 0.0
var _direction: float = 1.0
var _dead: bool = false

@onready var _health: HealthComponent = $Health
@onready var _hitbox: Hitbox = $Hitbox
@onready var _stomp_box: StompBox = get_node_or_null("StompBox") as StompBox
@onready var _spike_top: SpikeTop = get_node_or_null("SpikeTop") as SpikeTop


func _ready() -> void:
	_origin_x = position.x
	_health.died.connect(die)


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
	_patrol(delta)


func die() -> void:
	if _dead:
		return
	_dead = true
	queue_free()


func _patrol(delta: float) -> void:
	position.x += _direction * speed * delta
	var offset: float = position.x - _origin_x
	if absf(offset) >= patrol_distance:
		position.x = _origin_x + signf(offset) * patrol_distance
		_direction = -_direction
