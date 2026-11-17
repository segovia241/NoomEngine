extends SceneTree
## Capturas de las pantallas principales en una carpeta: Pokémon siguiéndote, NPC acompañante,
## combate, PC (almacenamiento) y mochila. Pone al día el sandbox (NovaSandbox) y las saca allí.
##   godot --headless --path . --script res://tools/dev/capture_screens.gd -- [CARPETA] [nombres...]
## Por defecto en docs/screenshots/. Nombres: following_pokemon npc_follower battle pc_storage bag.
## (o tools/dev/capture_screens.sh con los mismos argumentos)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out := ProjectSettings.globalize_path("res://docs/screenshots")
	var names := PackedStringArray()
	for a in args:
		if a in ["following_pokemon", "npc_follower", "battle", "pc_storage", "bag"]:
			names.append(a)
		else:
			out = a if a.is_absolute_path() else ProjectSettings.globalize_path("res://").path_join(a)
	var info := NovaSandbox.sync()
	print(NovaSandbox.describe(info))
	var root: String = info["path"]
	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tools/dev/capture/screens.gd.txt"), root.path_join("_capture_screens.gd"))
	var f := FileAccess.open(root.path_join("_capture_screens.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://_capture_screens.gd" id="1"]\n\n[node name="Capture" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	var exe := OS.get_executable_path()
	var o: Array = []
	OS.execute(exe, PackedStringArray(["--headless", "--import", "--path", root]), o, true)
	o = []
	var launch := PackedStringArray(["--path", root, "res://_capture_screens.tscn", "--", out])
	launch.append_array(names)
	OS.execute(exe, launch, o, true)
	for line in "".join(o).split("\n"):
		if line.begins_with("captura") or line.contains("SCRIPT ERROR"):
			print(line)
	DirAccess.remove_absolute(root.path_join("_capture_screens.gd"))
	DirAccess.remove_absolute(root.path_join("_capture_screens.tscn"))
	print("Capturas en ", out)
	quit(0)
