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
	listener.track(object)
	changed_events.clear()
	listener.untrack(object)
	assert(changed_events.is_empty(), "Expected untracking not to emit changed.")

	object = null
	await wait_frames(2)

	assert(released_ids.is_empty(), "Expected no releases; got %s." % [released_ids])
	assert(changed_events.is_empty(), "Expected no changes; got %s." % [changed_events])
	assert(listener.is_empty(), "Expected the listener to be empty after untracking.")
	passed.emit()
