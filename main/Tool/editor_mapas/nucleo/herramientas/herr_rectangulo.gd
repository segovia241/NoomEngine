## Rectángulo (R, de Nova): arrastrar dibuja un rectángulo; al soltar se rellena con el patrón de
## la selección, con su esquina arriba a la izquierda del rectángulo. Mientras se arrastra solo se
## ve la vista previa (el mapa no cambia hasta soltar). Clic derecho: cuentagotas.
class_name HerrRectangulo
extends Herramienta

var _fin: Vector2i = Vector2i.ZERO


func id() -> StringName:
	return &"rectangulo"


func nombre() -> String:
	return "Rectángulo"


func atajo() -> Key:
	return KEY_R


func modos() -> Array[int]:
	return [SesionEditor.Modo.MAPA, SesionEditor.Modo.COLISION]


func pulsar(c: Vector2i, boton: MouseButton, mods: int) -> void:
	if _delegar_derecho(c, boton, mods):
		return
	if boton != MOUSE_BUTTON_LEFT or not _puede_pintar():
		return
	var colision := _modo() == SesionEditor.Modo.COLISION
	_empezar_trazo("Rectángulo de colisión" if colision else "Rectángulo")
	_inicio = c
	_fin = c
	_cursor = c
	vista_previa_cambiada.emit()


func arrastrar(c: Vector2i, mods: int) -> void:
	if _arrastrar_delegado(c, mods):
		return
	_cursor = c
	if _trazo != null:
		_fin = c
	vista_previa_cambiada.emit()


func soltar(c: Vector2i, mods: int) -> void:
	if _soltar_delegado(c, mods):
		return
	if _trazo == null:
		return
	_fin = c
	var r := _rect()
	_aplicar_patron(_casillas_de(r), r.position)
	_terminar_trazo()
	vista_previa_cambiada.emit()


func vista_previa() -> Array[Dictionary]:
	if _delegado != null:
		return _delegado.vista_previa()
	if _trazo != null:
		var r := _rect()
		return _vista_patron(_casillas_de(r), r.position)
	if not _hay_cursor:
		return []
	return _vista_patron(_casillas_de(Rect2i(_cursor, _tam_patron())), _cursor)


func contorno() -> Rect2i:
	if _delegado != null:
		return _delegado.contorno()
	return _rect() if _trazo != null else Rect2i()


func cursor() -> Cursor:
	return Cursor.RECTANGULO


## El rectángulo, recortado al mapa.
func _rect() -> Rect2i:
	var r := _rect_entre(_inicio, _fin)
	var m := _mapa()
	return r.intersection(Rect2i(Vector2i.ZERO, _tam_rejilla())) if m != null else r
