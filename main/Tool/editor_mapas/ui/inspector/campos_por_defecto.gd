extends RefCounted
## Campos de cada clase de evento para el inspector cuando el EventoDoc aún no da los suyos
## (EventoDoc.campos() de la base devuelve []; las subclases de 2A — ObjetoDoc, WarpDoc,
## DisparadorDoc, JugadorDoc — los traen). Son las propiedades exactas del motor de la tabla de
## CONTRATOS.md 8.1, con sus valores por defecto de addons/nova_rpg/. En cuanto e.campos() no esté
## vacío, el inspector usa los de 2A y esto no se mira.

const C := CampoEvento.Tipo


static func de(e: EventoDoc) -> Array[CampoEvento]:
	var propios := e.campos()
	if not propios.is_empty():
		return propios
	var r: Array[CampoEvento] = []
	match e.clase:
		&"ObjectEvent":
			r.append(campo(&"graphics", "Sprite", C.RECURSO, null, "Sprite de overworld (RpgObjectGraphics)", [], "RpgObjectGraphics"))
			r.append(campo(&"movement_type", "Movimiento", C.ENUM, 8, "Tipo de movimiento (MOVEMENT_TYPE_*); da también la dirección inicial",
				ObjectEvent.MOVEMENT_TYPE_HINT.split(",")))
			r.append(campo(&"range_x", "Rango X", C.ENTERO, 0, "Casillas que se aleja al deambular", [], "", 0, 15))
			r.append(campo(&"range_y", "Rango Y", C.ENTERO, 0, "", [], "", 0, 15))
			r.append(campo(&"elevation", "Elevación", C.ENTERO, 3, "", [], "", 0, 15))
			r.append(campo(&"local_id", "Local id", C.ENTERO, 0, "Id del objeto en los scripts (applymovement, removeobject…)", [], "", 0, 255))
			r.append(campo(&"script_label", "Script", C.ETIQUETA_PKS, "", "Etiqueta del .pks del mapa que se ejecuta al hablarle"))
			r.append(campo(&"message", "Mensaje", C.TEXTO_LARGO, "", "Texto que dice si no tiene script"))
			r.append(campo(&"event_flag", "Flag", C.FLAG, "", "Si la flag está puesta, el objeto no aparece"))
			r.append(campo(&"trainer_type", "Te ve", C.ENUM, 0, "Entrenador que te ve: al frente o a los cuatro lados", ["Ninguno:0", "Al frente:1", "A todos lados:2", "Enterrado:3"]))
			r.append(campo(&"trainer_range", "Visión", C.ENTERO, 0, "Casillas que ve el entrenador", [], "", 0, 15))
			r.append(campo(&"trainer", "Entrenador", C.TEXTO, "", "TRAINER_X si no tiene script: lucha con las frases de su TrainerData"))
		&"RpgWarp":
			r.append(campo(&"id", "Id", C.TEXTO, &"door", "Nombre del warp (lo nombran target_warp de otros mapas)"))
			r.append(campo(&"kind", "Tipo", C.ENUM, 0, "", ["Puerta:0", "Flecha:1", "Paso:2", "Ninguno:3"]))
			r.append(campo(&"target_map", "Mapa destino", C.MAPA, ""))
			r.append(campo(&"target_warp", "Warp destino", C.WARP_DESTINO, &""))
			r.append(campo(&"enter_direction", "Entrar mirando", C.ENUM, 2, "", ["Ninguna:0", "Sur:1", "Norte:2", "Oeste:3", "Este:4"]))
			r.append(campo(&"exit_direction", "Salir mirando", C.ENUM, 1, "", ["Ninguna:0", "Sur:1", "Norte:2", "Oeste:3", "Este:4"]))
			r.append(campo(&"door_frames", "Puerta", C.RECURSO, null, "Hoja de la animación de la puerta", [], "Texture2D"))
			r.append(campo(&"door_column", "Columna", C.ENTERO, 0, "", [], "", 0, 64))
			r.append(campo(&"door_size", "Tamaño puerta", C.TAMANO, Vector2i(16, 16)))
			r.append(campo(&"door_offset", "Desfase puerta", C.TAMANO, Vector2i.ZERO, "", [], "", -256, 256))
			r.append(campo(&"door_frame_ticks", "Ticks", C.ENTERO, 4, "", [], "", 1, 60))
			r.append(campo(&"sound_open", "Sonido abrir", C.RECURSO, null, "", [], "AudioStream"))
			r.append(campo(&"sound_close", "Sonido cerrar", C.RECURSO, null, "", [], "AudioStream"))
			r.append(campo(&"fade_time", "Fundido", C.REAL, 0.25))
		&"RpgCoordEvent":
			r.append(campo(&"size", "Tamaño", C.TAMANO, Vector2i.ONE, "Casillas que cubre", [], "", 1, 255))
			r.append(campo(&"script_label", "Script", C.ETIQUETA_PKS, "", "Etiqueta que se ejecuta al pisarlo"))
			r.append(campo(&"trigger_var", "Variable", C.VAR, "", "Solo salta si esta variable vale…"))
			r.append(campo(&"trigger_value", "Valor", C.ENTERO, 0, "", [], "", -32768, 32767))
			r.append(campo(&"done_flag", "Flag hecho", C.FLAG, ""))
	return r


static func campo(prop: StringName, etiqueta: String, tipo: CampoEvento.Tipo, defecto: Variant, ayuda: String = "",
		opciones: Array = [], tipo_recurso: String = "", minimo: int = 0, maximo: int = 0) -> CampoEvento:
	var c := CampoEvento.new()
	c.prop = prop
	c.etiqueta = etiqueta
	c.tipo = tipo
	c.defecto = defecto
	c.ayuda = ayuda
	c.opciones = PackedStringArray(opciones)
	c.tipo_recurso = tipo_recurso
	c.minimo = minimo
	c.maximo = maximo
	return c
