class_name PatrolEnemy
extends Node2D
## Prototype enemy: walks back and forth around
## where it was placed. One bullet kills it, and so does a stomp if it has a StompBox.
## Touching it otherwise hurts the player. Used by both the stompable enemy and the
## spiked one (D-17), which has a SpikeTop instead of a StompBox.
##
## On death it stops, turns off its areas, flashes for death_flash_time and emits
## Events.enemy_killed, then frees itself (FP-05). Gems drop at once (GemDropper).
##
## It does not collide with the world: place it on a platform by hand, with its
## centre 8 px above the platform top, and keep patrol_distance inside the platform.

@export var speed: float = 40.0
## Distance in px it walks to each side of its start position.
@export var patrol_distance: float = 32.0
## Seconds the dead enemy stays, frozen and flashing, before it disappears (FP-05).
@export var death_flash_time: float = 0.08
## Colour of the dead enemy while it flashes. Values above 1 draw it white (FP-05).
@export var death_flash_color: Color = Color(4.0, 4.0, 4.0, 1.0)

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


func _patrol(delta: float) -> void:
	position.x += _direction * speed * delta
	var offset: float = position.x - _origin_x
	if absf(offset) >= patrol_distance:
		position.x = _origin_x + signf(offset) * patrol_distance
		_direction = -_direction
