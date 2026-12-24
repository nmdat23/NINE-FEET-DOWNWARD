extends TestCase


func _make(max_health: int, invulnerable_time: float) -> HealthComponent:
	var health: HealthComponent = HealthComponent.new()
	health.max_health = max_health
	health.invulnerable_time = invulnerable_time
	add_child(health)
	return health


func test_starts_full() -> void:
	var health: HealthComponent = _make(3, 0.0)
	check_eq(health.current, 3)


func test_damage_reduces_health() -> void:
	var health: HealthComponent = _make(3, 0.0)
	check(health.take_damage(1), "damage should apply")
	check_eq(health.current, 2)


func test_invulnerable_after_hit() -> void:
	var health: HealthComponent = _make(3, 1.0)
	health.take_damage(1)
	check(health.is_invulnerable(), "should be invulnerable right after a hit")
	check(not health.take_damage(1), "second hit during invulnerability should be ignored")
	check_eq(health.current, 2)


func test_invulnerability_wears_off() -> void:
	var health: HealthComponent = _make(3, 0.05)
	health.take_damage(1)
	await get_tree().create_timer(0.15, true, true).timeout
	check(health.take_damage(1), "hit after invulnerability should apply")
	check_eq(health.current, 1)


func test_died_emits_once_at_zero() -> void:
	var health: HealthComponent = _make(2, 0.0)
	var deaths: Array[int] = [0]
	health.died.connect(func() -> void: deaths[0] += 1)
	health.take_damage(5)
	health.take_damage(1)
	check_eq(health.current, 0)
	check_eq(deaths[0], 1)
	check(health.is_dead(), "should report dead")


func test_zero_damage_is_ignored() -> void:
	var health: HealthComponent = _make(3, 0.0)
	check(not health.take_damage(0), "zero damage should not apply")
	check_eq(health.current, 3)


func test_kill_ignores_invulnerability() -> void:
	var health: HealthComponent = _make(3, 1.0)
	var deaths: Array[int] = [0]
	health.died.connect(func() -> void: deaths[0] += 1)
	health.take_damage(1)
	health.kill()
	health.kill()
	check_eq(health.current, 0)
	check_eq(deaths[0], 1, "died emitted once")


func test_invincible_ignores_damage_but_not_kill() -> void:
	var health: HealthComponent = _make(3, 0.0)
	health.invincible = true
	check(not health.take_damage(1), "damage is ignored")
	check_eq(health.current, 3)
	health.kill()
	check(health.is_dead(), "kill() still works")


func test_start_run_sets_the_maximum_and_fills_it() -> void:
	var health: HealthComponent = HealthComponent.new()
	health.max_health = 3
	add_child(health)
	health.take_damage(2)
	health.start_run(5)
	check_eq(health.max_health, 5, "maximum 5")
	check_eq(health.current, 5, "full")
	check(not health.is_invulnerable(), "no invulnerability carried over")
	health.start_run(0)
	check_eq(health.max_health, 1, "never below 1")
