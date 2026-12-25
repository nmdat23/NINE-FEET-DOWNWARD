class_name PauseMenu
extends CanvasLayer
## Pause menu with the settings and the Restart and Quit questions (VS-04, TDD 4.6, GDD D-31).
##
## `open()` pauses the whole game. The menu never reloads or quits by itself: it closes, then emits
## `restart_requested` or `quit_requested`, and game.gd does the rest. Settings go through GameSettings.
## Lives in game.tscn with process_mode Always, so it works while the game is paused.

## The player confirmed Restart. The menu is already closed and the game no longer paused.
signal restart_requested
## The player confirmed Quit. Same state as above.
signal quit_requested

enum Page { PAUSED, SETTINGS, CONFIRM_RESTART, CONFIRM_QUIT }

const ITEM_RESUME: StringName = &"resume"
const ITEM_RESTART: StringName = &"restart"
const ITEM_SETTINGS: StringName = &"settings"
const ITEM_QUIT: StringName = &"quit"
const ITEM_BACK: StringName = &"back"
const ITEM_SHAKE: StringName = &"shake"
const ITEM_SOUND: StringName = &"sound"
const ITEM_FULLSCREEN: StringName = &"fullscreen"
const ITEM_YES: StringName = &"yes"
const ITEM_NO: StringName = &"no"

const ITEM_TEXT: Dictionary[StringName, String] = {
	ITEM_RESUME: "Resume",
	ITEM_RESTART: "Restart",
	ITEM_SETTINGS: "Settings",
	ITEM_QUIT: "Quit",
	ITEM_BACK: "Back",
	ITEM_SHAKE: "Shake",
	ITEM_SOUND: "Sound",
	ITEM_FULLSCREEN: "Fullscreen",
	ITEM_YES: "Yes",
	ITEM_NO: "No",
}
const PAGE_TITLE: Dictionary[Page, String] = {
	Page.PAUSED: "Paused",
	Page.SETTINGS: "Settings",
	Page.CONFIRM_RESTART: "Restart?",
	Page.CONFIRM_QUIT: "Quit?",
}
## Item of the first page that leads to each other page. Going back puts the cursor there.
const PAGE_ENTRANCE: Dictionary[Page, StringName] = {
	Page.SETTINGS: ITEM_SETTINGS,
	Page.CONFIRM_RESTART: ITEM_RESTART,
	Page.CONFIRM_QUIT: ITEM_QUIT,
}

## Colours from the table in TDD 4.5.
const SELECTED_COLOR: Color = Color("faf9fa")
const UNSELECTED_COLOR: Color = Color("aca6c6")
const CURSOR_COLOR: Color = Color("ffe14d")
## Width of the column that holds the cursor, px.
const CURSOR_WIDTH: float = 14.0

## Sound of moving the cursor from one item to the next (TDD 2.5). Null = silent.
@export var move_sound: AudioStream = preload("res://assets/audio/sfx/menu-select.mp3")

## True while the menu is shown. Read only from outside.
var is_open: bool = false

var _in_run: bool = false
var _page: Page = Page.PAUSED
var _items: Array[StringName] = []
var _selected: int = 0

@onready var _title_label: Label = $Center/Box/TitleLabel
@onready var _warning_label: Label = $Center/Box/WarningLabel
@onready var _item_box: VBoxContainer = $Center/Box/Items
@onready var _total_gems_label: Label = $Center/Box/TotalGemsLabel


func _ready() -> void:
	hide()
	set_process_unhandled_input(false)


func _exit_tree() -> void:
	# A menu freed while open (scene reload) must not leave the next scene paused.
	if is_open and is_inside_tree():
		get_tree().paused = false


## Pauses the game and shows the first page. `in_run` is false while the cat is still at the mouth
## of the well: there is nothing to restart and no gem to lose.
## Does nothing if the menu is open or something else already paused the game.
func open(in_run: bool) -> void:
	if is_open or get_tree().paused:
		return
	_in_run = in_run
	is_open = true
	_show_page(Page.PAUSED)
	show()
	set_process_unhandled_input(true)
	get_tree().paused = true


## Hides the menu and resumes the game. The button is released so the press that chose an item
## does not also jump the cat.
func close() -> void:
	if not is_open:
		return
	is_open = false
	hide()
	set_process_unhandled_input(false)
	get_tree().paused = false
	Input.action_release(&"jump")


## Items of the current page, top to bottom.
func item_ids() -> Array[StringName]:
	return _items


## The item the cursor is on.
func selected_id() -> StringName:
	return _items[_selected]


## Moves the cursor by `step` items, wrapping around at both ends.
func move_selection(step: int) -> void:
	if not is_open:
		return
	var before: int = _selected
	_selected = posmod(_selected + step, _items.size())
	_refresh_items()
	if _selected != before:
		OneShotSfx.play(get_tree(), move_sound, 0.03)


