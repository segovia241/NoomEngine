## Estado de la pestaña del editor de mapas, sin Control (CONTRATOS.md, 6.3). Una por pestaña.
##
## Lleva los mapas abiertos (cada uno con su Historial), el activo, el modo, la herramienta, la
## selección de la paleta, los eventos elegidos, el cursor y las opciones. Avisa al usuario solo con
## la señal `estado`. La interfaz escucha sus señales; nada de aquí conoce la interfaz.
##
## Selección por modo: la paleta de metatiles / capas y la de permisos son distintas (como en
## Porymap). La sesión recuerda la última de cada clase y al pasar a Colisión pone la de permisos
## (y al volver a Mapa, la de pintura); `seleccion_activa()` da la que vale en el modo actual.
class_name SesionEditor
extends RefCounted

signal mapa_abierto(ruta: String)
signal mapa_cerrado(ruta: String)
signal mapa_activado(ruta: String)              # cambia el activo (también a "" si no queda ninguno)
signal mapa_sucio_cambiado(ruta: String, sucio: bool)
signal modo_cambiado(modo: int)                 # Modo
signal herramienta_cambiada(id: StringName)
signal seleccion_cambiada(seleccion: SeleccionMetatiles)
signal eventos_elegidos_cambiados(eventos: Array[EventoDoc])
signal cursor_movido(casilla: Vector2i, valida: bool)
signal opcion_cambiada(clave: StringName, valor: Variant)
signal estado(texto: String, tipo: int)         # TipoEstado
signal historial_cambiado(ruta: String)

enum Modo { MAPA, COLISION, EVENTOS, CABECERA, CONEXIONES, ENCUENTROS, TILESET, REGION }
enum TipoEstado { INFO, EXITO, AVISO, ERROR }

## Claves de opciones y su valor inicial (la interfaz las guarda en user://settings.cfg,
## sección «editor_mapas»).
const OPCIONES: Dictionary = {
	&"rejilla": true, &"borde": true, &"vecinos": true, &"smart_paths": false,
	&"eventos_en_mapa": false, &"cursor": true, &"vista_jugador": false,
	&"opacidad_colision": 0.5, &"pintar_colision_sugerida": true, &"capa_activa": "",
	&"foco_capa": false,
}

var proyecto: ProyectoMapas
var abiertos: Dictionary = {}          # {ruta_res: MapaDoc}
var historiales: Dictionary = {}       # {ruta_res: Historial}
var mapa: MapaDoc                      # el activo, o null
var modo: int = Modo.MAPA
var herramienta: Herramienta
var seleccion: SeleccionMetatiles
var eventos_elegidos: Array[EventoDoc] = []
## Navegacion (atrás / adelante, A10): la crea 4B en la fase 4. Hasta que exista la clase va con
## tipo RefCounted (GDScript no deja nombrar una clase que aún no existe); null hasta entonces.
var navegacion: RefCounted
var cursor: Vector2i = Vector2i.ZERO
var cursor_valido: bool = false

var _herramientas: Array[Herramienta] = []
var _opciones: Dictionary = {}
var _conexiones: Dictionary = {}       # {ruta_res: [callable del historial, callable de sucio]}
var _sel_pintura: SeleccionMetatiles = null                 # última de BLOQUES o CELDAS
var _sel_permiso: SeleccionMetatiles = SeleccionMetatiles.de_permiso(0, 3)


func _init(proy: ProyectoMapas) -> void:
	proyecto = proy
	_opciones = OPCIONES.duplicate(true)


# --- Mapas ---------------------------------------------------------------------------------------

