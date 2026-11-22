class_name MapaDoc
extends RefCounted
## Un mapa abierto en el editor: la vista de mapa sobre un TscnDocumento (la escena es la verdad).
## Capas por RUTA de nodo (la capa «Middle» y la «Border/Middle» del borde son distintas), permisos,
## borde, cabecera (propiedades de la raíz RpgMap), conexiones y eventos como secciones [node].
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 3.1.
##
## Pintar no toca el texto: escribe en las TileMapLayer vivas. El texto se genera en guardar() y
## solo para las capas cuyas celdas cambiaron. Lo que el modelo no entiende no se toca.

signal celdas_cambiadas(capa: String, rect: Rect2i)          # capa = ruta (también «Permissions» y las de «Border/…»)
signal eventos_cambiados                                      # alta, baja u orden
signal evento_cambiado(evento: EventoDoc, propiedad: StringName)   # &"casilla" al moverlo
signal cabecera_cambiada(propiedad: StringName)               # nombre de la propiedad de RpgMap (o de PlayerAvatar)
signal conexiones_cambiadas
signal borde_cambiado
signal tamano_cambiado(tamano: Vector2i)
signal sucio_cambiado(sucio: bool)

const TILE := 16                       # = RpgMap.TILE
const PERMISOS := "Permissions"        # = RpgMap.PERMISSIONS_LAYER
const BORDE := "Border"
## Clases del motor que son eventos del mapa (RpgMap._collect_objects y las de la fase 5).
const CLASES_EVENTO: Array[StringName] = [&"PlayerAvatar", &"ObjectEvent", &"RpgWarp", &"RpgCoordEvent",
	&"RpgBgEvent", &"RpgHealLocation"]
const _SCRIPT_RPG_MAP := "res://addons/nova_rpg/rpg_map.gd"

var ruta_res: String = ""
var proyecto: ProyectoMapas
var doc: TscnDocumento
var error: String = ""
var clase_raiz: StringName = &""       # &"RpgMap" o el class_name / ruta del script que lo extiende
var tamano: Vector2i = Vector2i.ZERO   # RpgMap.map_size (la única verdad del tamaño)
var capas: Array[CapaDoc] = []         # gráficas: TileMapLayer hijas DIRECTAS de la raíz menos Permissions (= RpgMap._collect_layers), en orden
var permisos: CapaDoc                  # o null si la escena no tiene Permissions
var capas_borde: Array[CapaDoc] = []   # las TileMapLayer hijas de «Border» (no son capas del mapa)
var borde: BordeDoc
var eventos: Array[EventoDoc] = []     # ObjectEvent, RpgWarp, RpgCoordEvent… en todo el árbol (= RpgMap._collect_objects), sin el jugador
var jugador: EventoDoc                 # el PlayerAvatar (o null)
var conexiones: Array[ConexionDoc] = []
var cabecera: CabeceraDoc
var tileset_metatiles: LectorTileset   # el de las capas Bottom/Middle/Top si es de metatiles; si no, null

var _sucio: bool = false
var _borde_leido: Dictionary = {}      # a_metadata() al abrir o guardar: si cambia, se escribe


static func abrir(ruta: String, proy: ProyectoMapas) -> MapaDoc:
	var m := MapaDoc.new()
	m.ruta_res = ruta
	m.proyecto = proy
	m._cargar()
	return m


