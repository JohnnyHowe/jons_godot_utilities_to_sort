const ObjectReleaseListener := preload("../../object_release_listener.gd")


class SignalRecorder:
	var instance_ids: Array[int] = []
	var tracking_states: Array[bool] = []
	var changed_count := 0
	var changed_tracking_states: Array[bool] = []
	var listener: ObjectReleaseListener
	var object: Object


	func record(instance_id: int) -> void:
		instance_ids.append(instance_id)
		tracking_states.append(listener.is_tracking(object))


	func record_changed() -> void:
		changed_count += 1
		changed_tracking_states.append(listener.is_tracking(object))


func test_release_emits_instance_id_and_stops_tracking() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	var object_id := listener.track(object)
	var recorder := SignalRecorder.new()
	recorder.listener = listener
	recorder.object = object
	listener.released.connect(recorder.record)
	listener.changed.connect(recorder.record_changed)

	var changed: bool = listener.release(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(true, changed),
		TestCaseResult.from_equals([object_id] as Array[int], recorder.instance_ids),
		TestCaseResult.from_equals([false] as Array[bool], recorder.tracking_states),
		TestCaseResult.from_equals(1, recorder.changed_count),
		TestCaseResult.from_equals([false] as Array[bool], recorder.changed_tracking_states),
		TestCaseResult.from_equals(false, listener.is_tracking(object)),
	]
	object.free()
	listener.free()
	return results


func test_releasing_untracked_object_is_no_op() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	var recorder := SignalRecorder.new()
	recorder.listener = listener
	recorder.object = object
	listener.released.connect(recorder.record)
	listener.changed.connect(recorder.record_changed)

	var changed: bool = listener.release(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(false, changed),
		TestCaseResult.from_equals([] as Array[int], recorder.instance_ids),
		TestCaseResult.from_equals(0, recorder.changed_count),
	]
	object.free()
	listener.free()
	return results


func test_untrack_stops_tracking_without_emitting() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	var recorder := SignalRecorder.new()
	listener.track(object)
	recorder.listener = listener
	recorder.object = object
	listener.released.connect(recorder.record)
	listener.changed.connect(recorder.record_changed)

	var changed: bool = listener.untrack(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(true, changed),
		TestCaseResult.from_equals(false, listener.is_tracking(object)),
		TestCaseResult.from_equals([] as Array[int], recorder.instance_ids),
		TestCaseResult.from_equals(0, recorder.changed_count),
	]
	object.free()
	listener.free()
	return results


func test_untracking_untracked_object_is_no_op() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var object := Object.new()
	var recorder := SignalRecorder.new()
	recorder.listener = listener
	recorder.object = object
	listener.released.connect(recorder.record)
	listener.changed.connect(recorder.record_changed)

	var changed: bool = listener.untrack(object)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(false, changed),
		TestCaseResult.from_equals([] as Array[int], recorder.instance_ids),
		TestCaseResult.from_equals(0, recorder.changed_count),
	]
	object.free()
	listener.free()
	return results


func test_releasing_null_is_no_op() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var recorder := SignalRecorder.new()
	recorder.listener = listener
	listener.released.connect(recorder.record)
	listener.changed.connect(recorder.record_changed)

	var changed: bool = listener.release(null)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(false, changed),
		TestCaseResult.from_equals([] as Array[int], recorder.instance_ids),
		TestCaseResult.from_equals(0, recorder.changed_count),
	]
	listener.free()
	return results


func test_untracking_null_is_no_op() -> Array[TestCaseResult]:
	var listener := ObjectReleaseListener.new()
	var recorder := SignalRecorder.new()
	recorder.listener = listener
	listener.released.connect(recorder.record)
	listener.changed.connect(recorder.record_changed)

	var changed: bool = listener.untrack(null)

	var results: Array[TestCaseResult] = [
		TestCaseResult.from_equals(false, changed),
		TestCaseResult.from_equals([] as Array[int], recorder.instance_ids),
		TestCaseResult.from_equals(0, recorder.changed_count),
	]
	listener.free()
	return results
