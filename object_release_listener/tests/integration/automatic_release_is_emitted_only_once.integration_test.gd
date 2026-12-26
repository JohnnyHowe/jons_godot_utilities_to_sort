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
	var object: RefCounted = RefCounted.new()
	var object_id := listener.track(object)
	changed_events.clear()

	object = null
	await wait_frames(4)

	assert(released_ids == [object_id], "Expected one release for %s; got %s." % [object_id, released_ids])
	assert(changed_events.size() == 1, "Expected one change; got %s." % [changed_events.size()])
	assert(listener.is_empty(), "Expected the listener to be empty after release.")

	await wait_frames(3)

	assert(released_ids == [object_id], "Expected no later releases; got %s." % [released_ids])
	assert(changed_events.size() == 1, "Expected no later changes; got %s." % [changed_events.size()])
	passed.emit()