## Vuelca capas → tile_map_data (solo las cambiadas), borde → Border y metadata/nova_borde, y
## guarda con TscnDocumento.guardar (los eventos y la cabecera ya escriben en sus secciones).
## forzar = sobrescribir aunque haya cambiado en disco (si no, ERR_BUSY).
func guardar(forzar: bool = false) -> Error:
	if doc == null or doc.raiz() == null:
		error = "El mapa no está abierto."
		return ERR_DOES_NOT_EXIST
	if not forzar and doc.cambio_en_disco():
		error = "La escena %s cambió en disco desde que se abrió." % ruta_res
		return ERR_BUSY
	var meta_borde := borde.a_metadata() if borde != null else {}
	var borde_cambio := not meta_borde.is_empty() and not iguales(meta_borde, _borde_leido)
	if borde_cambio:
		borde.regenerar(self)
		doc.raiz().poner(BordeDoc.CLAVE, meta_borde)
	for c: CapaDoc in _todas_las_capas():
		if c.instanciada or not c.cambiada():
			continue
		if c.usadas().is_empty():
			c.seccion.quitar("tile_map_data")
		else:
			c.seccion.poner_crudo("tile_map_data", CapaDoc.texto_datos(c.datos()))
	doc.limpiar_huerfanos()
	var err := doc.guardar(proyecto.a_abs(ruta_res))
	if err != OK:
		error = doc.error
		return err
	error = ""
	for c: CapaDoc in _todas_las_capas():
		c.marcar_guardada()
	_borde_leido = meta_borde if borde_cambio else _borde_leido
	return OK


## Vuelve a leer del disco (pierde lo no guardado).
func recargar() -> Error:
	var antes := tamano
	_cargar()
	if not error.is_empty():
		return ERR_PARSE_ERROR if FileAccess.file_exists(proyecto.a_abs(ruta_res)) else ERR_FILE_NOT_FOUND
	EventosMapa.sincronizar(self)
	for c: CapaDoc in _todas_las_capas():
		celdas_cambiadas.emit(c.ruta, c.rect_usado())
	eventos_cambiados.emit()
	conexiones_cambiadas.emit()
	borde_cambiado.emit()
	if antes != tamano:
		tamano_cambiado.emit(tamano)
	marcar_sucio(false)
	return OK


func sucio() -> bool:
	return _sucio


func marcar_sucio(s: bool) -> void:
	if s == _sucio:
		return
	_sucio = s
	sucio_cambiado.emit(s)


# --- Capas -----------------------------------------------------------------------------------

## Gráfica, Permissions o de Border, por su ruta exacta («Middle» ≠ «Border/Middle»); o null.
func capa(ruta: String) -> CapaDoc:
	for c: CapaDoc in _todas_las_capas():
		if c.ruta == ruta:
			return c
	return null


func es_de_metatiles() -> bool:
	return tileset_metatiles != null