## Abre (o reutiliza) y lo activa; ERR_* + estado().
func abrir_mapa(ruta_res: String) -> Error:
	if abiertos.has(ruta_res):
		activar(ruta_res)
		return OK
	if proyecto == null:
		avisar("No hay proyecto abierto.", TipoEstado.ERROR)
		return ERR_DOES_NOT_EXIST
	if not proyecto.existe(ruta_res):
		avisar("No existe el mapa %s." % ruta_res, TipoEstado.ERROR)
		_poner_estado_entrada(ruta_res, EntradaMapa.Estado.ERROR, "No existe.")
		return ERR_FILE_NOT_FOUND
	var m := MapaDoc.abrir(ruta_res, proyecto)
	if m.cabecera == null:
		# MapaDoc._cargar sale antes de crear la cabecera si la escena no se entiende o no es un RpgMap.
		avisar("No se pudo abrir %s: %s" % [ruta_res, m.error], TipoEstado.ERROR)
		_poner_estado_entrada(ruta_res, EntradaMapa.Estado.ERROR, m.error)
		return ERR_PARSE_ERROR
	if not m.error.is_empty():
		avisar("%s se abrió con avisos: %s" % [ruta_res, m.error], TipoEstado.AVISO)
	var h := Historial.new(m)
	abiertos[ruta_res] = m
	historiales[ruta_res] = h
	var cb_historial := _al_cambiar_historial.bind(ruta_res)
	var cb_sucio := _al_cambiar_sucio.bind(ruta_res)
	h.cambiado.connect(cb_historial)
	m.sucio_cambiado.connect(cb_sucio)
	_conexiones[ruta_res] = [cb_historial, cb_sucio]
	_poner_estado_entrada(ruta_res, EntradaMapa.Estado.ABIERTO)
	mapa_abierto.emit(ruta_res)
	activar(ruta_res)
	return OK


func activar(ruta_res: String) -> void:
	var m: MapaDoc = abiertos.get(ruta_res)
	if ruta_res != "" and m == null:
		push_error("SesionEditor.activar: %s no está abierto" % ruta_res)
		return
	if m == mapa and m != null:
		return
	_cancelar_herramienta()
	mapa = m
	cursor_valido = mapa != null and mapa.dentro(cursor)
	if not eventos_elegidos.is_empty():
		eventos_elegidos = []
		eventos_elegidos_cambiados.emit(eventos_elegidos)
	mapa_activado.emit(ruta_res)


## ERR_BUSY si está sucio y no se descarta.
func cerrar_mapa(ruta_res: String, descartar: bool = false) -> Error:
	var m: MapaDoc = abiertos.get(ruta_res)
	if m == null:
		return ERR_DOES_NOT_EXIST
	if m.sucio() and not descartar:
		avisar("%s tiene cambios sin guardar." % ruta_res.get_file(), TipoEstado.AVISO)
		return ERR_BUSY
	if m == mapa:
		_cancelar_herramienta()
	var h: Historial = historiales[ruta_res]
	var cbs: Array = _conexiones.get(ruta_res, [])
	if cbs.size() == 2:
		h.cambiado.disconnect(cbs[0])
		m.sucio_cambiado.disconnect(cbs[1])
	_conexiones.erase(ruta_res)
	abiertos.erase(ruta_res)
	historiales.erase(ruta_res)
	_poner_estado_entrada(ruta_res, EntradaMapa.Estado.CARGADO)
	mapa_cerrado.emit(ruta_res)
	if m == mapa:
		mapa = null
		var quedan := abiertos.keys()
		activar(quedan[-1] if not quedan.is_empty() else "")
	return OK


## "" = el activo.
func guardar(ruta_res: String = "", forzar: bool = false) -> Error:
	var ruta := _ruta_o_activa(ruta_res)
	var m: MapaDoc = abiertos.get(ruta)
	if m == null:
		avisar("No hay ningún mapa que guardar.", TipoEstado.AVISO)
		return ERR_DOES_NOT_EXIST
	if m == mapa and herramienta != null and herramienta.en_trazo():
		herramienta.cancelar()
	var err := m.guardar(forzar)
	if err == OK:
		(historiales[ruta] as Historial).marcar_guardado()
		_poner_estado_entrada(ruta, EntradaMapa.Estado.ABIERTO)
		avisar("Guardado %s." % ruta.get_file(), TipoEstado.EXITO)
	elif err == ERR_BUSY:
		avisar("%s cambió en disco: recarga el mapa o guarda encima." % ruta.get_file(), TipoEstado.AVISO)
	else:
		avisar("No se pudo guardar %s: %s" % [ruta.get_file(), m.error], TipoEstado.ERROR)
	return err


## El primer error que haya (sigue con los demás).
func guardar_todo() -> Error:
	var primero: Error = OK
	for ruta in sucios():
		var err := guardar(ruta)
		if err != OK and primero == OK:
			primero = err
	return primero


func sucios() -> PackedStringArray:
	var r := PackedStringArray()
	for ruta: String in abiertos:
		if (abiertos[ruta] as MapaDoc).sucio():
			r.append(ruta)
	return r


