class_name EventoDoc
extends RefCounted
## Un evento del mapa (ObjectEvent, PlayerAvatar, RpgWarp, RpgCoordEvent…) como sección [node] de
## la escena: se lee y se escribe en su texto, sin instanciar nada.
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 3.7 (base de 0E) y 8.1 (subclases de 2A).
##
## Subclases (2A): ObjetoDoc (ObjectEvent), JugadorDoc (PlayerAvatar), WarpDoc (RpgWarp),
## DisparadorDoc (RpgCoordEvent). Cada una da sus campos (CampoEvento) con la propiedad exacta del
## motor y su valor por defecto (el del script: si se pone, se quita la línea, como Godot).
##
## Los campos RECURSO se leen y se escriben como ruta_res (String; "" = ninguno): poner añade el
## ext_resource si hace falta (el que se queda sin usar lo quita MapaDoc.guardar).
## Sin historial: los cambios con deshacer van por CmdPropiedad, CmdEventoMover y los CmdEvento*.

const _TIPO_EXT := {"RpgObjectGraphics": "Resource", "Texture2D": "Texture2D", "AudioStream": "AudioStream"}

## Campos por clase (los crea cada subclase una vez).
static var _campos_cache: Dictionary = {}

## Sin referencia fuerte al mapa (el MapaDoc ya tiene a sus eventos: así no hay ciclo).
var mapa: MapaDoc:
	get:
		return _mapa_ref.get_ref() as MapaDoc if _mapa_ref != null else null
	set(v):
		_mapa_ref = weakref(v) if v != null else null
var seccion: TscnSeccion
var ruta: String = ""                # ruta del nodo («Objects/Vecina»)
var nombre: String = ""
var clase: StringName = &""          # la del motor de la que deriva: &"ObjectEvent", &"PlayerAvatar", &"RpgWarp", &"RpgCoordEvent" (y &"RpgBgEvent", &"RpgHealLocation" en la fase 5)
var script_ruta: String = ""         # ruta_res del script del nodo (puede ser uno propio que extiende)
var instanciado: bool = false        # nodo de una escena instanciada: solo casilla editable

var _mapa_ref: WeakRef


## Crea el EventoDoc de la subclase que toque (ObjetoDoc, JugadorDoc, WarpDoc, DisparadorDoc; la
## base para las clases que aún no tienen la suya).
static func desde_seccion(m: MapaDoc, sec: TscnSeccion, cls: StringName) -> EventoDoc:
	var e: EventoDoc
	match cls:
		&"ObjectEvent":
			e = ObjetoDoc.new()
		&"PlayerAvatar":
			e = JugadorDoc.new()
		&"RpgWarp":
			e = WarpDoc.new()
		&"RpgCoordEvent":
			e = DisparadorDoc.new()
		_:
			e = EventoDoc.new()
	e.mapa = m
	e.seccion = sec
	e.clase = cls
	e.actualizar_ruta()
	e.instanciado = not sec.atributo("instance").is_empty()
	var s: Variant = sec.valor("script") if sec.tiene("script") else null
	if s is TscnRef and (s as TscnRef).clase == &"ExtResource" and m != null:
		var ext := m.doc.ext((s as TscnRef).id)
		if ext != null:
			e.script_ruta = ext.atributo("path")
	return e


## De position, como RpgWarp.tile(): floori((p + 0.01) / 16).
func casilla() -> Vector2i:
	var p: Variant = valor(&"position")
	var v: Vector2 = p if p is Vector2 else Vector2.ZERO
	return Vector2i(floori((v.x + 0.01) / MapaDoc.TILE), floori((v.y + 0.01) / MapaDoc.TILE))


func poner_casilla(c: Vector2i) -> void:
	poner(&"position", Vector2(c * MapaDoc.TILE))


func tamano() -> Vector2i:
	if clase == &"RpgCoordEvent":
		var s: Variant = valor(&"size")
		if s is Vector2i:
			return Vector2i(maxi(1, s.x), maxi(1, s.y))
	return Vector2i.ONE


## El valor leído con TscnValor; si no está, el por defecto del campo. Los campos RECURSO, como
## ruta_res ("" = ninguno).
func valor(prop: StringName) -> Variant:
	var c := campo(prop)
	if c != null and c.tipo == CampoEvento.Tipo.RECURSO:
		return _ruta_recurso(seccion.valor(prop) if seccion.tiene(prop) else null)
	if seccion.tiene(prop):
		return seccion.valor(prop)
	return _defecto(prop)


