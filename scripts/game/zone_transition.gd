class_name ZoneTransition
extends CanvasLayer
## Free-fall transition cutscene between biome zones (scenes/game/zone_transition.tscn).
##
## Runs with PROCESS_MODE_ALWAYS so scrolling walls, wind streaks, and the falling cat keep
## animating while ChoicePanel pauses the SceneTree (GDD D-26).
## Does not load the next zone itself: emits `transition_finished` when done.

## Emitted once after the fall animation and optional upgrade selection finish.
signal transition_finished

const TILE_SIZE: int = 16
const WELL_WIDTH: float = 224.0
const WELL_HEIGHT: float = 360.0
## 4x5 biome atlas layout (TDD 7): row 1 has solid rock above/below.
## Col 2 is open on the right (inner left well wall); col 0 is open on the left (inner right wall).
const LEFT_WALL_REGION: Rect2 = Rect2(32.0, 16.0, 16.0, 16.0)
const RIGHT_WALL_REGION: Rect2 = Rect2(0.0, 16.0, 16.0, 16.0)
const FALLBACK_WALL_COLOR: Color = Color("1c1926")
const STREAK_COLOR: Color = Color("6e6a7c", 0.45)

## Default atlas used when previewing this scene standalone (F6).
@export var tileset_atlas: Texture2D
## Upgrade pool drawn from during the transition (resources/upgrades/upgrade_pool.tres).
@export var upgrade_pool: UpgradePool
## Base number of upgrades offered before RunState.extra_choices (GDD 3.9).
@export var base_choice_count: int = 3
## Title shown on ChoicePanel during zone transition (English, GDD D-25).
@export var choice_title: String = "Choose an upgrade"
## Biome number prefix used in the zone header (e.g. 1 -> "ZONE 1-2").
@export var biome_index: int = 1

## Scroll speed while falling freely, px/s.
@export var fall_scroll_speed: float = 260.0
## Scroll speed while ChoicePanel is open so the fall feels gentle and readable, px/s.
@export var choice_scroll_speed: float = 110.0
## Duration of free-fall before opening ChoicePanel, s.
@export var intro_fall_duration: float = 0.9
## Duration of free-fall after picking an upgrade (or when skipping choice), s.
@export var outro_fall_duration: float = 0.7
## Cat Y position during free-fall inside the 224x360 well, px.
@export var cat_center_y: float = 156.0
## Cat Y position while ChoicePanel is open (shifted above the choice band at y = 108..244), px.
@export var cat_choice_y: float = 76.0
## Subtle vertical float amplitude while falling, px.
@export var cat_bob_amplitude: float = 3.0
## Bobbing speed, rad/s.
@export var cat_bob_speed: float = 4.0
## Number of vertical wind streaks drawn inside the shaft.
@export var streak_count: int = 14
## Multiplier applied to scroll speed for wind streaks (parallax).
@export var streak_speed_multiplier: float = 1.9
## Fallback delay when previewing standalone (F6) before reloading, s.
@export var standalone_reload_delay: float = 0.4
## Sound of taking an upgrade, the same as in a power-up room (TDD 2.5). Null = silent.
@export var take_sound: AudioStream = preload("res://assets/audio/sfx/upgrade.mp3")

var _active_atlas: Texture2D = null
var _scroll_y: float = 0.0
var _current_speed: float = 0.0
var _target_speed: float = 0.0
var _bob_time: float = 0.0
var _cat_base_y: float = 156.0
var _cat_tween: Tween = null
var _playing: bool = false
var _streaks: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _active_panel: ChoicePanel = null
var _offered_upgrades: Array[UpgradeData] = []
var _choice_done: bool = false
var _chosen_index: int = -1

@onready var _shaft_layer: Node2D = $WellClip/ShaftLayer
@onready var _player_sprite: AnimatedSprite2D = $WellClip/PlayerSprite
@onready var _zone_label: Label = $WellClip/ZoneLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_active_atlas = tileset_atlas
	_current_speed = fall_scroll_speed
	_target_speed = fall_scroll_speed
	_cat_base_y = cat_center_y
	_init_streaks()
	_shaft_layer.draw.connect(_on_shaft_layer_draw)
	_start_fall_animation()
	_player_sprite.position = Vector2(WELL_WIDTH * 0.5, _cat_base_y)

	# Standalone F6 preview.
	if get_tree().current_scene == self:
		setup(2, tileset_atlas)
		play(true)
		await transition_finished
		await get_tree().create_timer(standalone_reload_delay, true).timeout
		if is_inside_tree():
			get_tree().reload_current_scene()


