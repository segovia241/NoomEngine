extends SceneTree


func _init() -> void:
	var root := String(get_script().resource_path).get_base_dir().get_base_dir()
	var scripts: Array[String] = []
	_collect(root, scripts)
	var broken := 0
	for path in scripts:
		var script := load(path) as GDScript
		if script == null or not script.can_instantiate():
			broken += 1
			print("DOES NOT COMPILE: %s" % path)
	print("scripts: %d, broken: %d" % [scripts.size(), broken])
	quit(1 if broken > 0 or scripts.is_empty() else 0)


func _collect(directory: String, out: Array[String]) -> void:
	for file in DirAccess.get_files_at(directory):
		if file.get_extension() == "gd":
			out.append(directory.path_join(file))
	for sub in DirAccess.get_directories_at(directory):
		_collect(directory.path_join(sub), out)
