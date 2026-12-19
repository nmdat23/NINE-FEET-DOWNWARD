extends TestCase
## FP-09: the Windows export preset exists and keeps its key settings, so a stray edit in the
## export dialog cannot silently change what players get (TDD 10).

const PRESETS_PATH: String = "res://export_presets.cfg"
const PRESET_NAME: String = "Windows Desktop"


## Returns the section name of the Windows preset ("preset.0"), or "" if there is none.
func _windows_section(config: ConfigFile) -> String:
	for section: String in config.get_sections():
		if section.begins_with("preset.") and not section.ends_with(".options"):
			if config.get_value(section, "name", "") == PRESET_NAME:
				return section
	return ""


func _load() -> ConfigFile:
	var config: ConfigFile = ConfigFile.new()
	check_eq(config.load(PRESETS_PATH), OK, "export_presets.cfg can be read")
	return config


func test_windows_preset_exists() -> void:
	var config: ConfigFile = _load()
	var section: String = _windows_section(config)
	check(section != "", "there is a preset named %s" % PRESET_NAME)
	check_eq(config.get_value(section, "platform", ""), "Windows Desktop", "it targets Windows Desktop")


func test_build_is_one_64_bit_exe() -> void:
	var config: ConfigFile = _load()
	var section: String = _windows_section(config)
	check(str(config.get_value(section, "export_path", "")).ends_with(".exe"), "the output is an .exe")
	check_eq(config.get_value(section + ".options", "binary_format/embed_pck", false), true, "the data is embedded: one file to send around")
	check_eq(config.get_value(section + ".options", "binary_format/architecture", ""), "x86_64", "64-bit")


func test_a_texture_format_is_selected() -> void:
	# Godot refuses to export when no texture format is ticked.
	var config: ConfigFile = _load()
	var options: String = _windows_section(config) + ".options"
	var s3tc: bool = config.get_value(options, "texture_format/s3tc_bptc", false)
	var etc2: bool = config.get_value(options, "texture_format/etc2_astc", false)
	check(s3tc or etc2, "at least one texture format is selected (S3TC/BPTC is the Windows one)")


func test_tests_and_docs_stay_out_of_the_build() -> void:
	var config: ConfigFile = _load()
	var section: String = _windows_section(config)
	var excluded: String = str(config.get_value(section, "exclude_filter", ""))
	check(excluded.contains("tests/*"), "test scripts are not shipped")
	check(excluded.contains("docs/*"), "design documents are not shipped")


func test_font_licenses_are_in_the_build() -> void:
	# The OFL asks for the license text to travel with the fonts (VS-34).
	var config: ConfigFile = _load()
	var included: String = str(config.get_value(_windows_section(config), "include_filter", ""))
	check(included.contains("assets/fonts/*.txt"), "the font licenses are shipped")