func _process(delta: float) -> void:
	_current_speed = move_toward(_current_speed, _target_speed, 500.0 * delta)
	_scroll_y = fposmod(_scroll_y + _current_speed * delta, float(TILE_SIZE))
	_update_streaks(delta)

	_bob_time += delta * cat_bob_speed
	_player_sprite.position = Vector2(
		roundf(WELL_WIDTH * 0.5),
		roundf(_cat_base_y + sin(_bob_time) * cat_bob_amplitude)
	)
	_shaft_layer.queue_redraw()


func _exit_tree() -> void:
	_kill_cat_tween()
	_disconnect_panel()


## Configures visuals and starts wall scrolling before the fade-in lifts.
func setup(next_zone_index: int, atlas: Texture2D = null) -> void:
	_kill_cat_tween()
	if atlas != null:
		_active_atlas = atlas
	_zone_label.text = "ZONE %d-%d" % [biome_index, next_zone_index]
	_current_speed = fall_scroll_speed
	_target_speed = fall_scroll_speed
	_cat_base_y = cat_center_y
	_start_fall_animation()
	_shaft_layer.queue_redraw()


## Runs the full fall sequence, opens ChoicePanel if requested and available, then emits
## `transition_finished`. Safe to call after the parent fade finishes.
func play(offer_power_up: bool = true) -> void:
	if _playing:
		return
	_playing = true
	_run_sequence.call_deferred(offer_power_up)


func _run_sequence(offer_power_up: bool) -> void:
	if intro_fall_duration > 0.0:
		await get_tree().create_timer(intro_fall_duration, true).timeout
		if not is_inside_tree():
			return

	if offer_power_up:
		await _run_power_up_choice()
		if not is_inside_tree():
			return

	_target_speed = fall_scroll_speed
	_tween_cat_y(cat_center_y, 0.25)
	if outro_fall_duration > 0.0:
		await get_tree().create_timer(outro_fall_duration, true).timeout
		if not is_inside_tree():
			return

	_playing = false
	transition_finished.emit()


func _run_power_up_choice() -> void:
	var upgrades: Array[UpgradeData] = _pick_upgrades()
	if upgrades.is_empty():
		return

	var panel: ChoicePanel = get_tree().get_first_node_in_group(Groups.CHOICE_PANEL) as ChoicePanel
	if panel == null:
		push_error("ZoneTransition: no ChoicePanel found in group '%s'" % Groups.CHOICE_PANEL)
		return
	if panel.is_open:
		push_warning("ZoneTransition: ChoicePanel is already open, skipping upgrade choice")
		return

	_target_speed = choice_scroll_speed
	await _tween_cat_y(cat_choice_y, 0.25)
	if not is_inside_tree():
		return
	if panel.is_open:
		push_warning("ZoneTransition: ChoicePanel opened during transition tween, skipping upgrade choice")
		_target_speed = fall_scroll_speed
		return

	_offered_upgrades = upgrades
	var entries: Array[ChoiceEntry] = []
	for data: UpgradeData in _offered_upgrades:
		entries.append(ChoiceEntry.make(data.display_name, data.description, data.icon))

	_choice_done = false
	_chosen_index = -1
	_active_panel = panel
	_active_panel.chosen.connect(_on_panel_chosen)
	_active_panel.exited.connect(_on_panel_exited)
	_active_panel.open(choice_title, entries, false)

	while not _choice_done and is_inside_tree():
		await get_tree().process_frame

	_disconnect_panel()
	if not is_inside_tree():
		return

	_take_chosen_upgrade()


## Gives the run the upgrade the player chose and plays its sound. A panel that closed with no
## choice, or an upgrade the run already has, makes no sound. Forgets the offer either way.
func _take_chosen_upgrade() -> void:
	if _chosen_index >= 0 and _chosen_index < _offered_upgrades.size():
		if RunState.add_upgrade(_offered_upgrades[_chosen_index]):
			OneShotSfx.play(get_tree(), take_sound, 0.03)
	_offered_upgrades.clear()


