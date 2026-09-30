@tool
extends EditorPlugin


const ADDON_NAME := "NovaTest"


func _enter_tree() -> void:
	print("[%s] ACTIVADO. Ruta: %s" % [ADDON_NAME, get_script().resource_path])
	# Probamos que las clases del addon están disponibles:
	print("[%s] NovaLogger dice: %s" % [ADDON_NAME, NovaLogger.hello()])
	print("[%s] NovaMath dice: %s" % [ADDON_NAME, NovaMath.hello()])


func _exit_tree() -> void:
	print("[%s] DESACTIVADO." % ADDON_NAME)


func _enable_plugin() -> void:
	print("[%s] _enable_plugin() llamado." % ADDON_NAME)


func _disable_plugin() -> void:
	print("[%s] _disable_plugin() llamado." % ADDON_NAME)
