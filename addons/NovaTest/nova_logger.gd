@tool
class_name NovaLogger
extends RefCounted


const PREFIX := "[NOVA]"


static func hello() -> String:
	return "Hola desde NovaLogger"


static func info(message: String) -> void:
	print("%s %s" % [PREFIX, message])


static func warn(message: String) -> void:
	push_warning("%s %s" % [PREFIX, message])


static func error(message: String) -> void:
	push_error("%s %s" % [PREFIX, message])
