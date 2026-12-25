extends TestCase
## Music (TDD 2.5): one track per state on the Music bus, crossfades, and Game's states.

const START: AudioStream = preload("res://assets/audio/music/start-ost.mp3")
const ZONE: AudioStream = preload("res://assets/audio/music/zone-ost.mp3")
const GAME_OVER: AudioStream = preload("res://assets/audio/music/gameover-ost.mp3")
const BIOME_CLEAR: AudioStream = preload("res://assets/audio/music/biome-clear.mp3")
const GAME_PATH: String = "res://scenes/game/game.tscn"


func _exit_tree() -> void:
	Game.reset_intro_flags()
	get_tree().paused = false
	HitStop.reset()


func _music() -> MusicPlayer:
	var music: MusicPlayer = MusicPlayer.new()
	music.crossfade_time = 0.0
	add_child(music)
	return music


func _players_of(music: MusicPlayer) -> Array[Node]:
	return music.find_children("*", "AudioStreamPlayer", false, false)


## The game as it opens: the main menu first.
func _game() -> Game:
	Game.reset_intro_flags()
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	add_child(game)
	return game


## A game that starts straight in zone 1, without the main menu and the tutorial (as Retry does).
func _zone_one_game() -> Game:
	Game._skip_menu_once = true
	Game._skip_tutorial_once = true
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	add_child(game)
	return game


## A game with no menu and no tutorial: the run begins when the cat falls below `surface_depth`.
func _surface_game() -> Game:
	Game.reset_intro_flags()
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	game.main_menu_scene = null
	game.tutorial_scene = null
	add_child(game)
	return game


func _music_of(game: Game) -> MusicPlayer:
	for child: Node in game.get_children():
		if child is MusicPlayer:
			return child as MusicPlayer
	return null


func test_it_starts_silent() -> void:
	var music: MusicPlayer = _music()
	check_eq(music.state, MusicPlayer.State.NONE, "no state yet")
	check(not music.is_playing(), "nothing plays")


func test_each_state_plays_its_track_on_the_music_bus() -> void:
	var music: MusicPlayer = _music()
	music.play_state(MusicPlayer.State.START)
	check(music.current_stream() == START, "the mouth of the well: the start track")
	check(music.is_playing(), "and it plays")
	check_eq((_players_of(music)[0] as AudioStreamPlayer).bus, &"Music", "on the Music bus")
	music.play_state(MusicPlayer.State.ZONE)
	check(music.current_stream() == ZONE, "the descent: the zone track")
	music.play_state(MusicPlayer.State.GAME_OVER)
	check(music.current_stream() == GAME_OVER, "game over: the game over track")


func test_asking_for_the_same_state_does_nothing() -> void:
	var music: MusicPlayer = _music()
	music.play_state(MusicPlayer.State.ZONE)
	var first: Node = _players_of(music)[0]
	music.play_state(MusicPlayer.State.ZONE)
	check_eq(_players_of(music).size(), 1, "still one player")
	check(_players_of(music)[0] == first, "the same track keeps playing, not restarted")


func test_a_switch_without_a_fade_replaces_the_track_at_once() -> void:
	var music: MusicPlayer = _music()
	music.play_state(MusicPlayer.State.START)
	var old: Node = _players_of(music)[0]
	music.play_state(MusicPlayer.State.ZONE)
	await get_tree().process_frame
	check(not is_instance_valid(old), "the old track is gone")
	check_eq(_players_of(music).size(), 1, "one track plays")


func test_a_crossfade_keeps_both_tracks_then_removes_the_old_one() -> void:
	var music: MusicPlayer = MusicPlayer.new()
	music.crossfade_time = 0.2
	add_child(music)
	music.play_state(MusicPlayer.State.START)
	music.play_state(MusicPlayer.State.ZONE)
	check_eq(_players_of(music).size(), 2, "both tracks play during the fade")
	await get_tree().create_timer(0.5).timeout
	check_eq(_players_of(music).size(), 1, "after the fade only the new track is left")
	check(music.current_stream() == ZONE, "and it is the zone track")


func test_none_fades_the_music_out() -> void:
	var music: MusicPlayer = _music()
	music.play_state(MusicPlayer.State.ZONE)
	music.play_state(MusicPlayer.State.NONE)
	await get_tree().process_frame
	check(not music.is_playing(), "nothing plays")
	check_eq(_players_of(music).size(), 0, "no player left")


func test_the_start_and_zone_tracks_loop_and_game_over_does_not() -> void:
	var music: MusicPlayer = _music()
	music.play_state(MusicPlayer.State.START)
	check((START as AudioStreamMP3).loop, "the start track loops")
	music.play_state(MusicPlayer.State.ZONE)
	check((ZONE as AudioStreamMP3).loop, "the zone track loops")
	music.play_state(MusicPlayer.State.GAME_OVER)
	check(not (GAME_OVER as AudioStreamMP3).loop, "game over plays once")
	music.play_state(MusicPlayer.State.BIOME_CLEAR)
	check(music.current_stream() == BIOME_CLEAR, "a cleared biome: its own track")
	check(not (BIOME_CLEAR as AudioStreamMP3).loop, "the biome clear track plays once")


func test_the_music_goes_on_while_the_game_is_paused() -> void:
	var music: MusicPlayer = _music()
	music.play_state(MusicPlayer.State.ZONE)
	get_tree().paused = true
	await get_tree().process_frame
	check_eq(music.process_mode, Node.PROCESS_MODE_ALWAYS, "the node ignores the pause")
	check(music.is_playing(), "and the track still plays")
	get_tree().paused = false


func test_the_game_starts_with_the_start_music_on_the_main_menu() -> void:
	var game: Game = _game()
	var music: MusicPlayer = _music_of(game)
	check_eq(music.state, MusicPlayer.State.START, "start track on the main menu")
	game.free()


func test_a_run_that_skips_the_menu_starts_with_the_descent_music() -> void:
	var game: Game = _zone_one_game()
	var music: MusicPlayer = _music_of(game)
	check_eq(music.state, MusicPlayer.State.ZONE, "Retry goes straight to zone 1 and its music")
	game.free()


func test_going_below_the_surface_switches_to_the_descent_music() -> void:
	var game: Game = _surface_game()
	var music: MusicPlayer = _music_of(game)
	check_eq(music.state, MusicPlayer.State.START, "start track above the surface")
	(game.get_node("World/Player") as Player).global_position.y = game.surface_depth + 40.0
	await get_tree().physics_frame
	await get_tree().physics_frame
	check_eq(music.state, MusicPlayer.State.ZONE, "the descent starts the zone track")
	game.free()


func test_dying_plays_game_over_and_clearing_the_biome_plays_its_jingle() -> void:
	var game: Game = _game()
	var music: MusicPlayer = _music_of(game)
	game._end_run(&"health")
	check_eq(music.state, MusicPlayer.State.GAME_OVER, "death: the game over track")
	game.free()
	var winner: Game = _game()
	var winner_music: MusicPlayer = _music_of(winner)
	winner._end_run(&"biome_cleared")
	check_eq(winner_music.state, MusicPlayer.State.BIOME_CLEAR, "a cleared biome: its own track")
	winner.free()
