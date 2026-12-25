class_name PlayerBullet
extends Area2D
## A bullet fired downward by the player.
##
## Contract for enemies and breakables: implement `take_hit(damage: int)`
## on the body or Area2D (hurtbox) that the bullet touches.
##
## Where it breaks on the terrain (a body without take_hit) it leaves `impact_effect`. On a
## bullet-proof Hurtbox (the turtle, D-29) it breaks with `spark_effect` and does no damage.
## Effects go into the `effects` container (TDD 5.9).
##
## A bullet moves several pixels a tick, so it is already inside the terrain when it touches it.
## The impact is put on the surface the bullet crossed, found with a ray along its last step.

var speed: float = 600.0
var damage: int = 1
## Set by the weapon before the bullet enters the tree. True for a Frenzy bullet.
var frenzy: bool = false
## Set by the weapon before the bullet enters the tree. Size of the picture and the hitbox, always
## together, so a bigger picture never lies about the reach (D-35).
var size_scale: float = 1.0
## Set by the weapon before the bullet enters the tree. How many enemies the bullet can pass
## through before it is spent (Piercing rounds, GDD 3.9). 0 = the bullet stops at the first thing.
var pierce: int = 0

## Effect where the bullet breaks on a wall or the floor.
@export var impact_effect: PackedScene = preload("res://scenes/fx/bullet_impact.tscn")
## Effect where the bullet breaks on a bullet-proof enemy: the turtle's shell (D-29).
@export var spark_effect: PackedScene = preload("res://scenes/fx/shell_spark.tscn")

@onready var _notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	if not is_equal_approx(size_scale, 1.0):
		_apply_size_scale()
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)
	_notifier.screen_exited.connect(queue_free)


## Makes the picture, the hitbox and the on-screen area bigger. The shape is shared by every bullet
## of the scene, so this bullet gets its own copy.
func _apply_size_scale() -> void:
	(get_node("Sprite") as Sprite2D).scale *= size_scale
	var box: RectangleShape2D = _shape.shape.duplicate() as RectangleShape2D
	box.size *= size_scale
	_shape.shape = box
	_notifier.rect = Rect2(_notifier.rect.position * size_scale, _notifier.rect.size * size_scale)


func _physics_process(delta: float) -> void:
	position.y += speed * delta


func _on_hit(target: Node2D) -> void:
	if is_queued_for_deletion():
		return
	var hurtbox: Hurtbox = target as Hurtbox
	if hurtbox != null and hurtbox.bullet_proof:
		# D-29: the bullet breaks on the shell, piercing or not, and the enemy takes nothing.
		Effects.spawn(self, spark_effect, global_position)
		queue_free()
		return
	if target.has_method("take_hit"):
		target.call("take_hit", damage)
	else:
		# The terrain: enemies and blocks show their own effects when hit.
		Effects.spawn(self, impact_effect, _surface_point(target))
	# Only enemies (Hurtbox, an Area2D) can be passed through. Blocks and walls are bodies: they
	# always stop the bullet.
	if pierce > 0 and target is Area2D:
		pierce -= 1
		return
	queue_free()



## The point where the bullet's front crossed into `target` during its last step. Falls back to the
## bullet's position when the ray finds no surface of `target` (it started inside, or no shape).
func _surface_point(target: Node2D) -> Vector2:
	var half_height: float = _shape.shape.get_rect().size.y * 0.5
	var step: float = speed * get_physics_process_delta_time()
	var from: Vector2 = global_position - Vector2(0.0, step + half_height)
	var to: Vector2 = global_position + Vector2(0.0, half_height)
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, to, collision_mask)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit["collider"] != target:
		return global_position
	return Vector2(global_position.x, (hit["position"] as Vector2).y)
