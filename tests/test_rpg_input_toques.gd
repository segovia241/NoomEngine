extends Node
## RpgInput.read_held no pierde un toque cuya pulsación y suelta llegan en el mismo fotograma
## (toques muy rápidos, juego a pocos FPS o entrada reenviada desde la pestaña «Jugar» de Nova).

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _tap(code: int) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = p
		Input.parse_input_event(e)


func _ready() -> void:
	RpgInput.ensure_actions()
	await get_tree().physics_frame
	check(RpgInput.read_held() == 0, "sin pulsar, nada")
	_tap(KEY_Z)
	# Los eventos de parse_input_event se aplican al vaciar la cola, uno o dos fotogramas después.
	var frames_with_a := 0
	for i in 6:
		await get_tree().physics_frame
		if RpgInput.read_held() & RpgInput.A:
			frames_with_a += 1
	check(frames_with_a >= 1, "un toque de Z (pulsar y soltar juntos) cuenta como A (%d fotograma)" % frames_with_a)
	check(frames_with_a <= 1, "solo un fotograma: no se queda pulsada")
	var e := InputEventKey.new()
	e.physical_keycode = KEY_RIGHT
	e.keycode = KEY_RIGHT
	e.pressed = true
	Input.parse_input_event(e)
	for i in 3:
		await get_tree().physics_frame
	check(RpgInput.read_held() & RpgInput.RIGHT, "mantener la flecha sigue contando mientras está pulsada")
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(RpgInput.read_held() & RpgInput.RIGHT == 0, "y al soltarla deja de contar")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(0 if failures == 0 else 1)
