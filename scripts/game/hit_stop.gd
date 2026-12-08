class_name HitStop
extends RefCounted
## Freezes the whole game for a moment (hitstop) through Engine.time_scale (FP-05).
##
## The timer runs on real time, so the game always resumes. A freeze that comes
## while a longer one is running never shortens it. game.gd calls reset() when a
## run starts and ends, so a restart (R) during a freeze never leaves the game stuck.

## Real time (Time.get_ticks_usec) when the current freeze ends, 0 when not frozen.
static var _until_usec: int = 0
## Id of the freeze that ends last. Only its timer may resume the game.
static var _latest_id: int = 0


## Freezes the game for `duration` seconds of real time. Does nothing if duration <= 0.
static func freeze(tree: SceneTree, duration: float) -> void:
	if duration <= 0.0:
		return
	var until: int = Time.get_ticks_usec() + int(duration * 1000000.0)
	if until <= _until_usec:
		return
	_until_usec = until
	_latest_id += 1
	var id: int = _latest_id
	Engine.time_scale = 0.0
	tree.create_timer(duration, true, false, true).timeout.connect(func() -> void: _release(id))


## True while a freeze is running.
static func is_frozen() -> bool:
	return _until_usec > 0


## Ends any freeze at once and sets the time scale back to 1.
static func reset() -> void:
	_until_usec = 0
	Engine.time_scale = 1.0


static func _release(id: int) -> void:
	# An older timer firing while a longer freeze runs must not resume the game.
	if id == _latest_id:
		reset()
