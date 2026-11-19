@tool
extends EditorScript
## Genera la plantilla de proyecto de Nova (_templates/nova_template.novatpl), con todo lo
## que se copia a cada proyecto nuevo. Ejecutar desde el editor (File > Run) o sin abrirlo:
##   godot --headless --editor --path . --script res://tools/battle/build_template.gd
## Formato y motivo: scripts/nova_template_archive.gd.

## Qué archivos lleva: NovaTemplateSource (lo mismo que copia el sandbox, NovaSandbox).

const OUTPUT := "res://_templates/nova_template." + NovaTemplateArchive.EXTENSION


func _run() -> void:
	print("== Nova: plantilla de proyecto")
	# Lo editado en el sandbox (en el editor de Godot) entra antes en la plantilla.
	if NovaSandbox.exists():
		print(NovaSandbox.describe(NovaSandbox.sync()))
	var files: Dictionary = {}
	if NovaTemplateSource.collect_all(files) != OK:
		return

	DirAccess.make_dir_recursive_absolute(OUTPUT.get_base_dir())
	var err := NovaTemplateArchive.write(OUTPUT, files)
	if err != OK:
		push_error("No se pudo escribir %s (%d)" % [OUTPUT, err])
		return
	var size := FileAccess.open(OUTPUT, FileAccess.READ).get_length()
	print("Plantilla creada: %s (%d archivos, %.1f MB)" % [OUTPUT, files.size(), size / 1048576.0])

