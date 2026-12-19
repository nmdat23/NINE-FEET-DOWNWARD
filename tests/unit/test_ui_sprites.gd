extends TestCase
## VS-32: the UI code cuts these sprites into frames and pieces by pixel (TDD 4.2 to 4.4),
## so a sheet with another size would be drawn wrong without any error.

const ROOT: String = "res://assets/sprites/ui/"
## Size of the whole sheet, px.
const SIZES: Dictionary[String, Vector2i] = {
	"hud/heart.png": Vector2i(32, 16),
	"hud/health_frame.png": Vector2i(96, 16),
	"hud/health_fill.png": Vector2i(92, 12),
	"hud/health_divider.png": Vector2i(2, 12),
	"hud/ammo_frame.png": Vector2i(24, 229),
	"hud/ammo_fill.png": Vector2i(16, 219),
	"hud/ammo_fill_flash.png": Vector2i(16, 219),
	"hud/ammo_divider.png": Vector2i(16, 5),
	"hud/ammo_burst.png": Vector2i(48, 17),
	"hud/gem_frame.png": Vector2i(80, 16),
	"hud/streak_bar.png": Vector2i(24, 12),
	"hud/streak_gem.png": Vector2i(12, 12),
	"hud/frenzy_bar.png": Vector2i(72, 12),
	"hud/frenzy_text.png": Vector2i(640, 16),
	"panels/choice_band.png": Vector2i(224, 136),
	"panels/choice_arrow.png": Vector2i(64, 16),
	"panels/results_band.png": Vector2i(224, 208),
	"panels/title_game_over.png": Vector2i(160, 24),
	"panels/title_cleared.png": Vector2i(160, 24),
	"shop/leave.png": Vector2i(24, 24),
}


func test_every_sheet_has_the_size_the_code_expects() -> void:
	for file: String in SIZES:
		check(ResourceLoader.exists(ROOT + file), "%s exists" % file)
		if not ResourceLoader.exists(ROOT + file):
			continue
		var texture: Texture2D = load(ROOT + file) as Texture2D
		check_eq(Vector2i(texture.get_size()), SIZES[file], file)
