extends Node
## Eventos de mapa (cinemáticas como las de B2W2) en un proyecto nuevo
## (tests/data/field_events_probe.gd.txt): los tres eventos de ejemplo de scripts/maps/map_test.pks.
##   - La Vigilante (disparador de casillas RpgCoordEvent): control bloqueado, la cámara va hacia
##     ella y vuelve, el globo «!» sale y se va, viene hasta el jugador, mensajes en orden, música de
##     evento y vuelta a la del mapa, salta una sola vez (FLAG_MAPTEST_VIGILANTE) y se devuelve el
##     control.
##   - La visita guiada (MAP_SCRIPT_ON_FRAME_TABLE al llegar con warpsilent): fundidos, cámara a dos
##     sitios, música y una sola vez.
##   - Los vecinos que conversan: globos «...», «?», corazón y nota, salto, desaparece y vuelve.
## Y los comandos sueltos: applymovement con OBJ_EVENT_ID_CAMERA, camerashake, walkto.
##   godot --headless --path . res://tests/test_field_events.tscn

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_field_events_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Eventos") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["scripts/maps/map_test.pks", "addons/nova_rpg/rpg_event_camera.gd", "addons/nova_rpg/rpg_coord_event.gd",
			"graphics/field_effects/emotion_bubble_exclamation.png", "graphics/field_effects/emotion_bubble_heart.png",
			"audio/sfx/field/emote_exclamation.ogg", "data/music/event_follow_me.tres", "data/music/event_emotion.tres"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/field_events_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["900", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("  --") or line.begins_with("  textos") or "SCRIPT ERROR" in line or "Parse Error" in line or "NovaScript:" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
