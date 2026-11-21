## Herramientas y sesión del editor de mapas (paquete 1C; CONTRATOS.md, sección 6): `Herramienta`
## y las 7 de la fase 1 (lápiz, puntero, cubo, cuentagotas, mover, rectángulo, borrador),
## `SeleccionMetatiles` y `SesionEditor`.
##
## En un proyecto temporal abre `emerald_town` (metatiles) y `map_test` (por capas) con una
## `SesionEditor` y prueba cada herramienta sobre el `MapaDoc` real: lápiz con un patrón de 2×2
## encajado en su rejilla, línea recta con Ctrl, clic derecho como cuentagotas (y arrastrando, un
## rectángulo con su colisión), cubo y relleno mágico (Ctrl), rectángulo, borrador, colisión y
## elevación en modo Colisión, modo capa, cancelar a mitad de trazo, el puntero (zona y eventos) y
## los atajos de Porymap (N, P, B, E, M, R, D). Comprueba que cada trazo es una sola entrada del
## historial y que deshacer lo de cada herramienta deja el archivo, tras guardar, byte a byte igual.
## También las señales, opciones, guardar y cerrar de la sesión.
##
## Se lanza con:
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_herramientas.tscn
extends Node

const TOWN := "res://scenes/maps/emerald_town.tscn"
const MAP_TEST := "res://scenes/maps/map_test.tscn"
const IZQ := MOUSE_BUTTON_LEFT
const DER := MOUSE_BUTTON_RIGHT
const CTRL := KEY_MASK_CMD_OR_CTRL

var failures := 0
var base := ""
var proyecto: ProyectoMapas
var s: SesionEditor
var original_town := ""
var original_map_test := ""
var ids: Array[int] = []           # metatiles que van y vuelven (celdas(id) → id_de = id)
var senales: Dictionary = {}       # nombre → Array de argumentos


## Mueve eventos (hace de CmdEventoMover de 2A para probar la fábrica del puntero).
class CmdMoverPrueba extends Comando:
	var rutas: PackedStringArray = []
	var delta := Vector2i.ZERO

	func _init() -> void:
		id = Id.MOVER_EVENTOS

	func hacer(mapa: MapaDoc) -> void:
		for r in rutas:
			var e := mapa.evento_por_ruta(r)
			e.poner_casilla(e.casilla() + delta)

	func deshacer(mapa: MapaDoc) -> void:
		for r in rutas:
			var e := mapa.evento_por_ruta(r)
			e.poner_casilla(e.casilla() - delta)

	func fusionar(otro: Comando) -> bool:
		var o := otro as CmdMoverPrueba
		if o == null or o.rutas != rutas:
			return false
		delta += o.delta
		return true

	func nombre() -> String:
		return "Mover eventos"


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	base = OS.get_temp_dir().path_join("nova_editor_mapas_herramientas_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Herramientas") == OK, "proyecto creado")
	proyecto = ProyectoMapas.abrir(manager.project_path)
	check(proyecto.error.is_empty(), "ProyectoMapas abierto")
	original_town = FileAccess.get_file_as_string(proyecto.a_abs(TOWN))
	original_map_test = FileAccess.get_file_as_string(proyecto.a_abs(MAP_TEST))

	s = SesionEditor.new(proyecto)
	for nombre_senal in ["mapa_abierto", "mapa_cerrado", "mapa_activado", "mapa_sucio_cambiado", "modo_cambiado",
			"herramienta_cambiada", "seleccion_cambiada", "eventos_elegidos_cambiados", "cursor_movido",
			"opcion_cambiada", "estado", "historial_cambiado"]:
		senales[nombre_senal] = []
		s.connect(nombre_senal, _apuntar.bind(nombre_senal))
	s.registrar_herramientas_base()

	if _sesion_basica():
		_lapiz()
		_patron()
		_linea_recta()
		_clic_derecho()
		_cubo()
		_relleno_magico()
		_cuentagotas()
		_rectangulo()
		_borrador()
		_colision()
		_cancelar()
		_fusion()
		_puntero()
		_atajos()
		_modo_capa()
		_guardar_y_cerrar()
	_terminar()


## Guarda los argumentos de cada señal (el último argumento del bind es el nombre).
func _apuntar(a: Variant = null, b: Variant = null, c: Variant = null) -> void:
	var args := [a, b, c].filter(func(x: Variant) -> bool: return x != null)
	var nombre_senal: String = args.pop_back()
	(senales[nombre_senal] as Array).append(args)


func _cuenta(nombre_senal: String) -> int:
	return (senales[nombre_senal] as Array).size()


func _m() -> MapaDoc:
	return s.mapa


func _h() -> Historial:
	return s.historial()


func _lapiz_h() -> HerrLapiz:
	return s.herramienta_por_id(&"lapiz") as HerrLapiz


func _id(i: int) -> int:
	return ids[i % ids.size()]


## Deshace todo lo del mapa activo, guarda y compara con el archivo original.
func _deshacer_todo(etiqueta: String) -> void:
	var original := original_town if _m().ruta_res == TOWN else original_map_test
	while _h().puede_deshacer():
		s.deshacer()
	check(not _m().sucio(), "%s: tras deshacer todo, el mapa no está sucio" % etiqueta)
	check(s.guardar() == OK, "%s: guardar tras deshacer" % etiqueta)
	check(FileAccess.get_file_as_string(proyecto.a_abs(_m().ruta_res)) == original,
		"%s: deshacer deja el archivo byte a byte igual" % etiqueta)
	_h().limpiar()


