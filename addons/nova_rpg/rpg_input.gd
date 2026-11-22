class_name RpgInput
extends RefCounted
## Botones del GBA como máscaras (include/gba/io_reg.h: A_BUTTON, B_BUTTON...), leídos de las
## acciones de entrada del proyecto. NovaProjectManager crea estas acciones en cada proyecto:
##   nova_a (Z / Espacio / mando A), nova_b (X / Escape / mando B), nova_start (Enter / C),
##   nova_select (Shift / mando Back), nova_up/down/left/right (flechas, WASD, cruceta),
##   nova_l / nova_r (Q / E, gatillos del mando) y nova_x / nova_y (F / G, mando X / Y: los botones X
##   e Y de la DS, que usan pantallas como la ficha del Pokémon).

const A := 1
const B := 2
const SELECT := 4
const START := 8
const RIGHT := 16
const LEFT := 32
const UP := 64
const DOWN := 128
const R := 256
const L := 512
## X e Y de la DS (no están en el GBA).
const X := 1024
const Y := 2048
const DPAD := UP | DOWN | LEFT | RIGHT

const ACTIONS := {
	&"nova_a": A, &"nova_b": B, &"nova_select": SELECT, &"nova_start": START,
	&"nova_right": RIGHT, &"nova_left": LEFT, &"nova_up": UP, &"nova_down": DOWN,
	&"nova_l": L, &"nova_r": R, &"nova_x": X, &"nova_y": Y,
}


## gMain.heldKeys a partir de Input. Cuenta también lo pulsado en este fotograma aunque ya se haya
## soltado: si la pulsación y la suelta llegan juntas (un toque muy rápido, el juego a pocos FPS o
## la entrada reenviada desde la pestaña «Jugar» de Nova), `is_action_pressed` ya da false al
## leerla y el toque se perdería; `is_action_just_pressed` lo conserva ese fotograma.
static func read_held() -> int:
	var held := 0
	for action in ACTIONS:
		if InputMap.has_action(action) and (Input.is_action_pressed(action) or Input.is_action_just_pressed(action)):
			held |= ACTIONS[action]
	return held


## La cruceta como dirección, con la prioridad de FieldGetPlayerInput (arriba, abajo, izquierda, derecha).
static func dpad_to_direction(held: int) -> int:
	if held & UP:
		return RpgConst.DIR_NORTH
	if held & DOWN:
		return RpgConst.DIR_SOUTH
	if held & LEFT:
		return RpgConst.DIR_WEST
	if held & RIGHT:
		return RpgConst.DIR_EAST
	return RpgConst.DIR_NONE


## Teclas por defecto de cada acción (las usa NovaProjectManager al crear project.godot).
const DEFAULT_KEYS := {
	&"nova_a": [KEY_Z, KEY_SPACE],
	&"nova_b": [KEY_X, KEY_ESCAPE, KEY_BACKSPACE],
	&"nova_start": [KEY_ENTER, KEY_KP_ENTER, KEY_C],
	&"nova_select": [KEY_SHIFT, KEY_V],
	&"nova_up": [KEY_UP, KEY_W],
	&"nova_down": [KEY_DOWN, KEY_S],
	&"nova_left": [KEY_LEFT, KEY_A],
	&"nova_right": [KEY_RIGHT, KEY_D],
	&"nova_l": [KEY_Q, KEY_PAGEUP],
	&"nova_r": [KEY_E, KEY_PAGEDOWN],
	&"nova_x": [KEY_F],
	&"nova_y": [KEY_G],
}
const DEFAULT_JOY_BUTTONS := {
	&"nova_a": [JOY_BUTTON_A], &"nova_b": [JOY_BUTTON_B], &"nova_start": [JOY_BUTTON_START],
	&"nova_select": [JOY_BUTTON_BACK], &"nova_up": [JOY_BUTTON_DPAD_UP], &"nova_down": [JOY_BUTTON_DPAD_DOWN],
	&"nova_left": [JOY_BUTTON_DPAD_LEFT], &"nova_right": [JOY_BUTTON_DPAD_RIGHT],
	&"nova_l": [JOY_BUTTON_LEFT_SHOULDER], &"nova_r": [JOY_BUTTON_RIGHT_SHOULDER],
	&"nova_x": [JOY_BUTTON_X], &"nova_y": [JOY_BUTTON_Y],
}


## Si el proyecto no define las acciones (p. ej. al abrir la escena desde otro proyecto), las crea.
static func ensure_actions() -> void:
	for action in DEFAULT_KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in DEFAULT_KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
		for b in DEFAULT_JOY_BUTTONS[action]:
			var jb := InputEventJoypadButton.new()
			jb.button_index = b
			InputMap.action_add_event(action, jb)
