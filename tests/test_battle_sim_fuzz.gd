extends Node
## Fuzz de la UI de elección: ambos lados manuales pulsando botones al azar
## (mecánicas, movimientos, objetivos, cambios) en singles y dobles de gen7-9.
## Showdown valida cada elección: cualquier "[Invalid choice]" es un fallo de la UI.
##   godot --headless --path . res://tests/test_battle_sim_fuzz.tscn

const CASES: Array = [
	["gen9randombattle", 3], ["gen9randomdoublesbattle", 4],
	["gen8customgame", 2], ["gen8doublescustomgame", 3],
	["gen7customgame", 2], ["gen7doublescustomgame", 3],
]
var failures: int = 0
var rng := RandomNumberGenerator.new()


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _buttons(box: Node, prefixes: Array) -> Array:
	var out: Array = []
	for prefix in prefixes:
		for c in box.find_children(prefix + "*", "Button", true, false):
			if not c.disabled and not c.is_queued_for_deletion() and not c.button_pressed:
				out.append(c)
	return out


func _ready() -> void:
	rng.seed = 12345
	for c in CASES:
		for k in int(c[1]):
			await _battle(String(c[0]), "%d,%d,7,9" % [k + 1, k + 3])
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _battle(format: String, seed_text: String) -> void:
	var scene: BattleSimTool = load("res://main/Tool/battle_sim/BattleSim.tscn").instantiate()
	add_child(scene)
	await get_tree().process_frame
	scene.format_opt.select(scene.FORMATS.find(format))
	scene.control_opt.select(3)   # ambos lados manuales
	scene.speed_slider.value = 0
	scene.seed_edit.text = seed_text
	scene.start_battle()
	var frames := 0
	var choices := 0
	while scene.pid > 0 and frames < 20000:
		await get_tree().process_frame
		frames += 1
		if not (scene.awaiting_choice and scene.choice_panel.visible):
			continue
		var mechs := _buttons(scene.choice_box, ["mech_"])
		if not mechs.is_empty() and rng.randf() < 0.6:
			mechs[rng.randi() % mechs.size()].pressed.emit()
			await get_tree().process_frame
		var acts := _buttons(scene.choice_box, ["preview_", "target_", "move_", "switch_"])
		if acts.is_empty():
			continue
		acts[rng.randi() % acts.size()].pressed.emit()
		choices += 1
	var text := scene.log_view.get_parsed_text()
	var errors := text.count("[Invalid choice]") + text.count("[Unavailable choice]")
	check(scene.pid <= 0 and ("Gana" in text or "Empate" in text) and errors == 0,
		"%s seed %s: %d elecciones, %d errores, %d turnos" % [format, seed_text, choices, errors, scene.turn])
	if errors > 0:
		for l in text.split("\n"):
			if "choice]" in l:
				print("      ", l)
	scene.stop_battle()
	scene.queue_free()
	await get_tree().process_frame
