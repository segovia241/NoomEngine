class_name PSModsRegistry
extends RefCounted
## GENERADO por ts2gd.js: tablas de datos de cada mod de Showdown portado.

const MODS: Array = []

## Carga perezosa por nombre de clase: nombrar la clase aquí haría que Godot compilase
## todos los módulos al cargar este registro (segundos); así solo se compila el que se pide.
static var _paths: Dictionary = {}

static func _cls(name: String) -> Script:
	if _paths.is_empty():
		for c in ProjectSettings.get_global_class_list():
			_paths[String(c["class"])] = c["path"]
	return load(_paths[name])

static func table(mod: String, data_type: String) -> Variant:
	return null
