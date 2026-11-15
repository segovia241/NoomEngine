extends Node
## Bots y equipos aleatorios NATIVOS contra Showdown: con la misma semilla, el generador de
## equipos (RandomTeams) debe dar los mismos equipos y dos RandomPlayerAI el mismo combate.
## Fixtures: node tools/battle/gen_ai_fixtures.js
##   godot --headless --path . res://tests/test_battle_ai.tscn

const DIR := "res://tests/fixtures/ai"
var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var files := Array(DirAccess.get_files_at(DIR)).filter(func(f: String) -> bool: return f.ends_with(".json"))
	files.sort()
	for f in files:
		var fx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR.path_join(f)))
		JS.errors.clear()
		var runner := PSBattleRunner.new()
		runner.start(fx["format"], fx["seed"], {"p1": "", "p2": ""})
		runner.set_bot("p1", fx["ai"]["p1"], 0.5)
		runner.set_bot("p2", fx["ai"]["p2"], 0.5)
		runner.run()
		var same_teams: bool = runner.packed_teams.get("p1") == fx["teams"][0] and runner.packed_teams.get("p2") == fx["teams"][1]
		var got: Array = runner.get_log().filter(func(l): return not String(l).begins_with("|t:|"))
		var want: Array = fx["log"].filter(func(l): return not String(l).begins_with("|t:|"))
		var first := -1
		for i in maxi(got.size(), want.size()):
			if i >= got.size() or i >= want.size() or String(got[i]) != String(want[i]):
				first = i
				break
		check(same_teams, "%s: equipos aleatorios idénticos" % f)
		if not same_teams:
			print("      nativo  : ", String(runner.packed_teams.get("p1", "")).left(160))
			print("      showdown: ", String(fx["teams"][0]).left(160))
		check(first < 0 and JS.errors.is_empty(), "%s: combate bot contra bot idéntico (%d líneas)" % [f, want.size()])
		if first >= 0:
			print("      línea %d\n      Showdown: %s\n      Nativo  : %s" % [first, want[first] if first < want.size() else "<fin>", got[first] if first < got.size() else "<fin>"])
		if not JS.errors.is_empty():
			print("      errores: ", "; ".join(JS.errors.slice(0, 3)))
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
