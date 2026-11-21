## Cubo (B; Porymap B6 floodFill): rellena la zona contigua (4 vecinos) de casillas iguales a la
## pulsada con el patrón de la selección, encajado en la casilla pulsada. Con Ctrl, relleno mágico
## (B7 magicFill): cambia TODAS las casillas del mapa iguales a la pulsada. «Iguales» = mismo
## metatile (las tres celdas del bloque), misma celda de la capa (modo capa) o mismo permiso (modo
## Colisión). Al arrastrar sigue rellenando donde pasa (todo en la misma entrada del historial).
## Clic derecho: cuentagotas.
class_name HerrCubo
extends Herramienta

var _magico: bool = false
var _rellenadas: Dictionary = {}        # casillas ya rellenadas en este trazo


func id() -> StringName:
	return &"cubo"


func nombre() -> String:
	return "Cubo"


func atajo() -> Key:
	return KEY_B


func modos() -> Array[int]:
	return [SesionEditor.Modo.MAPA, SesionEditor.Modo.COLISION]


func pulsar(c: Vector2i, boton: MouseButton, mods: int) -> void:
	if _delegar_derecho(c, boton, mods):
		return
	if boton != MOUSE_BUTTON_LEFT or not _puede_pintar():
		return
	_magico = _ctrl(mods)
	var colision := _modo() == SesionEditor.Modo.COLISION
	var etiqueta := "Relleno mágico" if _magico else "Rellenar"
	_empezar_trazo(etiqueta + (" de colisión" if colision else ""))
	_rellenadas.clear()
	_cursor = c
	_rellenar(c)
	vista_previa_cambiada.emit()


func arrastrar(c: Vector2i, mods: int) -> void:
	if _arrastrar_delegado(c, mods):
		return
	_cursor = c
	if _trazo != null and not _rellenadas.has(c):
		_rellenar(c)
	vista_previa_cambiada.emit()


func soltar(c: Vector2i, mods: int) -> void:
	if _soltar_delegado(c, mods):
		return
	_terminar_trazo()
	_rellenadas.clear()


func cancelar() -> void:
	_rellenadas.clear()
	super.cancelar()


func vista_previa() -> Array[Dictionary]:
	if _delegado != null:
		return _delegado.vista_previa()
	if not _hay_cursor:
		return []
	var casillas: Array[Vector2i] = [_cursor]
	return _vista_patron(casillas, _cursor)


func cursor() -> Cursor:
	return Cursor.CUBO


## Casillas que rellenaría un clic en c (sin pintar). Público nuevo (no en el contrato).
func zona(c: Vector2i, magico: bool) -> Array[Vector2i]:
	var m := _mapa()
	var r: Array[Vector2i] = []
	if m == null or not _dentro(c):
		return r
	var clave: Variant = _clave(c)
	if magico:
		var tam := _tam_rejilla()
		for y in tam.y:
			for x in tam.x:
				var p := Vector2i(x, y)
				if _clave(p) == clave:
					r.append(p)
		return r
	var vistas := {c: true}
	var pendientes: Array[Vector2i] = [c]
	while not pendientes.is_empty():
		var p: Vector2i = pendientes.pop_back()
		r.append(p)
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var v := p + d
			if not vistas.has(v) and _dentro(v) and _clave(v) == clave:
				vistas[v] = true
				pendientes.append(v)
	return r


func _rellenar(c: Vector2i) -> void:
	if _mapa() == null or not _dentro(c):
		return
	var casillas := zona(c, _magico)
	for p in casillas:
		_rellenadas[p] = true
	_aplicar_patron(casillas, c)
