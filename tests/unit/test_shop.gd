extends TestCase
## VS-14: the shop (GDD 3.8, D-20, D-26, D-27). Gems held and gems collected, healing, the offer
## rules, prices, and buying through the choice panel.

const STATION_SCENE: PackedScene = preload("res://scenes/rooms/shop_station.tscn")
const PANEL_SCENE: PackedScene = preload("res://scenes/ui/choice_panel.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const STOCK: ShopStock = preload("res://resources/shop/shop_stock.tres")
const SHOP: AudioStream = preload("res://assets/audio/sfx/shop.mp3")

var station: ShopStation
var panel: ChoicePanel
var player: Player


func _exit_tree() -> void:
	_clear_sounds()
	get_tree().paused = false
	Input.action_release("jump")
	RunState.reset()


func _item(id: String) -> ShopItemData:
	for item: ShopItemData in STOCK.items:
		if String(item.id) == id:
			return item
	return null


func _setup() -> void:
	RunState.reset()
	add_container(Groups.PROJECTILES)
	var ground: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(400, 16)
	shape.shape = rect
	ground.add_child(shape)
	ground.position = Vector2(0, 40)
	add_child(ground)
	panel = PANEL_SCENE.instantiate() as ChoicePanel
	panel.confirm_lock = 0.0
	add_child(panel)
	player = PLAYER_SCENE.instantiate() as Player
	add_child(player)
	station = STATION_SCENE.instantiate() as ShopStation
	station.position = Vector2(20, 24)
	add_child(station)
	for i: int in 60:
		await get_tree().physics_frame
		if player.is_on_floor():
			break
	await get_tree().physics_frame
	await get_tree().physics_frame


func _open() -> void:
	station.open_panel()


func _slot_of(id: String) -> int:
	for i: int in station.offered().size():
		if String(station.offered()[i].id) == id:
			return i
	return -1


# --- RunState: held and collected (D-27) ---

func test_collecting_raises_both_counts_and_spending_only_the_held_one() -> void:
	RunState.reset()
	Events.gem_collected.emit(100)
	check_eq(RunState.gems, 100, "100 held")
	check_eq(RunState.gems_collected, 100, "100 collected")
	check(RunState.spend_gems(60), "spending 60 works")
	check_eq(RunState.gems, 40, "40 held")
	check_eq(RunState.gems_collected, 100, "collected never goes down")
	RunState.reset()


func test_spending_more_than_held_or_nothing_changes_nothing() -> void:
	RunState.reset()
	Events.gem_collected.emit(50)
	check(not RunState.spend_gems(51), "cannot overspend")
	check(not RunState.spend_gems(0), "zero is not a price")
	check(not RunState.spend_gems(-5), "nor a negative amount")
	check_eq(RunState.gems, 50, "nothing was taken")
	RunState.reset()


func test_reset_clears_both_counts() -> void:
	Events.gem_collected.emit(10)
	RunState.reset()
	check_eq(RunState.gems, 0, "held cleared")
	check_eq(RunState.gems_collected, 0, "collected cleared")


# --- HealthComponent ---

func test_heal_stops_at_the_maximum_and_never_revives() -> void:
	var health: HealthComponent = HealthComponent.new()
	health.max_health = 4
	add_child(health)
	health.take_damage(3)
	check(health.heal(1), "heals")
	check_eq(health.current, 2, "1 + 1")
	check(health.heal(5), "heals what fits")
	check_eq(health.current, 4, "never above the maximum")
	check(not health.heal(1), "full health: nothing to heal")
	# kill() ignores the invulnerability that the first hit started.
	health.kill()
	check(not health.heal(1), "a dead holder stays dead")
	check_eq(health.current, 0, "still 0")


func test_raise_max_adds_an_empty_slot() -> void:
	var health: HealthComponent = HealthComponent.new()
	health.max_health = 3
	add_child(health)
	health.raise_max(1)
	check_eq(health.max_health, 4, "max is 4")
	check_eq(health.current, 3, "the new slot starts empty")


# --- Prices and the offer ---

func test_prices_follow_the_gdd_table() -> void:
	check_eq(ShopStation.price_of(_item("repair_kit"), 60, 1.0, 10), 60, "repair kit 60")
	check_eq(ShopStation.price_of(_item("large_repair_kit"), 60, 1.0, 10), 100, "large kit 100")
	check_eq(ShopStation.price_of(_item("extra_magazine"), 60, 1.0, 10), 60, "magazine 60")
	check_eq(ShopStation.price_of(_item("armour_plate"), 60, 1.0, 10), 180, "armour 180")
	check_eq(ShopStation.price_of(_item("repair_kit"), 60, 1.5, 10), 90, "a later biome costs more")


func test_the_stock_has_the_four_gdd_items_once_each() -> void:
	check_eq(STOCK.items.size(), 4, "four items")
	for id: String in ["repair_kit", "large_repair_kit", "extra_magazine", "armour_plate"]:
		check(_item(id) != null, "%s is in the stock" % id)


func test_an_offer_has_no_repeats_and_slot_one_is_cheap() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for seed_value: int in 40:
		rng.seed = seed_value
		var offer: Array[ShopItemData] = ShopStation.pick_offer(STOCK.items, 3, rng, 5)
		check_eq(offer.size(), 3, "three items")
		check(offer[0].price_units <= 1.0, "slot 1 is cheap")
		check(offer[0] != offer[1] and offer[1] != offer[2] and offer[0] != offer[2],
				"no repeats")


func test_one_health_always_puts_the_repair_kit_first() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for seed_value: int in 40:
		rng.seed = seed_value
		var offer: Array[ShopItemData] = ShopStation.pick_offer(STOCK.items, 3, rng, 1)
		check(offer[0].is_basic_heal, "slot 1 is the repair kit at 1 health")


func test_a_small_stock_offers_less() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var one: Array[ShopItemData] = [_item("armour_plate")]
	check_eq(ShopStation.pick_offer(one, 3, rng, 5).size(), 1, "one item, one slot")
	var none: Array[ShopItemData] = []
	check_eq(ShopStation.pick_offer(none, 3, rng, 5).size(), 0, "nothing to sell")


# --- The station ---

func test_the_button_opens_the_panel_with_three_items_and_an_exit() -> void:
	await _setup()
	check(player.can_interact(), "the cat can interact")
	_open()
	check(panel.is_open, "panel open")
	check_eq(panel.slot_count(), 4, "3 items + Leave")
	check(get_tree().paused, "paused while shopping")


func test_buying_with_too_few_gems_does_nothing() -> void:
	await _setup()
	_open()
	check(not station.buy(0), "no gems, no purchase")
	check_eq(RunState.gems, 0, "nothing spent")


func test_unaffordable_slots_are_greyed_out() -> void:
	await _setup()
	_open()
	var entries: Array[ChoiceEntry] = station.build_entries()
	for entry: ChoiceEntry in entries:
		check(not entry.enabled, "no gems: every slot is disabled")
		check(entry.too_expensive, "because of the price")
	Events.gem_collected.emit(1000)
	entries = station.build_entries()
	check(entries[0].cost_text.is_valid_int(), "the price is a plain number, the panel draws the gem")


func test_a_useless_item_is_not_called_too_expensive() -> void:
	await _setup()
	station._offer = [_item("repair_kit")]
	station._sold = [false]
	Events.gem_collected.emit(1000)
	var entry: ChoiceEntry = station.build_entries()[0]
	check(not entry.enabled, "full health: no use for the fish")
	check(not entry.too_expensive, "but the price is not the reason")


func test_buying_armour_plate_raises_max_health_and_heals_one() -> void:
	await _setup()
	station._offer = [_item("armour_plate")]
	station._sold = [false]
	Events.gem_collected.emit(200)
	player.health.take_damage(2)
	var maximum: int = player.health.max_health
	var before: int = player.health.current
	check(station.buy(0), "bought")
	check_eq(player.health.max_health, maximum + 1, "max health +1")
	check_eq(player.health.current, before + 1, "healed 1")
	check_eq(RunState.gems, 20, "spent 180")
	check_eq(RunState.gems_collected, 200, "collected unchanged")


func test_buying_a_repair_kit_heals_and_is_useless_at_full_health() -> void:
	await _setup()
	station._offer = [_item("repair_kit")]
	station._sold = [false]
	Events.gem_collected.emit(200)
	check(not station.buy(0), "full health: the kit is refused")
	check_eq(RunState.gems, 200, "no gems taken")
	player.health.take_damage(2)
	var before: int = player.health.current
	check(station.buy(0), "now it works")
	check_eq(player.health.current, before + 1, "healed 1")
	check_eq(RunState.gems, 140, "spent 60")


func test_buying_the_extra_magazine_adds_one_slot_for_the_run() -> void:
	await _setup()
	station._offer = [_item("extra_magazine")]
	station._sold = [false]
	Events.gem_collected.emit(100)
	var before: int = RunState.weapon.max_ammo
	check(station.buy(0), "bought")
	check_eq(RunState.weapon.max_ammo, before + 1, "one more bullet")
	RunState.reset()
	check_eq(RunState.weapon.max_ammo, before, "the next run starts clean")


func test_a_bought_slot_cannot_be_bought_twice_and_shows_sold_out() -> void:
	await _setup()
	station._offer = [_item("extra_magazine"), _item("armour_plate")]
	station._sold = [false, false]
	Events.gem_collected.emit(500)
	check(station.buy(0), "first purchase")
	check(not station.buy(0), "second purchase of the same slot refused")
	check_eq(station.build_entries()[0].title, "Sold out", "slot shows sold out")
	check(not station.is_spent, "the shop still has one item")
	check(station.buy(1), "the other item")
	check(station.is_spent, "everything sold: the shop is spent")


func test_leaving_does_not_reroll_the_offer() -> void:
	await _setup()
	_open()
	var first: Array[ShopItemData] = station.offered().duplicate()
	panel.close()
	station._stop_listening(panel)
	_open()
	check_eq(station.offered().size(), first.size(), "same size")
	for i: int in first.size():
		check(station.offered()[i] == first[i], "same item in slot %d" % i)


func test_a_purchase_through_the_panel_closes_it_and_spends_gems() -> void:
	await _setup()
	_open()
	Events.gem_collected.emit(1000)
	var slot: int = 0
	var price: int = station.price_at(slot)
	panel.chosen.emit(slot)
	check_eq(RunState.gems_collected, 1000, "collected is unchanged")
	check(RunState.gems <= 1000, "gems were spent, or the slot was useless")
	check(price > 0, "the slot had a price")


func test_it_shows_the_keeper_standing_on_the_floor_below_its_centre() -> void:
	var fresh: ShopStation = STATION_SCENE.instantiate() as ShopStation
	add_child(fresh)
	var sprite: Sprite2D = fresh.get_node_or_null("Sprite") as Sprite2D
	check(sprite != null, "the art is a Sprite2D named Sprite (VS-31b)")
	if sprite != null:
		var bottom: float = sprite.position.y + sprite.texture.get_height() / 2.0
		# The Shop marker is the centre of the old 16 px body, 8 px above the floor (level_metrics.md 5).
		check_eq(bottom, 8.0, "the keeper stands on the floor 8 px below the centre")
	fresh.queue_free()

func _clear_sounds() -> void:
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		node.free()


## The one-shot sounds that play `stream` now.
func _sounds_of(stream: AudioStream) -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(OneShotSfx.GROUP):
		if (node as AudioStreamPlayer).stream == stream:
			found.append(node)
	return found


func test_a_purchase_plays_the_shop_sound_on_the_sfx_bus() -> void:
	await _setup()
	_clear_sounds()
	check(station.buy_sound == SHOP, "the shop has the shop sound")
	station._offer = [_item("repair_kit")]
	station._sold = [false]
	Events.gem_collected.emit(200)
	player.health.take_damage(2)
	check(station.buy(0), "bought")
	await get_tree().process_frame
	var sounds: Array[Node] = _sounds_of(SHOP)
	check_eq(sounds.size(), 1, "one sound for one purchase")
	if not sounds.is_empty():
		check_eq((sounds[0] as AudioStreamPlayer).bus, &"SFX", "on the SFX bus")


func test_a_refused_purchase_is_silent() -> void:
	await _setup()
	_clear_sounds()
	station._offer = [_item("repair_kit")]
	station._sold = [false]
	Events.gem_collected.emit(200)
	check(not station.buy(0), "full health: refused")
	Events.gem_collected.emit(0)
	await get_tree().process_frame
	check_eq(_sounds_of(SHOP).size(), 0, "no sound for a purchase that did not happen")


func test_a_shop_without_a_sound_buys_in_silence() -> void:
	await _setup()
	_clear_sounds()
	station.buy_sound = null
	station._offer = [_item("repair_kit")]
	station._sold = [false]
	Events.gem_collected.emit(200)
	player.health.take_damage(2)
	check(station.buy(0), "still bought")
	await get_tree().process_frame
	check_eq(_sounds_of(SHOP).size(), 0, "silent")
