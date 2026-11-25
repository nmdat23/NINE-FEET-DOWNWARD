class_name Player
extends CharacterBody2D
## The cat in its mech suit. Public API: the signals and public methods below.
##
## One button (action `jump`, spec 3.1): on the floor it jumps, in the air it
## fires while held, but only after a press that started in the air.
##
## Only this script writes `velocity`. Other nodes change it through the
## public methods below (apply_recoil, bounce, take_damage, die).

signal landed(impact_speed: float)
signal shot_fired
signal ammo_changed(current: int, maximum: int)
signal died(cause: StringName)

const DEAD_COLOR: Color = Color(0.45, 0.45, 0.45, 1.0)
## Blinks per second while invulnerable after a hit (readable damage reaction, GDD 3.6).
const HURT_BLINK_HZ: float = 10.0
## Impacts at most this many physics frames apart count as one: a stomp and a
## floor landing in the same moment are judged once.
## One frame of slack because Area2D overlaps update one frame late.
const IMPACT_MERGE_FRAMES: int = 1

@export var tuning: PlayerTuning

var is_dead: bool = false
## Vertical speed just before the latest move_and_slide(). Read only from outside.
var last_fall_speed: float = 0.0
var _last_landing_speed: float = 0.0
var _last_landing_frame: int = -100
var _impact_frame: int = -100
var _impact_result: LandingCheck.Result = LandingCheck.Result.SAFE
## True while the held button may fire: set by a press made in the air (spec 3.1).
var _fire_armed: bool = false
## True while letting go of the button still cuts the current jump or bounce (spec 3.2).
var _jump_cuttable: bool = false
## Whether the button was held on the previous physics frame (press edge detection).
var _was_held: bool = false

## Read only from outside. Deal damage through take_damage().
@onready var health: HealthComponent = $Health
@onready var _placeholder: Polygon2D = $Placeholder
@onready var _weapon: WeaponMount = $WeaponMount
@onready var _landing: LandingCheck = $LandingCheck
@onready var _danger: DangerIndicator = $DangerIndicator


func _ready() -> void:
	# A button already held at spawn is not a new press.
	_was_held = Input.is_action_pressed("jump")
	_weapon.fired.connect(_on_weapon_fired)
	_weapon.ammo_changed.connect(_on_weapon_ammo_changed)
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_health_died)


func _process(_delta: float) -> void:
	_update_hurt_blink()


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	var was_on_floor: bool = is_on_floor()
	_apply_horizontal(delta, was_on_floor)

	if not was_on_floor:
		velocity.y += tuning.gravity * delta

	_apply_action_button(was_on_floor)

	velocity.y = minf(velocity.y, tuning.max_fall_speed)

	# Must be read BEFORE move_and_slide(): it zeroes velocity.y on landing (TDD 6.1).
	last_fall_speed = velocity.y
	move_and_slide()

	if not was_on_floor and is_on_floor():
		_last_landing_speed = last_fall_speed
		_last_landing_frame = Engine.get_physics_frames()
		_fire_armed = false
		_jump_cuttable = false
		landed.emit(last_fall_speed)
		resolve_impact(last_fall_speed)
		if not is_dead:
			_weapon.refill()

	_update_danger_indicator()


## Pushes the player up by `force` px/s without ever rising faster than `max_rise`.
func apply_recoil(force: float, max_rise: float) -> void:
	velocity.y = recoil_velocity(velocity.y, force, max_rise)
	_jump_cuttable = false


## Sets an upward speed after stomping an enemy. Not limited by the recoil cap.
## Works like a jump (spec 3.5): letting go cuts it, and firing needs a new press.
func bounce(force: float) -> void:
	if is_dead:
		return
	velocity.y = -force
	_jump_cuttable = true
	_fire_armed = false


func refill_ammo() -> void:
	_weapon.refill()


