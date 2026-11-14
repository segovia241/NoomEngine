extends SceneTree
## Carga todos los scripts generados y cuenta los que no compilan.
##   godot --headless --path . --script res://tools/battle/transpiler/check_scripts.gd

func _initialize() -> void:
	var bad := 0
	var total := 0
	for dir in ["res://addons/nova_battle/sim/js", "res://addons/nova_battle/sim/ps", "res://addons/nova_battle/sim/ps/mods", "res://addons/nova_battle/sim/hand", "res://addons/nova_battle/dex/moves",
			"res://addons/nova_battle/dex/abilities", "res://addons/nova_battle/dex/items", "res://addons/nova_battle/dex/conditions"]:
		for f in DirAccess.get_files_at(dir):
			if f.get_extension() != "gd":
				continue
			total += 1
			var s: GDScript = load(dir.path_join(f))
			if s == null or not s.can_instantiate():
				bad += 1
				print("NO COMPILA: ", dir.path_join(f))
	print("scripts: %d, con errores: %d" % [total, bad])
	quit(1 if bad > 0 else 0)
