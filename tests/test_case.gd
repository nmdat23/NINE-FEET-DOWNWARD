class_name TestCase
extends Node
## Base class for headless tests (runner: tests/run_tests.gd).
##
## Every method whose name starts with `test_` runs on a fresh instance of its
## script, already added to the scene tree. Tests may `await` (e.g. physics frames).

var failures: PackedStringArray = []
var test_name: String = ""


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		failures.append("expected %s, got %s %s" % [str(expected), str(actual), message])
