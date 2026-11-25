extends SceneTree
## Solo para montar la exportación (no se exporta): genera dex_data/index.res en el proyecto de paso,
## con las rutas ya en su sitio definitivo. Lo lanza tools/battle/exportar_combate.py.


func _init() -> void:
	var err := PSDexIndex.build()
	print("PSDexIndex.build: %s" % error_string(err))
	quit(0 if err == OK else 1)
