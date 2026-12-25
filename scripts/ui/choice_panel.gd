class_name ChoicePanel
extends CanvasLayer
## Choice panel shared by power-up rooms and shops (VS-12, GDD D-26, TDD 4.4).
##
## `open()` pauses the whole game: enemies, bullets and the gem streak timer stand still until the
## panel closes, so choosing never costs health or Frenzy. Left and right (`move_left`, `move_right`)
## move the selection, the one button (`jump`) takes the selected slot. A shop passes `allow_exit`
## to get one extra slot that leaves without taking anything; a power-up room has none.
##
## The panel knows nothing about upgrades or prices. It reports the chosen index through `chosen`
## (or `exited`) and the room that opened it does the rest.
## Lives in game.tscn, in group Groups.CHOICE_PANEL, with process_mode Always so it works while paused.

## The player took slot `index` of the entries passed to open().
signal chosen(index: int)
## The player took the exit slot (only when open() was called with allow_exit).
signal exited

## Tint of an icon (TDD 4.5).
const SELECTED_COLOR: Color = Color("ffffff")
const UNSELECTED_COLOR: Color = Color("aca6c6")
const DISABLED_COLOR: Color = Color("6e6a7c")
## Price the player cannot pay.
const TOO_EXPENSIVE_COLOR: Color = Color("ff3b4e")
const EXIT_TITLE: String = "Leave"
const EXIT_ICON: Texture2D = preload("res://assets/sprites/ui/shop/leave.png")
## The black band across the well, px. `Slots` and `Info` cover the same area.
const BAND_POSITION: Vector2 = Vector2(208, 108)
const BAND_SIZE: Vector2 = Vector2(224, 136)
const ICON_SIZE: float = 24.0
## Distance between the centres of two icons, px. Four of them fit the band.
const SLOT_SPACING: float = 48.0
## Top of an icon, of the selected icon and of the arrow, from the top of the band, px.
const ICON_Y: float = 28.0
const SELECTED_ICON_Y: float = 22.0
const ARROW_Y: float = 4.0
const ARROW_SIZE: float = 16.0
## Top of the description with and without a price above it, px.
const DESCRIPTION_Y: float = 76.0
const DESCRIPTION_Y_WITH_COST: float = 90.0

## Seconds after opening before the button works. The press that opened the panel must not also
## take a slot, and a fast double press should not either. Real time (the game is paused).
@export var confirm_lock: float = 0.25
## Speed of the arrow, frames per second.
@export var arrow_fps: float = 15.0
## The text starts this far to the side after the selection moves, px, and takes this long to arrive, s.
@export var slide_distance: float = 6.0
@export var slide_time: float = 0.1
## Sound of moving the selection from one slot to the next (TDD 2.5). Null = silent.
@export var move_sound: AudioStream = preload("res://assets/audio/sfx/menu-select.mp3")

## True while the panel is shown. Read only from outside.
var is_open: bool = false

var _entries: Array[ChoiceEntry] = []
var _allow_exit: bool = false
var _selected: int = 0
var _opened_at_msec: int = 0
var _slots: Array[TextureRect] = []
var _arrow_time: float = 0.0
var _slide: Tween

@onready var _title_label: Label = $TitleLabel
@onready var _slot_row: Control = $Slots
@onready var _arrow: Sprite2D = $Arrow
@onready var _info: Control = $Info
@onready var _name_label: Label = $Info/NameLabel
@onready var _cost: Control = $Info/Cost
@onready var _cost_label: Label = $Info/Cost/CostLabel
@onready var _description_label: Label = $Info/DescriptionLabel


func _ready() -> void:
	hide()
	set_process_unhandled_input(false)


func _exit_tree() -> void:
	# A panel freed while open (scene reload) must not leave the next scene paused.
	if is_open and is_inside_tree():
		get_tree().paused = false


func _process(delta: float) -> void:
	if not is_open:
		return
	_arrow_time += delta
	_arrow.frame = int(_arrow_time * arrow_fps) % _arrow.hframes


## Shows the panel with these slots (plus an exit slot if `allow_exit`) and pauses the game.
## Does nothing if the panel is already open or there is nothing to choose.
func open(title: String, entries: Array[ChoiceEntry], allow_exit: bool = false) -> void:
	if is_open or entries.is_empty():
		return
	_entries = entries
	_allow_exit = allow_exit
	_selected = 0
	_title_label.text = title
	_info.position = BAND_POSITION
	_rebuild_slots()
	is_open = true
	_opened_at_msec = Time.get_ticks_msec()
	show()
	set_process_unhandled_input(true)
	get_tree().paused = true


