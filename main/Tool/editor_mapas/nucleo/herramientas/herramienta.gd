## Herramienta del lienzo como estrategia (CONTRATOS.md, 6.1): recibe casillas y modificadores,
## produce comandos y una vista previa. No sabe nada de la interfaz.
##
## Un trazo de pintura (lápiz, cubo, rectángulo, borrador) es UNA entrada del historial, como los
## comandos fusionados de Porymap: `pulsar` abre la fusión del historial, cada paso se aplica en
## vivo sobre el mapa y se junta en un `CmdPintar` del trazo, y `soltar` lo apila ya hecho
## (`Historial.apilar_hecho`) y cierra la fusión. Así `cancelar` (Esc o cambiar de herramienta en
## mitad del trazo) deshace lo pintado sin dejar nada en el historial.
##
## Aquí están también las piezas comunes de las herramientas de pintura (métodos `_x`): qué se
## pinta en cada modo, el valor con el que se comparan las casillas al rellenar, la línea recta con
## Ctrl y el clic derecho que hace de cuentagotas.
class_name Herramienta
extends RefCounted

signal vista_previa_cambiada

enum Cursor { FLECHA, LAPIZ, CUBO, CUENTAGOTAS, MANO, MOVER, CRUZ, BORRADOR, RECTANGULO }

## Vista previa como mucho de tantas casillas (un rectángulo enorme no satura la superposición).
const MAX_VISTA := 4096
## Color de la vista previa del borrador.
const COLOR_BORRAR := Color(1.0, 0.25, 0.25, 0.45)

var sesion: SesionEditor

# Estado de un trazo (lo usan las subclases).
var _trazo: CmdPintar = null
var _delegado: Herramienta = null       # el cuentagotas mientras dura un clic derecho
var _inicio: Vector2i = Vector2i.ZERO   # casilla donde se pulsó
var _ultimo: Vector2i = Vector2i.ZERO   # última casilla pintada del trazo
var _cursor: Vector2i = Vector2i.ZERO   # última casilla conocida del ratón
var _hay_cursor: bool = false
var _eje: int = -1                      # línea recta con Ctrl: -1 libre, 0 horizontal, 1 vertical


func id() -> StringName:
	return &""


func nombre() -> String:
	return ""


## KEY_N, KEY_P, KEY_B, KEY_E, KEY_M, KEY_S, KEY_R, KEY_D (decisión 4).
func atajo() -> Key:
	return KEY_NONE


## SesionEditor.Modo en los que vale.
func modos() -> Array[int]:
	return []


func pulsar(_c: Vector2i, _boton: MouseButton, _mods: int) -> void:
	pass


func arrastrar(_c: Vector2i, _mods: int) -> void:
	pass


func soltar(_c: Vector2i, _mods: int) -> void:
	pass


## Sin botón: actualiza la vista previa.
func mover_cursor(c: Vector2i, _mods: int) -> void:
	if _hay_cursor and c == _cursor:
		return
	_cursor = c
	_hay_cursor = true
	vista_previa_cambiada.emit()


## Esc o cambiar de herramienta en mitad de un trazo: deshace lo del trazo.
func cancelar() -> void:
	if _delegado != null:
		_delegado.cancelar()
		_delegado = null
	_cancelar_trazo()
	vista_previa_cambiada.emit()


## Lo que pinta la superposición. Cada elemento:
##   {"casilla": Vector2i, "capa": String, "celda": Vector4i}   una celda de una capa
##   {"casilla": Vector2i, "metatile": int}                      un metatile entero
##   {"casilla": Vector2i, "color": Color}                       casilla coloreada (borrador, permisos, regla)
func vista_previa() -> Array[Dictionary]:
	if _delegado != null:
		return _delegado.vista_previa()
	return []


## Rectángulo a recuadrar (selección, rectángulo); Rect2i() = nada.
func contorno() -> Rect2i:
	if _delegado != null:
		return _delegado.contorno()
	return Rect2i()


func cursor() -> Cursor:
	return Cursor.FLECHA


# --- Públicos nuevos de 1C (no en el contrato) ---------------------------------------------------

## Hay un trazo (o un arrastre) a medias: la sesión lo cancela antes de deshacer o cambiar de mapa.
func en_trazo() -> bool:
	return _trazo != null or _delegado != null


func vale_en(modo: int) -> bool:
	return modo in modos()


