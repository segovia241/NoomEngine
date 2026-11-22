class_name ObjetoDoc
extends EventoDoc
## Un ObjectEvent (addons/nova_rpg/object_event.gd): PNJ, objeto, entrenador… y, hasta que llegue
## RpgBgEvent (fase 5, decisión 5), también los carteles y objetos ocultos de hoy, que son
## ObjectEvent sin gráfico (Variante.CARTEL / OCULTO).
##
## La dirección a la que mira no es una propiedad: sale del tipo de movimiento, como en el motor
## (ObjectEvent.initial_facing_direction). Para cambiarla se cambia movement_type con
## `movimiento_mirando(dir)` (FACE_DOWN, FACE_UP…).

enum Variante { PNJ, ENTRENADOR, OBJETO, CARTEL, OCULTO }

const SCRIPT := "res://addons/nova_rpg/object_event.gd"
const MOVIMIENTO_POR_DEFECTO := 8      # RpgConst.MOVEMENT_TYPE_FACE_DOWN (el del script)
## Dirección (RpgConst.DIR_*: 1 sur, 2 norte, 3 oeste, 4 este) → MOVEMENT_TYPE_FACE_*.
const _MIRAR := {1: 8, 2: 7, 3: 9, 4: 10}

static var _graficos: Dictionary = {}    # {ruta_abs@fecha: RpgObjectGraphics}


func nombre_tipo() -> String:
	match variante():
		Variante.ENTRENADOR: return "Entrenador"
		Variante.OBJETO: return "Objeto"
		Variante.CARTEL: return "Cartel"
		Variante.OCULTO: return "Objeto oculto"
	return "PNJ"


## Lo que parece por sus propiedades (para el icono y el nombre; no se guarda).
func variante() -> Variante:
	var g := str(valor(&"graphics"))
	if g.is_empty():
		return Variante.OCULTO if not str(valor(&"event_flag")).is_empty() and str(valor(&"message")).is_empty() else Variante.CARTEL
	if int(valor(&"trainer_type")) != 0:
		return Variante.ENTRENADOR
	if g.get_file().begins_with("item_ball") or g.get_file().begins_with("pokeball"):
		return Variante.OBJETO
	return Variante.PNJ


## Dirección inicial (RpgConst.DIR_*), como ObjectEvent.initial_facing_direction(movement_type).
func direccion() -> int:
	return ObjectEvent.initial_facing_direction(int(valor(&"movement_type")))


## MOVEMENT_TYPE_FACE_* para mirar a una dirección (1 sur, 2 norte, 3 oeste, 4 este).
static func movimiento_mirando(dir: int) -> int:
	return _MIRAR.get(dir, MOVIMIENTO_POR_DEFECTO)


## Nombres de los tipos de movimiento (índice = valor), los del inspector de Godot.
static func movimientos() -> PackedStringArray:
	return PackedStringArray(ObjectEvent.MOVEMENT_TYPE_HINT.split(","))


## Valor de un tipo de movimiento por su nombre («INVISIBLE»), o -1.
static func movimiento(nombre_mov: String) -> int:
	return movimientos().find(nombre_mov)


## Fotograma con el que se dibuja en el lienzo, como ObjectEvent._editor_preview:
## {"textura": Texture2D, "region": Rect2, "voltear": bool, "desplazamiento": Vector2 (respecto a
## la esquina de la casilla)} o {} si no tiene gráfico (o no se puede leer).
func sprite() -> Dictionary:
	var m := mapa
	var g := str(valor(&"graphics"))
	if m == null or g.is_empty():
		return {}
	var gr := grafico(m.proyecto, g)
	if gr == null or gr.texture == null:
		return {}
	var dir := direccion()
	var image := 0
	var flip := false
	if not gr.inanimate:
		var anim: Array = RpgAnims.STANDARD[ObjectEvent.FACE_ANIM_NUMS[dir]][0]
		image = anim[0]
		flip = anim[2]
	var r: Array = gr.frame_region(image, flip)
	return {"textura": gr.texture, "region": r[0], "voltear": r[1],
		"desplazamiento": Vector2(8 - gr.frame_size.x / 2, 16 - gr.frame_size.y)}


