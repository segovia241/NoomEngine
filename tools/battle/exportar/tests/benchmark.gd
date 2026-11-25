extends SceneTree

const BATTLES := 20

var _root := ""
var _turn_times: Array[float] = []
var _last_turn_usec := 0
var _profile := {}


func _init() -> void:
	_root = String(get_script().resource_path).get_base_dir().get_base_dir()
	var mode := "warm"
	for argument in OS.get_cmdline_user_args():
		mode = argument
	match mode:
		"warm":
			_warm()
		"profile":
			_profile_run()
	quit(0)


func _warm() -> void:
	BattleEngine.warm_up()
	_line("memory_rss_after_warm_up_mib", _rss_kib() / 1024.0)
	for kind: String in ["singles_", "doubles_"]:
		for pass_index in [1, 2]:
			_measure(kind, "%s_pass%d" % [kind.trim_suffix("_"), pass_index])
	_line("memory_rss_end_mib", _rss_kib() / 1024.0)


func _measure(kind: String, name: String) -> void:
	var battle_format := "gen9customgame" if kind == "singles_" else "gen9doublescustomgame"
	var teams := _fixture_teams(kind, BATTLES)
	var prepare: Array[float] = []
	var totals: Array[float] = []
	var turns := 0
	_turn_times.clear()
	for i in teams.size():
		var engine := BattleEngine.new()
		engine.update.connect(_on_update)
		var t0 := Time.get_ticks_usec()
		engine.start(battle_format, teams[i], "%d,%d,%d,%d" % [i + 1, i + 2, i + 3, i + 4])
		var t1 := Time.get_ticks_usec()
		_last_turn_usec = 0
		engine.set_ai("p1", RandomBattleAI.new("%d,1,1,1" % (i + 1)))
		engine.set_ai("p2", RandomBattleAI.new("%d,2,2,2" % (i + 1)))
		var t2 := Time.get_ticks_usec()
		if not engine.is_ended:
			push_error("battle %d did not end" % i)
		prepare.append((t1 - t0) / 1000.0)
		totals.append((t2 - t0) / 1000.0)
		turns += engine.turn()
	_line(name + "_battles", teams.size())
	_line(name + "_prepare_mean_ms", _mean(prepare))
	_line(name + "_battle_mean_ms", _mean(totals))
	_line(name + "_battle_max_ms", totals.max())
	_line(name + "_turns_mean", float(turns) / teams.size())
	_line(name + "_turn_mean_ms", _mean(_turn_times))
	_line(name + "_turn_p95_ms", _percentile(_turn_times, 0.95))
	_line(name + "_turn_max_ms", _turn_times.max())


func _profile_run() -> void:
	BattleEngine.warm_up()
	for kind: String in ["singles_", "doubles_"]:
		_measure(kind, "%s_compile_pass" % kind.trim_suffix("_"))
	for kind: String in ["singles_", "doubles_"]:
		var battle_format := "gen9customgame" if kind == "singles_" else "gen9doublescustomgame"
		var teams := _fixture_teams(kind, BATTLES)
		_profile = {}
		var total := 0.0
		for i in teams.size():
			var engine := BattleEngine.new()
			engine.start(battle_format, teams[i], "%d,%d,%d,%d" % [i + 1, i + 2, i + 3, i + 4])
			var battle: Variant = engine._stream.battle
			_wrap(battle, "runAction", 1)
			_wrap(battle, "runEvent", 7)
			_wrap(battle, "singleEvent", 8)
			_wrap(battle, "makeRequest", 1)
			_wrap(battle.actions, "getDamage", 4)
			_wrap(battle.actions, "useMove", 3)
			var ai_one := TimedAI.new("%d,1,1,1" % (i + 1), _profile)
			var ai_two := TimedAI.new("%d,2,2,2" % (i + 1), _profile)
			var t0 := Time.get_ticks_usec()
			engine.set_ai("p1", ai_one)
			engine.set_ai("p2", ai_two)
			total += (Time.get_ticks_usec() - t0) / 1000.0
		var name := kind.trim_suffix("_")
		_line(name + "_profile_total_ms", total)
		var keys := _profile.keys()
		keys.sort_custom(func(a: String, b: String) -> bool: return _profile[a][1] > _profile[b][1])
		for key: String in keys:
			_line("%s_profile_%s" % [name, key], "%.1f ms in %d calls (%.1f%%)" % [_profile[key][1], _profile[key][0], 100.0 * _profile[key][1] / total])


func _wrap(target: Object, method: String, argc: int) -> void:
	var profile := _profile
	var dyn: Dictionary = target.get("_dyn")
	var holder := {}
	var wrapper := func(a = null, b = null, c = null, d = null, e = null, f = null, g = null, h = null) -> Variant:
		dyn.erase(method)
		var t0 := Time.get_ticks_usec()
		var args := [a, b, c, d, e, f, g, h].slice(0, argc)
		var result: Variant = target.callv(method, args)
		var spent := (Time.get_ticks_usec() - t0) / 1000.0
		dyn[method] = holder["wrapper"]
		var entry: Array = profile.get(method, [0, 0.0])
		entry[0] += 1
		entry[1] += spent
		profile[method] = entry
		return result
	holder["wrapper"] = wrapper
	dyn[method] = wrapper


class TimedAI:
	extends RandomBattleAI
	var _data: Dictionary

	func _init(seed_text: String, data: Dictionary) -> void:
		super(seed_text)
		_data = data

	func choose(request: BattleRequest) -> String:
		var t0 := Time.get_ticks_usec()
		var choice := super.choose(request)
		var entry: Array = _data.get("ai_choose", [0, 0.0])
		entry[0] += 1
		entry[1] += (Time.get_ticks_usec() - t0) / 1000.0
		_data["ai_choose"] = entry
		return choice


func _on_update(events: Array[BattleEvent]) -> void:
	for event in events:
		if event.type == "turn":
			var now := Time.get_ticks_usec()
			if _last_turn_usec > 0:
				_turn_times.append((now - _last_turn_usec) / 1000.0)
			_last_turn_usec = now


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
