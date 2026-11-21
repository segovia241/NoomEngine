## Cuentagotas (E; Porymap B8 y B3): un clic toma lo de la casilla; arrastrando (con el botón
## izquierdo o el derecho) toma un rectángulo del mapa, como el clic derecho arrastrando de
## Porymap. En modo metatile toma los bloques CON su colisión y elevación (con_permisos, como
## Porymap); en modo capa, las celdas de la capa activa; en modo Colisión, el permiso de la casilla
## pulsada. El lápiz, el cubo y el rectángulo lo usan para su clic derecho.
class_name HerrCuentagotas
extends Herramienta

var _activo: bool = false
var _fin: Vector2i = Vector2i.ZERO


func id() -> StringName:
	return &"cuentagotas"


func nombre() -> String:
	return "Cuentagotas"


func atajo() -> Key:
	return KEY_E


func modos() -> Array[int]:
	return [SesionEditor.Modo.MAPA, SesionEditor.Modo.COLISION]


func pulsar(c: Vector2i, boton: MouseButton, _mods: int) -> void:
	if boton != MOUSE_BUTTON_LEFT and boton != MOUSE_BUTTON_RIGHT:
		return
	if _mapa() == null:
		return
	_activo = true
	_inicio = c
	_fin = c
	_cursor = c
	vista_previa_cambiada.emit()


func arrastrar(c: Vector2i, _mods: int) -> void:
	_cursor = c
	if _activo:
		_fin = c
	vista_previa_cambiada.emit()


func soltar(c: Vector2i, _mods: int) -> void:
	if not _activo:
		return
	_activo = false
	_fin = c
	if _modo() == SesionEditor.Modo.COLISION:
		tomar(Rect2i(_inicio, Vector2i.ONE))
	else:
		tomar(_rect())
	vista_previa_cambiada.emit()


func cancelar() -> void:
	_activo = false
	vista_previa_cambiada.emit()


func en_trazo() -> bool:
	return _activo


func vista_previa() -> Array[Dictionary]:
	return []


func contorno() -> Rect2i:
	if _activo:
		return _rect()
	var m := _mapa()
	if _hay_cursor and m != null and _dentro(_cursor):
		return Rect2i(_cursor, Vector2i.ONE)
	return Rect2i()


func cursor() -> Cursor:
	return Cursor.CUENTAGOTAS


## Toma del mapa lo de este rectángulo (recortado al mapa) y lo pone como selección de la sesión.
## Público nuevo (no en el contrato): la paleta puede usarlo.
func tomar(r: Rect2i) -> void:
	var m := _mapa()
	if m == null:
		return
	r = r.intersection(Rect2i(Vector2i.ZERO, _tam_rejilla()))
	if r.size.x <= 0 or r.size.y <= 0:
		return
	var casillas := _casillas_de(r)
	if _modo() == SesionEditor.Modo.COLISION:
		var p := r.position
		sesion.poner_seleccion(SeleccionMetatiles.de_permiso(m.colision(p), m.elevacion(p)))
		sesion.avisar("Permiso: colisión %d, elevación %d." % [m.colision(p), m.elevacion(p)])
		return
	if _borra_bloques():
		var bloques: Array[Bloque] = []
		var desconocidos := 0
		for c in casillas:
			var b := m.bloque(c)
			if b.metatile < 0:
				desconocidos += 1
			bloques.append(b)
		if desconocidos == bloques.size():
			sesion.avisar("Ahí no hay ningún metatile conocido.", SesionEditor.TipoEstado.AVISO)
			return
		sesion.poner_seleccion(SeleccionMetatiles.de_bloques(r.size, bloques, true))
		if desconocidos > 0:
			sesion.avisar("%d casillas sin metatile conocido: el lápiz no las pinta." % desconocidos, SesionEditor.TipoEstado.AVISO)
		elif bloques.size() == 1:
			sesion.avisar("Metatile 0x%03X." % bloques[0].metatile)
		return
	var ruta := _capa_activa()
	if ruta.is_empty() or m.capa(ruta) == null:
		sesion.avisar("Elige una capa para tomar sus celdas.", SesionEditor.TipoEstado.AVISO)
		return
	var celdas: Array[Vector4i] = []
	for c in casillas:
		celdas.append(m.celda(ruta, c))
	sesion.poner_seleccion(SeleccionMetatiles.de_celdas(ruta, r.size, celdas))


func _rect() -> Rect2i:
	return _rect_entre(_inicio, _fin)