## "" = el del activo.
func historial(ruta_res: String = "") -> Historial:
	return historiales.get(_ruta_o_activa(ruta_res))


# --- Edición -------------------------------------------------------------------------------------

## En el historial del activo (y en los de c.otros_mapas() que estén abiertos, ya hecho).
func ejecutar(c: Comando) -> void:
	var h := historial()
	if h == null or c == null:
		return
	h.ejecutar(c)
	for otra in c.otros_mapas():
		if otra != mapa.ruta_res and historiales.has(otra):
			(historiales[otra] as Historial).apilar_hecho(c)


func deshacer() -> void:
	_cancelar_herramienta()
	var h := historial()
	if h != null and not h.deshacer():
		avisar("No hay nada que deshacer.")


func rehacer() -> void:
	_cancelar_herramienta()
	var h := historial()
	if h != null and not h.rehacer():
		avisar("No hay nada que rehacer.")


# --- Modo, herramienta, selección, eventos, cursor, opciones -------------------------------------

func poner_modo(m: int) -> void:
	if m == modo:
		return
	if m < 0 or m >= Modo.size():
		push_error("SesionEditor.poner_modo: modo %d fuera de rango" % m)
		return
	_cancelar_herramienta()
	modo = m
	# La selección de pintura y la de permisos van aparte.
	var antes := seleccion
	if modo == Modo.COLISION:
		seleccion = _sel_permiso
	elif modo == Modo.MAPA and seleccion != null and seleccion.tipo == SeleccionMetatiles.Tipo.PERMISOS:
		seleccion = _sel_pintura
	modo_cambiado.emit(modo)
	if herramienta != null and not herramienta.vale_en(modo):
		for alternativa: StringName in [&"puntero", &"mover"]:
			var h := herramienta_por_id(alternativa)
			if h != null and h.vale_en(modo):
				poner_herramienta(alternativa)
				break
	if seleccion != antes:
		seleccion_cambiada.emit(seleccion)


## Pone h.sesion = self. Una por id (registrar otra con el mismo id la sustituye).
func registrar_herramienta(h: Herramienta) -> void:
	for i in _herramientas.size():
		if _herramientas[i].id() == h.id():
			if herramienta == _herramientas[i]:
				herramienta = h
			_herramientas[i] = h
			h.sesion = self
			return
	_herramientas.append(h)
	h.sesion = self


## Público nuevo de 1C (no en el contrato): registra las 7 de la fase 1 y deja el lápiz. Desde la
## fase 2 (INT), el puntero es HerrEventoPuntero (mismo id; en Mapa y Colisión hace lo de HerrPuntero)
## y se añade el lápiz de eventos (N en modo Eventos).
func registrar_herramientas_base() -> void:
	var puntero := HerrEventoPuntero.new()
	puntero.fabrica_mover = CmdEventoMover.fabrica(self)
	for h: Herramienta in [HerrLapiz.new(), puntero, HerrCubo.new(), HerrCuentagotas.new(),
			HerrMover.new(), HerrRectangulo.new(), HerrBorrador.new(), HerrEventoLapiz.new()]:
		registrar_herramienta(h)
	if herramienta == null:
		poner_herramienta(&"lapiz")


func herramienta_por_id(id: StringName) -> Herramienta:
	for h in _herramientas:
		if h.id() == id:
			return h
	return null


func herramientas() -> Array[Herramienta]:
	return _herramientas.duplicate()


func poner_herramienta(id: StringName) -> void:
	var h := herramienta_por_id(id)
	if h == null:
		push_error("SesionEditor.poner_herramienta: no hay herramienta «%s»" % id)
		return
	if h == herramienta:
		return
	if not h.vale_en(modo):
		avisar("%s no vale en este modo." % h.nombre(), TipoEstado.AVISO)
		return
	_cancelar_herramienta()
	herramienta = h
	herramienta_cambiada.emit(id)


## Público nuevo de 1C (no en el contrato): la herramienta de un atajo (N, P, B, E, M, S, R, D;
## decisión 4), o null. Si varias usan la misma tecla (N: lápiz y lápiz de eventos), la que vale en
## el modo actual; si ninguna vale, la primera registrada.
func herramienta_por_atajo(tecla: Key) -> Herramienta:
	var primera: Herramienta = null
	for h in _herramientas:
		if h.atajo() == tecla:
			if h.vale_en(modo):
				return h
			if primera == null:
				primera = h
	return primera


