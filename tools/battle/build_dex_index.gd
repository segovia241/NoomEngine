extends SceneTree
## Regenera res://data/dex/index.res (PSDexIndex) desde los .tres del Dex, sin rehacerlos.
## Sirve también en un proyecto generado tras editar el Dex (si no se regenera, las entradas
## cambiadas se leen de su .tres y siguen funcionando, solo que más despacio).
##   godot --headless --path . --script res://tools/battle/build_dex_index.gd

func _initialize() -> void:
	var t := Time.get_ticks_msec()
	var err := PSDexIndex.build()
	print("Índice del Dex: %s (%.1f s)" % [error_string(err), (Time.get_ticks_msec() - t) / 1000.0])
	quit(0 if err == OK else 1)
