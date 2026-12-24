extends TestCase
## Character classes (proposal, TDD 5.9): four classes change health, damage, healing on kills,
## gem drops and how often power-up rooms and shops appear. The class never changes a `.tres`.

const BALANCED: CharacterClass = preload("res://resources/classes/balanced.tres")
const STURDY: CharacterClass = preload("res://resources/classes/sturdy.tres")
const LUCKY: CharacterClass = preload("res://resources/classes/lucky.tres")
const PROSPECTOR: CharacterClass = preload("res://resources/classes/prospector.tres")
const GAME_PATH: String = "res://scenes/game/game.tscn"


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.selected_class = BALANCED
	RunState.reset()


func _exit_tree() -> void:
	RunState.selected_class = BALANCED
	RunState.reset()


func _start(chosen: CharacterClass) -> void:
	RunState.selected_class = chosen
	RunState.reset()


func test_the_four_classes_follow_the_proposal() -> void:
	check_eq(BALANCED.max_health, 3, "balanced: 3 health")
	check_eq(BALANCED.damage_scale, 1.0, "balanced: normal damage")
	check_eq(STURDY.max_health, 5, "sturdy: 5 health")
	check_eq(STURDY.damage_scale, 0.5, "sturdy: half damage")
	check_eq(LUCKY.max_health, 2, "lucky: 2 health")
	check_eq(LUCKY.kill_heal_chance, 0.1, "lucky: 10% heal on a kill")
	check_eq(LUCKY.kill_heal_amount, 1, "lucky: 1 health")
	check_eq(PROSPECTOR.max_health, 3, "prospector: 3 health")
	check_eq(PROSPECTOR.gem_drop_scale, 1.5, "prospector: 50% more gems")
	check_eq(PROSPECTOR.room_chance_scale, 0.5, "prospector: half as many rooms and shops")


func test_a_run_without_a_choice_is_the_balanced_class() -> void:
	check_eq(RunState.max_health, 3, "3 health")
	check_eq(RunState.weapon.damage, 10, "normal damage")
	check_eq(RunState.gem_drop_scale, 1.0, "normal gems")
	check_eq(RunState.kill_heal_chance, 0.0, "no heal on a kill")


func test_sturdy_halves_the_damage_of_this_runs_copy_only() -> void:
	_start(STURDY)
	check_eq(RunState.max_health, 5, "5 health")
	check_eq(RunState.weapon.damage, 5, "damage 10 becomes 5")
	check_eq(RunState.weapon.frenzy_damage, 8, "Frenzy damage 15 becomes 8 (7.5 rounded)")
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	check_eq(base.damage, 10, "the .tres keeps 10")
	check_eq(base.frenzy_damage, 15, "the .tres keeps 15")


func test_the_choice_stays_for_the_next_runs_and_can_change() -> void:
	_start(STURDY)
	RunState.reset()
	check_eq(RunState.max_health, 5, "a restart plays the same class")
	_start(BALANCED)
	check_eq(RunState.max_health, 3, "back to balanced")
	check_eq(RunState.weapon.damage, 10, "and the damage is back")


func test_a_missing_class_falls_back_to_balanced() -> void:
	RunState.selected_class = null
	RunState.reset()
	check(RunState.selected_class != null, "a class is chosen again")
	check_eq(RunState.max_health, 3, "balanced")


func test_lucky_heals_on_about_one_kill_in_ten() -> void:
	_start(LUCKY)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 12345
	var healed: int = 0
	for i: int in 2000:
		healed += RunState.roll_kill_heal(rng)
	check(healed > 140 and healed < 260, "about 200 heals in 2000 kills, got %d" % healed)


func test_other_classes_never_heal_on_a_kill() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for chosen: CharacterClass in [BALANCED, STURDY, PROSPECTOR]:
		_start(chosen)
		for i: int in 200:
			check_eq(RunState.roll_kill_heal(rng), 0, "%s never heals" % chosen.display_name)


func test_a_certain_heal_always_happens() -> void:
	RunState.kill_heal_chance = 1.0
	RunState.kill_heal_amount = 1
	check_eq(RunState.roll_kill_heal(RandomNumberGenerator.new()), 1, "chance 1 heals")


func test_a_kill_in_the_game_heals_the_lucky_cat() -> void:
	_start(LUCKY)
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	add_child(game)
	# The game's run_started reset the numbers: make the heal certain only now.
	RunState.kill_heal_chance = 1.0
	var player: Player = game.get_node("World/Player") as Player
	check_eq(player.health.max_health, 2, "the lucky cat has 2 health")
	# Set directly: a real hit would freeze the game for a moment (HitStop).
	player.health.current = 1
	Events.enemy_killed.emit(Vector2.ZERO)
	check_eq(player.health.current, 2, "the kill gave 1 back")
	Events.enemy_killed.emit(Vector2.ZERO)
	check_eq(player.health.current, 2, "never above the maximum")
	game.free()


