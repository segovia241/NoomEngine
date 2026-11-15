extends Node
## Validador de equipos NATIVO (sim/team-validator.ts transpilado) contra Showdown:
## mismos problemas, en el mismo orden, para equipos legales e ilegales en varios formatos.
## Fixtures: node tools/battle/gen_validator_fixtures.js
##   godot --headless --path . res://tests/test_battle_validator.tscn

var failures: int = 0


func _ready() -> void:
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/validator.json"))
	var ok := 0
	var shown := 0
	for c in cases:
		JS.errors.clear()
		var v: Variant = PSTeamValidator.get_(c["format"])
		var team: Variant = PSTeamsMod.Teams.call("import", c["team"])
		var got: Variant = v.validateTeam(team)
		var got_list: Array = got if got is Array else []
		var want_list: Array = c["problems"] if c["problems"] is Array else []
		if got_list == want_list and JS.errors.is_empty():
			ok += 1
		else:
			failures += 1
			if shown < 8:
				shown += 1
				print("  FAIL %s: %s" % [c["format"], String(c["team"]).get_slice("\n", 0)])
				print("      Showdown: %s" % JSON.stringify(want_list).left(400))
				print("      Nativo  : %s" % JSON.stringify(got_list).left(400))
				if not JS.errors.is_empty():
					print("      errores: %s" % "; ".join(JS.errors.slice(0, 3)))
	print("\n%d/%d validaciones idénticas a Showdown" % [ok, cases.size()])
	print("RESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