## Color de un permiso en la superposición (bloqueado: rojo; pasable: un tono por elevación).
static func color_permiso(colision: int, elevacion: int) -> Color:
	if colision != 0:
		return Color(0.95, 0.2, 0.2, 0.5)
	return Color.from_hsv(fposmod(0.33 + elevacion / 16.0, 1.0), 0.65, 0.9, 0.5)


# --- Piezas comunes ------------------------------------------------------------------------------

func _mapa() -> MapaDoc:
	return sesion.mapa if sesion != null else null


func _modo() -> int:
	return sesion.modo if sesion != null else SesionEditor.Modo.MAPA


func _sel() -> SeleccionMetatiles:
	return sesion.seleccion_activa() if sesion != null else null


func _ctrl(mods: int) -> bool:
	return mods & KEY_MASK_CMD_OR_CTRL != 0


## Clic derecho con lápiz, cubo o rectángulo: hace de cuentagotas (como Porymap). true = delegado.
func _delegar_derecho(c: Vector2i, boton: MouseButton, mods: int) -> bool:
	if boton != MOUSE_BUTTON_RIGHT or sesion == null:
		return false
	var h := sesion.herramienta_por_id(&"cuentagotas")
	if h == null or h == self:
		return false
	_delegado = h
	h.pulsar(c, boton, mods)
	return true


func _arrastrar_delegado(c: Vector2i, mods: int) -> bool:
	if _delegado == null:
		return false
	_delegado.arrastrar(c, mods)
	vista_previa_cambiada.emit()
	return true


func _soltar_delegado(c: Vector2i, mods: int) -> bool:
	if _delegado == null:
		return false
	var d := _delegado
	_delegado = null
	d.soltar(c, mods)
	vista_previa_cambiada.emit()
	return true


## Comprueba que se puede pintar en el modo actual con la selección actual (si no, avisa).
func _puede_pintar(borrar: bool = false) -> bool:
	var m := _mapa()
	if m == null:
		return false
	if _modo() == SesionEditor.Modo.COLISION:
		if m.permisos == null or m.permisos.instanciada:
			sesion.avisar("Este mapa no tiene una capa Permissions que se pueda editar.", SesionEditor.TipoEstado.AVISO)
			return false
		return true
	if _modo() != SesionEditor.Modo.MAPA:
		return false
	var s := _sel()
	if borrar:
		if _borra_bloques():
			return true
		var k := m.capa(_capa_activa())
		if k == null or k.instanciada or k.es_permisos:
			sesion.avisar("Elige una capa del mapa para borrar.", SesionEditor.TipoEstado.AVISO)
			return false
		return true
	if s == null:
		sesion.avisar("Elige en la paleta qué pintar.", SesionEditor.TipoEstado.AVISO)
		return false
	match s.tipo:
		SeleccionMetatiles.Tipo.BLOQUES:
			if not m.es_de_metatiles():
				sesion.avisar("Este mapa no usa un tileset de metatiles: elige celdas de una capa.", SesionEditor.TipoEstado.ERROR)
				return false
			return not s.bloques.is_empty()
		SeleccionMetatiles.Tipo.CELDAS:
			var k := m.capa(s.capa)
			if k == null or k.instanciada or k.es_borde:
				sesion.avisar("No se puede pintar en la capa «%s»." % s.capa, SesionEditor.TipoEstado.ERROR)
				return false
			return not s.celdas.is_empty()
		_:
			sesion.avisar("Los permisos se pintan en el modo Colisión.", SesionEditor.TipoEstado.AVISO)
			return false


## Capa con la que trabajan el borrador y el cuentagotas en modo capa: la opción «capa_activa»,
## si no la de la selección de celdas, si no la primera capa del mapa.
func _capa_activa() -> String:
	var opc := str(sesion.opcion(&"capa_activa")) if sesion != null else ""
	var m := _mapa()
	if not opc.is_empty() and m != null and m.capa(opc) != null:
		return opc
	var s := _sel()
	if s != null and s.tipo == SeleccionMetatiles.Tipo.CELDAS:
		return s.capa
	return m.capas[0].ruta if m != null and not m.capas.is_empty() else ""


## Capa en cuya rejilla se trabaja: la de una selección de celdas o, en modo capa, la capa activa;
## "" = la de las casillas (16 px: bloques y colisión). Como LienzoMapa.tam_rejilla.
func _capa_rejilla() -> String:
	if _modo() != SesionEditor.Modo.MAPA:
		return ""
	var s := _sel()
	if s != null and s.tipo == SeleccionMetatiles.Tipo.CELDAS:
		return s.capa
	return "" if _borra_bloques() else _capa_activa()