func test_the_game_starts_with_the_classes_health() -> void:
	_start(STURDY)
	var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	add_child(game)
	var player: Player = game.get_node("World/Player") as Player
	check_eq(player.health.max_health, 5, "5 health")
	check_eq(player.health.current, 5, "starts full")
	check_eq(player.weapon_data().damage, 5, "the weapon deals 5")
	game.free()


func test_prospector_drops_half_again_as_many_gems() -> void:
	var dropper: GemDropper = GemDropper.new()
	dropper.count = 3
	check_eq(dropper.drop_count(), 3, "normal: 3")
	_start(PROSPECTOR)
	check_eq(dropper.drop_count(), 5, "3 x 1.5 = 4.5 rounds to 5")
	dropper.count = 30
	check_eq(dropper.drop_count(), 45, "a big gem vein drops 45")
	dropper.count = 0
	check_eq(dropper.drop_count(), 0, "nothing stays nothing")
	dropper.free()


# --- Rooms and shops ---

func _chunk() -> PackedScene:
	var root: LevelChunk = LevelChunk.new()
	root.height_units = 1
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	root.free()
	return scene


func _biome() -> BiomeData:
	var biome: BiomeData = BiomeData.new()
	biome.begin_chunk = _chunk()
	biome.transition_chunk = _chunk()
	biome.zone_1_chunks = [_chunk(), _chunk()] as Array[PackedScene]
	biome.zone_2_chunks = [_chunk(), _chunk()] as Array[PackedScene]
	biome.zone_3_chunks = [_chunk(), _chunk()] as Array[PackedScene]
	biome.shop_chunks = [_chunk()] as Array[PackedScene]
	biome.power_up_chunks = [_chunk()] as Array[PackedScene]
	biome.big_gem_chunks = [_chunk()] as Array[PackedScene]
	biome.zone_height_units = 3
	return biome


## How many shop and power-up rooms 200 levels hold with this scale.
func _rooms(biome: BiomeData, scale: float) -> Dictionary:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 99
	var shops: int = 0
	var power_ups: int = 0
	var big_gems: int = 0
	for i: int in 200:
		for scene: PackedScene in ChunkLoader.build_sequence(biome, rng, scale):
			if scene == biome.shop_chunks[0]:
				shops += 1
			elif scene == biome.power_up_chunks[0]:
				power_ups += 1
			elif scene == biome.big_gem_chunks[0]:
				big_gems += 1
	return {"shops": shops, "power_ups": power_ups, "big_gems": big_gems}


func test_the_default_scale_keeps_the_gdd_rooms() -> void:
	var rooms: Dictionary = _rooms(_biome(), 1.0)
	check_eq(rooms["shops"], 200, "one shop in every level")
	check(rooms["power_ups"] >= 200 and rooms["power_ups"] <= 400, "one or two power-up rooms")


func test_half_the_scale_makes_rooms_and_shops_rarer() -> void:
	var biome: BiomeData = _biome()
	var rooms: Dictionary = _rooms(biome, 0.5)
	check(rooms["shops"] > 60 and rooms["shops"] < 140, "about half the levels have a shop, got %d" % rooms["shops"])
	check(rooms["power_ups"] > 60 and rooms["power_ups"] < 180, "far fewer power-up rooms, got %d" % rooms["power_ups"])


func test_big_gem_rooms_are_not_scaled() -> void:
	var biome: BiomeData = _biome()
	var full: Dictionary = _rooms(biome, 1.0)
	var rare: Dictionary = _rooms(biome, 0.5)
	check(rare["big_gems"] > full["big_gems"] * 0.7, "about as many big gem rooms")
	check(rare["big_gems"] < full["big_gems"] * 1.3, "about as many big gem rooms")


func test_a_scale_of_zero_leaves_no_room_or_shop() -> void:
	var rooms: Dictionary = _rooms(_biome(), 0.0)
	check_eq(rooms["shops"], 0, "no shop")
	check_eq(rooms["power_ups"], 0, "no power-up room")


func test_the_game_asks_for_the_classes_room_scale() -> void:
	_start(PROSPECTOR)
	var shops: int = 0
	var first: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
	var biome: BiomeData = first.biome
	first.free()
	for i: int in 40:
		var game: Game = (load(GAME_PATH) as PackedScene).instantiate() as Game
		add_child(game)
		for scene: PackedScene in (game.get_node("World/LevelChunks") as ChunkStack).chunks:
			if biome.shop_chunks.has(scene):
				shops += 1
		game.free()
	check(shops < 40, "with half the chance, some of 40 levels have no shop, got %d" % shops)
	check(shops > 0, "and some still have one")
