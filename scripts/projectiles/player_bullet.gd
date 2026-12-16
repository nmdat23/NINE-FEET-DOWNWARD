class_name PlayerBullet
extends Area2D
## A bullet fired downward by the player.
##
## Contract for enemies and breakables: implement `take_hit(damage: int)`
## on the body or Area2D (hurtbox) that the bullet touches.

## Frenzy bullets are drawn this many times bigger (D-09). The hitbox does not change.
@export var frenzy_scale: float = 1.6
## Colour of a Frenzy bullet, brighter than the normal one (D-09).
@export var frenzy_color: Color = Color(1.0, 1.0, 0.8, 1.0)

var speed: float = 600.0
var damage: int = 1
## Set by the weapon before the bullet enters the tree. True for a Frenzy bullet.
var frenzy: bool = false
## Set by the weapon before the bullet enters the tree. How many enemies the bullet can pass
## through before it is spent (Piercing rounds, GDD 3.9). 0 = the bullet stops at the first thing.
var pierce: int = 0

@onready var _notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	if frenzy:
		_apply_frenzy_look()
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
	# Only enemies (Hurtbox, an Area2D) can be passed through. Blocks and walls are bodies: they
	# always stop the bullet.
	if pierce > 0 and target is Area2D:
		pierce -= 1
		return
	queue_free()


## Draws the bullet bigger and brighter. Only the picture changes, never the CollisionShape2D.
func _apply_frenzy_look() -> void:
	var look: Polygon2D = get_node_or_null("Placeholder") as Polygon2D
	if look == null:
		return
	look.scale = Vector2.ONE * frenzy_scale
	look.color = frenzy_color