## Judges a touchdown (floor landing or stomp, D-06) and applies the result:
## HURT costs health, LETHAL ends the run. Impacts within IMPACT_MERGE_FRAMES
## of the first one only apply the part that is worse than what was applied.
func resolve_impact(speed: float) -> LandingCheck.Result:
	var result: LandingCheck.Result = _landing.evaluate_impact(speed)
	var frame: int = Engine.get_physics_frames()
	var applied: LandingCheck.Result = LandingCheck.Result.SAFE
	if frame - _impact_frame <= IMPACT_MERGE_FRAMES:
		applied = _impact_result
	if result <= applied:
		return applied
	_impact_frame = frame
	_impact_result = result
	if is_dead:
		return result
	if result == LandingCheck.Result.LETHAL:
		die(&"critical_landing")
	elif applied == LandingCheck.Result.SAFE:
		health.take_damage(_landing.rules.hurt_damage)
	return result


## Downward speed to judge a stomp with. A floor landing in this frame or the
## previous one has already zeroed velocity.y, so its touchdown speed is used
## instead (stomp and landing in the same moment).
func stomp_speed() -> float:
	if Engine.get_physics_frames() - _last_landing_frame <= IMPACT_MERGE_FRAMES:
		return maxf(_last_landing_speed, last_fall_speed)
	return last_fall_speed


## Deals damage through Health. Returns false if the player is dead or invulnerable.
func take_damage(amount: int) -> bool:
	if is_dead:
		return false
	return health.take_damage(amount)


## Ends the run for this player. Safe to call more than once.
func die(cause: StringName) -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	_placeholder.color = DEAD_COLOR
	_placeholder.visible = true
	_danger.set_level(LandingCheck.Result.SAFE)
	died.emit(cause)
	Events.run_ended.emit(cause)


## Vertical speed after one shot of recoil. Positive y is down.
## Never rises faster than max_rise, and never cancels an existing faster rise (e.g. a jump).
static func recoil_velocity(vy: float, recoil: float, max_rise: float) -> float:
	return maxf(vy - recoil, minf(vy, -max_rise))


## The one button (spec 3.1, 3.2). Jumps on the floor. In the air: cuts a rising
## jump or bounce when let go, and fires while held after an in-air press.
func _apply_action_button(on_floor: bool) -> void:
	var held: bool = Input.is_action_pressed("jump")
	# Rising edge of the held state. is_action_just_pressed reports a press injected
	# by script (Input.action_press) one physics frame late, which would land after
	# a bounce or recoil that the press preceded.
	var pressed: bool = held and not _was_held
	_was_held = held
	if on_floor:
		_fire_armed = false
		if pressed:
			velocity.y = -tuning.jump_velocity
			_jump_cuttable = true
		return
	if pressed:
		_fire_armed = true
	elif not held:
		_fire_armed = false
	if _jump_cuttable:
		if velocity.y >= 0.0:
			_jump_cuttable = false
		elif not held:
			velocity.y *= tuning.jump_cut
			_jump_cuttable = false
	if _fire_armed and held:
		# On success the weapon emits `fired`, which applies recoil right away.
		_weapon.try_fire(velocity.y)


func _apply_horizontal(delta: float, on_floor: bool) -> void:
	var direction: float = Input.get_axis("move_left", "move_right")
	var target_speed: float = direction * tuning.run_speed
	var accel: float = tuning.air_accel
	if on_floor:
		accel = tuning.ground_accel if direction != 0.0 else tuning.ground_decel
	velocity.x = move_toward(velocity.x, target_speed, accel * delta)


func _update_hurt_blink() -> void:
	if is_dead or not health.is_invulnerable():
		_placeholder.visible = true
		return
	var phase: float = fmod(Time.get_ticks_msec() / 1000.0 * HURT_BLINK_HZ, 1.0)
	_placeholder.visible = phase < 0.5


func _update_danger_indicator() -> void:
	if is_dead or is_on_floor():
		_danger.set_level(LandingCheck.Result.SAFE)
	else:
		_danger.set_level(_landing.evaluate_impact(velocity.y))


func _on_weapon_fired(recoil: float, max_rise: float) -> void:
	apply_recoil(recoil, max_rise)
	shot_fired.emit()


func _on_weapon_ammo_changed(current: int, maximum: int) -> void:
	ammo_changed.emit(current, maximum)


func _on_health_changed(current: int, maximum: int) -> void:
	Events.player_health_changed.emit(current, maximum)


func _on_health_died() -> void:
	die(&"health")
