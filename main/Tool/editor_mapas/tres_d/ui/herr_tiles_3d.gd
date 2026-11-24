class_name HerrTiles3D
extends Node
## Las herramientas de tiles 3D del editor de mapas 3D (docs/EDITOR_MAPAS_3D_TILES.md, «Interfaz»): se
## pinta como el 2D sobre la rejilla de casillas del mapa (RejillaTiles3D, el nodo «Tiles3D»):
##   Tiles: Pincel (el tile de la paleta; los bordes salen solos), Goma (el objeto y luego la casilla),
##          Relleno (las casillas unidas del mismo tile y altura, o el vacío de alrededor), Rectángulo
##          (arrastrar de esquina a esquina), Cuentagotas (o Alt + clic: elige el tile de la casilla);
##   Altura: Subir y Bajar (un paso: 16 acantilado, 8 escalón que se anda), Aplanar (a la altura de
##          donde empieza el trazo), Rampa y Escalera (hacia la vecina más alta);
##   Colisión: Bloquear, Liberar y Por tile (quita lo pintado: vuelve la colisión del tile).
## Cada casilla cambia una vez por trazo y el trazo entero es UN paso de deshacer (ComandoTiles3D).
## Mientras se arrastra solo cambia la vista (se rehacen los bloques de malla tocados).
## También dibuja la malla de los tiles en la vista (la misma que el juego, MallaTiles3D), el contorno
## del pincel o del rectángulo y, con «Colisiones», los bordes que no se cruzan andando.

enum Herr { PINCEL, GOMA, RELLENO, RECTANGULO, CUENTAGOTAS, SUBIR, BAJAR, APLANAR, RAMPA, ESCALERA, BLOQUEAR, LIBERAR, POR_TILE, SALTO, PUENTE }

## [herramienta, texto, ayuda, grupo]
const HERRAMIENTAS := [
	[Herr.PINCEL, "Pincel", "Pintar el tile de la paleta (P); los bordes de agua, camino y montaña salen solos", "Tiles"],
	[Herr.GOMA, "Goma", "Borrar: primero el objeto, después el puente y después la casilla (E)", "Tiles"],
	[Herr.RELLENO, "Relleno", "Rellenar las casillas unidas del mismo tile y altura (o el hueco vacío) (L)", "Tiles"],
	[Herr.RECTANGULO, "Rectángulo", "Arrastrar de una esquina a otra para pintar un rectángulo (Q)", "Tiles"],
	[Herr.CUENTAGOTAS, "Cuentagotas", "Elegir el tile de una casilla del mapa (I, o Alt + clic con cualquier herramienta de tiles)", "Tiles"],
	[Herr.SUBIR, "Subir", "Levantar las casillas un paso de altura (montañas, mesetas)", "Altura"],
	[Herr.BAJAR, "Bajar", "Bajar las casillas un paso de altura (fosos, estanques hundidos)", "Altura"],
	[Herr.APLANAR, "Aplanar", "Dejar las casillas a la altura de donde empieza el trazo (y quitar rampas)", "Altura"],
	[Herr.RAMPA, "Rampa", "Rampa hacia la vecina más alta (se sube por sus extremos)", "Altura"],
	[Herr.ESCALERA, "Escalera", "Escalera hacia la vecina más alta", "Altura"],
	[Herr.SALTO, "Salto", "Saliente: desde estas casillas se salta a la vecina más baja (la de donde empieza el trazo), y no se sube", "Altura"],
	[Herr.PUENTE, "Puente", "Arrastrar desde una orilla por encima del río: un puente con el tile de la paleta a la altura de donde empieza; se pasa por encima y por debajo", "Altura"],
	[Herr.BLOQUEAR, "Bloquear", "Que no se pueda pisar (sin cambiar el tile)", "Colisión"],
	[Herr.LIBERAR, "Liberar", "Que se pueda pisar aunque el tile bloquee", "Colisión"],
	[Herr.POR_TILE, "Por tile", "Quitar lo pintado con Bloquear y Liberar: manda el tile", "Colisión"],
]
const TAMANOS := [1, 2, 3, 5]
const PASOS := [16, 8]
## Hasta dónde llega el relleno en el vacío alrededor de los tiles.
const MARGEN_RELLENO := 8

signal tile_elegido(id: int)
signal herramienta_cambiada(h: int)

var editor: EditorMapas3D
var herr: int = Herr.PINCEL
var tile_sel := 0
var tamano := 1
var paso := 16

