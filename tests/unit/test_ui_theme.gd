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
		&"SelectedPanel": &"PanelContainer",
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
		check(width <= 124.0, "\"%s\" is %d px wide, a slot has 124" % [display_name, int(width)])
