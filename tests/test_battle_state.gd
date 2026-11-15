extends Node
## Guardar/cargar un combate a mitad (sim/state.ts transpilado):
## 1. Estado guardado por SHOWDOWN -> cargado en el motor nativo -> se continúa con las
##    mismas entradas -> mismo log que Showdown.
## 2. Guardado y carga en el propio motor nativo (JSON de ida y vuelta) -> mismo log.
## Fixtures: node tools/battle/gen_state_fixtures.js
##   godot --headless --path . res://tests/test_battle_state.tscn

const DIR := "res://tests/fixtures/state"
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
		var want: Array = fx["log"].filter(func(l): return not String(l).begins_with("|t:|"))
		var input: Array = fx["inputLog"]
		var cut: int = int(fx["cut"])
		# 1. Estado de Showdown
		JS.errors.clear()
		var b1: Variant = PSStateMod.State.deserializeBattle(JS.json_stringify(JS.json_parse(JSON.stringify(fx["state"]))))
		var r1 := _continue(b1, input, cut)
		check(_same(r1, want) and JS.errors.is_empty(), "%s: estado guardado por Showdown, cargado y continuado" % f)
		if not _same(r1, want):
			_show_diff(r1, want)
		# 2. Guardar/cargar nativo
		JS.errors.clear()
		var s := PSBattleStream.new()
		for i in cut:
			s.write(input[i])
		var saved: Variant = JS.json_stringify(PSStateMod.State.serializeBattle(s.battle))
		var b2: Variant = PSStateMod.State.deserializeBattle(saved)
		var r2 := _continue(b2, input, cut)
		check(_same(r2, want) and JS.errors.is_empty(), "%s: guardado y cargado en el motor nativo" % f)
		if not _same(r2, want):
			_show_diff(r2, want)
		if not JS.errors.is_empty():
			print("      errores: ", "; ".join(JS.errors.slice(0, 3)))
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _continue(battle: Variant, input: Array, cut: int) -> Array:
	var s := PSBattleStream.new()
	s.battle = battle
	for i in range(cut, input.size()):
		s.write(input[i])
	return s.get_log().filter(func(l): return not String(l).begins_with("|t:|"))


func _same(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if String(a[i]) != String(b[i]):
			return false
	return true


func _show_diff(got: Array, want: Array) -> void:
	for i in maxi(got.size(), want.size()):
		var g: String = String(got[i]) if i < got.size() else "<fin>"
		var w: String = String(want[i]) if i < want.size() else "<fin>"
		if g != w:
			print("      línea %d\n      Showdown: %s\n      Nativo  : %s" % [i, w, g])
			return