func _pick_upgrades() -> Array[UpgradeData]:
	if upgrade_pool == null:
		return []
	var count: int = maxi(base_choice_count + RunState.extra_choices, 0)
	if count == 0:
		return []
	return UpgradePool.pick(upgrade_pool.upgrades, count, _rng, RunState.upgrades)


func _start_fall_animation() -> void:
	if _player_sprite.sprite_frames == null:
		return
	if _player_sprite.sprite_frames.has_animation(&"fall"):
		_player_sprite.play(&"fall")


func _tween_cat_y(target_y: float, duration: float) -> void:
	_kill_cat_tween()
	if duration <= 0.0:
		_cat_base_y = target_y
		return
	var tween: Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(self, "_cat_base_y", target_y, duration) \
		.set_trans(Tween.TRANS_CUBIC) \
		.set_ease(Tween.EASE_OUT)
	_cat_tween = tween
	await tween.finished
	if _cat_tween == tween:
		_cat_tween = null


func _kill_cat_tween() -> void:
	if _cat_tween != null and _cat_tween.is_valid():
		_cat_tween.kill()
	_cat_tween = null


func _init_streaks() -> void:
	_streaks.clear()
	for _i: int in streak_count:
		_streaks.append(_random_streak(true))


func _random_streak(random_y: bool) -> Dictionary:
	return {
		"x": roundf(_rng.randf_range(float(TILE_SIZE + 4), WELL_WIDTH - float(TILE_SIZE + 4))),
		"y": _rng.randf_range(0.0, WELL_HEIGHT) if random_y else _rng.randf_range(WELL_HEIGHT, WELL_HEIGHT + 64.0),
		"len": roundf(_rng.randf_range(10.0, 28.0)),
		"speed_scale": _rng.randf_range(0.75, 1.35),
	}


func _update_streaks(delta: float) -> void:
	for i: int in _streaks.size():
		var streak: Dictionary = _streaks[i]
		var next_y: float = float(streak["y"]) - _current_speed * streak_speed_multiplier * float(streak["speed_scale"]) * delta
		if next_y + float(streak["len"]) < 0.0:
			_streaks[i] = _random_streak(false)
		else:
			streak["y"] = next_y


func _disconnect_panel() -> void:
	if _active_panel == null:
		return
	if _active_panel.chosen.is_connected(_on_panel_chosen):
		_active_panel.chosen.disconnect(_on_panel_chosen)
	if _active_panel.exited.is_connected(_on_panel_exited):
		_active_panel.exited.disconnect(_on_panel_exited)
	_active_panel = null


func _on_shaft_layer_draw() -> void:
	# 1. Wind streaks inside the inner shaft (behind cat, moving upward).
	for streak: Dictionary in _streaks:
		var sx: float = float(streak["x"])
		var sy: float = roundf(float(streak["y"]))
		var slen: float = float(streak["len"])
		_shaft_layer.draw_rect(Rect2(sx, sy, 1.0, slen), STREAK_COLOR)

	# 2. Left and right rock walls wrapping seamlessly every 16 px.
	var offset: float = roundf(_scroll_y)
	var tile_f: float = float(TILE_SIZE)
	var tile_size_vec: Vector2 = Vector2(tile_f, tile_f)
	var right_wall_x: float = WELL_WIDTH - tile_f
	var y: float = -tile_f
	while y <= WELL_HEIGHT + tile_f:
		var draw_y: float = y - offset
		var left_dst: Rect2 = Rect2(Vector2(0.0, draw_y), tile_size_vec)
		var right_dst: Rect2 = Rect2(Vector2(right_wall_x, draw_y), tile_size_vec)
		if _active_atlas != null:
			_shaft_layer.draw_texture_rect_region(_active_atlas, left_dst, LEFT_WALL_REGION)
			_shaft_layer.draw_texture_rect_region(_active_atlas, right_dst, RIGHT_WALL_REGION)
		else:
			_shaft_layer.draw_rect(left_dst, FALLBACK_WALL_COLOR)
			_shaft_layer.draw_rect(right_dst, FALLBACK_WALL_COLOR)
		y += tile_f


func _on_panel_chosen(index: int) -> void:
	_chosen_index = index
	_choice_done = true


func _on_panel_exited() -> void:
	_chosen_index = -1
	_choice_done = true