## Un RpgObjectGraphics (.tres) leído como texto (sin load(): las rutas son las del proyecto), con
## su textura de ProyectoMapas.textura. Caché por ruta y fecha. null si no se puede leer.
static func grafico(proyecto: ProyectoMapas, ruta_res: String) -> RpgObjectGraphics:
	if proyecto == null or ruta_res.is_empty():
		return null
	var ruta_abs := proyecto.a_abs(ruta_res)
	if not FileAccess.file_exists(ruta_abs):
		return null
	var clave := ruta_abs + "@" + str(FileAccess.get_modified_time(ruta_abs))
	if _graficos.has(clave):
		return _graficos[clave]
	var doc := TscnDocumento.leer(ruta_abs)
	var res: TscnSeccion = null
	for s in doc.secciones:
		if s.cabecera == "resource":
			res = s
	if not doc.error.is_empty() or res == null:
		return null
	var gr := RpgObjectGraphics.new()
	var t: Variant = res.valor("texture")
	if t is TscnRef and (t as TscnRef).clase == &"ExtResource":
		var ext := doc.ext((t as TscnRef).id)
		if ext != null:
			gr.texture = proyecto.textura(ext.atributo("path"))
	var fs: Variant = res.valor("frame_size")
	if fs is Vector2i:
		gr.frame_size = fs
	var fm: Variant = res.valor("frame_map")
	if fm is PackedInt32Array or fm is Array:
		gr.frame_map = PackedInt32Array(fm)
	var em: Variant = res.valor("east_frame_map")
	if em is Dictionary:
		gr.east_frame_map = em
	gr.anim_table = int(res.valor("anim_table", RpgObjectGraphics.AnimTable.STANDARD)) as RpgObjectGraphics.AnimTable
	gr.inanimate = bool(res.valor("inanimate", false))
	_graficos[clave] = gr
	return gr



func _crear_campos() -> Array[CampoEvento]:
	var g := CampoEvento.crear(&"graphics", "Gráfico", CampoEvento.Tipo.RECURSO, null,
		"Sprite del mapa (RpgObjectGraphics de data/characters/). Sin gráfico no se ve (carteles y objetos ocultos).")
	g.tipo_recurso = "RpgObjectGraphics"
	return [
		_campo_casilla(),
		g,
		CampoEvento.crear(&"movement_type", "Movimiento", CampoEvento.Tipo.ENUM, MOVIMIENTO_POR_DEFECTO,
			"Tipo de movimiento de pokeemerald; también fija hacia dónde mira (FACE_DOWN, FACE_UP…).").con_opciones(movimientos()),
		CampoEvento.crear(&"range_x", "Rango X", CampoEvento.Tipo.ENTERO, 0, "Casillas que se aleja a los lados al deambular.").con_rango(0, 15),
		CampoEvento.crear(&"range_y", "Rango Y", CampoEvento.Tipo.ENTERO, 0, "Casillas que se aleja arriba y abajo al deambular.").con_rango(0, 15),
		CampoEvento.crear(&"elevation", "Elevación", CampoEvento.Tipo.ENTERO, 3, "Altura (0–15), como la de los permisos.").con_rango(0, 15),
		CampoEvento.crear(&"local_id", "Local id", CampoEvento.Tipo.ENTERO, 0,
			"Número del objeto en el mapa para los scripts (applymovement, removeobject). 0 = sin número.").con_rango(0, 255),
		CampoEvento.crear(&"script_label", "Script", CampoEvento.Tipo.ETIQUETA_PKS, "",
			"Etiqueta del .pks del mapa (script_file) o «res://x.pks:Etiqueta». Manda sobre el mensaje."),
		CampoEvento.crear(&"message", "Mensaje", CampoEvento.Tipo.TEXTO_LARGO, "", "Lo que dice al hablarle si no tiene script."),
		CampoEvento.crear(&"event_flag", "Flag", CampoEvento.Tipo.FLAG, "", "Con este flag puesto no sale en el mapa (FLAG_HIDE_*)."),
		CampoEvento.crear(&"trainer_type", "Tipo de entrenador", CampoEvento.Tipo.ENUM, 0, "").con_opciones(
			PackedStringArray(["Ninguno:0", "Normal:1", "Enterrado:3"])).en_grupo("Entrenador"),
		CampoEvento.crear(&"trainer_range", "Rango de visión", CampoEvento.Tipo.ENTERO, 0,
			"Casillas que ve delante (entrenadores).").con_rango(0, 15).en_grupo("Entrenador"),
	]
