extends IntegrationTesting.Test


const ObjectReleaseListener := preload("../../object_release_listener.gd")


func get_timeout_seconds() -> float:
	return 2.0


func _ready() -> void:
	var listener := ObjectReleaseListener.new()
	add_child(listener)
	var released_ids: Array[int] = []
	var changed_events: Array[bool] = []
	listener.released.connect(released_ids.append)
	listener.changed.connect(func(): changed_events.append(true))
	var freed_object: RefCounted = RefCounted.new()
	var live_object := RefCounted.new()
	var freed_object_id := listener.track(freed_object)
	listener.track(live_object)
	changed_events.clear()

	freed_object = null
	await wait_frames(2)

	assert(
		released_ids == [freed_object_id],
		"Expected only %s to be released; got %s." % [freed_object_id, released_ids],
	)
	assert(changed_events.size() == 1, "Expected one change; got %s." % [changed_events.size()])
	assert(not listener.is_empty(), "Expected the listener not to be empty.")
	assert(listener.is_tracking(live_object), "Expected the live object to remain tracked.")
	passed.emit()
