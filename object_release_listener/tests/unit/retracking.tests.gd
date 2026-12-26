const ObjectReleaseListener := preload("../../object_release_listener.gd")


class SignalRecorder:
	var tracked_instance_ids: Array[int] = []
	var tracked_objects: Array[Object] = []
	var changed_count := 0


	func record_tracked(instance_id: int, object: Object) -> void:
		tracked_instance_ids.append(instance_id)
		tracked_objects.append(object)


	func record_changed() -> void:
		changed_count += 1


func test_object_can_be_tracked_again_after_release() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	var expected_id := listener.track(object)
	var was_released: bool = listener.release(object)
	var was_tracking_after_release: bool = listener.is_tracking(object)
	var recorder := SignalRecorder.new()
	listener.tracked.connect(recorder.record_tracked)
	listener.changed.connect(recorder.record_changed)

	var retracked_id: int = listener.track(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(true, was_released),
		TestCaseResult.from_equals(false, was_tracking_after_release),
		TestCaseResult.from_equals(expected_id, retracked_id),
		TestCaseResult.from_equals(true, listener.is_tracking(object)),
		TestCaseResult.from_equals([expected_id] as Array[int], recorder.tracked_instance_ids),
		TestCaseResult.from_equals([object] as Array[Object], recorder.tracked_objects),
		TestCaseResult.from_equals(1, recorder.changed_count),
	]
	object.free()
	listener.free()
	return results


func test_object_can_be_tracked_again_after_untrack() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	var expected_id := listener.track(object)
	var was_untracked: bool = listener.untrack(object)
	var was_tracking_after_untrack: bool = listener.is_tracking(object)
	var recorder := SignalRecorder.new()
	listener.tracked.connect(recorder.record_tracked)
	listener.changed.connect(recorder.record_changed)

	var retracked_id: int = listener.track(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(true, was_untracked),
		TestCaseResult.from_equals(false, was_tracking_after_untrack),
		TestCaseResult.from_equals(expected_id, retracked_id),
		TestCaseResult.from_equals(true, listener.is_tracking(object)),
		TestCaseResult.from_equals([expected_id] as Array[int], recorder.tracked_instance_ids),
		TestCaseResult.from_equals([object] as Array[Object], recorder.tracked_objects),
		TestCaseResult.from_equals(1, recorder.changed_count),
	]
	object.free()
	listener.free()
	return results
