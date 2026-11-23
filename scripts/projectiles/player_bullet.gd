class_name PlayerBullet
extends Area2D
## A bullet fired downward by the player.
##
## Contract for enemies and breakables: implement `take_hit(damage: int)`
## on the body or Area2D (hurtbox) that the bullet touches.

var speed: float = 600.0
var damage: int = 1

@onready var _notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)
	_notifier.screen_exited.connect(queue_free)


func _physics_process(delta: float) -> void:
	position.y += speed * delta


func _on_hit(target: Node2D) -> void:
	if is_queued_for_deletion():
		return
	if target.has_method("take_hit"):
		target.call("take_hit", damage)
	queue_free()