# --- Sesión: abrir, señales, opciones ------------------------------------------------------------

func _sesion_basica() -> bool:
	check(s.herramientas().size() == 7, "7 herramientas registradas")
	check(s.herramienta != null and s.herramienta.id() == &"lapiz", "la herramienta inicial es el lápiz")
	for h: Herramienta in s.herramientas():
		check(h.sesion == s, "%s: sesion = la sesión" % h.id())
	check(s.abrir_mapa("res://scenes/maps/no_existe.tscn") == ERR_FILE_NOT_FOUND and s.mapa == null,
		"abrir un mapa que no existe: ERR_FILE_NOT_FOUND")
	check(_cuenta("estado") == 1 and senales["estado"][0][1] == SesionEditor.TipoEstado.ERROR, "y avisa con estado(ERROR)")
	var err := s.abrir_mapa(TOWN)
	check(err == OK and s.mapa != null and s.mapa.ruta_res == TOWN, "abrir emerald_town")
	if err != OK:
		return false
	check(senales["mapa_abierto"] == [[TOWN]] and senales["mapa_activado"] == [[TOWN]], "mapa_abierto y mapa_activado")
	check(s.historial() != null and s.historial() == s.historiales[TOWN], "historial del activo")
	check(proyecto.entrada(TOWN).estado == EntradaMapa.Estado.ABIERTO, "EntradaMapa: ABIERTO")
	check(s.abrir_mapa(TOWN) == OK and _cuenta("mapa_abierto") == 1, "abrir dos veces reutiliza")
	var cat := _m().tileset_metatiles.catalogo()
	for i in cat.ids():
		if i > 0 and cat.id_de(cat.celdas(i)) == i and cat.abajo(i) != CapaDoc.VACIA:
			ids.append(i)
		if ids.size() >= 12:
			break
	check(ids.size() >= 8, "metatiles de prueba: %s" % [ids])

	# Opciones
	check(s.opcion(&"rejilla") == true and s.opcion(&"pintar_colision_sugerida") == true, "opciones iniciales")
	s.poner_opcion(&"rejilla", false)
	s.poner_opcion(&"rejilla", false)
	check(s.opcion(&"rejilla") == false and senales["opcion_cambiada"] == [[&"rejilla", false]], "poner_opcion: una señal por cambio")
	s.poner_opcion(&"rejilla", true)

	# Cursor
	s.mover_cursor(Vector2i(3, 3))
	s.mover_cursor(Vector2i(-1, 3))
	check(senales["cursor_movido"] == [[Vector2i(3, 3), true], [Vector2i(-1, 3), false]], "cursor_movido con valida")
	return ids.size() >= 8


# --- Lápiz ---------------------------------------------------------------------------------------

func _lapiz() -> void:
	s.poner_herramienta(&"lapiz")
	var c := Vector2i(2, 4)
	var nuevo := _id(0) if _m().bloque(c).metatile != _id(0) else _id(1)
	s.poner_seleccion(SeleccionMetatiles.de_bloque(Bloque.crear(nuevo)))
	check(_cuenta("seleccion_cambiada") >= 1, "seleccion_cambiada")
	var sucios_antes := _cuenta("mapa_sucio_cambiado")
	var h := _lapiz_h()
	h.mover_cursor(c, 0)
	var vp := h.vista_previa()
	check(vp.size() == 1 and vp[0]["casilla"] == c and vp[0]["metatile"] == nuevo, "lápiz: vista previa del metatile bajo el cursor")
	h.pulsar(c, IZQ, 0)
	check(_m().bloque(c).metatile == nuevo, "lápiz: pinta al pulsar")
	check(_h().indice() == 0, "lápiz: el trazo no entra en el historial hasta soltar")
	h.arrastrar(c + Vector2i(4, 0), 0)     # salto de 4: se rellenan las de en medio
	h.soltar(c + Vector2i(4, 0), 0)
	var todas := true
	for x in 5:
		todas = todas and _m().bloque(c + Vector2i(x, 0)).metatile == nuevo
	check(todas, "lápiz: arrastrar pinta toda la recta, también las casillas saltadas")
	check(_h().entradas().size() == 1 and _h().entradas()[0].begins_with("Pintar "), "lápiz: una entrada «%s»" % [_h().entradas()])
	var cat := _m().tileset_metatiles.catalogo()
	check(_m().colision(c) == cat.colision(nuevo) and _m().elevacion(c) == cat.elevacion(nuevo),
		"lápiz: con «pintar_colision_sugerida» pone la colisión y elevación sugeridas")
	check(_m().sucio() and _cuenta("mapa_sucio_cambiado") == sucios_antes + 1 and senales["mapa_sucio_cambiado"][-1] == [TOWN, true],
		"mapa_sucio_cambiado(ruta, true)")
	check(proyecto.entrada(TOWN).estado == EntradaMapa.Estado.SIN_GUARDAR, "EntradaMapa: SIN_GUARDAR")
	check(_cuenta("historial_cambiado") > 0 and senales["historial_cambiado"][-1] == [TOWN], "historial_cambiado(ruta)")
	_deshacer_todo("lápiz")


