extends SceneTree
## Regenera _templates/nova_core.zip sin abrir el editor gráfico:
##   godot --headless --editor --path . --script res://tools/battle/build_template.gd
## (equivale a ejecutar scripts/executable/prepare_zip.gd desde el editor)

func _initialize() -> void:
	var builder: EditorScript = load("res://scripts/executable/prepare_zip.gd").new()
	builder._run()
	quit()
