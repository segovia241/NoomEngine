@tool
extends EditorScript


func _run() -> void:
	# 1. Crear el resource
	var res := NovaTestResource.new()
	res.display_name = "MiRecursoDePrueba"
	res.version = 3
	res.add_tag("alpha")
	res.add_tag("beta")
	res.data = {"hp": 100, "attack": 42}

	# 2. Guardarlo a disco
	var path := "res://_novatest_test/mi_recurso.tres"
	var err := res.save_to(path)
	print("Guardado: err=%d path=%s" % [err, path])

	# 3. Releerlo y comprobar
	var loaded := NovaTestResource.load_from(path)
	if loaded == null:
		push_error("No se pudo releer")
		return
	print("Leído: ", loaded.describe())
	print("  hp=", loaded.data.get("hp"))
	print("  attack=", loaded.data.get("attack"))
	print("  tags=", loaded.tags)
