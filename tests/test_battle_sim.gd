extends Node
## Humo de la escena de simulación (requiere Node + Showdown compilado).
##   godot --headless --path . res://tests/test_battle_sim.tscn

var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var scene: BattleSimTool = load("res://main/Tool/battle_sim/BattleSim.tscn").instantiate()
	add_child(scene)
	await get_tree().process_frame
	scene.seed_edit.text = "1,2,3,4"
	scene.speed_slider.value = 0
	scene.control_opt.select(0)
	scene.botmech_slider.value = 50
	scene.start_battle()
	check(scene.pid > 0, "proceso Node lanzado")
	var frames := 0
	while scene.pid > 0 and frames < 1800:
		await get_tree().process_frame
		frames += 1
	check(scene.pid <= 0, "el combate termina (%d frames)" % frames)
	check(scene.turn > 1, "turnos jugados: %d" % scene.turn)
	check(scene.sides["p1"]["fainted"] + scene.sides["p2"]["fainted"] >= 6, "se debilitaron Pokémon")
	check("Gana" in scene.log_view.get_parsed_text(), "el log muestra ganador")
	check(scene.sides["p1"]["name"] == "Bot 1", "nombre de p1")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
