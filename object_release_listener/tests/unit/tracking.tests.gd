const ObjectReleaseListener := preload("../../object_release_listener.gd")


class SignalRecorder:
	var tracked_instance_ids: Array[int] = []
	var tracked_objects: Array[Object] = []
	var tracking_states: Array[bool] = []
	var changed_count := 0
	var listener: ObjectReleaseListener


	func record_tracked(instance_id: int, object: Object) -> void:
		tracked_instance_ids.append(instance_id)
		tracked_objects.append(object)
		tracking_states.append(listener.is_tracking(object))


	func record_changed() -> void:
		changed_count += 1


func test_track_returns_instance_id_and_marks_object_as_tracked() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	var expected_id := object.get_instance_id()
	var recorder := SignalRecorder.new()
	recorder.listener = listener
	listener.tracked.connect(recorder.record_tracked)
	listener.changed.connect(recorder.record_changed)

	var actual_id: int = listener.track(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(expected_id, actual_id),
		TestCaseResult.from_equals(true, listener.is_tracking(object)),
		TestCaseResult.from_equals([expected_id] as Array[int], recorder.tracked_instance_ids),
		TestCaseResult.from_equals([object] as Array[Object], recorder.tracked_objects),
		TestCaseResult.from_equals([true] as Array[bool], recorder.tracking_states),
		TestCaseResult.from_equals(1, recorder.changed_count),
	]
	object.free()
	listener.free()
	return results


func test_tracking_same_object_twice_is_idempotent() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	var recorder := SignalRecorder.new()
	recorder.listener = listener
	listener.tracked.connect(recorder.record_tracked)
	listener.changed.connect(recorder.record_changed)

	var first_id: int = listener.track(object)
	var second_id: int = listener.track(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(first_id, second_id),
		TestCaseResult.from_equals([first_id] as Array[int], recorder.tracked_instance_ids),
		TestCaseResult.from_equals([object] as Array[Object], recorder.tracked_objects),
		TestCaseResult.from_equals(1, recorder.changed_count),
	]
	object.free()
	listener.free()
	return results


func test_track_rejects_null_object() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object: Object = null
	var recorder := SignalRecorder.new()
	recorder.listener = listener
	listener.tracked.connect(recorder.record_tracked)
	listener.changed.connect(recorder.record_changed)

	var actual_id: int = listener.track(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(0, actual_id),
		TestCaseResult.from_equals(false, listener.is_tracking(object)),
		TestCaseResult.from_equals([] as Array[int], recorder.tracked_instance_ids),
		TestCaseResult.from_equals(0, recorder.changed_count),
		TestCaseResult.from_equals(true, listener.is_empty()),
	]
	listener.free()
	return results