## Tamaño del mapa en celdas de la rejilla de trabajo: una capa de 8 px (Buildings de map_test)
## tiene el doble de celdas por lado que casillas el mapa.
func _tam_rejilla() -> Vector2i:
	var m := _mapa()
	if m == null:
		return Vector2i.ZERO
	var k := m.capa(_capa_rejilla())
	if k == null or k.tileset == null or k.tileset.tam_tile == Vector2i(MapaDoc.TILE, MapaDoc.TILE):
		return m.tamano
	var t := k.tileset.tam_tile.max(Vector2i.ONE)
	return Vector2i(m.tamano.x * MapaDoc.TILE / t.x, m.tamano.y * MapaDoc.TILE / t.y)


## La celda c (en la rejilla de trabajo) está dentro del mapa.
func _dentro(c: Vector2i) -> bool:
	var t := _tam_rejilla()
	return c.x >= 0 and c.y >= 0 and c.x < t.x and c.y < t.y


## El borrador y el cuentagotas trabajan con bloques (modo metatile) o con una capa.
func _borra_bloques() -> bool:
	var m := _mapa()
	if m == null or not m.es_de_metatiles():
		return false
	var s := _sel()
	return s == null or s.tipo != SeleccionMetatiles.Tipo.CELDAS


func _empezar_trazo(etiqueta: String) -> void:
	_trazo = CmdPintar.new()
	_trazo.etiqueta = etiqueta
	sesion.historial().abrir_fusion()


## Apila el trazo ya hecho (una entrada) y cierra la fusión.
func _terminar_trazo() -> void:
	if _trazo == null:
		return
	var h := sesion.historial()
	if h != null:
		h.apilar_hecho(_trazo)
		h.cerrar_fusion()
	_trazo = null


func _cancelar_trazo() -> void:
	if _trazo == null:
		return
	var m := _mapa()
	if m != null:
		_trazo.deshacer(m)
	var h := sesion.historial()
	if h != null:
		h.cerrar_fusion()
	_trazo = null


## Aplica en vivo un paso del trazo y lo junta con lo anterior.
func _aplicar_paso(paso: CmdPintar) -> void:
	if paso.vacio():
		return
	paso.hacer(_mapa())
	_trazo.fusionar(paso)


## Pinta el patrón de la selección en estas casillas (las de fuera del mapa no cuentan).
func _aplicar_patron(casillas: Array[Vector2i], origen: Vector2i) -> void:
	var m := _mapa()
	var paso := CmdPintar.new()
	var dentro: Array[Vector2i] = []
	for c in casillas:
		if _dentro(c):
			dentro.append(c)
	if dentro.is_empty():
		return
	var s := _sel()
	if _modo() == SesionEditor.Modo.COLISION:
		var p: Vector2i = s.permiso if s != null else Vector2i(0, 3)
		var celdas := {}
		for c in dentro:
			celdas[c] = Vector4i(0, p.x, p.y, 0)
		paso.anadir_celdas(m, m.permisos.ruta, celdas)
	elif s.tipo == SeleccionMetatiles.Tipo.BLOQUES:
		var bloques := {}
		for c in dentro:
			var b: Variant = s.en(c, origen)
			# Los huecos de la selección (Bloque -1: la paleta los pone donde no hay metatile) no se pintan.
			if b != null and (b as Bloque).metatile >= 0:
				bloques[c] = b
		if bloques.is_empty():
			return
		paso.anadir_bloques(m, bloques, s.con_permisos)
		if not s.con_permisos and bool(sesion.opcion(&"pintar_colision_sugerida")) \
				and m.permisos != null and not m.permisos.instanciada:
			# Colisión y elevación sugeridas por el metatile (custom data del tileset).
			var cat := m.tileset_metatiles.catalogo()
			var perm := {}
			for c in dentro:
				var b: Bloque = bloques[c]
				if b.metatile >= 0:
					perm[c] = Vector4i(0, cat.colision(b.metatile), cat.elevacion(b.metatile), 0)
			paso.anadir_celdas(m, m.permisos.ruta, perm)
	else:
		var celdas := {}
		for c in dentro:
			celdas[c] = s.en(c, origen)
		paso.anadir_celdas(m, s.capa, celdas)
	_aplicar_paso(paso)


