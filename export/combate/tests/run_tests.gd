extends SceneTree

const FIXTURES := "fixtures"

var _rejected: Array = []
var _input_index := -1


func _init() -> void:
	var filter := ""
	for argument in OS.get_cmdline_user_args():
		filter = argument
	var directory := String(get_script().resource_path).get_base_dir().path_join(FIXTURES)
	var files := Array(DirAccess.get_files_at(directory)).filter(func(f: String) -> bool: return f.ends_with(".json") and (filter.is_empty() or f.contains(filter)))
	files.sort()
	var passed := 0
	var failed: Array[String] = []
	var started := Time.get_ticks_msec()
	for file: String in files:
		if _run(directory.path_join(file)):
			passed += 1
		else:
			failed.append(file)
	var seconds := (Time.get_ticks_msec() - started) / 1000.0
	print("")
	print("%d/%d battles identical to Showdown (%.1f s)" % [passed, files.size(), seconds])
	for name in failed:
		print("  FAILED: %s" % name)
	print("RESULT: %s" % ("PASS" if failed.is_empty() and not files.is_empty() else "FAIL"))
	quit(0 if failed.is_empty() and not files.is_empty() else 1)


func _run(path: String) -> bool:
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var inputs: Array = fixture["inputLog"]
	var options: Dictionary = fixture.get("options", {})
	var start: Dictionary = JSON.parse_string(String(inputs[0]).substr(7))
	var full_format := String(start["formatid"])
	var base_format := full_format.get_slice("@@@", 0)
	var mega_rayquaza := bool(options.get("mega_rayquaza", false))
	var teams := {}
	var names := {}
	var index := 1
	while index < inputs.size() and String(inputs[index]).begins_with(">player "):
		var parts := String(inputs[index]).substr(8).split(" ", true, 1)
		var player: Dictionary = JSON.parse_string(parts[1])
		teams[parts[0]] = player["team"]
		names[parts[0]] = player["name"]
		index += 1
	JS.errors.clear()
	_rejected = []
	var engine := BattleEngine.new()
	engine.choice_rejected.connect(func(_side: String, _message: String) -> void:
		if not _rejected.has(_input_index):
			_rejected.append(_input_index))
	_input_index = 0
	engine.start(base_format, teams, String(start["seed"]), {"names": names, "dynamax": bool(options.get("dynamax", false)), "mega_rayquaza": mega_rayquaza})
	var name := path.get_file()
	if engine.format != full_format:
		print("  FAIL %s: format %s instead of %s" % [name, engine.format, full_format])
		return false
	for i in range(index, inputs.size()):
		_input_index = i
		var line := String(inputs[i])
		var space := line.find(" ")
		engine.choose(line.substr(1, space - 1), line.substr(space + 1))
	var got := Array(engine.raw_log()).filter(func(l: String) -> bool: return not l.begins_with("|t:|"))
	var want: Array = (fixture["log"] as Array).filter(func(l: Variant) -> bool: return not String(l).begins_with("|t:|"))
	for i in maxi(got.size(), want.size()):
		var g := String(got[i]) if i < got.size() else "<end>"
		var w := String(want[i]) if i < want.size() else "<end>"
		if g != w:
			print("  FAIL %s: line %d of %d" % [name, i, want.size()])
			print("    Showdown: %s" % w)
			print("    Engine  : %s" % g)
			if not JS.errors.is_empty():
				print("    JS errors: %s" % "; ".join(JS.errors.slice(0, 5)))
			return false
	var expected_rejected: Array = (fixture.get("rejected", []) as Array).map(func(v: Variant) -> int: return int(v))
	if _rejected != expected_rejected:
		print("  FAIL %s: rejected inputs %s instead of %s" % [name, _rejected, expected_rejected])
		return false
	if not JS.errors.is_empty():
		print("  FAIL %s: identical log but JS errors: %s" % [name, "; ".join(JS.errors.slice(0, 5))])
		return false
	return true

