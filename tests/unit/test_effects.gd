extends TestCase
## Effects (TDD 5.9): one-shot effects, debris and the turtle's shell go into the `effects`
## container and free themselves.

const FLASH: PackedScene = preload("res://scenes/fx/death_flash.tscn")
const SMOKE: PackedScene = preload("res://scenes/fx/death_smoke.tscn")
const IMPACT: PackedScene = preload("res://scenes/fx/bullet_impact.tscn")
const SPARK: PackedScene = preload("res://scenes/fx/shell_spark.tscn")
const DEBRIS: PackedScene = preload("res://scenes/fx/debris.tscn")
const SHELL: PackedScene = preload("res://scenes/fx/turtle_shell.tscn")
const GEM_GET: PackedScene = preload("res://scenes/fx/gem_get.tscn")


func test_spawn_puts_the_effect_in_the_container_at_the_point() -> void:
	var container: Node2D = add_container(Groups.EFFECTS)
	var effect: Node2D = Effects.spawn(self, FLASH, Vector2(40, 60))
	check(effect != null, "an effect is spawned")
	check_eq(effect.get_parent(), container, "the effect is in the effects container")
	check_eq(effect.global_position, Vector2(40, 60), "the effect is at the point")


func test_spawn_without_a_container_spawns_nothing_and_logs_no_error() -> void:
	check(Effects.spawn(self, FLASH, Vector2.ZERO) == null, "no container: nothing is spawned")


func test_spawn_of_no_scene_spawns_nothing() -> void:
	var container: Node2D = add_container(Groups.EFFECTS)
	check(Effects.spawn(self, null, Vector2.ZERO) == null, "a null scene spawns nothing")
	check_eq(container.get_child_count(), 0, "the container stays empty")


func test_one_shot_effects_play_once_and_free_themselves() -> void:
	add_container(Groups.EFFECTS)
	for scene: PackedScene in [FLASH, SMOKE, IMPACT, SPARK, GEM_GET]:
		var effect: AnimatedSprite2D = Effects.spawn(self, scene, Vector2.ZERO) as AnimatedSprite2D
		check(effect is OneShotEffect, "%s is a OneShotEffect" % scene.resource_path)
		check(effect.is_playing(), "%s plays at once" % scene.resource_path)
		check(not effect.sprite_frames.get_animation_loop(effect.animation),
				"%s does not loop" % scene.resource_path)
		var frames: int = effect.sprite_frames.get_frame_count(effect.animation)
		check(frames > 0, "%s has frames" % scene.resource_path)
		effect.animation_finished.emit()
		await get_tree().process_frame
		check(not is_instance_valid(effect), "%s frees itself when it ends" % scene.resource_path)


func test_effect_frame_counts_match_the_art() -> void:
	add_container(Groups.EFFECTS)
	var expected: Dictionary[PackedScene, int] = {FLASH: 3, SMOKE: 8, IMPACT: 6, SPARK: 5, GEM_GET: 4}
	for scene: PackedScene in expected:
		var effect: AnimatedSprite2D = Effects.spawn(self, scene, Vector2.ZERO) as AnimatedSprite2D
		check_eq(effect.sprite_frames.get_frame_count(effect.animation), expected[scene],
				"%s frames" % scene.resource_path)


func test_debris_flies_up_then_falls_and_frees_itself() -> void:
	add_container(Groups.EFFECTS)
	var piece: DebrisPiece = Effects.spawn(self, DEBRIS, Vector2(100, 100)) as DebrisPiece
	check(piece != null, "debris is a DebrisPiece")
	check(piece.velocity.y < 0.0, "debris starts moving up, vy = %f" % piece.velocity.y)
	var start_vy: float = piece.velocity.y
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(piece.velocity.y > start_vy, "gravity pulls the debris down")
	piece.lifetime = 0.0
	await get_tree().physics_frame
	await get_tree().process_frame
	check(not is_instance_valid(piece), "debris frees itself after its lifetime")


func test_the_shell_is_only_a_picture() -> void:
	add_container(Groups.EFFECTS)
	var shell: FadingCorpse = Effects.spawn(self, SHELL, Vector2.ZERO) as FadingCorpse
	check(shell != null, "the shell is a FadingCorpse")
	for child: Node in shell.get_children():
		check(not (child is CollisionObject2D), "the shell has no collision (%s)" % child.name)
	check(shell.z_index < 0, "the shell is drawn under the cat and the enemies")


func test_the_shell_stays_then_fades_out_and_frees_itself() -> void:
	add_container(Groups.EFFECTS)
	var shell: FadingCorpse = SHELL.instantiate() as FadingCorpse
	shell.hold_time = 0.05
	shell.fade_time = 0.05
	get_tree().get_first_node_in_group(Groups.EFFECTS).add_child(shell)
	check_eq(shell.modulate.a, 1.0, "the shell starts fully shown")
	await get_tree().create_timer(0.08).timeout
	check(is_instance_valid(shell) and shell.modulate.a < 1.0 and shell.modulate.a > 0.0,
			"the shell is fading")
	await get_tree().create_timer(0.1).timeout
	check(not is_instance_valid(shell), "the shell frees itself once faded")
