extends SceneTree

var _root := ""


func _init() -> void:
	_root = String(get_script().resource_path).get_base_dir().get_base_dir()
	var mode := "cold"
	for argument in OS.get_cmdline_user_args():
		mode = argument
	if mode == "compile":
		_compile()
	else:
		_cold()
	quit(0)


func _cold() -> void:
	var rss_before := _rss_kib()
	var static_before := OS.get_static_memory_usage()
	var t0 := Time.get_ticks_usec()
	var engine_script: GDScript = load(_root.path_join("engine/battle_engine.gd"))
	var t1 := Time.get_ticks_usec()
	var teams := _fixture_teams("singles_", 1)[0]
	var engine: RefCounted = engine_script.new()
	engine.call("start", "gen9customgame", teams, "1,2,3,4")
	var t2 := Time.get_ticks_usec()
	var ai_script: GDScript = load(_root.path_join("engine/random_battle_ai.gd"))
	engine.call("set_ai", "p1", ai_script.new("1,1,1,1"))
	engine.call("set_ai", "p2", ai_script.new("2,2,2,2"))
	var t3 := Time.get_ticks_usec()
	_line("cold_load_engine_scripts_ms", (t1 - t0) / 1000.0)
	_line("cold_first_start_ms", (t2 - t1) / 1000.0)
	_line("cold_first_battle_rest_ms", (t3 - t2) / 1000.0)
	_line("cold_first_battle_turns", engine.call("turn"))
	_line("cold_total_ms", (t3 - t0) / 1000.0)
	_line("memory_rss_before_mib", rss_before / 1024.0)
	_line("memory_rss_after_first_battle_mib", _rss_kib() / 1024.0)
	_line("memory_static_delta_mib", (OS.get_static_memory_usage() - static_before) / 1048576.0)


func _compile() -> void:
	var scripts: Array[String] = []
	_collect(_root.path_join("sim"), scripts)
	_collect(_root.path_join("data"), scripts)
	_collect(_root.path_join("effects"), scripts)
	_collect(_root.path_join("engine"), scripts)
	var t0 := Time.get_ticks_usec()
	for path in scripts:
		load(path)
	var t1 := Time.get_ticks_usec()
	_line("compile_core_scripts", scripts.size())
	_line("compile_core_ms", (t1 - t0) / 1000.0)
	var callbacks: Array[String] = []
	_collect(_root.path_join("dex"), callbacks)
	var sample := callbacks.slice(0, 200)
	var t2 := Time.get_ticks_usec()
	for path in sample:
		load(path)
	var t3 := Time.get_ticks_usec()
	_line("compile_callback_scripts_total", callbacks.size())
	_line("compile_callback_ms_each", (t3 - t2) / 1000.0 / sample.size())
	var t4 := Time.get_ticks_usec()
	var engine: RefCounted = (load(_root.path_join("engine/battle_engine.gd")) as GDScript).new()
	engine.call("start", "gen9customgame", _fixture_teams("singles_", 1)[0], "1,2,3,4")
	_line("data_first_start_after_compile_ms", (Time.get_ticks_usec() - t4) / 1000.0)


func _fixture_teams(prefix: String, count: int) -> Array[Dictionary]:
	var directory := _root.path_join("tests/fixtures")
	var files := Array(DirAccess.get_files_at(directory)).filter(func(f: String) -> bool: return f.begins_with(prefix))
	files.sort()
	var result: Array[Dictionary] = []
	for file: String in files.slice(0, count):
		var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(directory.path_join(file)))
		var teams := {}
		for line: String in fixture["inputLog"]:
			if line.begins_with(">player "):
				var parts := line.substr(8).split(" ", true, 1)
				teams[parts[0]] = (JSON.parse_string(parts[1]) as Dictionary)["team"]
		result.append(teams)
	return result


func _collect(directory: String, out: Array[String]) -> void:
	for file in DirAccess.get_files_at(directory):
		if file.get_extension() == "gd":
			out.append(directory.path_join(file))
	for sub in DirAccess.get_directories_at(directory):
		_collect(directory.path_join(sub), out)


func _rss_kib() -> float:
	var output: Array = []
	OS.execute("ps", ["-o", "rss=", "-p", str(OS.get_process_id())], output)
	return float(String(output[0]).strip_edges()) if not output.is_empty() else 0.0


func _mean(values: Array[float]) -> float:
	var total := 0.0
	for v in values:
		total += v
	return total / values.size() if not values.is_empty() else 0.0


func _percentile(values: Array[float], p: float) -> float:
	if values.is_empty():
		return 0.0
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[mini(sorted.size() - 1, int(p * sorted.size()))]


func _line(key: String, value: Variant) -> void:
	print("%s = %s" % [key, value if not value is float else "%.2f" % value])
