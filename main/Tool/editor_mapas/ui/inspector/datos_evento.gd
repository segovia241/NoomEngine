extends RefCounted
## Lecturas de un EventoDoc que comparten la capa de eventos del lienzo y el inspector (paquete 2B):
## su tipo para la lista (como las pestañas de Porymap), la ruta de un recurso, su sprite de
## overworld y la dirección a la que mira. Sin estado.

const Graficos := preload("res://main/Tool/editor_mapas/ui/inspector/graficos_overworld.gd")

## Tipos de la lista, en su orden: [id, título, letra del icono, color del icono].
const TIPOS: Array = [
	[&"jugador", "Jugador", "J", Color(0.95, 0.95, 0.95)],
	[&"objeto", "Objetos", "O", Color(0.35, 0.6, 1.0)],
	[&"warp", "Warps", "W", Color(0.7, 0.4, 1.0)],
	[&"disparador", "Disparadores", "D", Color(0.35, 0.85, 0.45)],
	[&"cartel", "Carteles", "C", Color(1.0, 0.75, 0.25)],
	[&"oculto", "Objetos ocultos", "?", Color(0.3, 0.85, 0.85)],
	[&"curacion", "Puntos de curación", "+", Color(1.0, 0.45, 0.65)],
	[&"otro", "Otros", "·", Color(0.6, 0.6, 0.6)],
]
## Clase del motor que crea cada tipo con el botón +, para crear_pedido (las de la fase 5 son de 5B/5C).
const CLASE_DE_TIPO: Dictionary = {&"objeto": &"ObjectEvent", &"warp": &"RpgWarp",
	&"disparador": &"RpgCoordEvent", &"cartel": &"RpgBgEvent", &"oculto": &"RpgBgEvent",
	&"curacion": &"RpgHealLocation"}


## Tipo de la lista: un ObjectEvent sin sprite e invisible con mensaje o script es un cartel (los de
## map_test y emerald_town, hasta que 5B traiga RpgBgEvent); sin sprite y visible, un objeto sin gráfico.
static func tipo_de(e: EventoDoc) -> StringName:
	match e.clase:
		&"PlayerAvatar":
			return &"jugador"
		&"RpgWarp":
			return &"warp"
		&"RpgCoordEvent":
			return &"disparador"
		&"RpgHealLocation":
			return &"curacion"
		&"RpgBgEvent":
			return &"oculto" if e.seccion != null and e.seccion.tiene("item") else &"cartel"
		&"ObjectEvent":
			if ruta_recurso(e, &"graphics").is_empty() and _entero(e.valor(&"movement_type"), 8) == Graficos.MOVIMIENTO_INVISIBLE:
				return &"cartel"
			return &"objeto"
	return &"otro"


static func info_tipo(tipo: StringName) -> Array:
	for t: Array in TIPOS:
		if t[0] == tipo:
			return t
	return TIPOS[TIPOS.size() - 1]


## ruta_res de un recurso del evento: vale tanto si el valor es un TscnRef (ext_resource) como si ya
## es una ruta (por si 2A los da como CabeceraDoc, en ruta_res). «» si no hay o es un sub_resource.
static func ruta_recurso(e: EventoDoc, prop: StringName) -> String:
	var v: Variant = e.valor(prop)
	if v is String or v is StringName:
		return str(v)
	if v is TscnRef and (v as TscnRef).clase == &"ExtResource" and e.mapa != null and e.mapa.doc != null:
		var ext := e.mapa.doc.ext((v as TscnRef).id)
		if ext != null:
			return ext.atributo("path")
	return ""


## El sprite del evento (o null): su «graphics» (ObjectEvent y PlayerAvatar).
static func grafico_de(e: EventoDoc) -> RpgObjectGraphics:
	if e.mapa == null or not e.clase in [&"ObjectEvent", &"PlayerAvatar"]:
		return null
	return Graficos.leer(e.mapa.proyecto, ruta_recurso(e, &"graphics"))


## A dónde mira en el editor: la dirección inicial de su movement_type (como ObjectEvent).
static func direccion_de(e: EventoDoc) -> int:
	if e.clase == &"PlayerAvatar":
		return Graficos.SUR
	return Graficos.direccion_de_movimiento(_entero(e.valor(&"movement_type"), 8))


## Destino de un warp: [ruta_res del mapa, id del warp].
static func destino_warp(e: EventoDoc) -> Array:
	if e.clase != &"RpgWarp":
		return ["", &""]
	var m: Variant = e.valor(&"target_map")
	var w: Variant = e.valor(&"target_warp")
	return [str(m) if m != null else "", StringName(str(w)) if w != null else &""]


static func _entero(v: Variant, defecto: int) -> int:
	if v is int:
		return v
	if v is float:
		return int(v)
	return defecto
