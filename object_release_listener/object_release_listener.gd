## Tracks objects and notifies when they are freed or explicitly released.
class_name ObjectReleaseListener
extends Node


signal released(instance_id: int)
signal tracked(instance_id: int, object: Object)
signal changed


const INVALID_OBJECT_ID: int = 0


@export var verbose: bool = false

var _objects: Dictionary[int, WeakRef] = {}
var _logger := PrettyDebugLogger.new("ObjectReleaseListener", func(): return verbose)


func _init() -> void:
	released.connect(changed.emit.unbind(1))
	tracked.connect(changed.emit.unbind(2))


func _process(_delta: float) -> void:
	for id in _objects.keys():
		_release_if_freed(id)


func _release_if_freed(instance_id: int) -> void:
	var weak_ref := _objects[instance_id]
	var real_ref := weak_ref.get_ref()

	if real_ref == null:
		_release_by_instance_id(instance_id)


## Begins tracking an object. Tracking the same object again has no effect.
## Returns its instance ID, or 0 when the object is invalid.
func track(object: Object) -> int:
	if object == null:
		return INVALID_OBJECT_ID

	var instance_id := object.get_instance_id()

	if not is_instance_valid(object):
		return INVALID_OBJECT_ID

	if not is_tracking(object):
		_objects[instance_id] = weakref(object)
		_logger.log("Started tracking %s" % [instance_id])
		tracked.emit(instance_id, object)

	return instance_id


func is_tracking(object: Object) -> bool:
	if object == null:
		return INVALID_OBJECT_ID

	return _objects.has(object.get_instance_id())


## Returns whether the object was tracked.
## [signal released] is emitted if the object was tracked.
func release(object: Object) -> bool:
	if object == null:
		return false

	return _release_by_instance_id(object.get_instance_id())


## Returns whether the object was tracked.
## Similar to [method release] but does not emit [signal released].
func untrack(object: Object) -> bool:
	if object == null:
		return false

	return _untrack_by_instance_id(object.get_instance_id())


func is_empty() -> bool:
	return _objects.is_empty()


## Same as [method release] but takes an instance id instead of object reference.
func _release_by_instance_id(instance_id: int) -> bool:

	if _untrack_by_instance_id(instance_id):
		_logger.log("Released %s (is_empty=%s)" % [instance_id, is_empty()])
		released.emit(instance_id)
		return true

	return false


## Same as [method untrack] but takes an instance id instead of object reference.
func _untrack_by_instance_id(instance_id: int) -> bool:
	if not _objects.has(instance_id):
		return false

	_objects.erase(instance_id)
	return true
