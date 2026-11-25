#!/usr/bin/env bash
# Ejecuta pruebas de Godot en paralelo sin llenar la RAM ni el swap.
#
#   tests/run_paralelo.sh                      # todas las de tests/run_all.sh
#   tests/run_paralelo.sh test_bag test_capture
#
# Variables:
#   NOVA_JOBS=3          pruebas a la vez como máximo
#   NOVA_MEM_MIN_MB=2500 solo arranca otra si quedan al menos estos MB disponibles (MemAvailable)
#   NOVA_TIMEOUT=1500    segundos por prueba
#   NOVA_MEM_MAX=5G      RAM máxima por prueba (tests/godot_limitado.sh); NOVA_NICE=10 prioridad de CPU
#
# Cada prueba corre igual que en run_all.sh (mismo comando, su propio proyecto en NovaTemp.dir()):
# solo cambia cuántas van a la vez. Las de SERIE (abren puertos, la app Nova o tocan la plantilla)
# van al final, de una en una. Registro de cada prueba y tiempos en ~/.cache/nova_pruebas/logs/<fecha>/.
cd "$(dirname "$0")/.." || exit 1

JOBS=${NOVA_JOBS:-3}
MEM_MIN=${NOVA_MEM_MIN_MB:-2500}
TMO=${NOVA_TIMEOUT:-1500}
SERIE=" test_play_tab test_sandbox test_project_template test_tool_tab test_battle_lab "

if [ $# -gt 0 ]; then
	TESTS=("$@")
else
	read -r -a TESTS <<< "$(grep -oE 'for t in [^;]+' tests/run_all.sh | sed 's/^for t in //')"
fi

LOGS="${NOVA_TEMP_DIR:-$HOME/.cache/nova_pruebas}/logs/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$LOGS"

mem_libre_mb() { awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo; }

correr() {  # $1 = prueba; escribe <prueba>.log y <prueba>.res («rc segundos»)
	local t=$1 ini=$SECONDS
	timeout "$TMO" tests/godot_limitado.sh --headless --path . "res://tests/$t.tscn" > "$LOGS/$t.log" 2>&1
	echo "$? $((SECONDS - ini))" > "$LOGS/$t.res"
}

paralelas=(); serie=()
for t in "${TESTS[@]}"; do
	if [[ "$SERIE" == *" $t "* ]]; then serie+=("$t"); else paralelas+=("$t"); fi
done

inicio=$SECONDS
for t in "${paralelas[@]}"; do
	# Espera hueco: menos de JOBS corriendo y memoria suficiente (o nada corriendo).
	while :; do
		n=$(jobs -rp | wc -l)
		if [ "$n" -eq 0 ] || { [ "$n" -lt "$JOBS" ] && [ "$(mem_libre_mb)" -ge "$MEM_MIN" ]; }; then break; fi
		sleep 2
	done
	echo "→ $t  (en curso: $(( $(jobs -rp | wc -l) + 1 )), libres: $(mem_libre_mb) MB)"
	correr "$t" &
	sleep 3   # que la importación del anterior arranque antes de medir la memoria otra vez
done
wait
for t in "${serie[@]}"; do
	echo "→ $t  (en serie)"
	correr "$t"
done

rc=0
echo
echo "=== Resumen ($(( SECONDS - inicio )) s en total; registros en $LOGS)"
for t in "${TESTS[@]}"; do
	read -r code seg < "$LOGS/$t.res"
	res=$(grep -E '^RESULTADO' "$LOGS/$t.log" | tail -1)
	[ -z "$res" ] && res="(sin RESULTADO, código $code)"
	[ "$code" -eq 0 ] || rc=1
	printf '%5ss  %-34s %s\n' "$seg" "$t" "$res"
done | sort -rn
for t in "${TESTS[@]}"; do
	read -r code _ < "$LOGS/$t.res"
	[ "$code" -eq 0 ] && continue
	rc=1
	echo "--- $t"
	grep -E '^\s*(PROBE )?FAIL' "$LOGS/$t.log" | head -5 | cut -c1-200
done
exit $rc
