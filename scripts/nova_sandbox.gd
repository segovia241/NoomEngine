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


## Pone el sandbox al día con la plantilla, en los dos sentidos. Lo crea si no existe.
## Por cada archivo se recuerda cómo se dejó la última vez (su md5, en STATE_FILE):
##   - cambiado solo en la plantilla (herramientas, git) -> se copia al sandbox;
##   - cambiado solo en el sandbox (editado en el editor de Godot) -> vuelve a la plantilla (a su
##     origen: _templates/project_base o el addon), sin los uid de importación, que cambian en cada
##     proyecto (NovaSandbox.normalize);
##   - cambiado en los dos -> gana la plantilla y lo del sandbox se guarda junto a él como
##     <archivo>.conflicto (info["conflicts"]);
##   - los archivos nuevos del sandbox que son de la plantilla (escenas, scripts, gráficos...:
##     NovaTemplateSource.is_pullable_new_file) también pasan a la plantilla.
## Con `pull = false`, solo de la plantilla al sandbox (como antes).
static func sync(pull := true) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var root := path()
	var info := {"path": root, "written": 0, "removed": 0, "pulled": 0, "pulled_files": [], "conflicts": [],
		"total": 0, "created": not exists(), "error": OK}
	var files := {}
	var err := NovaTemplateSource.collect_all(files)
	if err != OK:
		info["error"] = err
		return info
	var manager := NovaProjectManager.new()
	if info["created"]:
		DirAccess.make_dir_recursive_absolute(root)
		manager._create_project_structure(root)
	var state_path := root.path_join(STATE_FILE)
	var prev := _read_state(state_path)
	var state := {}
	for rel: String in files:
		var dst := root.path_join(rel)
		var bytes: PackedByteArray = files[rel]
		var t_hash := _md5(bytes)
		if not FileAccess.file_exists(dst):
			_write(dst, bytes)
			info["written"] += 1
			state[rel] = t_hash
			continue
		var s_bytes := FileAccess.get_file_as_bytes(dst)
		var s_hash := _md5(s_bytes)
		var base: String = prev.get(rel, "")
		if s_hash == t_hash:
			state[rel] = t_hash
			continue
		var edited_here := pull and not base.is_empty() and s_hash != base
		if edited_here and t_hash == base and not NovaTemplateSource.source_path(rel).is_empty():
			# Editado en el sandbox: a la plantilla.
			var normalized := normalize(rel, s_bytes)
			_write(ProjectSettings.globalize_path(NovaTemplateSource.source_path(rel)), normalized)
			if normalized != s_bytes:
				_write(dst, normalized)
			state[rel] = _md5(normalized)
			info["pulled"] += 1
			info["pulled_files"].append(rel)
			continue
		if edited_here:
			# Cambiado en los dos: gana la plantilla; lo del sandbox se guarda aparte.
			_write(dst + ".conflicto", s_bytes)
			info["conflicts"].append(rel)
		_write(dst, bytes)
		info["written"] += 1
		state[rel] = t_hash
	# Archivos nuevos en el sandbox que son de la plantilla. Solo si ya había huellas: la primera vez
	# (sandbox nuevo o registro antiguo, sin huellas) solo se apuntan.
	var had_hashes := prev.values().any(func(h: Variant) -> bool: return not String(h).is_empty())
	if pull and not info["created"] and had_hashes:
		for rel in _list_files(root, ""):
			if files.has(rel) or prev.has(rel) or rel.ends_with(".conflicto") \
					or not NovaTemplateSource.is_pullable_new_file(rel):
				continue
			var s_bytes := FileAccess.get_file_as_bytes(root.path_join(rel))
			var normalized := normalize(rel, s_bytes)
			_write(ProjectSettings.globalize_path(NovaTemplateSource.source_path(rel)), normalized)
			if normalized != s_bytes:
				_write(root.path_join(rel), normalized)
			state[rel] = _md5(normalized)
			info["pulled"] += 1
			info["pulled_files"].append(rel)
	# Los que ya no están en la plantilla.
	for rel in prev:
		if not files.has(rel) and not state.has(rel):
			for p in [root.path_join(rel), root.path_join(rel) + ".import"]:
				if FileAccess.file_exists(p):
					DirAccess.remove_absolute(p)
			info["removed"] += 1
	var list := FileAccess.open(state_path, FileAccess.WRITE)
	if list != null:
		list.store_string(JSON.stringify(state, "\t", true))
		list.close()
	# project.godot al día (y el manifiesto la primera vez).
	manager._create_godot_project(root, PROJECT_NAME)
	if not NovaProjectManifest.is_valid_project(root):
		NovaProjectManifest.create(root, PROJECT_NAME)
	info["total"] = files.size()
	info["msec"] = Time.get_ticks_msec() - t0
	return info


