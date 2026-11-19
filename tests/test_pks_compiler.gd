extends Node
## Compilador de .pks (addons/nova_script/compiler) contra Poryscript: cada entrada de
## tests/data/pks_reference.json (los programas de las pruebas de Poryscript, compilados por su
## binario de Go con optimize sí/no y con marcadores de línea) tiene que dar el mismo .inc, letra
## a letra, o el mismo error. La referencia se genera con tools/script/pks_reference/ (ver su README).
##   godot --headless --path . res://tests/test_pks_compiler.tscn

const REFERENCE := "res://tests/data/pks_reference.json"
const SWITCHES := {"GAME_VERSION": "RUBY", "LANG": "DE"}

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var data: Array = JSON.parse_string(FileAccess.get_file_as_string(REFERENCE))
	var total := 0
	var bad := 0
	var shown := 0
	var t0 := Time.get_ticks_msec()
	for entry in data:
		for r in entry["results"]:
			total += 1
			var got := PksCompiler.compile(entry["input"], {"optimize": r["optimize"], "line_markers": r["line_markers"],
				"path": "corpus.pks" if r["line_markers"] else "", "switches": SWITCHES})
			var want_ok: bool = String(r["err"]).is_empty()
			var same: bool = got["ok"] == want_ok and (got["output"] == r["out"] if want_ok else _same_error(got["error"], r["err"]))
			if not same:
				bad += 1
				if shown < 25:
					shown += 1
					print("  --- %s (optimize %s, marcadores %s)" % [entry["source"], r["optimize"], r["line_markers"]])
					if want_ok and got["ok"]:
						_print_diff(r["out"], got["output"])
					else:
						print("    esperado: ", r["err"] if not want_ok else "(salida)")
						print("    obtenido: ", got["error"] if not got["ok"] else "(salida)")
	print("  %d casos en %d ms" % [total, Time.get_ticks_msec() - t0])
	check(total > 700, "corpus de Poryscript cargado (%d casos)" % total)
	check(bad == 0, "mismo .inc o mismo error que Poryscript (%d distintos)" % bad)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


## Igual, salvo la lista de fuentes válidas, que Go da en el orden (aleatorio) de su mapa.
static func _same_error(a: String, b: String) -> bool:
	var re := RegEx.new()
	re.compile("'\\[([^\\]]*)\\]'")
	var ma := re.search(a)
	var mb := re.search(b)
	if ma == null or mb == null:
		return a == b
	var la := Array(ma.get_string(1).split(" "))
	var lb := Array(mb.get_string(1).split(" "))
	la.sort()
	lb.sort()
	return la == lb and re.sub(a, "", true) == re.sub(b, "", true)


func _print_diff(want: String, got: String) -> void:
	var a := want.split("\n")
	var b := got.split("\n")
	for i in maxi(a.size(), b.size()):
		var x: String = a[i] if i < a.size() else "<fin>"
		var y: String = b[i] if i < b.size() else "<fin>"
		if x != y:
			print("    línea %d\n      esperado: %s\n      obtenido: %s" % [i + 1, x.c_escape(), y.c_escape()])
			return