## Público nuevo de 1C (no en el contrato): atajo de teclado de una herramienta. Sin modificadores
## (Ctrl+S, Ctrl+E… son de la pestaña). true = era el atajo de una herramienta que vale en el modo.
func pulsar_atajo(tecla: Key, mods: int = 0) -> bool:
	if mods & (KEY_MASK_CMD_OR_CTRL | KEY_MASK_CTRL | KEY_MASK_META | KEY_MASK_ALT) != 0:
		return false
	var h := herramienta_por_atajo(tecla)
	if h == null or not h.vale_en(modo):
		return false
	poner_herramienta(h.id())
	return true


func poner_seleccion(s: SeleccionMetatiles) -> void:
	if s != null:
		if s.tipo == SeleccionMetatiles.Tipo.PERMISOS:
			_sel_permiso = s
		else:
			_sel_pintura = s
	seleccion = s
	seleccion_cambiada.emit(s)


## Público nuevo de 1C (no en el contrato): la selección que vale en el modo actual (en Colisión,
## siempre una de permisos; en Mapa, la última de bloques o celdas, o null).
func seleccion_activa() -> SeleccionMetatiles:
	if modo == Modo.COLISION:
		if seleccion != null and seleccion.tipo == SeleccionMetatiles.Tipo.PERMISOS:
			return seleccion
		return _sel_permiso
	if seleccion != null and seleccion.tipo != SeleccionMetatiles.Tipo.PERMISOS:
		return seleccion
	return _sel_pintura


func elegir_eventos(eventos: Array[EventoDoc]) -> void:
	eventos_elegidos = eventos.duplicate()
	eventos_elegidos_cambiados.emit(eventos_elegidos)


## Emite cursor_movido(c, mapa.dentro(c)).
func mover_cursor(c: Vector2i) -> void:
	cursor = c
	cursor_valido = mapa != null and mapa.dentro(c)
	cursor_movido.emit(c, cursor_valido)


func opcion(clave: StringName) -> Variant:
	if not _opciones.has(clave):
		push_error("SesionEditor.opcion: clave desconocida «%s»" % clave)
		return null
	return _opciones[clave]


func poner_opcion(clave: StringName, valor: Variant) -> void:
	if not OPCIONES.has(clave):
		push_error("SesionEditor.poner_opcion: clave desconocida «%s»" % clave)
		return
	if MapaDoc.iguales(_opciones[clave], valor):
		return
	_opciones[clave] = valor
	opcion_cambiada.emit(clave, valor)


## Emite estado.
func avisar(texto: String, tipo: int = TipoEstado.INFO) -> void:
	estado.emit(texto, tipo)


## Público nuevo de 1C (no en el contrato): rompe el ciclo sesión ↔ herramientas (las dos son
## RefCounted) para que se liberen. Lo llama la pestaña al cerrarse.
func liberar() -> void:
	_cancelar_herramienta()
	for h in _herramientas:
		h.sesion = null
		if h is HerrPuntero:
			(h as HerrPuntero).fabrica_mover = Callable()   # la fábrica guarda la sesión
	_herramientas.clear()
	herramienta = null


# --- Interno -------------------------------------------------------------------------------------

func _ruta_o_activa(ruta_res: String) -> String:
	if not ruta_res.is_empty():
		return ruta_res
	return mapa.ruta_res if mapa != null else ""


func _cancelar_herramienta() -> void:
	if herramienta != null and herramienta.en_trazo():
		herramienta.cancelar()


func _al_cambiar_historial(ruta_res: String) -> void:
	historial_cambiado.emit(ruta_res)


func _al_cambiar_sucio(sucio: bool, ruta_res: String) -> void:
	_poner_estado_entrada(ruta_res, EntradaMapa.Estado.SIN_GUARDAR if sucio else EntradaMapa.Estado.ABIERTO)
	mapa_sucio_cambiado.emit(ruta_res, sucio)


func _poner_estado_entrada(ruta_res: String, e: EntradaMapa.Estado, texto_error: String = "") -> void:
	if proyecto == null:
		return
	var en := proyecto.entrada(ruta_res)
	if en != null:
		en.estado = e
		en.error = texto_error
