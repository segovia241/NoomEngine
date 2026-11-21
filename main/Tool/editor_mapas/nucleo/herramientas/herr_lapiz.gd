## Lápiz (N; Porymap B4): pinta la selección. Con varios metatiles pinta el patrón entero con su
## esquina en la casilla pulsada y, al arrastrar, el patrón encaja en la rejilla de su tamaño (se
## puede «estampar» un patrón grande arrastrando). Con Ctrl, línea recta (B12). Clic derecho:
## cuentagotas. En modo Colisión pinta el permiso elegido.
##
## Los smart paths (Shift o la opción «smart_paths» con una selección 3×3, B11) llegan en la
## fase 4 (`smart_paths.gd`, 4D); hasta entonces el 3×3 se pinta como un patrón más.
class_name HerrLapiz
extends Herramienta

## Esquinas del patrón ya estampadas en este trazo (no se repinta la misma al arrastrar).
var _estampadas: Dictionary = {}


func id() -> StringName:
	return &"lapiz"


func nombre() -> String:
	return "Lápiz"


func atajo() -> Key:
	return KEY_N


func modos() -> Array[int]:
	return [SesionEditor.Modo.MAPA, SesionEditor.Modo.COLISION]


func pulsar(c: Vector2i, boton: MouseButton, mods: int) -> void:
	if _delegar_derecho(c, boton, mods):
		return
	if boton != MOUSE_BUTTON_LEFT or not _puede_pintar():
		return
	var colision := _modo() == SesionEditor.Modo.COLISION
	_empezar_trazo("Pintar colisión" if colision else "Pintar")
	_inicio = c
	_ultimo = c
	_cursor = c
	_eje = -1
	_estampadas.clear()
	_estampar(c)
	vista_previa_cambiada.emit()


func arrastrar(c: Vector2i, mods: int) -> void:
	if _arrastrar_delegado(c, mods):
		return
	_cursor = c
	if _trazo == null:
		return
	var destino := _bloquear_eje(c, mods)
	for p in _linea(_ultimo, destino):
		_estampar(p)
	_ultimo = destino
	vista_previa_cambiada.emit()


func soltar(c: Vector2i, mods: int) -> void:
	if _soltar_delegado(c, mods):
		return
	_terminar_trazo()
	_estampadas.clear()
	vista_previa_cambiada.emit()


func cancelar() -> void:
	_estampadas.clear()
	super.cancelar()


func vista_previa() -> Array[Dictionary]:
	if _delegado != null:
		return _delegado.vista_previa()
	if not _hay_cursor and _trazo == null:
		return []
	var esquina := _esquina(_cursor) if _trazo != null else _cursor
	return _vista_patron(_casillas_de(Rect2i(esquina, _tam_patron())), esquina)


func cursor() -> Cursor:
	return Cursor.LAPIZ


## Esquina del patrón que cubre la casilla p (rejilla con origen en la casilla pulsada, B4).
func _esquina(p: Vector2i) -> Vector2i:
	var t := _tam_patron()
	var d := p - _inicio
	return _inicio + Vector2i(floori(float(d.x) / t.x) * t.x, floori(float(d.y) / t.y) * t.y)


func _estampar(p: Vector2i) -> void:
	var esquina := _esquina(p)
	if _estampadas.has(esquina):
		return
	_estampadas[esquina] = true
	_aplicar_patron(_casillas_de(Rect2i(esquina, _tam_patron())), _inicio)
