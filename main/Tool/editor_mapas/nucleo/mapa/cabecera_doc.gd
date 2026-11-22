class_name CabeceraDoc
extends RefCounted
## La cabecera del mapa: propiedades de la raíz RpgMap y dos del Player (PlayerAvatar), leídas y
## escritas en la escena. Si una propiedad no está, vale lo del script (DEFECTOS); poner el valor
## por defecto quita la línea, como hace Godot.
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 3.5 (base de 0E; 3A añade la interfaz).

## Propiedades de RpgMap que edita la cabecera (nombres exactos de addons/nova_rpg/rpg_map.gd).
const PROPIEDADES: Array[StringName] = [
	&"map_name", &"name_icon", &"show_map_name", &"place_display", &"name_popup_scene",   # Lugar
	&"music", &"weather", &"weather_fade_time", &"environment",                  # Ambiente
	&"b2w2_camera", &"camera_settings", &"post_fx", &"post_fx_material",
	&"seasonal", &"season_textures", &"season_encounter_tables",
	&"script_file", &"map_scripts_label", &"encounter_table", &"wild_encounters", # Juego
	&"party_followers", &"start_menu_items", &"sound_effects", &"warm_distance",
	&"layer_priorities", &"rng_seed",
]
## De PlayerAvatar (nodo jugador del mapa).
const PROPIEDADES_JUGADOR: Array[StringName] = [&"map_allows_running", &"map_allows_cycling"]
## Las que son recursos: se leen y escriben como ruta_res (ext_resource).
const RECURSOS: Array[StringName] = [&"name_icon", &"name_popup_scene", &"music",
	&"camera_settings", &"post_fx_material", &"encounter_table"]
## Copiados de rpg_map.gd y player_avatar.gd (la prueba los compara con RpgMap.new() y PlayerAvatar.new()).
## Las listas van como Array (una constante no admite Packed*Array(...)); valor() las devuelve con
## su tipo: season_encounter_tables y start_menu_items PackedStringArray, layer_priorities PackedInt32Array.
const DEFECTOS: Dictionary = {
	&"map_name": "", &"name_icon": "", &"show_map_name": true, &"place_display": 1, &"name_popup_scene": "",
	&"music": "", &"weather": 0, &"weather_fade_time": 1.5, &"environment": "ground",
	&"b2w2_camera": true, &"camera_settings": "", &"post_fx": true, &"post_fx_material": "",
	&"seasonal": true, &"season_textures": {}, &"season_encounter_tables": [],
	&"script_file": "", &"map_scripts_label": "", &"encounter_table": "", &"wild_encounters": true,
	&"party_followers": true, &"start_menu_items": [], &"sound_effects": {},
	&"warm_distance": 6, &"layer_priorities": [3, 2, 1], &"rng_seed": 0,
	&"map_allows_running": true, &"map_allows_cycling": true,
}
## Tipo del ext_resource que se añade al poner un recurso.
const _TIPO_RECURSO: Dictionary = {
	&"name_icon": "Texture2D", &"name_popup_scene": "PackedScene", &"music": "Resource",
	&"camera_settings": "Resource", &"post_fx_material": "ShaderMaterial", &"encounter_table": "Resource",
}
const _SCRIPT_TABLA := "res://addons/nova_rpg/encounters/encounter_table.gd"

## Sin referencia fuerte al mapa (el MapaDoc ya tiene a su cabecera: así no hay ciclo).
var mapa: MapaDoc:
	get:
		return _mapa_ref.get_ref() as MapaDoc if _mapa_ref != null else null
	set(v):
		_mapa_ref = weakref(v) if v != null else null
var _mapa_ref: WeakRef


func valor(prop: StringName) -> Variant:
	var sec := _seccion(prop)
	if sec == null or not sec.tiene(prop):
		return _defecto(prop)
	var v: Variant = sec.valor(prop)
	if es_recurso(prop):
		return _ruta_de(v)
	if prop == &"season_encounter_tables":
		var rutas := PackedStringArray()
		if v is TscnArrayTipado:
			for e: Variant in (v as TscnArrayTipado).elementos:
				var r := _ruta_de(e)
				if not r.is_empty():
					rutas.append(r)
		return rutas
	return v


func poner(prop: StringName, v: Variant) -> void:
	var sec := _seccion(prop)
	if sec == null:
		push_error("CabeceraDoc: «%s» necesita un nodo que el mapa no tiene" % prop)
		return
	if MapaDoc.iguales(valor(prop), v):
		return    # sin cambios: no se marca la sección (deshacer deja el texto igual)
	if MapaDoc.iguales(v, _defecto(prop)):
		sec.quitar(prop)
	elif es_recurso(prop):
		var id := mapa.doc.anadir_ext(_TIPO_RECURSO[prop], str(v))
		sec.poner(prop, TscnRef.ext(id))
	elif prop == &"season_encounter_tables":
		var arr := TscnArrayTipado.new()
		var antes: Variant = sec.valor(prop) if sec.tiene(prop) else null
		if antes is TscnArrayTipado:
			arr.tipo = (antes as TscnArrayTipado).tipo
		else:
			arr.tipo = "ExtResource(\"%s\")" % mapa.doc.anadir_ext("Script", _SCRIPT_TABLA)
		for r: String in PackedStringArray(v):
			arr.elementos.append(TscnRef.ext(mapa.doc.anadir_ext("Resource", r)))
		sec.poner(prop, arr)
	else:
		sec.poner(prop, v)
	mapa.cabecera_cambiada.emit(prop)


func es_recurso(prop: StringName) -> bool:
	return prop in RECURSOS


## metadata/* de la raíz menos nova_* (atributos personalizados, 8D): {clave sin «metadata/»: valor}.
func metadata() -> Dictionary:
	var r := {}
	var raiz := mapa.doc.raiz()
	for par: Array in raiz.propiedades:
		var clave: String = par[0]
		if clave.begins_with("metadata/") and not clave.begins_with("metadata/nova_"):
			r[clave.trim_prefix("metadata/")] = raiz.valor(clave)
	return r


func poner_metadata(clave: String, v: Variant) -> void:
	var raiz := mapa.doc.raiz()
	var k := "metadata/" + clave
	if v == null:
		if not raiz.tiene(k):
			return
		raiz.quitar(k)
	else:
		if raiz.tiene(k) and MapaDoc.iguales(raiz.valor(k), v):
			return
		raiz.poner(k, v)
	mapa.cabecera_cambiada.emit(StringName(k))


func _seccion(prop: StringName) -> TscnSeccion:
	var m := mapa
	if m == null or m.doc == null:
		return null
	if prop in PROPIEDADES_JUGADOR:
		return m.jugador.seccion if m.jugador != null else null
	return m.doc.raiz()


func _defecto(prop: StringName) -> Variant:
	var d: Variant = DEFECTOS.get(prop)
	match prop:
		&"season_encounter_tables", &"start_menu_items":
			return PackedStringArray(d)
		&"layer_priorities":
			return PackedInt32Array(d)
	return d.duplicate() if d is Dictionary else d


## ExtResource → su ruta_res; lo demás (SubResource, null) → "".
func _ruta_de(v: Variant) -> String:
	if v is TscnRef and (v as TscnRef).clase == &"ExtResource":
		var ext := mapa.doc.ext((v as TscnRef).id)
		return ext.atributo("path") if ext != null else ""
	return ""
