extends TestCase
## VS-32: the ammo column of the HUD (TDD 4.2). Its height is fixed and split by the magazine size.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/hud.tscn")


func _spawn() -> AmmoGauge:
	var hud: Hud = HUD_SCENE.instantiate() as Hud
	add_child(hud)
	var gauge: AmmoGauge = hud.get_node("AmmoGauge") as AmmoGauge
	gauge.set_process(false)
	return gauge


func test_every_bullet_has_the_same_height() -> void:
	var gauge: AmmoGauge = _spawn()
	for maximum: int in [8, 9, 12]:
		gauge.set_ammo(maximum, maximum)
		check_eq(gauge.fill_top(maximum), 0, "full reaches the top")
		check_eq(gauge.fill_top(0), AmmoGauge.FILL_HEIGHT, "empty is at the bottom")
		var bullet: int = AmmoGauge.FILL_HEIGHT / maximum
		for count: int in maximum:
			check_eq(gauge.fill_top(count) - gauge.fill_top(count + 1), bullet, "bullet %d of %d" % [count, maximum])


func test_the_first_value_plays_no_effect() -> void:
	var gauge: AmmoGauge = _spawn()
	gauge.set_ammo(8, 8)
	check(not gauge.is_bursting() and not gauge.is_flashing(), "a new run starts calm")


func test_a_shot_bursts_and_a_reload_flashes() -> void:
	var gauge: AmmoGauge = _spawn()
	gauge.set_ammo(8, 8)
	gauge.set_ammo(7, 8)
	check(gauge.is_bursting(), "the spent bullet bursts")
	check(not gauge.is_flashing(), "a shot does not flash")
	gauge._process(1.0)
	check(not gauge.is_bursting(), "the burst ends")
	gauge.set_ammo(8, 8)
	check(gauge.is_flashing(), "a reload flashes")
	check(not gauge.is_bursting(), "and nothing bursts")
	gauge._process(1.0)
	check(not gauge.is_flashing(), "the flash ends")


func test_a_bigger_magazine_plays_no_effect() -> void:
	var gauge: AmmoGauge = _spawn()
	gauge.set_ammo(8, 8)
	gauge.set_ammo(9, 9)
	check(not gauge.is_bursting() and not gauge.is_flashing(), "buying a magazine is not a reload")


func test_the_number_turns_red_when_empty() -> void:
	var gauge: AmmoGauge = _spawn()
	gauge.set_ammo(0, 8)
	var count: Label = gauge.get_node("Count") as Label
	check_eq(count.text, "0", "the number is shown")
	check_eq(count.get_theme_color(&"font_color"), AmmoGauge.EMPTY_COLOR, "red at 0")
	gauge.set_ammo(1, 8)
	check(count.get_theme_color(&"font_color") != AmmoGauge.EMPTY_COLOR, "normal again")