## Hides the panel and resumes the game. The button is released so the press that took a slot
## does not also jump the cat when play resumes.
func close() -> void:
	if not is_open:
		return
	is_open = false
	hide()
	set_process_unhandled_input(false)
	get_tree().paused = false
	Input.action_release(&"jump")


## Left edge of icon `index` out of `count`, from the left edge of the band, px.
static func slot_x(index: int, count: int) -> float:
	return (BAND_SIZE.x - ICON_SIZE) / 2.0 + (index - (count - 1) / 2.0) * SLOT_SPACING


## Number of slots on screen, including the exit slot.
func slot_count() -> int:
	return _entries.size() + (1 if _allow_exit else 0)


## Index of the selected slot. The exit slot, if there is one, comes last.
func selected_index() -> int:
	return _selected


## True while the selected slot is the exit slot.
func is_exit_selected() -> bool:
	return _allow_exit and _selected == _entries.size()


## Moves the selection by `step` slots, wrapping around at both ends.
func move_selection(step: int) -> void:
	if not is_open:
		return
	var before: int = _selected
	_selected = posmod(_selected + step, slot_count())
	_refresh_slots()
	_slide_info(signf(step))
	if _selected != before:
		OneShotSfx.play(get_tree(), move_sound, 0.03)


## Takes the selected slot: closes the panel, then emits `chosen` or `exited`. Does nothing during
## the lock after opening, or on a disabled slot.
func confirm() -> void:
	if not is_open or is_locked():
		return
	if is_exit_selected():
		close()
		exited.emit()
		return
	if not _entries[_selected].enabled:
		return
	var index: int = _selected
	close()
	chosen.emit(index)


## True during the first `confirm_lock` seconds after open().
func is_locked() -> bool:
	return float(Time.get_ticks_msec() - _opened_at_msec) / 1000.0 < confirm_lock


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(&"move_left"):
		move_selection(-1)
	elif event.is_action_pressed(&"move_right"):
		move_selection(1)
	elif event.is_action_pressed(&"jump"):
		confirm()
	else:
		return
	# The panel owns the input while it is open.
	get_viewport().set_input_as_handled()


func _rebuild_slots() -> void:
	for slot: TextureRect in _slots:
		_slot_row.remove_child(slot)
		slot.queue_free()
	_slots.clear()
	for i: int in slot_count():
		var icon: TextureRect = TextureRect.new()
		icon.texture = _entry(i).icon
		icon.size = Vector2(ICON_SIZE, ICON_SIZE)
		_slot_row.add_child(icon)
		_slots.append(icon)
	_refresh_slots()


## The entry of slot `index`. The exit slot comes after the entries passed to open().
func _entry(index: int) -> ChoiceEntry:
	if index < _entries.size():
		return _entries[index]
	return ChoiceEntry.make(EXIT_TITLE, "", EXIT_ICON)


## Raises and lights the selected icon, dims the others, and describes the selected one.
func _refresh_slots() -> void:
	for i: int in _slots.size():
		var selected: bool = i == _selected
		_slots[i].position = Vector2(slot_x(i, _slots.size()), SELECTED_ICON_Y if selected else ICON_Y)
		if not _entry(i).enabled:
			_slots[i].modulate = DISABLED_COLOR
		else:
			_slots[i].modulate = SELECTED_COLOR if selected else UNSELECTED_COLOR
	_arrow.position = BAND_POSITION + Vector2(slot_x(_selected, _slots.size()) + (ICON_SIZE - ARROW_SIZE) / 2.0, ARROW_Y)
	_describe(_entry(_selected))


func _describe(entry: ChoiceEntry) -> void:
	_name_label.text = entry.title
	_cost.visible = entry.cost_text != ""
	_cost_label.text = entry.cost_text
	if entry.too_expensive:
		_cost_label.modulate = TOO_EXPENSIVE_COLOR
	else:
		_cost_label.modulate = SELECTED_COLOR if entry.enabled else DISABLED_COLOR
	_description_label.text = entry.description
	_description_label.position.y = DESCRIPTION_Y_WITH_COST if _cost.visible else DESCRIPTION_Y
	# The label grows with long text and would keep that height for a shorter one.
	_description_label.size.y = 0.0


## Moves the text in from the side the selection moved to. The node runs while the game is paused
## (process_mode Always), so its tween does too.
func _slide_info(direction: float) -> void:
	if _slide != null:
		_slide.kill()
	_set_info_offset(slide_distance * direction)
	_slide = create_tween()
	_slide.tween_method(_set_info_offset, slide_distance * direction, 0.0, slide_time)


func _set_info_offset(offset: float) -> void:
	_info.position.x = BAND_POSITION.x + roundf(offset)
