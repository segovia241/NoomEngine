## Borrador (D, de Nova): vacía las casillas por las que pasa. Modo metatile: el bloque entero
## (Bottom, Middle y Top; los permisos no se tocan). Modo capa: la celda de la capa activa (opción
## «capa_activa» o la de la selección). Modo Colisión: el permiso. Con Ctrl, línea recta.
class_name HerrBorrador
extends Herramienta


func id() -> StringName:
	return &"borrador"


func nombre() -> String:
	return "Borrador"


func atajo() -> Key:
	return KEY_D


func modos() -> Array[int]:
	return [SesionEditor.Modo.MAPA, SesionEditor.Modo.COLISION]


func pulsar(c: Vector2i, boton: MouseButton, _mods: int) -> void:
	if boton != MOUSE_BUTTON_LEFT or not _puede_pintar(true):
		return
	var colision := _modo() == SesionEditor.Modo.COLISION
	_empezar_trazo("Borrar colisión" if colision else "Borrar")
	_inicio = c
	_ultimo = c
	_cursor = c
	_eje = -1
	var una: Array[Vector2i] = [c]
	_borrar(una)
	vista_previa_cambiada.emit()


func arrastrar(c: Vector2i, mods: int) -> void:
	_cursor = c
	if _trazo == null:
		vista_previa_cambiada.emit()
		return
	var destino := _bloquear_eje(c, mods)
	_borrar(_linea(_ultimo, destino))
	_ultimo = destino
	vista_previa_cambiada.emit()


func soltar(_c: Vector2i, _mods: int) -> void:
	_terminar_trazo()


func vista_previa() -> Array[Dictionary]:
	var m := _mapa()
	if not _hay_cursor or m == null or not _dentro(_cursor):
		return []
	var r: Array[Dictionary] = [{"casilla": _cursor, "color": COLOR_BORRAR}]
	return r


func cursor() -> Cursor:
	return Cursor.BORRADOR


func _borrar(casillas: Array[Vector2i]) -> void:
	_aplicar_borrado(casillas)
