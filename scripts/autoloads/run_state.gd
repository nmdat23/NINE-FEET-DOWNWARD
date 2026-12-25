extends Node
## State of the CURRENT run (autoload: RunState).
##
## Everything here is temporary and is cleared when a new run starts (GDD 3.6, 3.11):
## gems collected this run, the gem streak and Frenzy, and later run upgrades.
## Persistent data (total gems, unlocks, settings) belongs in SaveData, NOT here.
##
## RunState is the only writer of the run's gem count and of the gem streak (TDD 2.4).
## It listens to `Events.gem_collected` and `Events.run_started`. UI listens to its own
## signals, never to `gem_collected`, so it cannot read a value before it was updated.
## Nodes inside game.tscn must not read RunState in `_ready()`: it still holds the
## previous run until `run_started` (TDD 2.4, start-of-run order).
##
## It also holds the run's COPIES of the player's WeaponData and PlayerTuning and the upgrades
## taken (TDD 8): upgrades change only the copies, so the next run starts from the `.tres`
## values again. game.gd gives the copies to the player and the weapon after `run_started`.
##
## The streak timer counts in `_process(delta)`, so it stops while the tree is paused
## (choice panels, D-26) and while HitStop freezes the game (time scale 0). game.gd also holds it
## between zones (`hold_timers`, D-35).

## Emitted after every change of `gems`, including the reset to 0.
signal gems_changed(total: int)
## Emitted after every change of `streak`, including the drop to 0.
signal streak_changed(streak: int)
## Emitted after an upgrade is taken, after the reset that clears them, and when a shop changes a
## stat of the run's copies (`add_max_ammo`). Listeners read the copies again.
signal upgrades_changed

## Gems the player holds now: collecting adds, a shop subtracts (`spend_gems`). The HUD shows it.
## Read only from outside (GDD D-27).
var gems: int = 0
## Gems collected in this run. Only grows. SaveData banks it and Run Results shows it, so buying
## never slows unlocks (GDD D-27). Read only from outside.
var gems_collected: int = 0
## Gems collected in a row without the timer running out (GDD 3.8, D-09). Read only from outside.
var streak: int = 0
## Seconds left before the streak drops to 0. 0 when there is no streak. The HUD reads it every frame.
var streak_time_left: float = 0.0
## True from the gem that reaches the threshold until the streak timer runs out.
var is_frenzy: bool = false
## This run's copy of the player's weapon stats. Upgrades change this, never the `.tres`.
## Null until game.gd has called set_bases() and a run has started.
var weapon: WeaponData
## This run's copy of the player's movement tuning. Same rules as `weapon`.
var player_tuning: PlayerTuning
## Upgrades taken this run, in the order they were taken. Read only from outside.
var upgrades: Array[UpgradeData] = []
## Slots a power-up room offers on top of its own `choice_count` (the Extra choice upgrade, GDD 3.9).
## Read only from outside; only upgrades change it, and `reset()` clears it.
var extra_choices: int = 0
## How fast the world around the cat runs: 1.0 normally, `slow_moment_scale` during a Slow moment
## (GDD 3.9). Enemies multiply their own delta by it. The cat, her bullets, gems and the camera
## never read it, so the cat keeps her normal speed. Read only from outside.
var world_speed: float = 1.0
## Seconds a Slow moment lasts, and how slow the world gets. Set by the Slow moment upgrade;
## a duration of 0 means the run does not have it. `reset()` clears both.
var slow_moment_duration: float = 0.0
var slow_moment_scale: float = 1.0
## Multiplier of the gems' magnet radius (the Gem magnet upgrade). 1.0 = the radius in GemTuning.
## Gems read it, and refresh when `upgrades_changed` fires. `reset()` clears it.
var gem_magnet_scale: float = 1.0
## Multiplier of every shop price (the Member card upgrade). 1.0 = full price. ShopStation reads it
## each time it prices an item. `reset()` clears it.
var shop_price_scale: float = 1.0
## The character class of the next runs. NOT run data: `reset()` keeps it, so a restart plays the
## same class, and game.gd may read it in `_ready()` (the level needs it before `run_started`).
## Until a class screen exists, set it from code. Never null.
var selected_class: CharacterClass = preload("res://resources/classes/balanced.tres")
## Health the cat starts this run with (from the class). game.gd gives it to the player.
var max_health: int = 3
## Multiplier of the gems every dropper drops (from the class). GemDropper reads it.
var gem_drop_scale: float = 1.0
## Chance and amount of health a kill gives back (from the class). See `roll_kill_heal()`.
var kill_heal_chance: float = 0.0
var kill_heal_amount: int = 1
## Damage a Drill stomp deals to the block the cat lands on. Set by the upgrade, cleared by `reset()`.
var drill_stomp_damage: int = 0
## Streak and Frenzy numbers. Tests may swap it for a smaller one.
var streak_tuning: StreakTuning = preload("res://resources/game/streak_tuning.tres")

var _base_weapon: WeaponData
var _base_tuning: PlayerTuning
## Seconds of Slow moment left. Counts in `_process`, so it waits out pauses and HitStop.
var _slow_left: float = 0.0
## True while the timers stand still between zones. See `hold_timers()`.
var _timers_held: bool = false


func _ready() -> void:
	Events.run_started.connect(reset)
	Events.gem_collected.connect(_on_gem_collected)


func _process(delta: float) -> void:
	if _timers_held:
		return
	advance_streak(delta)
	advance_slow_moment(delta)


## Stops the streak and Slow moment timers (true) or lets them run again (false). game.gd holds them
## while the cat falls between zones, where no gem can be collected (GDD D-35). `reset()` does not
## change it: game.gd releases it, also when the game scene is freed.
func hold_timers(held: bool) -> void:
	_timers_held = held


