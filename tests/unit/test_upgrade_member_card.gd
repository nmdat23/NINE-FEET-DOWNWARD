extends TestCase
## Member card (GDD 3.9 row 12): every shop price is 10% lower.

const MEMBER_CARD: UpgradeData = preload("res://resources/upgrades/member_card.tres")
const STATION_SCENE: PackedScene = preload("res://scenes/rooms/shop_station.tscn")
const STOCK: ShopStock = preload("res://resources/shop/shop_stock.tres")


func _ready() -> void:
	var base: WeaponData = load("res://resources/weapons/basic_blaster.tres") as WeaponData
	RunState.set_bases(load("res://resources/player/player_tuning.tres") as PlayerTuning, base)
	RunState.reset()


func _exit_tree() -> void:
	RunState.reset()


func _item(id: String) -> ShopItemData:
	for item: ShopItemData in STOCK.items:
		if String(item.id) == id:
			return item
	return null


## A shop that offers exactly `ids`, not yet opened.
func _shop(ids: Array[String]) -> ShopStation:
	var station: ShopStation = STATION_SCENE.instantiate() as ShopStation
	add_child(station)
	for id: String in ids:
		station._offer.append(_item(id))
	return station


func test_the_default_is_full_price() -> void:
	check_eq(RunState.shop_price_scale, 1.0, "no card, no discount")


func test_taking_it_sets_the_discount() -> void:
	RunState.add_upgrade(MEMBER_CARD)
	check_eq(RunState.shop_price_scale, 0.9, "10% lower")


func test_every_item_gets_cheaper() -> void:
	var station: ShopStation = _shop(["repair_kit", "large_repair_kit", "extra_magazine", "armour_plate"])
	check_eq(station.price_at(0), 60, "full price: 60")
	check_eq(station.price_at(3), 180, "full price: 180")
	RunState.add_upgrade(MEMBER_CARD)
	check_eq(station.price_at(0), 50, "60 becomes 50 (54 rounded to 10)")
	check_eq(station.price_at(1), 90, "100 becomes 90")
	check_eq(station.price_at(2), 50, "60 becomes 50")
	check_eq(station.price_at(3), 160, "180 becomes 160 (162 rounded to 10)")


func test_it_stacks_with_the_biome_price_scale() -> void:
	var station: ShopStation = _shop(["armour_plate"])
	station.price_scale = 1.5
	check_eq(station.price_at(0), 270, "biome only: 180 x 1.5")
	RunState.add_upgrade(MEMBER_CARD)
	check_eq(station.price_at(0), 240, "biome and card: 180 x 1.5 x 0.9 = 243, rounded to 240")


func test_buying_with_the_card_spends_the_lower_price() -> void:
	RunState.add_upgrade(MEMBER_CARD)
	Events.gem_collected.emit(100)
	check(RunState.spend_gems(50), "50 gems are enough for a magazine")
	check_eq(RunState.gems, 50, "50 left")
	check_eq(RunState.gems_collected, 100, "collected is unchanged")


func test_taking_it_twice_does_not_stack_and_the_next_run_pays_full_price() -> void:
	RunState.add_upgrade(MEMBER_CARD)
	RunState.add_upgrade(MEMBER_CARD)
	check_eq(RunState.shop_price_scale, 0.9, "still 0.9")
	RunState.reset()
	check_eq(RunState.shop_price_scale, 1.0, "the next run starts at full price")
