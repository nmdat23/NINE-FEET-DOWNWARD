class_name OneShotSfx
extends RefCounted
## Plays a short sound effect that must outlive the node that made it (a block that was just
## broken, TDD 2.5).
##
## The sound gets its own `AudioStreamPlayer` on the `SFX` bus, added under the scene tree's root
## (not under the dying node, and not under the current scene). It starts when it enters the tree
## and frees itself when it ends. Needs no container in the scene, so it never logs an error.

## Group of every player this makes, so a test can find them (they all share one name, and Godot
## renames the later ones).
const GROUP: StringName = &"one_shot_sfx"


## Plays `stream` once, at pitch `base_pitch` (1.0 = as recorded). The pitch is changed by up to
## `pitch_range` either way (0.05 = 5%) so repeated sounds are not identical. A null stream does
## nothing. Returns the player, or null.
static func play(tree: SceneTree, stream: AudioStream, pitch_range: float = 0.05,
		volume_db: float = 0.0, base_pitch: float = 1.0) -> AudioStreamPlayer:
	if stream == null or tree == null:
		return null
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.add_to_group(GROUP)
	# A menu or a choice panel pauses the game: its sounds must still be heard.
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.stream = stream
	player.bus = &"SFX"
	player.volume_db = volume_db
	player.pitch_scale = base_pitch + randf_range(-pitch_range, pitch_range)
	player.autoplay = true
	player.finished.connect(player.queue_free)
	# Deferred: blocks break inside physics callbacks and timers.
	tree.root.add_child.call_deferred(player)
	return player