## Sin historial (lo llaman los comandos). El valor por defecto quita la línea, como Godot. Los
## RECURSO reciben una ruta_res ("" quita la propiedad).
func poner(prop: StringName, v: Variant) -> void:
	var c := campo(prop)
	v = _coaccionar(c, v)
	if MapaDoc.iguales(valor(prop), v):
		return
	if c != null and c.tipo == CampoEvento.Tipo.RECURSO:
		var r := str(v)
		if r.is_empty():
			seccion.quitar(prop)
		else:
			var id := mapa.doc.anadir_ext(_TIPO_EXT.get(c.tipo_recurso, "Resource"), r)
			seccion.poner(prop, TscnRef.ext(id))
	else:
		var d: Variant = _defecto(prop)
		if d != null and MapaDoc.iguales(v, d):
			seccion.quitar(prop)
		else:
			seccion.poner(prop, v)
	var m := mapa
	if m != null:
		m.evento_cambiado.emit(self, &"casilla" if prop == &"position" else prop)


## Los campos de la clase, en el orden del inspector (base: ninguno).
func campos() -> Array[CampoEvento]:
	var k: String = (get_script() as Script).resource_path
	if not _campos_cache.has(k):
		var lista: Array[CampoEvento] = _crear_campos()
		_campos_cache[k] = lista
	return _campos_cache[k]


# --- Públicos nuevos de 2A ---------------------------------------------------------------------

## El campo de una propiedad, o null.
func campo(prop: StringName) -> CampoEvento:
	for c: CampoEvento in campos():
		if c.prop == prop:
			return c
	return null


## Lo que se puede editar de este evento: todo, salvo en un nodo instanciado (solo la casilla).
func editable(prop: StringName) -> bool:
	return not instanciado or prop == &"position"


## Texto corto para listas y la barra de estado («PNJ Vecina (10, 11)»).
func descripcion() -> String:
	return "%s %s (%d, %d)" % [nombre_tipo(), nombre, casilla().x, casilla().y]


## «PNJ», «Warp», «Disparador»… (las subclases lo afinan).
func nombre_tipo() -> String:
	return String(clase)


## metadata/* del nodo (atributos personalizados, 8D): {clave sin «metadata/»: valor}.
func metadata() -> Dictionary:
	var r := {}
	for par: Array in seccion.propiedades:
		var clave: String = par[0]
		if clave.begins_with("metadata/"):
			r[clave.trim_prefix("metadata/")] = seccion.valor(clave)
	return r


## null = quitar. Sin historial (CmdPropiedad con prop &"metadata/<clave>").
func poner_metadata(clave: String, v: Variant) -> void:
	var k := "metadata/" + clave
	if v == null:
		if not seccion.tiene(k):
			return
		seccion.quitar(k)
	else:
		if seccion.tiene(k) and MapaDoc.iguales(seccion.valor(k), v):
			return
		seccion.poner(k, v)
	var m := mapa
	if m != null:
		m.evento_cambiado.emit(self, StringName(k))


## Vuelve a leer ruta y nombre de la sección (tras renombrar, pegar o reinsertar).
func actualizar_ruta() -> void:
	ruta = seccion.ruta()
	nombre = seccion.nombre()


# --- Para las subclases ----------------------------------------------------------------------------

## Los de la subclase (se llama una vez por clase).
func _crear_campos() -> Array[CampoEvento]:
	return [_campo_casilla()]


func _campo_casilla() -> CampoEvento:
	return CampoEvento.crear(&"position", "Casilla", CampoEvento.Tipo.CASILLA, Vector2.ZERO,
		"Esquina de arriba a la izquierda, en píxeles (casilla × 16).")


func _defecto(prop: StringName) -> Variant:
	var c := campo(prop)
	if c != null:
		return "" if c.tipo == CampoEvento.Tipo.RECURSO else c.defecto
	match prop:
		&"position":
			return Vector2.ZERO
		&"size":
			return Vector2i.ONE if clase == &"RpgCoordEvent" else null
	return null


## Al tipo del campo (un String para un StringName, un float entero para un int…).
func _coaccionar(c: CampoEvento, v: Variant) -> Variant:
	if c == null or v == null:
		return v
	match c.tipo:
		CampoEvento.Tipo.RECURSO, CampoEvento.Tipo.TEXTO, CampoEvento.Tipo.TEXTO_LARGO, CampoEvento.Tipo.ETIQUETA_PKS, \
				CampoEvento.Tipo.FLAG, CampoEvento.Tipo.VAR, CampoEvento.Tipo.MAPA:
			return str(v)
		CampoEvento.Tipo.ENTERO, CampoEvento.Tipo.ENUM:
			return int(v)
		CampoEvento.Tipo.REAL:
			return float(v)
		CampoEvento.Tipo.BOOL:
			return bool(v)
	match typeof(c.defecto):
		TYPE_STRING_NAME:
			return StringName(str(v))
		TYPE_VECTOR2I:
			return Vector2i(v) if v is Vector2 or v is Vector2i else v
		TYPE_VECTOR2:
			return Vector2(v) if v is Vector2 or v is Vector2i else v
	return v


func _ruta_recurso(v: Variant) -> String:
	if v is TscnRef and (v as TscnRef).clase == &"ExtResource" and mapa != null:
		var ext := mapa.doc.ext((v as TscnRef).id)
		return ext.atributo("path") if ext != null else ""
	return ""
