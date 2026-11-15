#!/usr/bin/env bash
# Ejecuta la prueba nativa y agrupa los errores de ejecución únicos con su ubicación.
cd "$(dirname "$0")/../../.." || exit 1
NOVA_DIFF_CONTEXT=1 timeout ${T:-600} godot --headless --path . res://tests/${SCENE:-test_battle_native}.tscn -- "${1:-.json}" 2>&1 | awk '
/SCRIPT ERROR|^ERROR:/ { err=$0; getline; if ($0 ~ /at:/) loc=$0; else loc=""; key=err" @ "loc; if (!(key in seen)) { seen[key]=1; order[++n]=key } cnt[key]++; next }
/FAIL|OK  |Showdown:|Nativo|combates|  [SN]\+[0-9]|rechazada/ { print }
END { for (i=1;i<=n && i<=15;i++) print cnt[order[i]] "x " order[i] }' | sed 's/          at: / AT /'