## Abre el sandbox en el editor de Godot (para editar las escenas de la plantilla): lo pone al día,
## importa lo nuevo y lanza el editor. Lo que se guarde allí vuelve a la plantilla en la siguiente
## sincronización (Run, «Sincronizar ahora», tools/dev/sandbox.sh o al regenerar la plantilla).
static func open_editor() -> Dictionary:
	var info := sync()
	if info.get("error", OK) != OK:
		return info
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute(exe, PackedStringArray(["--headless", "--import", "--path", path()]), out, true)
	OS.create_process(exe, PackedStringArray(["--editor", "--path", path()]))
	return info


## Archivo del sandbox listo para la plantilla: en .tscn y .tres, sin los uid de los recursos
## importados (texturas, sonidos...), que Godot inventa en cada proyecto; se queda la ruta. Los de
## scripts y shaders (sus .uid viajan con ellos) y los de escenas o recursos con su uid en la
## cabecera se conservan.
static func normalize(rel: String, bytes: PackedByteArray) -> PackedByteArray:
	var ext := rel.get_extension().to_lower()
	if ext != "tscn" and ext != "tres":
		return bytes
	var text := bytes.get_string_from_utf8()
	var re := RegEx.new()
	re.compile('(\\[ext_resource[^\\]]*?) uid="(uid://[^"]*)"([^\\]]*?path="res://([^"]*)")')
	var re2 := RegEx.new()
	re2.compile('(\\[ext_resource[^\\]]*?path="res://([^"]*)"[^\\]]*?) uid="(uid://[^"]*)"')
	var out := text
	for m in re.search_all(text):
		if not _keeps_uid(m.get_string(4), m.get_string(2)):
			out = out.replace(m.get_string(0), m.get_string(1) + m.get_string(3))
	for m in re2.search_all(out):
		if not _keeps_uid(m.get_string(2), m.get_string(3)):
			out = out.replace(m.get_string(0), m.get_string(1))
	return out.to_utf8_buffer()


## ¿El uid de un recurso es el mismo en todos los proyectos? Sí si es un script o shader (con su
## .uid en la plantilla) o una escena o recurso con ese uid en su cabecera.
static func _keeps_uid(res_rel: String, uid: String) -> bool:
	var ext := res_rel.get_extension().to_lower()
	if ext == "gd" or ext == "gdshader" or ext == "cs":
		return true
	if ext == "tscn" or ext == "tres":
		var src := NovaTemplateSource.source_path(res_rel)
		if not src.is_empty() and FileAccess.file_exists(src):
			var head := FileAccess.get_file_as_string(src).get_slice("\n", 0)
			return head.contains(uid)
	return false


static func _read_state(state_path: String) -> Dictionary:
	if not FileAccess.file_exists(state_path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(state_path))
	if v is Dictionary:
		return v
	var d := {}
	if v is Array:   # formato antiguo: solo la lista (sin huellas)
		for rel in v:
			d[String(rel)] = ""
	return d


static func _md5(bytes: PackedByteArray) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_MD5)
	h.update(bytes)
	return h.finish().hex_encode()


static func _write(abs_path: String, bytes: PackedByteArray) -> void:
	DirAccess.make_dir_recursive_absolute(abs_path.get_base_dir())
	var w := FileAccess.open(abs_path, FileAccess.WRITE)
	if w == null:
		push_error("NovaSandbox: no se pudo escribir %s" % abs_path)
		return
	w.store_buffer(bytes)
	w.close()


## Archivos del sandbox (rutas relativas), sin .godot ni carpetas ocultas.
static func _list_files(root: String, rel: String) -> Array:
	var out: Array = []
	var dir := DirAccess.open(root.path_join(rel))
	if dir == null:
		return out
	for sub in dir.get_directories():
		if sub.begins_with("."):
			continue
		out.append_array(_list_files(root, rel.path_join(sub).trim_prefix("/")))
	for f in dir.get_files():
		out.append(rel.path_join(f).trim_prefix("/"))
	return out


## Texto corto para mostrar el resultado de sync().
static func describe(info: Dictionary) -> String:
	if info.get("error", OK) != OK:
		return "No se pudo sincronizar el sandbox (error %d)." % info["error"]
	var text := "%s %s: %d archivos cambiados, %d quitados (%d en total, %.1f s)." % [
		"Sandbox creado en" if info["created"] else "Sandbox al día en", info["path"], info["written"],
		info["removed"], info["total"], info.get("msec", 0) / 1000.0]
	if info.get("pulled", 0) > 0:
		text += " %d vuelven a la plantilla: %s." % [info["pulled"], ", ".join(info["pulled_files"])]
	if not info.get("conflicts", []).is_empty():
		text += " CONFLICTO (cambiados en los dos; lo del sandbox está en <archivo>.conflicto): %s." % ", ".join(info["conflicts"])
	return text