func _patron() -> void:
	var pat: Array[Bloque] = [Bloque.crear(_id(2)), Bloque.crear(_id(3)), Bloque.crear(_id(4)), Bloque.crear(_id(5))]
	var sel := SeleccionMetatiles.de_bloques(Vector2i(2, 2), pat, false)
	check(sel.en(Vector2i(7, 7), Vector2i(4, 4)).metatile == _id(5) and sel.en(Vector2i(3, 4), Vector2i(4, 4)).metatile == _id(3),
		"SeleccionMetatiles.en encaja el patrón en su rejilla (también a la izquierda del origen)")
	s.poner_seleccion(sel)
	var h := _lapiz_h()
	h.mover_cursor(Vector2i(4, 4), 0)
	check(h.vista_previa().size() == 4, "patrón: vista previa de 4 casillas")
	h.pulsar(Vector2i(4, 4), IZQ, 0)
	var ok := _m().bloque(Vector2i(4, 4)).metatile == _id(2) and _m().bloque(Vector2i(5, 4)).metatile == _id(3) \
		and _m().bloque(Vector2i(4, 5)).metatile == _id(4) and _m().bloque(Vector2i(5, 5)).metatile == _id(5)
	check(ok, "patrón 2×2: pulsar estampa el patrón con su esquina en la casilla")
	var antes_76 := _m().bloque(Vector2i(6, 7)).metatile
	h.arrastrar(Vector2i(5, 4), 0)
	h.arrastrar(Vector2i(7, 7), 0)
	h.soltar(Vector2i(7, 7), 0)
	ok = _m().bloque(Vector2i(6, 6)).metatile == _id(2) and _m().bloque(Vector2i(7, 6)).metatile == _id(3) \
		and _m().bloque(Vector2i(6, 7)).metatile == _id(4) and _m().bloque(Vector2i(7, 7)).metatile == _id(5)
	check(ok, "patrón 2×2: al arrastrar encaja en la rejilla de su tamaño (B4; antes (6,7) = %d)" % antes_76)
	check(_h().entradas().size() == 1, "patrón: el trazo es una entrada")
	_deshacer_todo("patrón")


func _linea_recta() -> void:
	var c := Vector2i(2, 10)
	var nuevo := _id(6)
	s.poner_seleccion(SeleccionMetatiles.de_bloque(Bloque.crear(nuevo)))
	var antes_fuera := _m().bloque(Vector2i(6, 11)).metatile
	var h := _lapiz_h()
	h.pulsar(c, IZQ, CTRL)
	h.arrastrar(Vector2i(4, 11), CTRL)
	h.arrastrar(Vector2i(6, 11), CTRL)
	h.soltar(Vector2i(6, 11), CTRL)
	var ok := true
	for x in range(2, 7):
		ok = ok and _m().bloque(Vector2i(x, 10)).metatile == nuevo
	check(ok, "Ctrl: línea recta en el eje dominante (B12)")
	check(_m().bloque(Vector2i(6, 11)).metatile == antes_fuera, "Ctrl: la otra fila no se toca")
	_deshacer_todo("línea recta")


func _clic_derecho() -> void:
	var h := _lapiz_h()
	var c := Vector2i(10, 6)
	h.pulsar(c, DER, 0)
	h.soltar(c, 0)
	var sel := s.seleccion
	check(sel != null and sel.tipo == SeleccionMetatiles.Tipo.BLOQUES and sel.tam == Vector2i.ONE
		and sel.bloques[0].igual(_m().bloque(c)) and sel.con_permisos,
		"clic derecho con el lápiz: toma el bloque con su colisión (B3)")
	check(s.herramienta == h, "y el lápiz sigue activo")
	h.pulsar(Vector2i(1, 1), DER, 0)
	h.arrastrar(Vector2i(3, 2), 0)
	check(h.contorno() == Rect2i(1, 1, 3, 2), "clic derecho arrastrando: recuadra el rectángulo")
	h.soltar(Vector2i(3, 2), 0)
	sel = s.seleccion
	check(sel.tam == Vector2i(3, 2) and sel.bloques.size() == 6 and sel.bloques[5].igual(_m().bloque(Vector2i(3, 2)))
		and sel.bloques[1].igual(_m().bloque(Vector2i(2, 1))), "clic derecho arrastrando: rectángulo 3×2 del mapa")
	check(_h().indice() == 0 and not _m().sucio(), "tomar no cambia el mapa")
	# Pintar lo tomado deja el mapa igual (mismo bloque y misma colisión).
	h.pulsar(Vector2i(1, 1), IZQ, 0)
	h.soltar(Vector2i(1, 1), 0)
	check(_h().indice() == 0, "pintar lo que se acaba de tomar en su sitio no apila nada")
	var cubo := s.herramienta_por_id(&"cubo")
	cubo.pulsar(Vector2i(5, 5), DER, 0)
	cubo.soltar(Vector2i(5, 5), 0)
	check(s.seleccion.tam == Vector2i.ONE and s.seleccion.bloques[0].igual(_m().bloque(Vector2i(5, 5))), "clic derecho con el cubo: cuentagotas")


# --- Cubo y relleno mágico -----------------------------------------------------------------------

func _clave(c: Vector2i) -> Array:
	var r := []
	for n in CatalogoMetatiles.CAPAS:
		r.append(_m().celda(n, c))
	return r


## Zona contigua de casillas iguales (BFS de la prueba).
func _zona(c: Vector2i) -> Dictionary:
	var k := _clave(c)
	var vistas := {c: true}
	var pend: Array[Vector2i] = [c]
	while not pend.is_empty():
		var p: Vector2i = pend.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var v := p + d
			if not vistas.has(v) and _m().dentro(v) and _clave(v) == k:
				vistas[v] = true
				pend.append(v)
	return vistas


func _instantanea() -> Dictionary:
	var r := {}
	for y in _m().tamano.y:
		for x in _m().tamano.x:
			r[Vector2i(x, y)] = _clave(Vector2i(x, y))
	return r