var _mallas: Node3D
var _contorno: MeshInstance3D
var _bordes: MeshInstance3D
var _trabajo: RejillaTiles3D
var _original: RejillaTiles3D
var _tocadas: Dictionary = {}
var _inicio := Vector2i.ZERO
var _altura_inicio := 0
var _dir_rampa := 0
var _dir_salto := 0
var _ultimo := Vector2i.ZERO


func conectar(e: EditorMapas3D) -> void:
	editor = e
	var vista := editor.vista
	_mallas = Node3D.new()
	_mallas.name = "Tiles3D"
	vista.mundo.add_child(_mallas)
	_contorno = MeshInstance3D.new()
	_contorno.name = "ContornoTiles"
	_contorno.mesh = ImmediateMesh.new()
	_contorno.material_override = VistaMapa3D._material_lineas(Color(1.0, 1.0, 1.0))
	vista.vp.add_child(_contorno)
	_bordes = MeshInstance3D.new()
	_bordes.name = "BordesTiles"
	vista._colisiones.add_child(_bordes)
	vista.trazo_tiles.connect(_al_trazo)
	vista.cursor_cambiado.connect(func(_c: Vector2i, _p: Vector3, _b: bool) -> void: _dibujar_contorno())


func activo() -> bool:
	return editor != null and editor.vista.herramienta == VistaMapa3D.Herramienta.TILES


## Elige una herramienta y pone la de tiles en la vista.
func elegir(h: int) -> void:
	herr = h
	editor.vista.poner_herramienta(VistaMapa3D.Herramienta.TILES)
	if h in [Herr.BLOQUEAR, Herr.LIBERAR, Herr.POR_TILE]:
		editor.ver_colisiones(true)
	herramienta_cambiada.emit(h)
	_dibujar_contorno()


func rejilla() -> RejillaTiles3D:
	return editor.doc.terreno.tiles if editor != null and editor.doc != null else null


func tileset() -> Tileset3D:
	var r := rejilla()
	return r.tileset if r != null else null


## Vuelve a dibujar los tiles como están en el documento (al abrir, tras cada cambio, deshacer o rehacer).
func refrescar() -> void:
	if editor == null or editor.doc == null:
		return
	_dibujar(rejilla(), {})
	editor.vista._construir_colisiones()


# --- Trazo --------------------------------------------------------------------------------------------

func _al_trazo(fase: int, c: Vector2i, alt: bool) -> void:
	match fase:
		0:
			if alt or herr == Herr.CUENTAGOTAS:
				cuentagotas(c)
			else:
				empezar(c)
		1: seguir(c)
		2: terminar()


## Elige el tile de la casilla (el objeto si lo hay, si no el suelo) y vuelve al pincel.
func cuentagotas(c: Vector2i) -> int:
	var r := rejilla()
	if r == null or not r.tiene(c):
		return 0
	var id := r.objeto_en(c) if r.objeto_en(c) > 0 else r.suelo_en(c)
	tile_sel = id
	tile_elegido.emit(id)
	if herr == Herr.CUENTAGOTAS:
		elegir(Herr.PINCEL)
	return id


func empezar(c: Vector2i) -> void:
	var doc := editor.doc
	if doc == null:
		return
	_original = doc.terreno.tiles
	_trabajo = _original.duplicar()
	doc.terreno.poner_tiles(_trabajo)
	_tocadas.clear()
	_inicio = c
	_ultimo = c
	_altura_inicio = _trabajo.altura_de(c)
	_dir_rampa = _trabajo.direccion_rampa(c) if herr in [Herr.RAMPA, Herr.ESCALERA] else 0
	_dir_salto = _trabajo.direccion_salto(c) if herr == Herr.SALTO else 0
	if herr == Herr.SALTO and _dir_salto == 0:
		editor.avisar("El salto baja hacia una casilla vecina más baja: no hay ninguna junto a (%d, %d)." % [c.x, c.y], true)
	if herr == Herr.PUENTE and (tile_sel <= 0 or tileset() == null or tileset().es_objeto(tile_sel)):
		editor.avisar("Elige en la paleta el suelo del tablero del puente (un tile de suelo).", true)
	if herr in [Herr.PINCEL, Herr.RELLENO, Herr.RECTANGULO] and (tile_sel <= 0 or tileset() == null or not tileset().tiene(tile_sel)):
		editor.avisar("Elige un tile en la paleta de la izquierda.", true)
	elif herr in [Herr.RAMPA, Herr.ESCALERA] and _dir_rampa == 0:
		editor.avisar("La rampa sube hacia una casilla vecina más alta: no hay ninguna junto a (%d, %d)." % [c.x, c.y], true)
	if herr == Herr.RELLENO:
		_aplicar(_trabajo.relleno(c, _limite_relleno()))
		return
	seguir(c)


