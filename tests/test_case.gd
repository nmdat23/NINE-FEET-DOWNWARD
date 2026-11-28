class_name TestCase
extends Node
## Base class for headless tests (runner: tests/run_tests.gd).
##
## Every method whose name starts with `test_` runs on a fresh instance of its
## script, already added to the scene tree. Tests may `await` (e.g. physics frames).
## Use expect_error() to test a push_error() path, add_container() to give spawners a container.

var failures: PackedStringArray = []
var test_name: String = ""
var _expected_errors: PackedStringArray = []


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		failures.append("expected %s, got %s %s" % [str(expected), str(actual), message])


## Declares that this test expects one engine error whose message contains
## `substring`. The runner does not count that error as a failure, and fails
## the test if no such error is logged.
func expect_error(substring: String) -> void:
	_expected_errors.append(substring)


## Used by the runner. Returns true and uses up one expectation if `message` matches it.
func consume_expected_error(message: String) -> bool:
	for i: int in _expected_errors.size():
		if message.contains(_expected_errors[i]):
			_expected_errors.remove_at(i)
			return true
	return false


## Used by the runner. Expectations that no logged error matched.
func unmet_expected_errors() -> PackedStringArray:
	return _expected_errors


## Adds a bare runtime container in `group` (TDD 4.1) under this test and returns it.
func add_container(group: StringName) -> Node2D:
	var container: Node2D = Node2D.new()
	container.name = String(group)
	container.add_to_group(group)
	add_child(container)
	return container
