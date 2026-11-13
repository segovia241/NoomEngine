#!/usr/bin/env bash
# Ejecuta todas las pruebas de Godot. Uso: tests/run_all.sh
cd "$(dirname "$0")/.." || exit 1
rc=0
for t in test_battle_prng test_battle_core test_tileset_importer test_battle_scene test_tool_tab test_project_template; do
	echo "=== $t"
	timeout 300 godot --headless --path . "res://tests/$t.tscn" 2>&1 | grep -E "FAIL|RESULTADO" 
	[ "${PIPESTATUS[0]}" -eq 0 ] || rc=1
done
exit $rc
