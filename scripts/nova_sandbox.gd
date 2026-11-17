class_name NovaSandbox
extends RefCounted
## Proyecto de pruebas de la plantilla: un proyecto de Nova fijo en `.sandbox/` (dentro de la
## carpeta de Nova; Godot no mira las carpetas ocultas y git lo ignora) que se pone al día con lo
## último de Nova cada vez que se usa, sin crear un proyecto nuevo ni regenerar el .novatpl:
##   - copia los mismos archivos que la plantilla (NovaTemplateSource: addons, _templates/project_base
##     y el Dex), directamente desde sus carpetas, y solo escribe los que han cambiado;
##   - borra los que ya no están en la plantilla (con su .import);
##   - regenera project.godot (propiedades del proyecto nuevas, plugins, escena principal).
## La partida guardada del sandbox (su user://) se conserva.
##
##   var info := NovaSandbox.sync()     # {"path", "written", "removed", "total", "created", "msec"}
## Desde Nova: pestaña Escenas > «Sandbox de la plantilla». Desde la terminal:
##   godot --headless --path . --script res://tools/dev/sandbox.gd -- [--run ESCENA] [--editor]

const DIR_NAME := ".sandbox"
const PROJECT_NAME := "Nova Sandbox"
## Lista de archivos copiados la última vez (para borrar los que se quiten de la plantilla).
const STATE_FILE := ".nova_sandbox_files.json"


## Carpeta del sandbox (absoluta).
static func path() -> String:
	var res := ProjectSettings.globalize_path("res://")
	if res.is_empty() or not DirAccess.dir_exists_absolute(res):
		return OS.get_user_data_dir().path_join("sandbox")
	return res.path_join(DIR_NAME)


static func exists() -> bool:
	return FileAccess.file_exists(path().path_join("project.godot"))


## Pone el sandbox al día con la plantilla. Lo crea si no existe.
static func sync() -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var root := path()
	var info := {"path": root, "written": 0, "removed": 0, "total": 0, "created": not exists(), "error": OK}
	var files := {}
	var err := NovaTemplateSource.collect_all(files)
	if err != OK:
		info["error"] = err
		return info
	var manager := NovaProjectManager.new()
	if info["created"]:
		DirAccess.make_dir_recursive_absolute(root)
		manager._create_project_structure(root)
	# Archivos nuevos o cambiados.
	for rel: String in files:
		var dst := root.path_join(rel)
		var bytes: PackedByteArray = files[rel]
		if FileAccess.file_exists(dst):
			var f := FileAccess.open(dst, FileAccess.READ)
			if f != null and f.get_length() == bytes.size() and f.get_buffer(bytes.size()) == bytes:
				continue
		DirAccess.make_dir_recursive_absolute(dst.get_base_dir())
		var w := FileAccess.open(dst, FileAccess.WRITE)
		if w == null:
			push_error("NovaSandbox: no se pudo escribir %s" % dst)
			continue
		w.store_buffer(bytes)
		w.close()
		info["written"] += 1
	# Los que ya no están en la plantilla.
	var state := root.path_join(STATE_FILE)
	if FileAccess.file_exists(state):
		var prev: Variant = JSON.parse_string(FileAccess.get_file_as_string(state))
		if prev is Array:
			for rel in prev:
				if not files.has(rel):
					for p in [root.path_join(rel), root.path_join(rel) + ".import"]:
						if FileAccess.file_exists(p):
							DirAccess.remove_absolute(p)
					info["removed"] += 1
	var list := FileAccess.open(state, FileAccess.WRITE)
	if list != null:
		list.store_string(JSON.stringify(files.keys()))
		list.close()
	# project.godot al día (y el manifiesto la primera vez).
	manager._create_godot_project(root, PROJECT_NAME)
	if not NovaProjectManifest.is_valid_project(root):
		NovaProjectManifest.create(root, PROJECT_NAME)
	info["total"] = files.size()
	info["msec"] = Time.get_ticks_msec() - t0
	return info


## Texto corto para mostrar el resultado de sync().
static func describe(info: Dictionary) -> String:
	if info.get("error", OK) != OK:
		return "No se pudo sincronizar el sandbox (error %d)." % info["error"]
	return "%s %s: %d archivos cambiados, %d quitados (%d en total, %.1f s)." % [
		"Sandbox creado en" if info["created"] else "Sandbox al día en", info["path"], info["written"],
		info["removed"], info["total"], info.get("msec", 0) / 1000.0]