func dentro(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < tamano.x and c.y < tamano.y


# --- Celdas sueltas (sin historial: lo llaman los comandos) -------------------------------------

func celda(ruta_capa: String, c: Vector2i) -> Vector4i:
	var k := capa(ruta_capa)
	if k == null:
		push_error("MapaDoc.celda: no hay capa «%s» en %s" % [ruta_capa, ruta_res])
		return CapaDoc.VACIA
	return k.celda(c)


## {Vector2i: Vector4i}; una sola señal con el rectángulo que cubre las casillas.
func poner_celdas(ruta_capa: String, celdas: Dictionary) -> void:
	var k := capa(ruta_capa)
	if k == null or k.instanciada:
		push_error("MapaDoc.poner_celdas: capa «%s» inexistente o de solo lectura" % ruta_capa)
		return
	if celdas.is_empty():
		return
	for c: Vector2i in celdas:
		k.poner(c, celdas[c])
	celdas_cambiadas.emit(ruta_capa, _rect_de(celdas.keys()))


# --- Bloques (modo metatile) ---------------------------------------------------------------------

## Metatile de Bottom/Middle/Top (-1 si las celdas no forman uno conocido) + colisión y elevación.
func bloque(c: Vector2i) -> Bloque:
	var b := Bloque.crear(-1, colision(c), elevacion(c))
	if es_de_metatiles():
		var cat := tileset_metatiles.catalogo()
		if cat != null:
			b.metatile = cat.id_de(_celdas_bloque(c))
	return b


## {Vector2i: Bloque}: el metatile en Bottom/Middle/Top según su layer_type (y, con_permisos, la
## colisión y elevación en Permissions). Una señal por capa tocada.
func poner_bloques(bloques: Dictionary, con_permisos: bool) -> void:
	if bloques.is_empty():
		return
	var cat: CatalogoMetatiles = tileset_metatiles.catalogo() if es_de_metatiles() else null
	if cat == null:
		push_error("MapaDoc.poner_bloques: %s no usa un tileset de metatiles" % ruta_res)
		return
	var tocadas: Dictionary = {}       # {ruta: true}
	for c: Vector2i in bloques:
		var b: Bloque = bloques[c]
		var por_capa: Dictionary = cat.celdas(b.metatile) if b.metatile >= 0 else {}
		for nombre_capa in CatalogoMetatiles.CAPAS:
			var k := capa(nombre_capa)
			if k == null or k.instanciada:
				continue
			var v: Vector4i = por_capa.get(nombre_capa, CapaDoc.VACIA)
			if k.celda(c) != v:
				k.poner(c, v)
				tocadas[k.ruta] = true
		if con_permisos and permisos != null and not permisos.instanciada:
			var p := Vector4i(0, b.colision, b.elevacion, 0)
			if permisos.celda(c) != p:
				permisos.poner(c, p)
				tocadas[permisos.ruta] = true
	var rect := _rect_de(bloques.keys())
	for ruta: String in tocadas:
		celdas_cambiadas.emit(ruta, rect)


## 0 pasable / 1 bloqueado; fuera del mapa o sin Permissions: 1.
func colision(c: Vector2i) -> int:
	if not dentro(c) or permisos == null:
		return 1
	var v := permisos.celda(c)
	return 1 if v.x >= 0 and v.y > 0 else 0


func elevacion(c: Vector2i) -> int:
	if not dentro(c) or permisos == null:
		return 0
	return maxi(permisos.celda(c).z, 0)


# --- Eventos (los crea/borra 2A con comandos; aquí, la lectura) ---------------------------------

## El de encima en la casilla (el jugador primero, luego el último del árbol); RpgCoordEvent por su rectángulo.
func evento_en(c: Vector2i) -> EventoDoc:
	if jugador != null and jugador.casilla() == c:
		return jugador
	for i in range(eventos.size() - 1, -1, -1):
		var e := eventos[i]
		if Rect2i(e.casilla(), e.tamano()).has_point(c):
			return e
	return null


func eventos_en(rect: Rect2i) -> Array[EventoDoc]:
	var r: Array[EventoDoc] = []
	for e: EventoDoc in _todos_los_eventos():
		if Rect2i(e.casilla(), e.tamano()).intersects(rect):
			r.append(e)
	return r


func evento_por_ruta(ruta: String) -> EventoDoc:
	for e: EventoDoc in _todos_los_eventos():
		if e.ruta == ruta:
			return e
	return null


## Dentro, pasable y sin ObjectEvent (el jugador también lo es).
func casilla_libre(c: Vector2i) -> bool:
	if not dentro(c) or colision(c) != 0:
		return false
	for e: EventoDoc in _todos_los_eventos():
		if (e.clase == &"ObjectEvent" or e.clase == &"PlayerAvatar") and e.casilla() == c:
			return false
	return true


# --- Altas y bajas de eventos (CONTRATOS.md 8.1; las hace EventosMapa de 2A, sin historial) ------

## padre «Objects», «Warps» o «Eventos» (lo crea si falta). props: [[prop, valor de EventoDoc.poner], ...].
func anadir_evento(clase: StringName, nombre: String, padre: String, c: Vector2i, props: Array = []) -> EventoDoc:
	return EventosMapa.anadir_evento(self, clase, nombre, padre, c, props)


## Devuelve el bloque_nodo para deshacer.
func quitar_evento(e: EventoDoc) -> String:
	return EventosMapa.quitar_evento(self, e)


func reinsertar_evento(bloque: String, padre: String, antes_de: String = "") -> EventoDoc:
	return EventosMapa.reinsertar_evento(self, bloque, padre, antes_de)


func nombre_libre(base: String, padre: String) -> String:
	return EventosMapa.nombre_libre(self, base, padre)


# --- Utilidades públicas del modelo ---------------------------------------------------------------

## == sin errores entre tipos distintos (int y float sí se comparan).
static func iguales(a: Variant, b: Variant) -> bool:
	var ta := typeof(a)
	var tb := typeof(b)
	var numeros := [TYPE_INT, TYPE_FLOAT]
	if ta != tb and not (ta in numeros and tb in numeros):
		# String y StringName se comparan por su texto
		if (ta == TYPE_STRING or ta == TYPE_STRING_NAME) and (tb == TYPE_STRING or tb == TYPE_STRING_NAME):
			return str(a) == str(b)
		# Array y Packed*Array, por elementos
		if _es_lista(ta) and _es_lista(tb):
			return Array(a) == Array(b)
		return false
	if ta == TYPE_OBJECT:
		return a == b
	return a == b


static func _es_lista(t: int) -> bool:
	return t == TYPE_ARRAY or (t >= TYPE_PACKED_BYTE_ARRAY and t <= TYPE_PACKED_VECTOR4_ARRAY)


# --- Carga -----------------------------------------------------------------------------------------

func _cargar() -> void:
	error = ""
	capas = []
	capas_borde = []
	permisos = null
	eventos = []
	jugador = null
	conexiones = []
	tileset_metatiles = null
	tamano = Vector2i.ZERO
	var avisos: PackedStringArray = []
	if proyecto == null:
		error = "No hay proyecto."
		return
	doc = TscnDocumento.leer(proyecto.a_abs(ruta_res))
	if not doc.error.is_empty():
		error = doc.error
		return
	var raiz := doc.raiz()
	if not doc.es_escena() or raiz == null:
		error = "%s no es una escena." % ruta_res
		return
	var script_raiz := _script_de(raiz)
	if script_raiz.is_empty() or (script_raiz != _SCRIPT_RPG_MAP and proyecto.clases.clase_motor(script_raiz) != &"RpgMap"):
		error = "La raíz de %s no es un RpgMap." % ruta_res
		return
	if script_raiz == _SCRIPT_RPG_MAP:
		clase_raiz = &"RpgMap"
	else:
		var cn := proyecto.clases.class_name_de(script_raiz)
		clase_raiz = cn if cn != &"" else StringName(script_raiz)
	var t: Variant = raiz.valor("map_size", Vector2i.ZERO)
	tamano = t if t is Vector2i else Vector2i.ZERO

	# Capas: hijas directas de la raíz (como _collect_layers) y las del nodo Border.
	for sec: TscnSeccion in doc.hijos("."):
		if sec.tipo() != "TileMapLayer":
			continue
		var c := _nueva_capa(sec, avisos)
		if c.nombre == PERMISOS:
			c.es_permisos = true
			permisos = c
		else:
			capas.append(c)
	if doc.nodo(BORDE) != null:
		for sec: TscnSeccion in doc.hijos(BORDE):
			if sec.tipo() == "TileMapLayer":
				var c := _nueva_capa(sec, avisos)
				c.es_borde = true
				capas_borde.append(c)
	for c: CapaDoc in capas:
		if c.nombre in CatalogoMetatiles.CAPAS and c.tileset != null and c.tileset.es_de_metatiles():
			tileset_metatiles = c.tileset
			break

	# Eventos: en todo el árbol, en el orden del archivo (= el del árbol, como _collect_objects).
	for sec: TscnSeccion in doc.nodos():
		if sec == raiz:
			continue
		var s := _script_de(sec)
		if s.is_empty():
			continue
		var cls := proyecto.clases.clase_motor(s)
		if not cls in CLASES_EVENTO:
			continue
		var e := EventoDoc.desde_seccion(self, sec, cls)
		if cls == &"PlayerAvatar":
			if jugador == null:
				jugador = e
		else:
			eventos.append(e)

	# Conexiones: Array[ExtResource(rpg_map_connection.gd)]([SubResource(...), ...]).
	var con: Variant = raiz.valor("connections") if raiz.tiene("connections") else null
	var elementos: Array = []
	if con is TscnArrayTipado:
		elementos = (con as TscnArrayTipado).elementos
	elif con is Array:
		elementos = con
	for el: Variant in elementos:
		if el is TscnRef and (el as TscnRef).clase == &"SubResource":
			var sub := doc.sub((el as TscnRef).id)
			if sub != null:
				conexiones.append(ConexionDoc.desde_sub(sub))

	cabecera = CabeceraDoc.new()
	cabecera.mapa = self
	borde = BordeDoc.leer(self)
	_borde_leido = borde.a_metadata()
	if not avisos.is_empty():
		error = "\n".join(avisos)


func _nueva_capa(sec: TscnSeccion, avisos: PackedStringArray) -> CapaDoc:
	var c := CapaDoc.desde_seccion(sec)
	c.instanciada = not sec.atributo("instance").is_empty()
	var ts: Variant = sec.valor("tile_set") if sec.tiene("tile_set") else null
	if ts is TscnRef and (ts as TscnRef).clase == &"ExtResource":
		var ext := doc.ext((ts as TscnRef).id)
		if ext != null:
			c.tileset_ruta = ext.atributo("path")
	if not c.tileset_ruta.is_empty():
		var lt := proyecto.tileset(c.tileset_ruta)
		if lt != null and lt.error.is_empty():
			c.tileset = lt
			c.capa.tile_set = lt.tile_set
		else:
			avisos.append("La capa %s: no se pudo leer el tileset %s%s." % [c.ruta, c.tileset_ruta,
				(" (" + lt.error + ")") if lt != null else ""])
	return c


## ruta_res del script de un nodo: el suyo o, si es una instancia, el de la raíz de su escena.
func _script_de(sec: TscnSeccion) -> String:
	var s: Variant = sec.valor("script") if sec.tiene("script") else null
	if s is TscnRef and (s as TscnRef).clase == &"ExtResource":
		var ext := doc.ext((s as TscnRef).id)
		return ext.atributo("path") if ext != null else ""
	var inst := sec.atributo("instance")
	if not inst.is_empty():
		var m := RegEx.create_from_string("ExtResource\\(\\s*\"([^\"]+)\"\\s*\\)").search(inst)
		var ext := doc.ext(m.get_string(1)) if m != null else null
		if ext != null:
			var r := TscnDocumento.leer_raiz(proyecto.a_abs(ext.atributo("path")))
			return str(r.get("script", ""))
	return ""


func _todas_las_capas() -> Array[CapaDoc]:
	var r: Array[CapaDoc] = []
	r.append_array(capas)
	if permisos != null:
		r.append(permisos)
	r.append_array(capas_borde)
	return r


func _todos_los_eventos() -> Array[EventoDoc]:
	var r: Array[EventoDoc] = []
	if jugador != null:
		r.append(jugador)
	r.append_array(eventos)
	return r


func _celdas_bloque(c: Vector2i) -> Dictionary:
	var d := {}
	for nombre_capa in CatalogoMetatiles.CAPAS:
		var k := capa(nombre_capa)
		d[nombre_capa] = k.celda(c) if k != null else CapaDoc.VACIA
	return d


static func _rect_de(casillas: Array) -> Rect2i:
	var r := Rect2i()
	var primera := true
	for c: Vector2i in casillas:
		if primera:
			r = Rect2i(c, Vector2i.ONE)
			primera = false
		else:
			r = r.expand(c).expand(c + Vector2i.ONE)
	return r