func seguir(c: Vector2i) -> void:
	if _trabajo == null:
		return
	_ultimo = c
	if herr == Herr.RECTANGULO:
		_dibujar_contorno()
		return
	if herr == Herr.RELLENO:
		return
	_aplicar(RejillaTiles3D.pincel(c, tamano))


## Aplica la herramienta a unas casillas (cada una una vez por trazo) y redibuja lo tocado.
func _aplicar(casillas: Array) -> void:
	var cambiadas: Array = []
	var ts := tileset()
	var hay_tile := tile_sel > 0 and ts != null and ts.tiene(tile_sel)
	for k: Vector2i in casillas:
		if _tocadas.has(k):
			continue
		_tocadas[k] = true
		cambiadas.append(k)
		match herr:
			Herr.PINCEL, Herr.RELLENO, Herr.RECTANGULO:
				if hay_tile:
					_trabajo.pintar(k, tile_sel, _altura_inicio)
			Herr.GOMA:
				_trabajo.borrar(k)
			Herr.SUBIR, Herr.BAJAR:
				if not _trabajo.tiene(k):
					if not hay_tile or ts.es_objeto(tile_sel):
						continue
					_trabajo.pintar_suelo(k, tile_sel, 0)
				_trabajo.poner_altura(k, _trabajo.altura_de(k) + (paso if herr == Herr.SUBIR else -paso))
			Herr.APLANAR:
				_trabajo.poner_altura(k, _altura_inicio)
				_trabajo.poner_rampa(k, 0, false)
			Herr.SALTO:
				if _dir_salto > 0:
					_trabajo.poner_salto(k, _dir_salto)
			Herr.PUENTE:
				# El tablero a la altura de donde empieza el trazo, por encima de lo que haya debajo.
				if hay_tile and not ts.es_objeto(tile_sel) and _trabajo.tiene(k) and _trabajo.altura_de(k) < _altura_inicio:
					_trabajo.poner_puente(k, _altura_inicio, tile_sel, _eje_puente())
			Herr.RAMPA, Herr.ESCALERA:
				if _dir_rampa > 0:
					_trabajo.poner_rampa(k, _dir_rampa, herr == Herr.ESCALERA)
			Herr.BLOQUEAR:
				_trabajo.colisiones[k] = 1
			Herr.LIBERAR:
				_trabajo.colisiones[k] = 0
			Herr.POR_TILE:
				_trabajo.colisiones.erase(k)
	if not cambiadas.is_empty():
		_dibujar(_trabajo, MallaTiles3D.bloques_afectados(cambiadas))
		if herr >= Herr.BLOQUEAR:
			editor.vista._construir_colisiones()
		_dibujar_contorno()


## Suelta el ratón: el trazo entero pasa al documento como un comando (un paso de deshacer).
func terminar() -> bool:
	if _trabajo == null:
		return false
	if herr == Herr.RECTANGULO:
		_aplicar(RejillaTiles3D.rectangulo(_inicio, _ultimo))
	if herr == Herr.PUENTE:
		# Todo el puente con el eje del trazo entero.
		var eje := _eje_puente()
		for k: Vector2i in _trabajo.puentes:
			if _tocadas.has(k):
				_trabajo.puentes[k][2] = eje
	var doc := editor.doc
	var hecho := _trabajo
	_trabajo = null
	doc.terreno.poner_tiles(_original)
	var nombre: String = ""
	for d: Array in HERRAMIENTAS:
		if d[0] == herr:
			nombre = d[1]
	if hecho.firma() == _original.firma() or not editor.ejecutar(ComandoTiles3D.new(hecho, nombre + " (tiles)")):
		refrescar()
		_dibujar_contorno()
		return false
	_dibujar_contorno()
	return true


## Un trazo entero de una vez (para atajos y pruebas): empieza en la primera casilla y pasa por las demás.
func trazo(casillas: Array[Vector2i]) -> bool:
	if casillas.is_empty():
		return false
	empezar(casillas[0])
	for i in range(1, casillas.size()):
		seguir(casillas[i])
	return terminar()