func _cubo() -> void:
	# Una zona de varias casillas que no sea todo el mapa.
	var c := Vector2i(-1, -1)
	var zona := {}
	for y in _m().tamano.y:
		for x in _m().tamano.x:
			var z := _zona(Vector2i(x, y))
			if z.size() >= 4 and z.size() < 200:
				c = Vector2i(x, y)
				zona = z
				break
		if c.x >= 0:
			break
	check(c.x >= 0, "cubo: zona de prueba en %s (%d casillas)" % [c, zona.size()])
	if c.x < 0:
		return
	var pat: Array[Bloque] = [Bloque.crear(_id(2)), Bloque.crear(_id(3)), Bloque.crear(_id(4)), Bloque.crear(_id(5))]
	var sel := SeleccionMetatiles.de_bloques(Vector2i(2, 2), pat, false)
	s.poner_seleccion(sel)
	s.poner_herramienta(&"cubo")
	check(s.herramienta.id() == &"cubo" and senales["herramienta_cambiada"][-1] == [&"cubo"], "herramienta_cambiada(cubo)")
	var cubo := s.herramienta as HerrCubo
	check(cubo.zona(c, false).size() == zona.size(), "cubo: zona() = la contigua (%d)" % cubo.zona(c, false).size())
	var antes := _instantanea()
	cubo.pulsar(c, IZQ, 0)
	cubo.soltar(c, 0)
	var ok := true
	var cambiadas := 0
	for p: Vector2i in antes:
		var ahora := _clave(p)
		if zona.has(p):
			ok = ok and _m().bloque(p).metatile == (sel.en(p, c) as Bloque).metatile
		elif ahora != antes[p]:
			cambiadas += 1
	check(ok, "cubo: toda la zona contigua lleva el patrón encajado en la casilla pulsada (B6)")
	check(cambiadas == 0, "cubo: fuera de la zona no cambia nada (%d)" % cambiadas)
	check(_h().entradas().size() == 1 and _h().entradas()[0].begins_with("Rellenar"), "cubo: una entrada «%s»" % [_h().entradas()])
	_deshacer_todo("cubo")


func _relleno_magico() -> void:
	# Un valor que esté en varias zonas separadas.
	var c := Vector2i(-1, -1)
	var total := 0
	var contigua := 0
	var cuentas := {}
	var inst := _instantanea()
	for p: Vector2i in inst:
		var k := str(inst[p])
		cuentas[k] = cuentas.get(k, 0) + 1
	for p: Vector2i in inst:
		var n: int = cuentas[str(inst[p])]
		if n >= 3 and n < 300:
			var z := _zona(p).size()
			if z < n:
				c = p
				total = n
				contigua = z
				break
	check(c.x >= 0, "relleno mágico: casilla %s, %d iguales (%d contiguas)" % [c, total, contigua])
	if c.x < 0:
		return
	var nuevo := _id(7)
	s.poner_seleccion(SeleccionMetatiles.de_bloque(Bloque.crear(nuevo)))
	var clave: Array = inst[c]
	var cubo := s.herramienta_por_id(&"cubo")
	cubo.pulsar(c, IZQ, CTRL)
	cubo.soltar(c, CTRL)
	var ok := true
	var otras := 0
	for p: Vector2i in inst:
		if inst[p] == clave:
			ok = ok and _m().bloque(p).metatile == nuevo
		elif _clave(p) != inst[p]:
			otras += 1
	check(ok and otras == 0, "Ctrl + cubo: cambia TODAS las casillas iguales del mapa y solo esas (B7)")
	check(_h().entradas().size() == 1 and _h().entradas()[0].begins_with("Relleno mágico %d" % total),
		"relleno mágico: una entrada «%s»" % [_h().entradas()])
	_deshacer_todo("relleno mágico")


# --- Cuentagotas, rectángulo, borrador -----------------------------------------------------------

func _cuentagotas() -> void:
	s.poner_herramienta(&"cuentagotas")
	var e := s.herramienta
	check(e.id() == &"cuentagotas" and e.cursor() == Herramienta.Cursor.CUENTAGOTAS, "cuentagotas activo")
	e.pulsar(Vector2i(12, 8), IZQ, 0)
	e.soltar(Vector2i(12, 8), 0)
	check(s.seleccion.tam == Vector2i.ONE and s.seleccion.bloques[0].igual(_m().bloque(Vector2i(12, 8))), "cuentagotas: un clic toma la casilla (B8)")
	e.pulsar(Vector2i(14, 9), IZQ, 0)
	e.arrastrar(Vector2i(12, 8), 0)
	e.soltar(Vector2i(12, 8), 0)
	check(s.seleccion.tam == Vector2i(3, 2) and s.seleccion.bloques[0].igual(_m().bloque(Vector2i(12, 8))),
		"cuentagotas: arrastrar hacia arriba a la izquierda toma el rectángulo normalizado")
	e.pulsar(Vector2i(28, 24), IZQ, 0)
	e.soltar(Vector2i(33, 30), 0)
	check(s.seleccion.tam == Vector2i(2, 2), "cuentagotas: el rectángulo se recorta al mapa")
	check(_h().indice() == 0, "cuentagotas: no cambia el mapa")


