extends TestCase
## VS-34: one theme for every UI screen (TDD 4.5). Text must use a font at its native size or a
## whole multiple of it, otherwise the pixels of the glyphs are distorted.

const THEME_PATH: String = "res://resources/ui/game_theme.tres"
const MAIN_FONT_PATH: String = "res://assets/fonts/press_start_2p.ttf"
const BODY_FONT_PATH: String = "res://assets/fonts/ark_pixel_10px.ttf"
## Native size of each font, px.
const NATIVE_SIZE: Dictionary[String, int] = {
	MAIN_FONT_PATH: 8,
	BODY_FONT_PATH: 10,
}
const SCREEN: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const POOL_PATH: String = "res://resources/upgrades/upgrade_pool.tres"
const STOCK_PATH: String = "res://resources/shop/shop_stock.tres"


func test_the_project_uses_the_theme() -> void:
	check_eq(ProjectSettings.get_setting("gui/theme/custom", ""), THEME_PATH, "every screen gets the theme")
	check(load(THEME_PATH) is Theme, "the theme loads")


func test_fonts_are_imported_for_pixel_art() -> void:
	for path: String in NATIVE_SIZE:
		var font: FontFile = load(path) as FontFile
		check(font != null, "%s loads" % path)
		if font == null:
			continue
		check_eq(font.antialiasing, TextServer.FONT_ANTIALIASING_NONE, "%s: no antialiasing" % path)
		check_eq(font.hinting, TextServer.HINTING_NONE, "%s: no hinting" % path)
		check_eq(font.subpixel_positioning, TextServer.SUBPIXEL_POSITIONING_DISABLED, "%s: whole pixels" % path)
		check(not font.allow_system_fallback, "%s: the same text on every machine" % path)


func test_theme_has_the_shared_styles() -> void:
	var theme: Theme = load(THEME_PATH) as Theme
	check(theme != null, "the theme loads")
	if theme == null:
		return
	check_eq(theme.default_font.resource_path, MAIN_FONT_PATH, "main font")
	check_eq(theme.default_font_size, 8, "main font size")
	var bases: Dictionary[StringName, StringName] = {
		&"BodyLabel": &"Label",
		&"HintLabel": &"Label",
		&"TitleLabel": &"Label",
		&"CursorButton": &"Button",
	}
	for variation: StringName in bases:
		check_eq(theme.get_type_variation_base(variation), bases[variation], "base of %s" % variation)


