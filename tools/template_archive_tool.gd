extends SceneTree
## Ver o extraer la plantilla de proyecto de Nova (formato en scripts/nova_template_archive.gd).
##   godot --headless --path . --script res://tools/template_archive_tool.gd -- list [filtro]
##   godot --headless --path . --script res://tools/template_archive_tool.gd -- extract <carpeta>
## Por defecto usa res://_templates/nova_template.novatpl; otra con --file=<ruta>.

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var path := "res://_templates/nova_template." + NovaTemplateArchive.EXTENSION
	var rest: Array[String] = []
	for a in args:
		if a.begins_with("--file="):
			path = a.trim_prefix("--file=")
		else:
			rest.append(a)
	var cmd: String = rest[0] if rest.size() > 0 else "list"
	match cmd:
		"list":
			var data := NovaTemplateArchive.read(path)
			if data.is_empty():
				print("No se pudo leer ", path)
				quit(1)
				return
			var filter: String = rest[1] if rest.size() > 1 else ""
			var total := 0
			var n := 0
			for rel in data["files"]:
				if filter.is_empty() or String(rel).contains(filter):
					print("%10d  %s" % [data["files"][rel].size(), rel])
					total += data["files"][rel].size()
					n += 1
			print("-- %d archivos, %.1f MB sin comprimir (formato %d, Godot %s)" % [n, total / 1048576.0, data["format"], data["godot"]])
		"extract":
			if rest.size() < 2:
				print("Falta la carpeta destino")
				quit(1)
				return
			var t := Time.get_ticks_msec()
			var err := NovaTemplateArchive.extract(path, rest[1])
			print("extract -> %s: %s (%d ms)" % [rest[1], error_string(err), Time.get_ticks_msec() - t])
			quit(0 if err == OK else 1)
			return
		_:
			print("Uso: -- list [filtro] | -- extract <carpeta> [--file=<ruta>]")
			quit(1)
			return
	quit()
