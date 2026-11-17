extends SceneTree
## Sandbox de la plantilla desde la terminal (NovaSandbox): pone al día el proyecto de pruebas
## .sandbox/ con lo último de Nova y, si se pide, lo abre.
##   godot --headless --path . --script res://tools/dev/sandbox.gd                 # solo sincroniza
##   godot --headless --path . --script res://tools/dev/sandbox.gd -- --run        # y juega (título)
##   godot --headless --path . --script res://tools/dev/sandbox.gd -- --run res://scenes/maps/map_test.tscn
##   godot --headless --path . --script res://tools/dev/sandbox.gd -- --editor     # y abre el editor
## (o tools/dev/sandbox.sh con los mismos argumentos)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var info := NovaSandbox.sync()
	print(NovaSandbox.describe(info))
	if info.get("error", OK) != OK:
		quit(1)
		return
	var root: String = info["path"]
	var exe := OS.get_executable_path()
	var run := args.find("--run")
	if run >= 0 or args.has("--editor"):
		# Importa antes (los recursos nuevos o cambiados) para que se abra ya con todo.
		var out: Array = []
		OS.execute(exe, PackedStringArray(["--headless", "--import", "--path", root]), out, true)
	if args.has("--editor"):
		OS.create_process(exe, PackedStringArray(["--editor", "--path", root]))
	elif run >= 0:
		var launch := PackedStringArray(["--path", root])
		if run + 1 < args.size() and not args[run + 1].begins_with("--"):
			launch.append(args[run + 1])
		OS.create_process(exe, launch)
	quit(0)
