class_name EventoDoc
extends RefCounted
## Un evento del mapa (ObjectEvent, PlayerAvatar, RpgWarp, RpgCoordEvent…) como sección [node] de
## la escena: se lee y se escribe en su texto, sin instanciar nada.
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 3.7 (base de 0E; 2A añade las subclases y campos).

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


## Crea el EventoDoc de la subclase que toque (ObjetoDoc, WarpDoc… desde la fase 2; antes, la base).
static func desde_seccion(m: MapaDoc, sec: TscnSeccion, cls: StringName) -> EventoDoc:
	var e := EventoDoc.new()
	e.mapa = m
	e.seccion = sec
	e.ruta = sec.ruta()
	e.nombre = sec.nombre()
	e.clase = cls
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


## El valor leído con TscnValor (TscnRef para los recursos); si no está, el por defecto del campo.
func valor(prop: StringName) -> Variant:
	if seccion.tiene(prop):
		return seccion.valor(prop)
	return _defecto(prop)


## Sin historial (lo llaman los comandos). El valor por defecto quita la línea, como Godot.
func poner(prop: StringName, v: Variant) -> void:
	if MapaDoc.iguales(valor(prop), v):
		return
	var d: Variant = _defecto(prop)
	if d != null and MapaDoc.iguales(v, d):
		seccion.quitar(prop)
	else:
		seccion.poner(prop, v)
	var m := mapa
	if m != null:
		m.evento_cambiado.emit(self, &"casilla" if prop == &"position" else prop)


func campos() -> Array[CampoEvento]:
	return []


func _defecto(prop: StringName) -> Variant:
	for c: CampoEvento in campos():
		if c.prop == prop:
			return c.defecto
	match prop:
		&"position":
			return Vector2.ZERO
		&"size":
			return Vector2i.ONE if clase == &"RpgCoordEvent" else null
	return null
