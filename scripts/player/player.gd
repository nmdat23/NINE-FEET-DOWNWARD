class_name Player
extends CharacterBody2D
## The cat in its mech suit. Public API: the signals and public methods below.
##
## One button (action `jump`, D-14): on the floor it jumps, in the air it
## fires while held, but only after a press that started in the air. Standing still next to
## a power-up room or shop, it opens that room's panel instead (D-26).
## Touching down is always safe (D-13): it only refills ammo.
## With no ammo, the held button brakes a little instead, at most once per dry_brake_cooldown (D-16).
##
## Only this script writes `velocity`. Other nodes change it through the
## public methods below (apply_recoil, bounce, take_damage, die).

signal landed(impact_speed: float)
signal shot_fired
## Emitted when an in-air press with no ammo brakes instead of firing (D-16).
signal dry_braked
signal ammo_changed(current: int, maximum: int)
## The button was pressed while the cat stands still on the ground next to a room or shop (D-26).
## The room that registered with enter_interact_zone() opens its panel; the cat does not jump.
signal interact_requested
signal died(cause: StringName)

## A stomp up to this many physics frames after a floor landing still counts
## as coming down: move_and_slide() has already zeroed velocity.y by then.
## One frame of slack because Area2D overlaps update one frame late.
const LANDING_MERGE_FRAMES: int = 1

@export var tuning: PlayerTuning
## Blinks per second while invulnerable after a hit (readable damage reaction, GDD 3.6, D-33).
@export var hurt_blink_hz: float = 20.0
## When false, disables in-air firing, dry brake, and jet brake (e.g. on the main menu).
@export var can_fire: bool = true
## Sound when the cat loses health, also for the hit that kills (TDD 2.5). Null = silent.
@export var hurt_sound: AudioStream = preload("res://assets/audio/sfx/hurt.mp3")

var is_dead: bool = false
## Time of the latest hit, msec. The blink counts from it, so the cat shows on the first frames.
var _hurt_at_msec: int = 0
## Way the current hit knocks the cat (-1, 0 or 1), set only while take_damage() runs.
var _knock_direction: float = 0.0
## Vertical speed just before the latest move_and_slide(). Read only from outside.
var last_fall_speed: float = 0.0
var _last_landing_speed: float = 0.0
var _last_landing_frame: int = -100
## True while the held button may fire: set by a press made in the air (D-14).
var _fire_armed: bool = false
## True while letting go of the button still cuts the current jump or bounce (D-14).
var _jump_cuttable: bool = false
## Seconds until the next dry brake is allowed (D-16).
var _dry_brake_cooldown_left: float = 0.0
## True once the jet brake has kicked the cat up in this fall. Landing and bounces give it back,
## so tapping the button cannot climb forever (GDD 3.9, proposed).
var _jet_kick_used: bool = false
## How many rooms or shops the cat is next to. While above 0, the button can open a panel (D-26).
var _interact_zones: int = 0

## Read only from outside. Deal damage through take_damage().
@onready var health: HealthComponent = $Health
@onready var _visual: PlayerVisual = $Visual
@onready var _weapon: WeaponMount = $WeaponMount
## Plays the cat's own sound effects on the `SFX` bus (TDD 2.5), see `play_sfx()`.
var _sfx_player: AudioStreamPlayer


func _ready() -> void:
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = &"SFX"
	_sfx_player.max_polyphony = 4
	add_child(_sfx_player)
	_weapon.fired.connect(_on_weapon_fired)
	_weapon.ammo_changed.connect(_on_weapon_ammo_changed)
	health.health_changed.connect(_on_health_changed)
	health.damaged.connect(_on_health_damaged)
	health.died.connect(_on_health_died)


func _process(_delta: float) -> void:
	_update_hurt_blink()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_dry_brake_cooldown_left = maxf(_dry_brake_cooldown_left - delta, 0.0)

	var was_on_floor: bool = is_on_floor()
	_apply_horizontal(delta, was_on_floor)

	if not was_on_floor:
		velocity.y += tuning.gravity * delta

	_apply_action_button(was_on_floor, delta)

	velocity.y = minf(velocity.y, tuning.max_fall_speed)

	# Must be read BEFORE move_and_slide(): it zeroes velocity.y on landing (TDD 6.1).
	last_fall_speed = velocity.y
	move_and_slide()

	if not was_on_floor and is_on_floor():
		_last_landing_speed = last_fall_speed
		_last_landing_frame = Engine.get_physics_frames()
		_fire_armed = false
		_jump_cuttable = false
		_dry_brake_cooldown_left = 0.0
		_jet_kick_used = false
		landed.emit(last_fall_speed)
		_visual.play_land(last_fall_speed)
		_weapon.refill()
		_drill_stomp()
	_visual.update_pose(is_on_floor(), absf(velocity.x) / tuning.run_speed, velocity.y)