func test_every_name_fits_on_one_line() -> void:
	var font: Font = load(MAIN_FONT_PATH) as Font
	check(font != null, "the main font loads")
	if font == null:
		return
	var names: Array[String] = []
	for upgrade: UpgradeData in (load(POOL_PATH) as UpgradePool).upgrades:
		names.append(upgrade.display_name)
	for item: ShopItemData in (load(STOCK_PATH) as ShopStock).items:
		names.append(item.display_name)
	for display_name: String in names:
		var width: float = font.get_string_size(display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		check(width <= 208.0, "\"%s\" is %d px wide, the panel has 208" % [display_name, int(width)])


func _exit_tree() -> void:
	get_tree().paused = false
	Input.action_release("jump")


func _spawn(path: String) -> Node:
	var node: Node = (load(path) as PackedScene).instantiate()
	add_child(node)
	return node


func _open_panel(entries: Array[ChoiceEntry], allow_exit: bool) -> ChoicePanel:
	var panel: ChoicePanel = _spawn("res://scenes/ui/choice_panel.tscn") as ChoicePanel
	panel.open("Choose an upgrade", entries, allow_exit)
	# Containers sort their children at the end of the frame.
	await get_tree().process_frame
	await get_tree().process_frame
	return panel


## The four upgrades with the longest descriptions.
func _longest_upgrades() -> Array[ChoiceEntry]:
	var upgrades: Array[UpgradeData] = (load(POOL_PATH) as UpgradePool).upgrades.duplicate()
	upgrades.sort_custom(func(a: UpgradeData, b: UpgradeData) -> bool:
		return a.description.length() > b.description.length())
	var entries: Array[ChoiceEntry] = []
	for upgrade: UpgradeData in upgrades.slice(0, 4):
		entries.append(ChoiceEntry.make(upgrade.display_name, upgrade.description, upgrade.icon))
	return entries


## The three shop items with the longest descriptions, with the longest text the shop can show.
func _longest_shop_items() -> Array[ChoiceEntry]:
	var items: Array[ShopItemData] = (load(STOCK_PATH) as ShopStock).items.duplicate()
	items.sort_custom(func(a: ShopItemData, b: ShopItemData) -> bool:
		return a.description.length() > b.description.length())
	var entries: Array[ChoiceEntry] = []
	for item: ShopItemData in items.slice(0, 3):
		entries.append(ChoiceEntry.make(item.display_name,
				"%s (health is full)" % item.description, item.icon, "9999"))
	return entries


func _check_text(root: Node, screen: String) -> void:
	var controls: Array[Node] = root.find_children("*", "Label", true, false)
	controls.append_array(root.find_children("*", "Button", true, false))
	check(not controls.is_empty(), "%s has text to check" % screen)
	for node: Node in controls:
		var control: Control = node as Control
		var font: Font = control.get_theme_font(&"font")
		var size: int = control.get_theme_font_size(&"font_size")
		var native: int = NATIVE_SIZE.get(font.resource_path, 0)
		check(native > 0, "%s/%s uses a font of the theme" % [screen, control.name])
		if native > 0:
			check_eq(size % native, 0, "%s/%s: size %d is not a multiple of %d" % [screen, control.name, size, native])


func _check_inside_screen(panel: ChoicePanel) -> void:
	var band: Rect2 = Rect2(ChoicePanel.BAND_POSITION, ChoicePanel.BAND_SIZE)
	for slot: Node in panel.get_node("Slots").get_children():
		check(band.encloses((slot as Control).get_global_rect()), "every icon is in the band")
	for i: int in panel.slot_count():
		await get_tree().process_frame
		await get_tree().process_frame
		var name_label: Label = panel.get_node("Info/NameLabel") as Label
		var description: Label = panel.get_node("Info/DescriptionLabel") as Label
		check_eq(name_label.get_line_count(), 1, "\"%s\" is one line" % name_label.text)
		check(description.get_global_rect().end.y <= band.end.y - 3.0,
				"the description of \"%s\" ends above the line, got %f" % [name_label.text, description.get_global_rect().end.y])
		panel.move_selection(1)


## Every page of the pause menu, with the widest values it can show.
func test_every_pause_menu_page_fits_and_uses_the_theme() -> void:
	var saved_total: int = SaveData.total_gems
	SaveData.total_gems = 9999999
	var menu: PauseMenu = _spawn("res://scenes/ui/pause_menu.tscn") as PauseMenu
	menu.open(true)
	var entrances: Array[StringName] = [&"", PauseMenu.ITEM_SETTINGS, PauseMenu.ITEM_RESTART, PauseMenu.ITEM_QUIT]
	for entrance: StringName in entrances:
		if entrance != &"":
			while menu.selected_id() != entrance:
				menu.move_selection(1)
			menu.select()
		# Containers sort their children at the end of the frame.
		await get_tree().process_frame
		await get_tree().process_frame
		var page: String = "pause_menu/%s" % (menu.get_node("Center/Box/TitleLabel") as Label).text
		_check_text(menu, page)
		var box: Rect2 = (menu.get_node("Center/Box") as Control).get_global_rect()
		var hint: Rect2 = (menu.get_node("HintLabel") as Control).get_global_rect()
		check(SCREEN.encloses(box), "%s fits 640x360, got %s" % [page, box])
		check(SCREEN.encloses(hint), "%s: the key hint fits, got %s" % [page, hint])
		check(not box.intersects(hint), "%s does not cover the key hint" % page)
		if entrance != &"":
			menu.back()
	SaveData.total_gems = saved_total


func test_screens_use_fonts_at_whole_multiples() -> void:
	_check_text(_spawn("res://scenes/ui/hud.tscn"), "hud")
	_check_text(_spawn("res://scenes/ui/run_results.tscn"), "run_results")
	_check_text(_spawn("res://scenes/game/surface_title.tscn"), "surface_title")
	# The overlay's script needs a player next to it. Only its label matters here.
	var overlay: Node = (load("res://scenes/ui/debug_overlay.tscn") as PackedScene).instantiate()
	overlay.set_script(null)
	add_child(overlay)
	_check_text(overlay, "debug_overlay")
	_check_text(await _open_panel(_longest_shop_items(), true), "choice_panel")


func test_four_longest_upgrades_fit_the_screen() -> void:
	await _check_inside_screen(await _open_panel(_longest_upgrades(), false))


func test_a_full_shop_fits_the_screen() -> void:
	await _check_inside_screen(await _open_panel(_longest_shop_items(), true))
