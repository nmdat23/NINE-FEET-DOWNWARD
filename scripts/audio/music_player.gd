class_name MusicPlayer
extends Node
## Plays the background music and crossfades between states (GDD 9.2, TDD 2.5).
##
## `Game` makes one and tells it the state of the run: the mouth of the well, the descent, game
## over. Each state has one track on the `Music` bus. A change fades the old track out and the new
## one in, so a restart of the same state does nothing. It keeps playing while the tree is paused
## (menus, choice panels) and its fades ignore the HitStop time scale.
##
## An autoload (as TDD 6 planned) needs `project.godot`, which only the Lead edits, so for now the
## game owns it. The music restarts with every new run.

enum State { NONE, START, ZONE, GAME_OVER, BIOME_CLEAR }

## Mouth of the well, before the cat has gone down. Loops.
@export var start_track: AudioStream = preload("res://assets/audio/music/start-ost.mp3")
## The descent. Loops.
@export var zone_track: AudioStream = preload("res://assets/audio/music/zone-ost.mp3")
## After the cat has died. Plays once.
@export var game_over_track: AudioStream = preload("res://assets/audio/music/gameover-ost.mp3")
## After the cat has landed at the bottom of the last zone. Plays once.
@export var biome_clear_track: AudioStream = preload("res://assets/audio/music/biome-clear.mp3")
## Seconds one track takes to fade out while the next fades in. 0 = switch at once.
@export var crossfade_time: float = 1.0
## Loudness of a playing track, dB. Below 0 so the sound effects stay clear (proposal).
@export var volume_db: float = -8.0

## The state that was asked for last. Read only from outside.
var state: State = State.NONE

var _current: AudioStreamPlayer
var _tween: Tween


## Switches to `new_state`. Asking for the state that already plays does nothing. `fade` is the
## crossfade time in seconds; a negative value uses `crossfade_time`. `NONE` fades the music out.
func play_state(new_state: State, fade: float = -1.0) -> void:
	if new_state == state:
		return
	state = new_state
	var seconds: float = crossfade_time if fade < 0.0 else fade
	var old: AudioStreamPlayer = _current
	_current = null
	var stream: AudioStream = _stream_for(new_state)
	if stream != null:
		_current = AudioStreamPlayer.new()
		_current.bus = &"Music"
		_current.stream = stream
		_current.volume_db = -80.0 if seconds > 0.0 else volume_db
		add_child(_current)
		_current.play()
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if seconds <= 0.0:
		if old != null:
			old.queue_free()
		return
	_tween = create_tween().set_parallel(true).set_ignore_time_scale(true)
	if _current != null:
		_tween.tween_property(_current, "volume_db", volume_db, seconds)
	if old != null:
		_tween.tween_property(old, "volume_db", -80.0, seconds)
		_tween.chain().tween_callback(old.queue_free)


## The track of the state that plays now, or null.
func current_stream() -> AudioStream:
	return _current.stream if _current != null else null


## True while a track is playing.
func is_playing() -> bool:
	return _current != null and _current.playing


func _ready() -> void:
	# Menus and choice panels pause the tree, and the music must go on.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _stream_for(wanted: State) -> AudioStream:
	var stream: AudioStream = null
	var loops: bool = true
	match wanted:
		State.START:
			stream = start_track
		State.ZONE:
			stream = zone_track
		State.GAME_OVER:
			stream = game_over_track
			loops = false
		State.BIOME_CLEAR:
			stream = biome_clear_track
			loops = false
	_set_loop(stream, loops)
	return stream


func _set_loop(stream: AudioStream, loops: bool) -> void:
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = loops
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = loops
