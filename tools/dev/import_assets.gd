extends SceneTree
## Importar recursos a un proyecto desde la terminal (NovaAssetImporter; lo mismo que la pestaña
## «Recursos» de Nova). Sin --apply solo enseña qué haría.
##   godot --headless --path . --script res://tools/dev/import_assets.gd -- --dest PROYECTO RUTAS... [opciones]
## Opciones:
##   --apply               hacerlo (si no, solo el plan)
##   --overwrite           sobrescribir lo que ya existe (por defecto, solo lo que falta)
##   --kind TIPO           front, back, anim_front, anim_back, overworld, icon, cry, item_icon
##   --to "pikachu, gen 1" aplicar cada archivo a esas especies (nombres, 1-151, gen 3, todas)
##   --only "gen 1-3"      importar solo esas especies
##   --shiny / --female    variante (con --to o --kind)
##   --no-shiny --no-female --no-forms   no importar esas variantes
##   --sandbox             el proyecto de pruebas .sandbox/ en vez de --dest


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dest := ""
	var paths := PackedStringArray()
	var imp_opts := {}
	var i := 0
	while i < args.size():
		var a := args[i]
		match a:
			"--dest":
				i += 1
				dest = args[i]
			"--sandbox":
				dest = NovaSandbox.path()
			"--kind", "--to", "--only":
				i += 1
				imp_opts[a] = args[i]
			"--apply", "--overwrite", "--shiny", "--female", "--no-shiny", "--no-female", "--no-forms":
				imp_opts[a] = true
			_:
				paths.append(a)
		i += 1
	if dest.is_empty() or not FileAccess.file_exists(dest.path_join("project.godot")):
		print("Falta --dest con un proyecto de Nova (o --sandbox).")
		quit(1)
		return
	var imp := NovaAssetImporter.new(dest)
	imp.only_missing = not imp_opts.has("--overwrite")
	imp.shiny = imp_opts.has("--shiny")
	imp.female = imp_opts.has("--female")
	imp.include_shiny = not imp_opts.has("--no-shiny")
	imp.include_female = not imp_opts.has("--no-female")
	imp.include_forms = not imp_opts.has("--no-forms")
	if imp_opts.has("--kind"):
		var k := String(imp_opts["--kind"]).to_upper()
		if NovaAssetImporter.Kind.has(k):
			imp.force_kind = NovaAssetImporter.Kind[k]
	if imp_opts.has("--to"):
		imp.targets = NovaAssetImporter.parse_species(imp_opts["--to"])
	if imp_opts.has("--only"):
		imp.only_species = NovaAssetImporter.parse_species(imp_opts["--only"])
	var rows := imp.plan(paths)
	var counts := {}
	for r in rows:
		var st: String = NovaAssetImporter.Status.keys()[r["status"]]
		counts[st] = int(counts.get(st, 0)) + 1
		if r["status"] != NovaAssetImporter.Status.SKIP or rows.size() <= 40:
			print("%-5s %-24s %-28s -> %s  %s" % [st, NovaAssetImporter.KIND_NAMES[r["kind"]],
				NovaAssetImporter.describe_row(r), r["dest"], "; ".join(r["notes"] + r["info"])])
	print("Plan: %d archivos %s" % [rows.size(), counts])
	if imp_opts.has("--apply"):
		var res := imp.apply(rows)
		print("Importados: %d. Fallos: %s" % [res["written"], res["failed"]])
	else:
		print("(Solo el plan: añade --apply para importar.)")
	quit(0)