## Takes the item the cursor is on.
func select() -> void:
	if not is_open:
		return
	match selected_id():
		ITEM_RESUME:
			close()
		ITEM_RESTART:
			_show_page(Page.CONFIRM_RESTART)
		ITEM_SETTINGS:
			_show_page(Page.SETTINGS)
		ITEM_QUIT:
			_show_page(Page.CONFIRM_QUIT)
		ITEM_BACK, ITEM_NO:
			back()
		ITEM_SHAKE:
			GameSettings.set_screen_shake(not SaveData.screen_shake)
			_refresh_items()
		ITEM_SOUND:
			GameSettings.set_sfx_volume(GameSettings.next_volume(SaveData.sfx_volume))
			_refresh_items()
		ITEM_FULLSCREEN:
			GameSettings.set_fullscreen(not SaveData.fullscreen)
			_refresh_items()
		ITEM_YES:
			_accept_question()


## One step back: closes the first page, and returns from any other page to the item that opened it.
func back() -> void:
	if not is_open:
		return
	if _page == Page.PAUSED:
		close()
	else:
		_show_page(Page.PAUSED, PAGE_ENTRANCE[_page])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	# Taken first: confirming Restart can remove this node from the tree.
	var viewport: Viewport = get_viewport()
	if event.is_action_pressed(&"pause"):
		back()
	elif event.is_action_pressed(&"move_left") or event.is_action_pressed(&"ui_up"):
		move_selection(-1)
	elif event.is_action_pressed(&"move_right") or event.is_action_pressed(&"ui_down"):
		move_selection(1)
	elif event.is_action_pressed(&"jump") or event.is_action_pressed(&"ui_accept"):
		select()
	else:
		return
	# The menu owns the input while it is open.
	viewport.set_input_as_handled()


## Closes before emitting, so the next scene never starts paused.
func _accept_question() -> void:
	var quitting: bool = _page == Page.CONFIRM_QUIT
	close()
	if quitting:
		quit_requested.emit()
	else:
		restart_requested.emit()


func _items_of(page: Page) -> Array[StringName]:
	match page:
		Page.SETTINGS:
			return [ITEM_BACK, ITEM_SHAKE, ITEM_SOUND, ITEM_FULLSCREEN]
		Page.CONFIRM_RESTART, Page.CONFIRM_QUIT:
			return [ITEM_YES, ITEM_NO]
	if _in_run:
		return [ITEM_RESUME, ITEM_RESTART, ITEM_SETTINGS, ITEM_QUIT]
	return [ITEM_RESUME, ITEM_SETTINGS, ITEM_QUIT]


func _show_page(page: Page, selected: StringName = &"") -> void:
	_page = page
	_items = _items_of(page)
	_selected = maxi(_items.find(selected), 0)
	_title_label.text = PAGE_TITLE[page]
	_warning_label.visible = _in_run and (page == Page.CONFIRM_RESTART or page == Page.CONFIRM_QUIT)
	_total_gems_label.visible = page == Page.PAUSED
	_total_gems_label.text = "Total gems: %d" % SaveData.total_gems
	for row: Node in _item_box.get_children():
		_item_box.remove_child(row)
		row.queue_free()
	for id: StringName in _items:
		_add_row(ITEM_TEXT[id])
	_refresh_items()


## One row: cursor, name, value. Rows are in the same order as `_items`.
func _add_row(text: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	var cursor: Label = Label.new()
	cursor.name = "Cursor"
	cursor.custom_minimum_size = Vector2(CURSOR_WIDTH, 0.0)
	cursor.add_theme_color_override("font_color", CURSOR_COLOR)
	row.add_child(cursor)
	var title: Label = Label.new()
	title.name = "Name"
	title.text = text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	var value: Label = Label.new()
	value.name = "Value"
	row.add_child(value)
	_item_box.add_child(row)


func _refresh_items() -> void:
	for i: int in _items.size():
		var row: Node = _item_box.get_child(i)
		var color: Color = SELECTED_COLOR if i == _selected else UNSELECTED_COLOR
		(row.get_node("Cursor") as Label).text = ">" if i == _selected else ""
		for column: String in ["Name", "Value"]:
			(row.get_node(column) as Label).add_theme_color_override("font_color", color)
		(row.get_node("Value") as Label).text = _value_text(_items[i])


## Current value of a setting, empty for every other item.
func _value_text(id: StringName) -> String:
	match id:
		ITEM_SHAKE:
			return "ON" if SaveData.screen_shake else "OFF"
		ITEM_SOUND:
			return "%d%%" % SaveData.sfx_volume
		ITEM_FULLSCREEN:
			return "ON" if SaveData.fullscreen else "OFF"
	return ""