## El eje del puente que se arrastra: el de la dirección del trazo (0 este-oeste, 1 norte-sur).
func _eje_puente() -> int:
	var d := _ultimo - _inicio
	return 0 if absi(d.x) >= absi(d.y) else 1


func _limite_relleno() -> Rect2i:
	var r := _trabajo.caja()
	if r.size.x <= 0:
		return Rect2i(_inicio - Vector2i(16, 16), Vector2i(32, 32))
	return r.grow(MARGEN_RELLENO)


# --- Dibujo -------------------------------------------------------------------------------------------

## Las mallas de los tiles (solo los bloques `bloques` si no está vacío).
func _dibujar(r: RejillaTiles3D, bloques: Dictionary) -> void:
	if r == null:
		return
	if bloques.is_empty():
		for n in _mallas.get_children():
			n.free()
	var mallas := MallaTiles3D.mallas(r, r.tileset, bloques)
	for b: Vector2i in (bloques.keys() if not bloques.is_empty() else mallas.keys()):
		var nombre := "Bloque_%d_%d" % [b.x, b.y]
		var mi := _mallas.get_node_or_null(nombre) as MeshInstance3D
		if not mallas.has(b):
			if mi != null:
				mi.free()
			continue
		if mi == null:
			mi = MeshInstance3D.new()
			mi.name = nombre
			_mallas.add_child(mi)
		mi.mesh = mallas[b]
	_dibujar_bordes(r)


## Bordes que no se cruzan andando (desniveles y lados de las rampas), en rojo dentro de «Colisiones».
func _dibujar_bordes(r: RejillaTiles3D) -> void:
	var im := ImmediateMesh.new()
	var hay := false
	for c: Vector2i in r.celdas:
		for l in RejillaTiles3D.LADOS.size():
			var lado: Array = RejillaTiles3D.LADOS[l]
			var v: Vector2i = c + lado[0]
			if r.tiene(v) and (v.y < c.y or (v.y == c.y and v.x < c.x)):
				continue
			if r.permite_paso(c, v) and r.permite_paso(v, c):
				continue
			var e := r.esquinas(c)
			var x0 := c.x * 16.0
			var z0 := c.y * 16.0
			var esq := [Vector3(x0, 0, z0), Vector3(x0 + 16, 0, z0), Vector3(x0 + 16, 0, z0 + 16), Vector3(x0, 0, z0 + 16)]
			var a: Vector3 = esq[lado[1]]
			var b: Vector3 = esq[lado[2]]
			a.y = e[lado[1]] + 1.0
			b.y = e[lado[2]] + 1.0
			if not hay:
				im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
				hay = true
			for p in [a, b, b + Vector3(0, 5, 0), a, b + Vector3(0, 5, 0), a + Vector3(0, 5, 0)]:
				im.surface_add_vertex(p)
	if hay:
		im.surface_end()
	_bordes.mesh = im
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.95, 0.15, 0.15, 0.6)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_bordes.material_override = mat


## El contorno de las casillas del pincel (o del rectángulo que se arrastra) sobre el terreno.
func _dibujar_contorno() -> void:
	var im := _contorno.mesh as ImmediateMesh
	im.clear_surfaces()
	var vista := editor.vista if editor != null else null
	if vista == null or not activo() or not vista.hay_cursor or editor.doc == null:
		return
	var casillas: Array[Vector2i] = []
	if herr == Herr.RECTANGULO and _trabajo != null:
		casillas = RejillaTiles3D.rectangulo(_inicio, _ultimo)
	elif herr in [Herr.RELLENO, Herr.CUENTAGOTAS, Herr.RECTANGULO]:
		casillas = [vista.cursor]
	else:
		casillas = RejillaTiles3D.pincel(vista.cursor, tamano)
	var t := editor.doc.terreno
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for c in casillas:
		var x0 := c.x * 16.0 + 0.5
		var z0 := c.y * 16.0 + 0.5
		var x1 := x0 + 15.0
		var z1 := z0 + 15.0
		var q := [Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z1)]
		for i in 4:
			q[i].y = t.altura_en(Vector3(q[i].x, 0, q[i].z)) + 0.5 if t.dentro(q[i]) else 0.5
		for i in 4:
			im.surface_add_vertex(q[i])
			im.surface_add_vertex(q[(i + 1) % 4])
	im.surface_end()