## Drill stomp (extra upgrade): landing on a breakable block breaks it. The block still held the
## cat up this frame, so she lands normally and then falls through the hole.
func _drill_stomp() -> void:
	if not RunState.has_upgrade(&"drill_stomp"):
		return
	for i: int in get_slide_collision_count():
		var block: Breakable = get_slide_collision(i).get_collider() as Breakable
		if block != null:
			# Deferred: the block frees itself when it breaks, and that must not happen before
			# its GemDropper has queued the gems. Called here, in the middle of the physics tick, the
			# free would win.
			block.take_hit.call_deferred(RunState.drill_stomp_damage)


## The weapon's stats resource. game.gd reads it to give RunState the base to copy.
func weapon_data() -> WeaponData:
	return _weapon.data


## Switches to this run's copies of the movement tuning and the weapon stats (TDD 8).
## game.gd calls it once per run, right after `run_started`.
func use_run_data(run_tuning: PlayerTuning, run_weapon: WeaponData) -> void:
	tuning = run_tuning
	_weapon.set_data(run_weapon)


## Pushes the player up by `force` px/s without ever rising faster than `max_rise`.
func apply_recoil(force: float, max_rise: float) -> void:
	velocity.y = recoil_velocity(velocity.y, force, max_rise)
	_jump_cuttable = false


## Plays a sound effect of the cat on the `SFX` bus. Up to 4 overlap. A null stream is silent.
## Things that die at once (a stomped enemy) call this instead of playing their own sound.
func play_sfx(stream: AudioStream) -> void:
	if stream == null:
		return
	_sfx_player.stream = stream
	_sfx_player.play()


## True while a sound played through `play_sfx()` is still playing.
func is_sfx_playing() -> bool:
	return _sfx_player != null and _sfx_player.playing


## Sets an upward speed after stomping an enemy. Not limited by the recoil cap.
## Works like a jump (D-06): letting go cuts it, and firing needs a new press. The cat tumbles.
func bounce(force: float) -> void:
	if is_dead:
		return
	velocity.y = -force * tuning.bounce_scale
	# A stomp rolls the cat the way it moves, like a hit does (D-33).
	_visual.play_tumble(signf(velocity.x))
	_jump_cuttable = true
	_fire_armed = false
	_jet_kick_used = false


## Knocks the player up after landing on spikes (D-17). Unlike bounce(),
## letting go never cuts it. Firing still needs a new press.
func hurt_bounce(force: float) -> void:
	if is_dead:
		return
	velocity.y = -force
	_jump_cuttable = false
	_fire_armed = false
	_jet_kick_used = false


## A power-up room or shop calls this when the cat steps next to it, and exit_interact_zone()
## when it leaves. Counted, so two rooms side by side cannot cancel each other.
func enter_interact_zone() -> void:
	_interact_zones += 1


func exit_interact_zone() -> void:
	_interact_zones = maxi(_interact_zones - 1, 0)


## True when a button press would open a panel instead of jumping (D-26): next to a room or shop,
## on the ground and standing still.
func can_interact() -> bool:
	return not is_dead and _interact_zones > 0 and is_on_floor() \
			and absf(velocity.x) <= tuning.interact_max_speed


func refill_ammo() -> void:
	_weapon.refill()


## Downward speed to judge a stomp with. A rising player is never stomping,
## so this is negative while going up (e.g. right after a bounce). A floor
## landing in this frame or the previous one has already zeroed velocity.y,
## so its touchdown speed is used instead (stomp and landing in the same moment).
func stomp_speed() -> float:
	# Already rising (jumped or bounced since touching down): never a stomp.
	if velocity.y < 0.0 or last_fall_speed < 0.0:
		return minf(velocity.y, last_fall_speed)
	if Engine.get_physics_frames() - _last_landing_frame <= LANDING_MERGE_FRAMES:
		return maxf(_last_landing_speed, last_fall_speed)
	return last_fall_speed


## Deals damage through Health. Returns false if the player is dead or invulnerable.
## `source` is where the hit came from: a hit that does not kill pushes the cat away from it and
## knocks it up (D-33). Leave it out when the caller moves the cat itself (spikes).
func take_damage(amount: int, source: Vector2 = Vector2.INF) -> bool:
	if is_dead:
		return false
	_knock_direction = signf(global_position.x - source.x) if source.is_finite() else 0.0
	var applied: bool = health.take_damage(amount)
	if applied and not is_dead and source.is_finite():
		velocity.x = _knock_direction * tuning.hurt_knockback
		hurt_bounce(tuning.hurt_hop)
	_knock_direction = 0.0
	return applied