func _rectangulo() -> void:
	var pat: Array[Bloque] = [Bloque.crear(_id(2)), Bloque.crear(_id(3)), Bloque.crear(_id(4)), Bloque.crear(_id(5))]
	s.poner_seleccion(SeleccionMetatiles.de_bloques(Vector2i(2, 2), pat, false))
	s.poner_herramienta(&"rectangulo")
	var r := s.herramienta
	var antes := _instantanea()
	r.pulsar(Vector2i(4, 14), IZQ, 0)
	r.arrastrar(Vector2i(1, 16), 0)
	check(r.contorno() == Rect2i(1, 14, 4, 3), "rectángulo: contorno %s" % r.contorno())
	check(r.vista_previa().size() == 12, "rectángulo: vista previa de 12 casillas")
	check(_instantanea() == antes, "rectángulo: no pinta hasta soltar")
	r.soltar(Vector2i(1, 16), 0)
	var ok := true
	for y in range(14, 17):
		for x in range(1, 5):
			ok = ok and _m().bloque(Vector2i(x, y)).metatile == pat[(x - 1) % 2 + ((y - 14) % 2) * 2].metatile
	check(ok, "rectángulo: lleno con el patrón desde su esquina")
	check(_h().entradas().size() == 1 and _h().entradas()[0].begins_with("Rectángulo"), "rectángulo: una entrada «%s»" % [_h().entradas()])
	check(r.contorno() == Rect2i(), "rectángulo: sin contorno tras soltar")
	_deshacer_todo("rectángulo")


func _borrador() -> void:
	s.poner_herramienta(&"borrador")
	var b := s.herramienta
	check(b.cursor() == Herramienta.Cursor.BORRADOR, "borrador activo")
	var perm_antes := _m().permisos.celda(Vector2i(8, 8))
	b.pulsar(Vector2i(8, 8), IZQ, 0)
	b.arrastrar(Vector2i(10, 8), 0)
	b.soltar(Vector2i(10, 8), 0)
	var ok := true
	for x in range(8, 11):
		var c := Vector2i(x, 8)
		ok = ok and _m().bloque(c).metatile == -1
		for n in CatalogoMetatiles.CAPAS:
			ok = ok and _m().celda(n, c) == CapaDoc.VACIA
	check(ok, "borrador: vacía el bloque entero (Bottom, Middle, Top)")
	check(_m().permisos.celda(Vector2i(8, 8)) == perm_antes, "borrador: no toca los permisos en modo Mapa")
	check(_h().entradas().size() == 1 and _h().entradas()[0].begins_with("Borrar"), "borrador: una entrada «%s»" % [_h().entradas()])
	_deshacer_todo("borrador")


# --- Modo Colisión -------------------------------------------------------------------------------

func _colision() -> void:
	var sel_mapa := s.seleccion
	s.poner_herramienta(&"lapiz")
	s.poner_modo(SesionEditor.Modo.COLISION)
	check(senales["modo_cambiado"][-1] == [SesionEditor.Modo.COLISION], "modo_cambiado(COLISION)")
	check(s.seleccion != null and s.seleccion.tipo == SeleccionMetatiles.Tipo.PERMISOS and s.seleccion.permiso == Vector2i(0, 3),
		"en Colisión la selección es de permisos (por defecto pasable, elevación 3)")
	check(s.herramienta.id() == &"lapiz", "el lápiz vale en Colisión")
	s.poner_seleccion(SeleccionMetatiles.de_permiso(1, 4))
	var c := Vector2i(3, 3)
	var middle := _m().celda("Middle", c)
	var h := _lapiz_h()
	h.mover_cursor(c, 0)
	var vp := h.vista_previa()
	check(vp.size() == 1 and vp[0].has("color"), "colisión: vista previa coloreada")
	h.pulsar(c, IZQ, 0)
	h.arrastrar(c + Vector2i(1, 0), 0)
	h.soltar(c + Vector2i(1, 0), 0)
	check(_m().colision(c) == 1 and _m().elevacion(c) == 4 and _m().colision(c + Vector2i(1, 0)) == 1, "colisión: pinta colisión 1 y elevación 4")
	check(_m().celda("Middle", c) == middle, "colisión: no toca los metatiles")
	check(_h().entradas()[-1].begins_with("Pintar colisión"), "colisión: entrada «%s»" % _h().entradas()[-1])
	# Cuentagotas de permisos con el clic derecho.
	h.pulsar(Vector2i(20, 20), DER, 0)
	h.soltar(Vector2i(20, 20), 0)
	check(s.seleccion.tipo == SeleccionMetatiles.Tipo.PERMISOS and s.seleccion.permiso == Vector2i(_m().colision(Vector2i(20, 20)), _m().elevacion(Vector2i(20, 20))),
		"colisión: el clic derecho toma el permiso")
	# Cubo de permisos.
	s.poner_seleccion(SeleccionMetatiles.de_permiso(1, 7))
	var cubo := s.herramienta_por_id(&"cubo") as HerrCubo
	s.poner_herramienta(&"cubo")
	var zona := cubo.zona(Vector2i(0, 0), false)
	var clave := _m().permisos.celda(Vector2i(0, 0))
	cubo.pulsar(Vector2i(0, 0), IZQ, 0)
	cubo.soltar(Vector2i(0, 0), 0)
	var ok := zona.size() > 0
	for p in zona:
		ok = ok and _m().colision(p) == 1 and _m().elevacion(p) == 7
	check(ok, "colisión: el cubo rellena los permisos iguales contiguos (%d, %s)" % [zona.size(), clave])
	check(_h().entradas()[-1].begins_with("Rellenar de colisión"), "colisión: entrada «%s»" % _h().entradas()[-1])
	# Borrador de permisos.
	s.poner_herramienta(&"borrador")
	s.herramienta.pulsar(Vector2i(5, 3), IZQ, 0)
	s.herramienta.soltar(Vector2i(5, 3), 0)
	check(_m().permisos.celda(Vector2i(5, 3)) == CapaDoc.VACIA, "colisión: el borrador vacía el permiso")
	_deshacer_todo("colisión")
	s.poner_modo(SesionEditor.Modo.MAPA)
	check(s.seleccion == sel_mapa, "al volver a Mapa vuelve la selección de metatiles")
	s.poner_herramienta(&"lapiz")


