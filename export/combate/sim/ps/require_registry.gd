class_name PSRequireRegistry
extends RefCounted
## GENERADO por ts2gd.js: módulos de Showdown disponibles para JS.require().

## Carga perezosa por nombre de clase: nombrar la clase aquí haría que Godot compilase
## todos los módulos al cargar este registro (segundos); así solo se compila el que se pide.
static var _paths: Dictionary = {}

static func _cls(name: String) -> Script:
	if _paths.is_empty():
		for c in ProjectSettings.get_global_class_list():
			_paths[String(c["class"])] = c["path"]
	return load(_paths[name])

static func module(path: String) -> Variant:
	return null