## Marks the player dead and emits `died`. Safe to call more than once.
## The player only reports its death; game.gd ends the run (TDD 2.4).
func die(cause: StringName) -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	_visual.show_dead()
	died.emit(cause)


## Vertical speed after one shot of recoil. Positive y is down.
## Never rises faster than max_rise, and never cancels an existing faster rise (e.g. a jump).
static func recoil_velocity(vy: float, recoil: float, max_rise: float) -> float:
	return maxf(vy - recoil, minf(vy, -max_rise))


## The one button (D-14). Jumps on the floor. In the air: cuts a rising
## jump or bounce when let go, and fires while held after an in-air press.
func _apply_action_button(on_floor: bool, delta: float) -> void:
	var pressed: bool = Input.is_action_just_pressed("jump")
	var held: bool = Input.is_action_pressed("jump")
	if on_floor:
		_fire_armed = false
		# ChoicePanel.close() calls Input.action_release(&"jump"), which clears `held`
		# immediately but leaves is_action_just_pressed() true for the rest of this physics frame.
		if pressed and held:
			if can_interact():
				interact_requested.emit()
			else:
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
	if not can_fire:
		_fire_armed = false
		return
	if _fire_armed and (held or pressed):
		if _weapon.is_empty():
			if RunState.has_upgrade(&"jet_brake"):
				_jet_brake(delta)
			else:
				_try_dry_brake()
		else:
			# On success the weapon emits `fired`, which applies recoil right away.
			_weapon.try_fire(velocity.y)


## Out of ammo (D-16): a small recoil-like push, at most once per cooldown.
func _try_dry_brake() -> void:
	if _dry_brake_cooldown_left > 0.0:
		return
	_dry_brake_cooldown_left = tuning.dry_brake_cooldown
	apply_recoil(tuning.dry_brake, tuning.dry_brake_max_rise)
	dry_braked.emit()


## Jet brake upgrade: with no ammo the held button works like a jetpack, instead of the small
## repeated dry brake (GDD 3.9, D-16). The first time in a fall it kicks the cat up a short way
## (`jet_brake_lift_speed`). After that it slows the fall down to `jet_brake_fall_speed` and the cat
## floats down at that speed: it never hovers, and it does not rise again until it lands or bounces.
func _jet_brake(delta: float) -> void:
	if not _jet_kick_used:
		_jet_kick_used = true
		velocity.y = minf(velocity.y, -tuning.jet_brake_lift_speed)
		_jump_cuttable = false
		return
	if velocity.y <= tuning.jet_brake_fall_speed:
		return
	velocity.y = maxf(velocity.y - tuning.jet_brake_decel * delta, tuning.jet_brake_fall_speed)
	_jump_cuttable = false


func _apply_horizontal(delta: float, on_floor: bool) -> void:
	var direction: float = Input.get_axis("move_left", "move_right")
	_visual.face(direction)
	var target_speed: float = direction * tuning.run_speed
	var accel: float = tuning.air_accel
	if on_floor:
		accel = tuning.ground_accel if direction != 0.0 else tuning.ground_decel
	velocity.x = move_toward(velocity.x, target_speed, accel * delta)


func _update_hurt_blink() -> void:
	if is_dead or not health.is_invulnerable():
		_visual.blink(true)
		return
	var since_hit: float = (Time.get_ticks_msec() - _hurt_at_msec) / 1000.0
	var phase: float = fmod(since_hit * hurt_blink_hz, 1.0)
	_visual.blink(phase < 0.5)


func _on_weapon_fired(recoil: float, max_rise: float) -> void:
	apply_recoil(recoil, max_rise)
	# The press that fires the last bullet never also dry-brakes (D-16):
	# braking needs a new press once the gun is empty.
	if _weapon.is_empty():
		_fire_armed = false
	_visual.play_shoot()
	shot_fired.emit()


func _on_weapon_ammo_changed(current: int, maximum: int) -> void:
	ammo_changed.emit(current, maximum)


func _on_health_changed(current: int, maximum: int) -> void:
	Events.player_health_changed.emit(current, maximum)


## A hit that does not kill shows the hurt pose and the burst (D-33), and starts the Slow moment
## if the run has the upgrade (GDD 3.9).
func _on_health_damaged(_amount: int) -> void:
	_hurt_at_msec = Time.get_ticks_msec()
	# Also for the hit that kills. Its own player (OneShotSfx), so it never cuts another sound.
	OneShotSfx.play(get_tree(), hurt_sound, 0.03)
	if not health.is_dead():
		_visual.play_hurt(_knock_direction)
		RunState.start_slow_moment()


func _on_health_died() -> void:
	die(&"health")