# --- Cancelar y fusión ---------------------------------------------------------------------------

func _cancelar() -> void:
	s.poner_seleccion(SeleccionMetatiles.de_bloque(Bloque.crear(_id(1))))
	var antes := _instantanea()
	var h := _lapiz_h()
	h.pulsar(Vector2i(2, 20), IZQ, 0)
	h.arrastrar(Vector2i(6, 20), 0)
	check(_instantanea() != antes and h.en_trazo(), "cancelar: el trazo pintó")
	h.cancelar()
	check(_instantanea() == antes and _h().indice() == 0 and not h.en_trazo(), "Esc (cancelar): deshace el trazo sin dejar entrada")
	h.pulsar(Vector2i(2, 20), IZQ, 0)
	h.arrastrar(Vector2i(6, 20), 0)
	s.poner_herramienta(&"cubo")
	check(_instantanea() == antes and _h().indice() == 0, "cambiar de herramienta a mitad de trazo lo cancela")
	s.poner_herramienta(&"lapiz")
	h.pulsar(Vector2i(2, 20), IZQ, 0)
	h.arrastrar(Vector2i(6, 20), 0)
	s.deshacer()
	check(_instantanea() == antes and _h().indice() == 0, "deshacer a mitad de trazo lo cancela")
	_deshacer_todo("cancelar")


func _fusion() -> void:
	s.poner_seleccion(SeleccionMetatiles.de_bloque(Bloque.crear(_id(3))))
	var h := _lapiz_h()
	var antes := _instantanea()
	h.pulsar(Vector2i(1, 18), IZQ, 0)
	for x in range(2, 12):
		h.arrastrar(Vector2i(x, 18), 0)
	h.arrastrar(Vector2i(11, 19), 0)
	h.soltar(Vector2i(11, 19), 0)
	check(_h().entradas().size() == 1, "fusión: un trazo de 12 pasos es una sola entrada (%d)" % _h().entradas().size())
	var cmd_nombre := _h().entradas()[0]
	h.pulsar(Vector2i(1, 22), IZQ, 0)
	h.arrastrar(Vector2i(3, 22), 0)
	h.soltar(Vector2i(3, 22), 0)
	check(_h().entradas().size() == 2, "fusión: otro trazo es otra entrada")
	s.deshacer()
	check(_m().bloque(Vector2i(5, 18)).metatile == _id(3) and _clave(Vector2i(2, 22)) == antes[Vector2i(2, 22)],
		"deshacer quita solo el último trazo")
	s.deshacer()
	check(_instantanea() == antes, "deshacer el primero lo quita entero de una vez («%s»)" % cmd_nombre)
	s.rehacer()
	check(_m().bloque(Vector2i(11, 19)).metatile == _id(3), "rehacer lo vuelve a poner")
	# Varios CmdPintar ejecutados con la fusión abierta (la otra forma: sesion.ejecutar).
	_h().abrir_fusion()
	s.ejecutar(CmdPintar.de_bloques(_m(), {Vector2i(1, 24): Bloque.crear(_id(4))}, false))
	s.ejecutar(CmdPintar.de_bloques(_m(), {Vector2i(2, 24): Bloque.crear(_id(4))}, false))
	_h().cerrar_fusion()
	check(_h().entradas().size() == 2, "sesion.ejecutar con la fusión abierta: una entrada")
	_deshacer_todo("fusión")


# --- Puntero -------------------------------------------------------------------------------------

