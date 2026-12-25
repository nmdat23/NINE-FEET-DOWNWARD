class_name PowerUpStation
extends Area2D
## The object of a power-up room (VS-12, GDD 3.9, D-20, D-26, TDD 4.4).
##
## When the cat stands still on the ground next to it, the one button opens the choice panel
## with `choice_count` random upgrades from `pool` (never one the run already has). The player
## takes one for free, RunState applies it, and the station is spent for the rest of the run.
## There is no exit slot: the upgrade is free (D-26).
##
## Art (VS-31b): a gem floating in a bubble. Taking the upgrade plays `pop` on the Sprite (the
## bubble flashes three times and bursts), which then rests on `spent`, the empty base.
##
## It reaches the player only through `Player.enter_interact_zone()` and the signal
## `Player.interact_requested`. The panel is found by group (Groups.CHOICE_PANEL); without one it
## logs an error and does nothing.

## Upgrades this room draws from.
@export var pool: UpgradePool
## Slots on the panel. 3 in the GDD. The Extra choice upgrade adds `RunState.extra_choices` to it (4).
@export var choice_count: int = 3
@export var panel_title: String = "Choose an upgrade"
## Sound of taking an upgrade (TDD 2.5). Null = silent.
@export var take_sound: AudioStream = preload("res://assets/audio/sfx/upgrade.mp3")

## True once the player took an upgrade here. Read only from outside.
var is_spent: bool = false

var _player: Player
var _offered: Array[UpgradeData] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	_rng.randomize()
	_sprite.play(&"idle")
	_sprite.animation_finished.connect(_on_sprite_finished)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


## Opens the panel with this room's offer. Called by the player's `interact_requested`.
func open_panel() -> void:
	if is_spent:
		return
	var panel: ChoicePanel = get_tree().get_first_node_in_group(Groups.CHOICE_PANEL) as ChoicePanel
	if panel == null:
		push_error("PowerUpStation: no node in group 'choice_panel' (TDD 4.4)")
		return
	if pool == null:
		push_error("PowerUpStation: no upgrade pool")
		return
	_offered = UpgradePool.pick(pool.upgrades, choice_count + RunState.extra_choices, _rng, RunState.upgrades)
	if _offered.is_empty():
		return
	var entries: Array[ChoiceEntry] = []
	for upgrade: UpgradeData in _offered:
		entries.append(ChoiceEntry.make(upgrade.display_name, upgrade.description, upgrade.icon))
	panel.chosen.connect(_on_panel_chosen, CONNECT_ONE_SHOT)
	panel.open(panel_title, entries, false)


func _on_panel_chosen(index: int) -> void:
	if RunState.add_upgrade(_offered[index]):
		OneShotSfx.play(get_tree(), take_sound, 0.03)
	_spend()


func _spend() -> void:
	is_spent = true
	_release_player()
	_sprite.play(&"pop")


func _process(_delta: float) -> void:
	# Slow moment (GDD 3.9): the world, this station included, runs slower.
	_sprite.speed_scale = RunState.world_speed


func _on_sprite_finished() -> void:
	if _sprite.animation == &"pop":
		_sprite.play(&"spent")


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
