## Mover la vista (M; Porymap B9). No cambia el mapa: el lienzo desplaza la cámara en píxeles
## mientras esta herramienta está activa y se arrastra (también con el botón central y la rueda,
## con cualquier herramienta). Aquí solo se lleva el arrastre en casillas, por si alguien lo
## necesita (`desplazamiento()`), y la forma del cursor.
class_name HerrMover
extends Herramienta

var _activo: bool = false
var _delta: Vector2i = Vector2i.ZERO


func id() -> StringName:
	return &"mover"


func nombre() -> String:
	return "Mover"


func atajo() -> Key:
	return KEY_M


func modos() -> Array[int]:
	var r: Array[int] = []
	r.assign(SesionEditor.Modo.values())
	return r


func pulsar(c: Vector2i, boton: MouseButton, _mods: int) -> void:
	if boton != MOUSE_BUTTON_LEFT and boton != MOUSE_BUTTON_MIDDLE:
		return
	_activo = true
	_inicio = c
	_delta = Vector2i.ZERO


func arrastrar(c: Vector2i, _mods: int) -> void:
	if _activo:
		_delta = c - _inicio


func soltar(_c: Vector2i, _mods: int) -> void:
	_activo = false


func cancelar() -> void:
	_activo = false
	_delta = Vector2i.ZERO


func en_trazo() -> bool:
	return _activo


func cursor() -> Cursor:
	return Cursor.MOVER if _activo else Cursor.MANO


## Casillas arrastradas desde que se pulsó. Público nuevo (no en el contrato).
func desplazamiento() -> Vector2i:
	return _delta
