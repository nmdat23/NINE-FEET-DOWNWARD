extends TestCase
## Test framework helpers: expect_error() and add_container().


func test_expected_error_is_not_a_failure() -> void:
	expect_error("test_test_case expected boom")
	push_error("test_test_case expected boom")


func test_an_expectation_covers_one_error() -> void:
	var other: TestCase = TestCase.new()
	other.expect_error("boom")
	check(other.consume_expected_error("a boom here"), "a matching message is consumed")
	check(not other.consume_expected_error("a boom again"), "one expectation covers one error")
	check_eq(other.unmet_expected_errors().size(), 0, "nothing left unmet")
	other.free()


func test_unmatched_expectation_is_reported() -> void:
	var other: TestCase = TestCase.new()
	other.expect_error("never")
	check(not other.consume_expected_error("something else"), "a different message is not consumed")
	check_eq(other.unmet_expected_errors(), PackedStringArray(["never"]), "the expectation stays unmet")
	other.free()


func test_add_container_joins_group_under_the_test() -> void:
	var container: Node2D = add_container(&"test_group")
	check(container.is_in_group(&"test_group"), "container is in the group")
	check_eq(container.get_parent(), self, "container is a child of the test")
