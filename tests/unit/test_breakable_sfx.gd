extends TestCase
## Block sounds (TDD 2.5): a hit that does not break the block, a break with gems, a break without.

const GEM_BLOCK: PackedScene = preload("res://scenes/breakables/breakable_block.tscn")
const PLAIN_BLOCK: PackedScene = preload("res://scenes/breakables/breakable_block_plain.tscn")
const BIG_GEM: PackedScene = preload("res://scenes/breakables/big_gem.tscn")
const HIT: AudioStream = preload("res://assets/audio/sfx/block-hit.mp3")
const BREAK: AudioStream = preload("res://assets/audio/sfx/block-break.mp3")
const GEM_BREAK: AudioStream = preload("res://assets/audio/sfx/block-gem-break.mp3")


func _ready() -> void:
	_clear()


func _exit_tree() -> void:
	_clear()


func _clear() -> void:
	for node: Node in _sounds():
		node.free()


func _sounds() -> Array[Node]:
	return get_tree().get_nodes_in_group(OneShotSfx.GROUP)


func _streams() -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for node: Node in _sounds():
		out.append((node as AudioStreamPlayer).stream)
	return out


func _block(scene: PackedScene, max_health: int = -1) -> Breakable:
	add_container(Groups.PICKUPS)
	var block: Breakable = scene.instantiate() as Breakable
	if max_health > 0:
		(block.get_node("Health") as HealthComponent).max_health = max_health
	add_child(block)
	return block


func test_the_real_blocks_have_their_sounds() -> void:
	var block: Breakable = GEM_BLOCK.instantiate() as Breakable
	check(block.hit_sound != null and block.break_sound != null and block.gem_break_sound != null, "all three sounds are set")
	block.free()


func test_a_hit_that_does_not_break_the_block_makes_the_hit_sound() -> void:
	var block: Breakable = _block(PLAIN_BLOCK, 30)
	block.take_hit(10)
	await get_tree().process_frame
	var streams: Array[AudioStream] = _streams()
	check_eq(streams.size(), 1, "one sound")
	check(streams.size() == 1 and streams[0] == HIT, "it is the hit sound")


func test_a_hit_that_breaks_it_makes_only_the_break_sound() -> void:
	var block: Breakable = _block(PLAIN_BLOCK, 10)
	block.take_hit(10)
	await get_tree().process_frame
	var streams: Array[AudioStream] = _streams()
	check_eq(streams.size(), 1, "one sound, not hit and break")
	check(streams.size() == 1 and streams[0] == BREAK, "a block without gems makes the break sound")


func test_a_block_with_gems_makes_the_gem_break_sound() -> void:
	var block: Breakable = _block(GEM_BLOCK, 10)
	block.take_hit(10)
	await get_tree().process_frame
	var streams: Array[AudioStream] = _streams()
	check(streams.size() == 1 and streams[0] == GEM_BREAK, "a block with gems makes the gem break sound")


func test_a_block_that_lost_its_gems_makes_the_plain_break_sound() -> void:
	var block: Breakable = _block(GEM_BLOCK, 10)
	block.remove_gems()
	block.take_hit(10)
	await get_tree().process_frame
	var streams: Array[AudioStream] = _streams()
	check(streams.size() == 1 and streams[0] == BREAK, "no gems left: the plain break sound")


func test_the_huge_gem_vein_makes_the_gem_break_sound() -> void:
	var vein: Breakable = _block(BIG_GEM)
	vein.take_hit(30)
	await get_tree().process_frame
	var streams: Array[AudioStream] = _streams()
	check(streams.size() == 1 and streams[0] == GEM_BREAK, "the vein shatters like a gem block")


func test_the_sound_is_on_the_sfx_bus_and_inside_the_pitch_range() -> void:
	var block: Breakable = _block(PLAIN_BLOCK, 10)
	block.take_hit(10)
	await get_tree().process_frame
	var sounds: Array[Node] = _sounds()
	check_eq(sounds.size(), 1, "one sound")
	if sounds.size() == 1:
		var player: AudioStreamPlayer = sounds[0] as AudioStreamPlayer
		check_eq(player.bus, &"SFX", "on the SFX bus, so the volume setting works")
		check(player.pitch_scale >= 0.95 and player.pitch_scale <= 1.05, "pitch %f is inside 0.95 to 1.05" % player.pitch_scale)


func test_the_sound_does_not_need_a_container_and_the_block_still_breaks() -> void:
	var block: Breakable = PLAIN_BLOCK.instantiate() as Breakable
	add_child(block)
	block.take_hit(10)
	await get_tree().process_frame
	check(not is_instance_valid(block) or block.is_queued_for_deletion(), "the block broke")
	check_eq(_streams().size(), 1, "and its sound played")


func test_the_sound_does_not_land_in_the_pickups_container() -> void:
	var pickups: Node2D = add_container(Groups.PICKUPS)
	var block: Breakable = PLAIN_BLOCK.instantiate() as Breakable
	add_child(block)
	block.take_hit(10)
	await get_tree().process_frame
	check_eq(pickups.get_child_count(), 0, "nothing but gems goes into the pickups container")


func test_a_silent_block_breaks_without_a_sound() -> void:
	var block: Breakable = _block(PLAIN_BLOCK, 10)
	block.break_sound = null
	block.take_hit(10)
	await get_tree().process_frame
	check_eq(_streams().size(), 0, "no sound set: silent")


func test_a_null_stream_plays_nothing() -> void:
	check(OneShotSfx.play(get_tree(), null) == null, "null stream: no player")
