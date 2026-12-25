class_name ShopStation
extends Area2D
## The object of a shop (VS-14, GDD 3.8, D-20, D-26, D-27, TDD 5.8).
##
## When the cat stands still on the ground next to it, the one button opens the choice panel with
## `choice_count` items from `stock`, without repeats, and an exit slot. Slot 1 always holds a cheap
## item (1x), and the plain repair kit when the cat has 1 health or less. Buying spends gems through
## `RunState.spend_gems()` and applies the item; the panel closes, and the button opens it again to
## buy more. The offer is rolled once, the first time the shop opens, so leaving and coming back
## never rerolls it. A bought slot stays on the panel as "Sold out".
##
## It reaches the player only through `Player.enter_interact_zone()` and `Player.interact_requested`,
## like PowerUpStation. The panel is found by group (Groups.CHOICE_PANEL).

## Items below or at this price are cheap: slot 1 is one of them (GDD 3.8).
const CHEAP_UNITS: float = 1.0

## What this shop sells and what a price unit costs.
@export var stock: ShopStock
## Slots on the panel, not counting the exit slot. 3 in the GDD.
@export var choice_count: int = 3
## Prices rise in each later biome (GDD 3.8): the biome's shop sets this above 1. The Member card
## upgrade lowers every price on top of it (`RunState.shop_price_scale`).
@export var price_scale: float = 1.0
@export var panel_title: String = "Shop"
## Look of a shop with nothing left to sell.
@export var spent_color: Color = Color(0.35, 0.35, 0.4, 1.0)
## Sound of a purchase (TDD 2.5). Null = silent.
@export var buy_sound: AudioStream = preload("res://assets/audio/sfx/shop.mp3")

## True once every offered item is sold. Read only from outside.
var is_spent: bool = false

var _player: Player
var _offer: Array[ShopItemData] = []
var _sold: Array[bool] = []
var _listening: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var _body: Node2D = $Sprite


func _ready() -> void:
	_rng.randomize()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


## Price of `item` in gems: units times `gems_per_unit` times `scale`, rounded to a multiple of
## `round_to` (at least one such step).
static func price_of(item: ShopItemData, gems_per_unit: int, scale: float, round_to: int) -> int:
	var raw: float = item.price_units * float(gems_per_unit) * scale
	if round_to <= 1:
		return roundi(raw)
	return maxi(roundi(raw / float(round_to)) * round_to, round_to)


## Picks what a shop offers (GDD 3.8): up to `count` different items. Slot 1 is the plain repair kit
## if `health` is 1 or less, otherwise a random cheap item (or any item when none is cheap). The
## other slots are random. `items` is not changed.
static func pick_offer(items: Array[ShopItemData], count: int, rng: RandomNumberGenerator,
		health: int) -> Array[ShopItemData]:
	var offer: Array[ShopItemData] = []
	var left: Array[ShopItemData] = items.duplicate()
	if left.is_empty() or count <= 0:
		return offer
	var first: ShopItemData = null
	if health <= 1:
		for item: ShopItemData in left:
			if item.is_basic_heal:
				first = item
				break
	if first == null:
		var cheap: Array[ShopItemData] = []
		for item: ShopItemData in left:
			if item.price_units <= CHEAP_UNITS:
				cheap.append(item)
		var source: Array[ShopItemData] = cheap if not cheap.is_empty() else left
		first = source[rng.randi_range(0, source.size() - 1)]
	offer.append(first)
	left.erase(first)
	while offer.size() < count and not left.is_empty():
		var index: int = rng.randi_range(0, left.size() - 1)
		offer.append(left[index])
		left.remove_at(index)
	return offer


## The items on offer, in slot order. Empty until the shop has been opened once.
func offered() -> Array[ShopItemData]:
	return _offer


## Price of the item in slot `index`, in gems: the biome's `price_scale` times the run's
## `shop_price_scale` (the Member card upgrade).
func price_at(index: int) -> int:
	return price_of(_offer[index], stock.gems_per_unit, price_scale * RunState.shop_price_scale,
			stock.round_to)


