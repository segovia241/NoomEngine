#!/usr/bin/env sh
# Sandbox de la plantilla: sincroniza .sandbox/ con lo último de Nova y, si se pide, lo abre.
#   tools/dev/sandbox.sh                       solo sincroniza
#   tools/dev/sandbox.sh --run                 juega (pantalla de título)
#   tools/dev/sandbox.sh --run res://scenes/maps/map_test.tscn
#   tools/dev/sandbox.sh --editor              abre el sandbox en el editor de Godot
# GODOT=/ruta/a/godot para otro ejecutable.
cd "$(dirname "$0")/../.." || exit 1
exec "${GODOT:-godot}" --headless --path . --script res://tools/dev/sandbox.gd -- "$@"
