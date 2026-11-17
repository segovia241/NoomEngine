#!/usr/bin/env sh
# Importar recursos (sprites, gritos, iconos...) a un proyecto de Nova. Ver tools/dev/import_assets.gd.
#   tools/dev/import_assets.sh --dest PROYECTO CARPETA_O_ARCHIVOS... [--apply] [--overwrite] [--to "gen 1"] ...
cd "$(dirname "$0")/../.." || exit 1
exec "${GODOT:-godot}" --headless --path . --script res://tools/dev/import_assets.gd -- "$@"
