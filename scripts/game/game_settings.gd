class_name GameSettings
extends RefCounted
## Changes, applies and saves the player's settings (VS-04, TDD 4.6, GDD 8.6).
##
## SaveData keeps the values. Every setter stores the new value there, applies it to the running
## game and writes the file at once, so nothing is lost if the game closes.

const SFX_BUS: StringName = &"SFX"
## How much one press lowers the volume, percent.
const VOLUME_STEP: int = 10


## Applies all settings held by SaveData. game.gd calls this at the start of every run.
static func apply() -> void:
	_apply_screen_shake()
	_apply_sfx_volume()
	_apply_fullscreen()


static func set_screen_shake(enabled: bool) -> void:
	SaveData.screen_shake = enabled
	_apply_screen_shake()
	SaveData.save_data()


## Sets the SFX volume in percent, clamped to 0..100. 0 mutes the bus.
static func set_sfx_volume(percent: int) -> void:
	SaveData.sfx_volume = clampi(percent, 0, 100)
	_apply_sfx_volume()
	SaveData.save_data()


static func set_fullscreen(enabled: bool) -> void:
	SaveData.fullscreen = enabled
	_apply_fullscreen()
	SaveData.save_data()


## Volume after one press: one step down, and from 0 back to 100.
static func next_volume(percent: int) -> int:
	if percent <= 0:
		return 100
	return maxi(percent - VOLUME_STEP, 0)


## Mode a window in mode `current` should switch to. A window that already matches keeps its mode,
## so a maximized window stays maximized.
static func window_mode(current: Window.Mode, want_fullscreen: bool) -> Window.Mode:
	var is_full: bool = current == Window.MODE_FULLSCREEN or current == Window.MODE_EXCLUSIVE_FULLSCREEN
	if is_full == want_fullscreen:
		return current
	return Window.MODE_FULLSCREEN if want_fullscreen else Window.MODE_WINDOWED


static func _apply_screen_shake() -> void:
	DescentCamera.shake_enabled = SaveData.screen_shake


static func _apply_sfx_volume() -> void:
	var bus: int = AudioServer.get_bus_index(SFX_BUS)
	AudioServer.set_bus_mute(bus, SaveData.sfx_volume == 0)
	# linear_to_db(0) is minus infinity; the mute above already covers it.
	AudioServer.set_bus_volume_db(bus, linear_to_db(float(maxi(SaveData.sfx_volume, 1)) / 100.0))


static func _apply_fullscreen() -> void:
	var window: Window = (Engine.get_main_loop() as SceneTree).root
	var mode: Window.Mode = window_mode(window.mode, SaveData.fullscreen)
	if mode != window.mode:
		window.mode = mode
