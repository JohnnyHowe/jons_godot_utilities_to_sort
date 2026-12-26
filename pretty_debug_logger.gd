class_name PrettyDebugLogger

var prefix_color_hex: String = "#888888"

var _name: StringName
var _enabled: Callable


func _init(name: StringName, enabled: Callable, prefix_color: Color = Color.GRAY) -> void:
	_name = name
	_enabled = enabled
	prefix_color_hex = "#" + prefix_color.to_html().substr(0, 6)


func log(message: Variant) -> void:
	if not _enabled.call():
		return
	print_rich(_get_pretty_log(message))


func log_error(message: Variant) -> void:
	push_error("%s %s" % [_get_log_prefix(), message])


func _get_pretty_log(message: Variant) -> String:
	return "[color=%s]%s[/color] %s" % [prefix_color_hex, _get_log_prefix(), message]


func _get_log(message: Variant) -> String:
	return "%s %s" % [_get_log_prefix(), message]


func _get_log_prefix() -> String:
	return "[%s] (frame=%s)" % [_name, Engine.get_process_frames()]
