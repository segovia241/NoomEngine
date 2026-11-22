class_name WarpDoc
extends EventoDoc
## Un RpgWarp (addons/nova_rpg/rpg_warp.gd): la casilla que lleva a otro mapa (target_map) y a un
## warp de allí (target_warp, el `id` del de llegada).

const SCRIPT := "res://addons/nova_rpg/rpg_warp.gd"
## RpgWarp.Kind
const KIND: Array[String] = ["Puerta:0", "Felpudo con flecha:1", "Al pisar:2", "Solo de llegada:3"]
const DIRECCIONES: Array[String] = ["Ninguna:0", "Sur:1", "Norte:2", "Oeste:3", "Este:4"]


func nombre_tipo() -> String:
	return "Warp"


func destino() -> String:
	return str(valor(&"target_map"))


## Los id de los RpgWarp de un mapa (para el desplegable «Warp de destino»), en el orden de la
## escena. Lee el texto (sin abrir el mapa entero). Vacío si no se puede leer.
static func warps_de(proyecto: ProyectoMapas, ruta_mapa: String) -> PackedStringArray:
	var r := PackedStringArray()
	if proyecto == null or ruta_mapa.is_empty() or not proyecto.existe(ruta_mapa):
		return r
	var doc := TscnDocumento.leer(proyecto.a_abs(ruta_mapa))
	if not doc.error.is_empty():
		return r
	for sec in doc.nodos():
		var s: Variant = sec.valor("script") if sec.tiene("script") else null
		if not (s is TscnRef) or (s as TscnRef).clase != &"ExtResource":
			continue
		var ext := doc.ext((s as TscnRef).id)
		if ext == null:
			continue
		var ruta_script := ext.atributo("path")
		if ruta_script != SCRIPT and proyecto.clases.clase_motor(ruta_script) != &"RpgWarp":
			continue
		var id: Variant = sec.valor("id", &"door")
		r.append(str(id))
	return r


func _crear_campos() -> Array[CampoEvento]:
	var puerta := CampoEvento.crear(&"door_frames", "Hoja de la puerta", CampoEvento.Tipo.RECURSO, null,
		"Columnas = estilos de puerta, filas = fotogramas (0 cerrada … abierta).").en_grupo("Puerta")
	puerta.tipo_recurso = "Texture2D"
	var abrir := CampoEvento.crear(&"sound_open", "Sonido al abrir", CampoEvento.Tipo.RECURSO, null, "").en_grupo("Puerta")
	abrir.tipo_recurso = "AudioStream"
	var cerrar := CampoEvento.crear(&"sound_close", "Sonido al cerrar", CampoEvento.Tipo.RECURSO, null, "").en_grupo("Puerta")
	cerrar.tipo_recurso = "AudioStream"
	return [
		_campo_casilla(),
		CampoEvento.crear(&"id", "Id", CampoEvento.Tipo.NOMBRE, &"door", "Para que otros warps lleguen aquí (su target_warp)."),
		CampoEvento.crear(&"kind", "Tipo", CampoEvento.Tipo.ENUM, 0,
			"Puerta animada, felpudo (se pulsa la dirección encima), al pisar o solo de llegada.").con_opciones(PackedStringArray(KIND)),
		CampoEvento.crear(&"target_map", "Mapa de destino", CampoEvento.Tipo.MAPA, "", "Escena del mapa al que lleva."),
		CampoEvento.crear(&"target_warp", "Warp de destino", CampoEvento.Tipo.WARP_DESTINO, &"",
			"El id del warp de llegada en el mapa de destino."),
		CampoEvento.crear(&"enter_direction", "Dirección para entrar", CampoEvento.Tipo.ENUM, 2,
			"La que hay que pulsar para entrar.").con_opciones(PackedStringArray(DIRECCIONES)),
		CampoEvento.crear(&"exit_direction", "Dirección al salir", CampoEvento.Tipo.ENUM, 1,
			"Hacia dónde sale el jugador al llegar por aquí.").con_opciones(PackedStringArray(DIRECCIONES)),
		puerta,
		CampoEvento.crear(&"door_column", "Columna", CampoEvento.Tipo.ENTERO, 0, "Estilo de puerta de la hoja.").con_rango(0, 255).en_grupo("Puerta"),
		CampoEvento.crear(&"door_size", "Tamaño", CampoEvento.Tipo.TAMANO, Vector2i(16, 16), "Del fotograma, en píxeles.").en_grupo("Puerta"),
		CampoEvento.crear(&"door_offset", "Desplazamiento", CampoEvento.Tipo.CASILLA, Vector2i.ZERO,
			"Del dibujo de la puerta respecto a la casilla, en píxeles.").en_grupo("Puerta"),
		CampoEvento.crear(&"door_frame_ticks", "Ticks por fotograma", CampoEvento.Tipo.ENTERO, 4, "").con_rango(1, 60).en_grupo("Puerta"),
		abrir,
		cerrar,
		CampoEvento.crear(&"fade_time", "Fundido", CampoEvento.Tipo.REAL, 0.25, "Segundos del fundido a negro al salir y al llegar."),
	]
