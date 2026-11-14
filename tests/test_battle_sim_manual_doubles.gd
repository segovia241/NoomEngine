extends Node
## Control manual: pulsa el primer botón habilitado cada vez que se pide elegir.
##   godot --headless --path . res://tests/test_battle_sim_manual.tscn

const FORMAT := "gen9randomdoublesbattle"
var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _first_enabled(node: Node) -> Button:
	## Primer botón de acción habilitado (ignora los de mecánica y "rehacer").
	for prefix in ["preview_default", "target_", "move_", "switch_"]:
		for c in node.find_children(prefix + "*", "Button", true, false):
			if not c.disabled and not c.is_queued_for_deletion():
				return c
	return null


func _ready() -> void:
	var scene: BattleSimTool = load("res://main/Tool/battle_sim/BattleSim.tscn").instantiate()
	add_child(scene)
	await get_tree().process_frame
	scene.seed_edit.text = "1,2,3,4"
	scene.speed_slider.value = 0
	scene.control_opt.select(1)  # controlo P1
	scene.format_opt.select(scene.FORMATS.find(FORMAT))
	scene.start_battle()
	var choices := 0
	var frames := 0
	var saw_panel := false
	while scene.pid > 0 and frames < 6000:
		await get_tree().process_frame
		frames += 1
		if scene.awaiting_choice and scene.choice_panel.visible:
			saw_panel = true
			var b := _first_enabled(scene.choice_box)
			if b:
				b.pressed.emit()
				choices += 1
	check(saw_panel, "apareció el panel de elección")
	check(choices > 3, "elecciones manuales enviadas: %d" % choices)
	check(scene.pid <= 0, "el combate terminó (%d frames)" % frames)
	check("Gana" in scene.log_view.get_parsed_text(), "hay ganador")
	check("P1 elige" in scene.log_view.get_parsed_text(), "el log registra mis elecciones")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
