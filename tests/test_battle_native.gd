extends Node
## Prueba diferencial del motor NATIVO (Showdown transpilado a GDScript): repite la entrada
## exacta (inputLog) de combates reales de Showdown (tests/fixtures/battles, generados con
## tools/battle/gen_battle_fixtures.js) y compara el log línea a línea.
##   godot --headless --path . res://tests/test_battle_native.tscn [-- filtro]

const DIR := "res://tests/fixtures/battles"
var failures: int = 0


func _ready() -> void:
	var filter := ""
	for a in OS.get_cmdline_user_args():
		filter = a
	var files := Array(DirAccess.get_files_at(DIR)).filter(func(f: String) -> bool: return f.ends_with(".json") and (filter.is_empty() or f.contains(filter)))
	files.sort()
	var ok := 0
	var t0 := Time.get_ticks_msec()
	for f in files:
		if _run(DIR.path_join(f)):
			ok += 1
		else:
			failures += 1
	print("\n%d/%d combates idénticos a Showdown (%.1f s)" % [ok, files.size(), (Time.get_ticks_msec() - t0) / 1000.0])
	print("RESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _run(path: String) -> bool:
	var fx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	JS.errors.clear()
	var stream := PSBattleStream.new()
	var choice_errors: Array = []
	for line in fx["inputLog"]:
		var before: int = stream.output.size()
		stream.write(line)
		for k in range(before, stream.output.size()):
			var o: Array = stream.output[k]
			if o[0] == "sideupdate" and String(o[1]).contains("|error|"):
				choice_errors.append("%s -> %s" % [line, String(o[1]).replace("\n", " ")])
	var got: Array = stream.get_log().filter(func(l: Variant) -> bool: return not String(l).begins_with("|t:|"))
	var want: Array = fx["log"].filter(func(l: Variant) -> bool: return not String(l).begins_with("|t:|"))
	var name := path.get_file()
	for i in maxi(got.size(), want.size()):
		var g: String = String(got[i]) if i < got.size() else "<fin>"
		var w: String = String(want[i]) if i < want.size() else "<fin>"
		if g != w:
			print("  FAIL %s: línea %d de %d" % [name, i, want.size()])
			for j in range(maxi(0, i - 4), i):
				print("         = %s" % want[j])
			print("    Showdown: %s" % w)
			print("    Nativo  : %s" % g)
			if OS.get_environment("NOVA_DIFF_CONTEXT") != "":
				for j in range(i + 1, mini(i + 6, want.size())):
					print("      S+%d: %s" % [j - i, want[j]])
				for j in range(i + 1, mini(i + 6, got.size())):
					print("      N+%d: %s" % [j - i, got[j]])
			if not JS.errors.is_empty():
				print("    errores JS: %s" % "; ".join(JS.errors.slice(0, 5)))
			for ce in choice_errors.slice(0, 3):
				print("    elección rechazada: %s" % ce)
			return false
	if not JS.errors.is_empty():
		print("  FAIL %s: log idéntico pero con errores: %s" % [name, "; ".join(JS.errors.slice(0, 5))])
		return false
	print("  OK   %s (%d líneas)" % [name, want.size()])
	return true
