extends Node
## Headless test runner. See README, "Running Tests".
## Prints PASS/FAIL per test and "N/M passed". Exit code 1 if any test failed.
##
## A script error inside a test stops that test function without failing a
## check, so the runner also records every engine error logged while a test
## runs and fails the test if there was any.

const TEST_DIR: String = "res://tests/unit/"
## Tests write the save here, never to the player's real save.cfg (FP-17).
const TEST_SAVE_PATH: String = "user://test_run_save.cfg"


## Collects errors the engine logs (script errors, failed loads...).
class ErrorCatcher:
	extends Logger

	var _messages: PackedStringArray = []
	var _mutex: Mutex = Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtrace: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_mutex.lock()
		_messages.append("%s (%s:%d)" % [rationale if rationale != "" else code, file, line])
		_mutex.unlock()

	## Returns the errors logged since the last call and clears them.
	func take() -> PackedStringArray:
		_mutex.lock()
		var messages: PackedStringArray = _messages
		_messages = []
		_mutex.unlock()
		return messages


var _errors: ErrorCatcher = ErrorCatcher.new()


func _ready() -> void:
	OS.add_logger(_errors)
	# Many tests end runs; SaveData must not write the real save file while they do.
	SaveData.save_path = TEST_SAVE_PATH
	SaveData.total_gems = 0
	# The real settings of whoever runs the tests must not change the results.
	SaveData.reset_settings()
	var total: int = 0
	var failed: int = 0
	var files: PackedStringArray = DirAccess.get_files_at(TEST_DIR)
	files.sort()
	for file: String in files:
		if not (file.begins_with("test_") and file.ends_with(".gd")):
			continue
		_errors.take()
		var script: GDScript = load(TEST_DIR + file) as GDScript
		var load_errors: PackedStringArray = _errors.take()
		if script == null or not script.can_instantiate() or not load_errors.is_empty():
			total += 1
			failed += 1
			print("FAIL %s: could not load" % file)
			for message: String in load_errors:
				print("    ", message)
			continue
		for method: Dictionary in script.get_script_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue
			total += 1
			var case: TestCase = script.new() as TestCase
			case.test_name = "%s::%s" % [file.get_basename(), method_name]
			add_child(case)
			await case.call(method_name)
			for message: String in _errors.take():
				if not case.consume_expected_error(message):
					case.failures.append("engine error: " + message)
			for substring: String in case.unmet_expected_errors():
				case.failures.append("expected engine error containing \"%s\"" % substring)
			if case.failures.is_empty():
				print("PASS ", case.test_name)
			else:
				failed += 1
				for failure: String in case.failures:
					print("FAIL %s: %s" % [case.test_name, failure])
			case.queue_free()
			# Let the freed case leave the tree (its _exit_tree may release input
			# actions) before the next case spawns, so no held button leaks over.
			await get_tree().process_frame
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
	print("%d/%d passed" % [total - failed, total])
	OS.remove_logger(_errors)
	get_tree().quit(1 if failed > 0 else 0)