func _puntero() -> void:
	s.poner_herramienta(&"puntero")
	var p := s.herramienta as HerrPuntero
	p.pulsar(Vector2i(1, 1), IZQ, 0)
	p.arrastrar(Vector2i(3, 4), 0)
	check(p.contorno() == Rect2i(1, 1, 3, 4), "puntero: arrastrar marca una zona")
	p.soltar(Vector2i(3, 4), 0)
	check(p.zona == Rect2i(1, 1, 3, 4) and p.contorno() == p.zona, "puntero: la zona queda marcada")
	p.pulsar(Vector2i(2, 2), IZQ, 0)
	p.soltar(Vector2i(2, 2), 0)
	check(p.zona == Rect2i(), "puntero: un clic quita la zona")

	s.poner_herramienta(&"lapiz")
	s.poner_modo(SesionEditor.Modo.EVENTOS)
	check(s.herramienta.id() == &"puntero", "en Eventos el lápiz no vale: pasa al puntero")
	var vecina := _m().evento_por_ruta("Objects/Vecina")
	p.pulsar(Vector2i(10, 11), IZQ, 0)
	p.soltar(Vector2i(10, 11), 0)
	check(s.eventos_elegidos == [vecina] and senales["eventos_elegidos_cambiados"][-1] == [[vecina]], "puntero: clic elige el evento")
	p.pulsar(Vector2i(13, 3), IZQ, CTRL)
	p.soltar(Vector2i(13, 3), CTRL)
	check(s.eventos_elegidos.size() == 2 and _m().jugador in s.eventos_elegidos, "puntero: Ctrl + clic añade otro")
	p.pulsar(Vector2i(13, 3), IZQ, CTRL)
	p.soltar(Vector2i(13, 3), CTRL)
	check(s.eventos_elegidos == [vecina], "puntero: Ctrl + clic en uno elegido lo quita")
	# Arrastrar con la fábrica de 2A (aquí una de prueba): una entrada por arrastre.
	p.fabrica_mover = func(evs: Array[EventoDoc], d: Vector2i) -> Comando:
		var cmd := CmdMoverPrueba.new()
		for e in evs:
			cmd.rutas.append(e.ruta)
		cmd.delta = d
		return cmd
	p.pulsar(Vector2i(10, 11), IZQ, 0)
	p.arrastrar(Vector2i(11, 11), 0)
	p.arrastrar(Vector2i(12, 12), 0)
	p.soltar(Vector2i(12, 12), 0)
	check(vecina.casilla() == Vector2i(12, 12) and _h().entradas() == PackedStringArray(["Mover eventos"]),
		"puntero: arrastrar mueve los elegidos en una sola entrada")
	p.pulsar(Vector2i(20, 20), IZQ, 0)
	p.soltar(Vector2i(20, 20), 0)
	check(s.eventos_elegidos.is_empty(), "puntero: clic en una casilla vacía deselecciona")
	p.pulsar(Vector2i(2, 2), DER, 0)
	p.arrastrar(Vector2i(6, 5), 0)
	check(p.regla() == Vector2i(4, 3) and p.vista_previa().size() == 2, "puntero: clic derecho arrastrando, regla (4, 3)")
	p.soltar(Vector2i(6, 5), 0)
	_deshacer_todo("puntero (mover eventos)")
	check(vecina.casilla() == Vector2i(10, 11), "deshacer devuelve el evento a su casilla")
	p.fabrica_mover = Callable()
	s.poner_modo(SesionEditor.Modo.MAPA)


# --- Atajos --------------------------------------------------------------------------------------

func _atajos() -> void:
	var esperados := {KEY_N: &"lapiz", KEY_P: &"puntero", KEY_B: &"cubo", KEY_E: &"cuentagotas",
		KEY_M: &"mover", KEY_R: &"rectangulo", KEY_D: &"borrador"}
	for tecla: Key in esperados:
		var h := s.herramienta_por_id(esperados[tecla])
		check(h != null and h.atajo() == tecla, "%s: atajo %s" % [esperados[tecla], OS.get_keycode_string(tecla)])
		check(s.pulsar_atajo(tecla) and s.herramienta.id() == esperados[tecla], "atajo %s → %s" % [OS.get_keycode_string(tecla), esperados[tecla]])
	check(not s.pulsar_atajo(KEY_S), "S (desplazar) aún no está registrada (fase 3)")
	check(not s.pulsar_atajo(KEY_F), "F ya no es el relleno (B es el cubo, decisión 4)")
	s.pulsar_atajo(KEY_N)
	check(not s.pulsar_atajo(KEY_B, CTRL) and s.herramienta.id() == &"lapiz", "Ctrl+B no cambia de herramienta")
	s.poner_modo(SesionEditor.Modo.EVENTOS)
	check(not s.pulsar_atajo(KEY_B) and s.herramienta.id() == &"puntero", "en Eventos el cubo no vale")
	check(s.pulsar_atajo(KEY_M) and s.herramienta.id() == &"mover", "M vale en todos los modos")
	s.poner_modo(SesionEditor.Modo.MAPA)
	var cursores := {&"lapiz": Herramienta.Cursor.LAPIZ, &"cubo": Herramienta.Cursor.CUBO, &"puntero": Herramienta.Cursor.FLECHA,
		&"mover": Herramienta.Cursor.MANO, &"rectangulo": Herramienta.Cursor.RECTANGULO}
	for i: StringName in cursores:
		check(s.herramienta_por_id(i).cursor() == cursores[i], "%s: cursor" % i)
	s.poner_herramienta(&"lapiz")


# --- Modo capa (map_test) ------------------------------------------------------------------------