## Borra estas casillas: el bloque entero (modo metatile), la celda de la capa activa (modo capa)
## o el permiso (modo colisión).
func _aplicar_borrado(casillas: Array[Vector2i]) -> void:
	var m := _mapa()
	var paso := CmdPintar.new()
	var celdas := {}
	var bloques := {}
	for c in casillas:
		if _dentro(c):
			celdas[c] = CapaDoc.VACIA
			bloques[c] = Bloque.crear(-1)
	if celdas.is_empty():
		return
	if _modo() == SesionEditor.Modo.COLISION:
		paso.anadir_celdas(m, m.permisos.ruta, celdas)
	elif _borra_bloques():
		paso.anadir_bloques(m, bloques, false)
	else:
		paso.anadir_celdas(m, _capa_activa(), celdas)
	_aplicar_paso(paso)


## Lo que se compara al rellenar: el permiso (colisión), las tres celdas del bloque (metatile,
## como el metatileId de Porymap) o la celda de la capa (modo capa).
func _clave(c: Vector2i) -> Variant:
	var m := _mapa()
	if _modo() == SesionEditor.Modo.COLISION:
		return m.permisos.celda(c)
	var s := _sel()
	if s != null and s.tipo == SeleccionMetatiles.Tipo.CELDAS:
		return m.celda(s.capa, c)
	var r := []
	for nombre_capa in CatalogoMetatiles.CAPAS:
		var k := m.capa(nombre_capa)
		r.append(k.celda(c) if k != null else CapaDoc.VACIA)
	return r


## Vista previa del patrón en estas casillas.
func _vista_patron(casillas: Array[Vector2i], origen: Vector2i) -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	var m := _mapa()
	if m == null:
		return r
	var s := _sel()
	var colision := _modo() == SesionEditor.Modo.COLISION
	if not colision and (_modo() != SesionEditor.Modo.MAPA or s == null):
		return r
	for c in casillas:
		if r.size() >= MAX_VISTA:
			break
		if not _dentro(c):
			continue
		if colision:
			var p: Vector2i = s.permiso if s != null and s.tipo == SeleccionMetatiles.Tipo.PERMISOS else Vector2i(0, 3)
			r.append({"casilla": c, "color": color_permiso(p.x, p.y)})
		elif s.tipo == SeleccionMetatiles.Tipo.BLOQUES:
			var b: Variant = s.en(c, origen)
			if b != null and (b as Bloque).metatile >= 0:
				r.append({"casilla": c, "metatile": (b as Bloque).metatile})
		elif s.tipo == SeleccionMetatiles.Tipo.CELDAS:
			var v: Variant = s.en(c, origen)
			if v != null:
				r.append({"casilla": c, "capa": s.capa, "celda": v})
	return r


## Tamaño del patrón actual (1×1 en colisión).
func _tam_patron() -> Vector2i:
	var s := _sel()
	if _modo() == SesionEditor.Modo.COLISION or s == null:
		return Vector2i.ONE
	return Vector2i(maxi(s.tam.x, 1), maxi(s.tam.y, 1))


## Casillas de un rectángulo, fila a fila.
static func _casillas_de(r: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			out.append(Vector2i(x, y))
	return out


## Rectángulo entre dos casillas (las dos incluidas).
static func _rect_entre(a: Vector2i, b: Vector2i) -> Rect2i:
	var p := Vector2i(mini(a.x, b.x), mini(a.y, b.y))
	return Rect2i(p, (a - b).abs() + Vector2i.ONE)


## Casillas de la recta de a a b (Bresenham), las dos incluidas.
static func _linea(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var d := (b - a).abs()
	var paso := Vector2i(1 if b.x >= a.x else -1, 1 if b.y >= a.y else -1)
	var err := d.x - d.y
	var p := a
	while true:
		out.append(p)
		if p == b:
			break
		var e2 := 2 * err
		if e2 > -d.y:
			err -= d.y
			p.x += paso.x
		if e2 < d.x:
			err += d.x
			p.y += paso.y
	return out


## Línea recta con Ctrl (B12, lockNondominantAxis de Porymap): el eje se decide con el primer
## movimiento y la otra coordenada queda la de la casilla pulsada. Sin Ctrl, libre.
func _bloquear_eje(c: Vector2i, mods: int) -> Vector2i:
	if not _ctrl(mods):
		_eje = -1
		return c
	if _eje == -1 and c != _inicio:
		var d := (c - _inicio).abs()
		_eje = 0 if d.x >= d.y else 1
	if _eje == 0:
		return Vector2i(c.x, _inicio.y)
	if _eje == 1:
		return Vector2i(_inicio.x, c.y)
	return c
