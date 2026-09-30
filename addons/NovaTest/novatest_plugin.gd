@tool
extends EditorPlugin


const ADDON_NAME := "NovaTest"
const TEST_DIR := "res://_novatest_test"


func _enter_tree() -> void:
	print("[%s] ACTIVADO" % ADDON_NAME)
	_ensure_test_dir()


func _exit_tree() -> void:
	print("[%s] DESACTIVADO" % ADDON_NAME)


func _ensure_test_dir() -> void:
	if not DirAccess.dir_exists_absolute(TEST_DIR):
		DirAccess.make_dir_recursive_absolute(TEST_DIR)
