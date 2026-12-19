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

## Tint of a slot's content (icon and text). The border comes from the theme (TDD 4.5).
const SELECTED_COLOR: Color = Color("ffffff")
const UNSELECTED_COLOR: Color = Color("aca6c6")
const DISABLED_COLOR: Color = Color("6e6a7c")
## Theme types (TDD 4.5). An empty name is the default look of the node.
const SELECTED_PANEL: StringName = &"SelectedPanel"
const BODY_LABEL: StringName = &"BodyLabel"
const EXIT_TITLE: String = "Leave"

## Seconds after opening before the button works. The press that opened the panel must not also
## take a slot, and a fast double press should not either. Real time (the game is paused).
@export var confirm_lock: float = 0.25
## Width of one slot, px. Four slots (the Extra choice upgrade) still fit the 640 px screen.
@export var slot_width: float = 140.0

## True while the panel is shown. Read only from outside.
var is_open: bool = false

var _entries: Array[ChoiceEntry] = []
var _allow_exit: bool = false
var _selected: int = 0
var _opened_at_msec: int = 0
var _slots: Array[PanelContainer] = []

@onready var _title_label: Label = $Center/Box/TitleLabel
@onready var _slot_row: HBoxContainer = $Center/Box/Slots


func _ready() -> void:
	hide()
	set_process_unhandled_input(false)


func _exit_tree() -> void:
	# A panel freed while open (scene reload) must not leave the next scene paused.
	if is_open and is_inside_tree():
		get_tree().paused = false


## Shows the panel with these slots (plus an exit slot if `allow_exit`) and pauses the game.
## Does nothing if the panel is already open or there is nothing to choose.
func open(title: String, entries: Array[ChoiceEntry], allow_exit: bool = false) -> void:
	if is_open or entries.is_empty():
		return
	_entries = entries
	_allow_exit = allow_exit
	_selected = 0
	_title_label.text = title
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
	_selected = posmod(_selected + step, slot_count())
	_refresh_slots()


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
	for slot: PanelContainer in _slots:
		_slot_row.remove_child(slot)
		slot.queue_free()
	_slots.clear()
	for entry: ChoiceEntry in _entries:
		_add_slot(entry)
	if _allow_exit:
		_add_slot(ChoiceEntry.make(EXIT_TITLE, ""))
	_refresh_slots()


func _add_slot(entry: ChoiceEntry) -> void:
	var slot: PanelContainer = PanelContainer.new()
	slot.custom_minimum_size = Vector2(slot_width, 110.0)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	slot.add_child(box)
	if entry.icon != null:
		var icon: TextureRect = TextureRect.new()
		icon.texture = entry.icon
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		box.add_child(icon)
	box.add_child(_make_label(entry.title))
	if entry.description != "":
		box.add_child(_make_label(entry.description, BODY_LABEL))
	if entry.cost_text != "":
		box.add_child(_make_label(entry.cost_text))
	_slot_row.add_child(slot)
	_slots.append(slot)


func _make_label(text: String, variation: StringName = &"") -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(slot_width - 16.0, 0.0)
	label.theme_type_variation = variation
	return label


## Marks the selected slot with the bright border. Content is dim when not selected and grey when
## disabled. Only the content is tinted, so the border keeps its theme colour.
func _refresh_slots() -> void:
	for i: int in _slots.size():
		var selected: bool = i == _selected
		var disabled: bool = i < _entries.size() and not _entries[i].enabled
		_slots[i].theme_type_variation = SELECTED_PANEL if selected else &""
		var content: CanvasItem = _slots[i].get_child(0) as CanvasItem
		if disabled:
			content.modulate = DISABLED_COLOR
		else:
			content.modulate = SELECTED_COLOR if selected else UNSELECTED_COLOR
