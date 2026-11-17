#!/usr/bin/env sh
# Capturas de las pantallas principales (en docs/screenshots/ o la carpeta que se diga).
#   tools/dev/capture_screens.sh [CARPETA] [following_pokemon npc_follower battle pc_storage bag]
cd "$(dirname "$0")/../.." || exit 1
exec "${GODOT:-godot}" --headless --path . --script res://tools/dev/capture_screens.gd -- "$@"
