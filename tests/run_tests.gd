extends Node
## Headless test runner. See README, "Running Tests".
## Prints PASS/FAIL per test and "N/M passed". Exit code 1 if any test failed.

const TEST_DIR: String = "res://tests/unit/"


func _ready() -> void:
	var total: int = 0
	var failed: int = 0
	var files: PackedStringArray = DirAccess.get_files_at(TEST_DIR)
	files.sort()
	for file: String in files:
		if not (file.begins_with("test_") and file.ends_with(".gd")):
			continue
		var script: GDScript = load(TEST_DIR + file) as GDScript
		if script == null:
			total += 1
			failed += 1
			print("FAIL %s: could not load" % file)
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
			if case.failures.is_empty():
				print("PASS ", case.test_name)
			else:
				failed += 1
				for failure: String in case.failures:
					print("FAIL %s: %s" % [case.test_name, failure])
			case.queue_free()
	print("%d/%d passed" % [total - failed, total])
	get_tree().quit(1 if failed > 0 else 0)