func _modo_capa() -> void:
	check(s.abrir_mapa(MAP_TEST) == OK and s.mapa.ruta_res == MAP_TEST, "abrir map_test (por capas)")
	check(senales["mapa_activado"][-1] == [MAP_TEST] and s.abiertos.size() == 2, "dos mapas abiertos, map_test activo")
	check(not _m().es_de_metatiles(), "map_test no es de metatiles")
	var estados := _cuenta("estado")
	s.poner_seleccion(SeleccionMetatiles.de_bloque(Bloque.crear(_id(0))))
	var h := _lapiz_h()
	h.pulsar(Vector2i(1, 1), IZQ, 0)
	h.soltar(Vector2i(1, 1), 0)
	check(_h().indice() == 0 and _cuenta("estado") == estados + 1 and senales["estado"][-1][1] == SesionEditor.TipoEstado.ERROR,
		"bloques en un mapa por capas: avisa y no pinta")
	var k := _m().capa("Buildings")
	var usadas := k.usadas()
	check(usadas.size() > 0, "Buildings tiene celdas")
	if usadas.is_empty():
		return
	var v := k.celda(usadas[0])
	var c := Vector2i(-1, -1)
	for y in _m().tamano.y:
		for x in _m().tamano.x:
			if k.celda(Vector2i(x, y)) != v:
				c = Vector2i(x, y)
				break
		if c.x >= 0:
			break
	s.poner_seleccion(SeleccionMetatiles.de_celda("Buildings", v))
	h.mover_cursor(c, 0)
	var vp := h.vista_previa()
	check(vp.size() == 1 and vp[0]["capa"] == "Buildings" and vp[0]["celda"] == v, "modo capa: vista previa de la celda")
	h.pulsar(c, IZQ, 0)
	h.soltar(c, 0)
	check(_m().celda("Buildings", c) == v, "modo capa: el lápiz pinta en Buildings")
	var otras := true
	for capa: CapaDoc in _m().capas:
		if capa.ruta != "Buildings":
			otras = otras and not capa.cambiada()
	check(otras and not _m().permisos.cambiada(), "modo capa: las demás capas no cambian")
	# Cuentagotas por capa y borrador en la capa activa.
	h.pulsar(usadas[0], DER, 0)
	h.soltar(usadas[0], 0)
	check(s.seleccion.tipo == SeleccionMetatiles.Tipo.CELDAS and s.seleccion.capa == "Buildings" and s.seleccion.celdas[0] == v,
		"modo capa: el clic derecho toma la celda de la capa")
	s.poner_herramienta(&"borrador")
	s.herramienta.pulsar(c, IZQ, 0)
	s.herramienta.soltar(c, 0)
	check(_m().celda("Buildings", c) == CapaDoc.VACIA, "modo capa: el borrador vacía la celda de la capa activa")
	s.poner_opcion(&"capa_activa", "Bottom")
	var b0 := _m().celda("Bottom", Vector2i(0, 0))
	s.herramienta.pulsar(Vector2i(0, 0), IZQ, 0)
	s.herramienta.soltar(Vector2i(0, 0), 0)
	check(_m().celda("Bottom", Vector2i(0, 0)) == CapaDoc.VACIA and (b0 == CapaDoc.VACIA or _h().entradas().size() == 3),
		"modo capa: con «capa_activa» = Bottom borra en Bottom")
	s.poner_opcion(&"capa_activa", "")
	s.poner_herramienta(&"cubo")
	s.herramienta.pulsar(c, IZQ, 0)
	s.herramienta.soltar(c, 0)
	check(_m().celda("Buildings", c) == v, "modo capa: el cubo rellena en Buildings")
	s.poner_herramienta(&"lapiz")
	_deshacer_todo("modo capa")
	s.activar(TOWN)
	check(s.mapa.ruta_res == TOWN and senales["mapa_activado"][-1] == [TOWN], "activar emerald_town")


# --- Guardar y cerrar ----------------------------------------------------------------------------

func _guardar_y_cerrar() -> void:
	s.poner_seleccion(SeleccionMetatiles.de_bloque(Bloque.crear(_id(5))))
	var h := _lapiz_h()
	var c := Vector2i(6, 2)
	if _m().bloque(c).metatile == _id(5):
		s.poner_seleccion(SeleccionMetatiles.de_bloque(Bloque.crear(_id(6))))
	h.pulsar(c, IZQ, 0)
	h.soltar(c, 0)
	check(s.sucios() == PackedStringArray([TOWN]), "sucios() = [emerald_town]")
	check(s.cerrar_mapa(TOWN) == ERR_BUSY and s.abiertos.has(TOWN), "cerrar un mapa sucio: ERR_BUSY")
	check(s.guardar_todo() == OK and s.sucios().is_empty() and not _m().sucio(), "guardar_todo")
	check(senales["mapa_sucio_cambiado"][-1] == [TOWN, false], "mapa_sucio_cambiado(ruta, false) al guardar")
	check(senales["estado"][-1][1] == SesionEditor.TipoEstado.EXITO, "guardar avisa con EXITO")
	var texto := FileAccess.get_file_as_string(proyecto.a_abs(TOWN))
	check(texto != original_town and MapaDoc.abrir(TOWN, proyecto).bloque(c).metatile == _m().bloque(c).metatile,
		"lo guardado se relee con el metatile pintado")
	check(s.cerrar_mapa(TOWN) == OK and not s.abiertos.has(TOWN) and senales["mapa_cerrado"][-1] == [TOWN], "cerrar emerald_town")
	check(s.mapa != null and s.mapa.ruta_res == MAP_TEST and senales["mapa_activado"][-1] == [MAP_TEST], "queda activo map_test")
	check(proyecto.entrada(TOWN).estado == EntradaMapa.Estado.CARGADO, "EntradaMapa: CARGADO al cerrar")
	check(s.cerrar_mapa(MAP_TEST) == OK and s.mapa == null and senales["mapa_activado"][-1] == [""], "cerrar el último: mapa_activado(\"\")")
	check(s.historial() == null and s.cerrar_mapa(TOWN) == ERR_DOES_NOT_EXIST, "sin mapas: historial null; cerrar otra vez ERR_DOES_NOT_EXIST")


func _terminar() -> void:
	if s != null:
		s.liberar()
	s = null
	LectorTileset.vaciar_cache()   # la caché estática retiene texturas hasta la salida
	_borrar_carpeta(base)
	check(not DirAccess.dir_exists_absolute(base), "carpeta temporal borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _borrar_carpeta(ruta: String) -> void:
	if not ruta.begins_with(OS.get_temp_dir()):
		push_error("Solo se borran carpetas temporales: " + ruta)
		return
	var d := DirAccess.open(ruta)
	if d == null:
		return
	d.include_hidden = true
	for sub in d.get_directories():
		_borrar_carpeta(ruta.path_join(sub))
	for fl in d.get_files():
		DirAccess.remove_absolute(ruta.path_join(fl))
	DirAccess.remove_absolute(ruta)
