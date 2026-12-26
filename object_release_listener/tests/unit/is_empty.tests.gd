const ObjectReleaseListener := preload("../../object_release_listener.gd")


func test_new_listener_is_empty() -> TestCaseResult:
	var listener := ObjectReleaseListener.new()

	var result := TestCaseResult.from_equals(true, listener.is_empty())
	listener.free()
	return result


func test_tracking_object_makes_listener_non_empty() -> TestCaseResult:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	listener.track(object)

	var result := TestCaseResult.from_equals(false, listener.is_empty())
	object.free()
	listener.free()
	return result


func test_releasing_last_object_makes_listener_empty() -> TestCaseResult:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	listener.track(object)
	listener.release(object)

	var result := TestCaseResult.from_equals(true, listener.is_empty())
	object.free()
	listener.free()
	return result


func test_untracking_last_object_makes_listener_empty() -> TestCaseResult:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	listener.track(object)
	listener.untrack(object)

	var result := TestCaseResult.from_equals(true, listener.is_empty())
	object.free()
	listener.free()
	return result


func test_releasing_one_of_multiple_objects_does_not_make_listener_empty() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var released_object := Object.new()
	var remaining_object := Object.new()
	listener.track(released_object)
	listener.track(remaining_object)
	listener.release(released_object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(false, listener.is_empty()),
		TestCaseResult.from_equals(true, listener.is_tracking(remaining_object)),
	]
	released_object.free()
	remaining_object.free()
	listener.free()
	return results


func test_untracking_one_of_multiple_objects_does_not_make_listener_empty() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var untracked_object := Object.new()
	var remaining_object := Object.new()
	listener.track(untracked_object)
	listener.track(remaining_object)
	listener.untrack(untracked_object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(false, listener.is_empty()),
		TestCaseResult.from_equals(true, listener.is_tracking(remaining_object)),
	]
	untracked_object.free()
	remaining_object.free()
	listener.free()
	return results


func test_releasing_all_objects_makes_listener_empty() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var first_object := Object.new()
	var second_object := Object.new()
	listener.track(first_object)
	listener.track(second_object)
	listener.release(first_object)
	var was_empty_after_first_release := listener.is_empty()
	listener.release(second_object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(false, was_empty_after_first_release),
		TestCaseResult.from_equals(true, listener.is_empty()),
	]
	first_object.free()
	second_object.free()
	listener.free()
	return results