## Clears all run-only state. Called on `Events.run_started` (new run, including after R or death).
## Makes fresh copies of the base weapon and tuning, so every upgrade of the last run is gone.
func reset() -> void:
	gems = 0
	gems_collected = 0
	gems_changed.emit(gems)
	_end_streak()
	weapon = _base_weapon.duplicate() as WeaponData if _base_weapon != null else null
	player_tuning = _base_tuning.duplicate() as PlayerTuning if _base_tuning != null else null
	upgrades.clear()
	_apply_class()
	extra_choices = 0
	gem_magnet_scale = 1.0
	shop_price_scale = 1.0
	drill_stomp_damage = 0
	world_speed = 1.0
	slow_moment_duration = 0.0
	slow_moment_scale = 1.0
	_slow_left = 0.0
	upgrades_changed.emit()


## Takes the numbers of `selected_class` for this run: health, gem and heal rules, and the damage of
## this run's weapon copy. Called by `reset()` after the copies are made.
func _apply_class() -> void:
	if selected_class == null:
		selected_class = preload("res://resources/classes/balanced.tres")
	max_health = selected_class.max_health
	gem_drop_scale = selected_class.gem_drop_scale
	kill_heal_chance = selected_class.kill_heal_chance
	kill_heal_amount = selected_class.kill_heal_amount
	if weapon != null and not is_equal_approx(selected_class.damage_scale, 1.0):
		weapon.damage = maxi(roundi(weapon.damage * selected_class.damage_scale), 1)
		weapon.frenzy_damage = maxi(roundi(weapon.frenzy_damage * selected_class.damage_scale), 1)


## Rolls the class's chance of a heal for one enemy kill. Returns the health to give back: 0 for no
## heal. game.gd calls it on `Events.enemy_killed`.
func roll_kill_heal(rng: RandomNumberGenerator) -> int:
	if kill_heal_chance <= 0.0 or kill_heal_amount <= 0:
		return 0
	if kill_heal_chance >= 1.0 or rng.randf() < kill_heal_chance:
		return kill_heal_amount
	return 0


## Tells RunState which resources to copy at the start of each run. game.gd passes the player's
## and the weapon's own `.tres` resources before it emits `run_started`. Takes effect at the next reset().
func set_bases(base_tuning: PlayerTuning, base_weapon: WeaponData) -> void:
	_base_tuning = base_tuning
	_base_weapon = base_weapon


## Adds an upgrade to the run and applies it. Returns false if the run already has it (D-20: once
## per run), so a panel can never hand out the same upgrade twice.
func add_upgrade(data: UpgradeData) -> bool:
	if data == null or has_upgrade(data.id):
		return false
	upgrades.append(data)
	data.apply(self)
	upgrades_changed.emit()
	return true


## True if the run has taken the upgrade with this id. Behaviour upgrades ask this where they act.
func has_upgrade(id: StringName) -> bool:
	for upgrade: UpgradeData in upgrades:
		if upgrade.id == id:
			return true
	return false


## Runs the streak timer by `delta` seconds. Called every frame by `_process`, which does not
## run while the game is paused. Does nothing without a streak.
func advance_streak(delta: float) -> void:
	if streak <= 0:
		return
	streak_time_left -= delta
	if streak_time_left <= 0.0:
		_end_streak()


## Slows the world for `slow_moment_duration` seconds. The player calls it when she is hurt but
## still alive. Does nothing without the Slow moment upgrade. A new hit restarts the time.
func start_slow_moment() -> void:
	if slow_moment_duration <= 0.0:
		return
	world_speed = slow_moment_scale
	_slow_left = slow_moment_duration


## Runs the Slow moment timer by `delta` seconds. Called every frame by `_process`, which does not
## run while the game is paused or frozen by HitStop. Does nothing outside a Slow moment.
func advance_slow_moment(delta: float) -> void:
	if _slow_left <= 0.0:
		return
	_slow_left -= delta
	if _slow_left <= 0.0:
		_slow_left = 0.0
		world_speed = 1.0


## Spends gems in a shop. Returns false, and changes nothing, if `amount` is not positive or the
## player holds fewer gems. Never touches `gems_collected` (GDD D-27). A shop calls this and never
## writes `gems` itself.
func spend_gems(amount: int) -> bool:
	if amount <= 0 or amount > gems:
		return false
	gems -= amount
	gems_changed.emit(gems)
	return true


## Raises the magazine of this run's weapon copy (a shop's Extra magazine). WeaponMount hears
## `upgrades_changed` and fills the new slots. Does nothing without a weapon copy.
func add_max_ammo(amount: int) -> void:
	if weapon == null or amount <= 0:
		return
	weapon.max_ammo += amount
	upgrades_changed.emit()


func _on_gem_collected(amount: int) -> void:
	if amount <= 0:
		return
	gems += amount
	gems_collected += amount
	gems_changed.emit(gems)
	_add_to_streak(amount)


func _add_to_streak(amount: int) -> void:
	streak += amount
	streak_time_left = streak_tuning.streak_time
	streak_changed.emit(streak)
	if not is_frenzy and streak >= streak_tuning.frenzy_threshold:
		is_frenzy = true
		Events.frenzy_started.emit()


## Drops the streak to 0 and ends Frenzy if it was on. Announces only real changes.
func _end_streak() -> void:
	var had_streak: bool = streak != 0
	streak = 0
	streak_time_left = 0.0
	if had_streak:
		streak_changed.emit(streak)
	if is_frenzy:
		is_frenzy = false
		Events.frenzy_ended.emit()