## Opens the panel with this shop's offer. Called by the player's `interact_requested`.
func open_panel() -> void:
	if is_spent or _listening:
		return
	var panel: ChoicePanel = get_tree().get_first_node_in_group(Groups.CHOICE_PANEL) as ChoicePanel
	if panel == null:
		push_error("ShopStation: no node in group 'choice_panel' (TDD 4.4)")
		return
	if stock == null or _player == null:
		push_error("ShopStation: no stock, or no player next to it")
		return
	if _offer.is_empty():
		_offer = pick_offer(stock.items, choice_count, _rng, _player.health.current)
		_sold.clear()
		_sold.resize(_offer.size())
		_sold.fill(false)
	if _offer.is_empty():
		return
	panel.chosen.connect(_on_panel_chosen)
	panel.exited.connect(_on_panel_exited)
	_listening = true
	panel.open("%s    Gems: %d" % [panel_title, RunState.gems], build_entries(), true)
	if not panel.is_open:
		_stop_listening(panel)


## What the panel shows for each slot: price, and greyed out when sold, unaffordable or useless.
func build_entries() -> Array[ChoiceEntry]:
	var entries: Array[ChoiceEntry] = []
	for i: int in _offer.size():
		var item: ShopItemData = _offer[i]
		if _sold[i]:
			entries.append(ChoiceEntry.make("Sold out", "", item.icon, "", false))
			continue
		var price: int = price_at(i)
		var useful: bool = _is_useful(item)
		var description: String = item.description if useful else "%s (health is full)" % item.description
		var affordable: bool = RunState.gems >= price
		entries.append(ChoiceEntry.make(item.display_name, description, item.icon,
				str(price), useful and affordable, not affordable))
	return entries


## Buys the item in slot `index`: spends the gems and applies it. Returns false, and changes
## nothing, if the slot is sold, useless, too expensive or does not exist.
func buy(index: int) -> bool:
	if _player == null or index < 0 or index >= _offer.size() or _sold[index]:
		return false
	var item: ShopItemData = _offer[index]
	if not _is_useful(item) or not RunState.spend_gems(price_at(index)):
		return false
	var health: HealthComponent = _player.health
	if item.max_health > 0:
		health.raise_max(item.max_health)
	if item.heal > 0:
		health.heal(item.heal)
	if item.max_ammo > 0:
		RunState.add_max_ammo(item.max_ammo)
	_sold[index] = true
	OneShotSfx.play(get_tree(), buy_sound, 0.03)
	if not _sold.has(false):
		_spend()
	return true


func _is_useful(item: ShopItemData) -> bool:
	# A plain heal is no use at full health. Anything that also raises a maximum always is.
	if item.heal > 0 and item.max_health == 0 and item.max_ammo == 0:
		return _player.health.current < _player.health.max_health
	return true


func _on_panel_chosen(index: int) -> void:
	_stop_listening(get_tree().get_first_node_in_group(Groups.CHOICE_PANEL) as ChoicePanel)
	buy(index)


func _on_panel_exited() -> void:
	_stop_listening(get_tree().get_first_node_in_group(Groups.CHOICE_PANEL) as ChoicePanel)


func _stop_listening(panel: ChoicePanel) -> void:
	_listening = false
	if panel == null:
		return
	if panel.chosen.is_connected(_on_panel_chosen):
		panel.chosen.disconnect(_on_panel_chosen)
	if panel.exited.is_connected(_on_panel_exited):
		panel.exited.disconnect(_on_panel_exited)


func _spend() -> void:
	is_spent = true
	_release_player()
	_body.modulate = spent_color


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null or _player != null or is_spent:
		return
	_player = player
	_player.enter_interact_zone()
	_player.interact_requested.connect(open_panel)


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_release_player()


func _release_player() -> void:
	if _player == null:
		return
	_player.exit_interact_zone()
	if _player.interact_requested.is_connected(open_panel):
		_player.interact_requested.disconnect(open_panel)
	_player = null
