#!/usr/bin/env bash
# Ejecuta godot con un tope de RAM y prioridad baja, para que una prueba desbocada no cuelgue el equipo.
#
#   tests/godot_limitado.sh --headless --path . res://tests/test_x.tscn
#
# Variables:
#   NOVA_MEM_MAX=5G   RAM máxima de la prueba (incluye el godot hijo que lanza el proyecto de prueba);
#                     al pasarla, el kernel mata solo esta prueba (código 137) y el resto sigue
#   NOVA_NICE=10      prioridad de CPU (más alto = cede más CPU al escritorio)
MEM=${NOVA_MEM_MAX:-5G}
NICE=${NOVA_NICE:-10}
if command -v systemd-run >/dev/null 2>&1 && systemd-run --user --scope -q true 2>/dev/null; then
	exec systemd-run --user --scope -q -p MemoryMax="$MEM" -p MemorySwapMax=0 -- nice -n "$NICE" godot "$@"
fi
exec nice -n "$NICE" godot "$@"
