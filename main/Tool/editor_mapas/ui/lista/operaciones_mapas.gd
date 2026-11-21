extends RefCounted
## Operaciones de la lista de mapas (paquete 1D): crear, duplicar, renombrar y borrar mapas y
## copiar los tiles de otro mapa (decisión 2: cada mapa con sus propios tiles).
##
## Las firmas son las de ProyectoMapas en CONTRATOS.md 8.5 (fase 4, 4B): cuando 4B las ponga en
## ProyectoMapas, este archivo se puede quitar y la pestaña llamará a las de allí. Mientras, vive
## aquí, sin class_name (solo lo usa la pestaña):
##   const OperacionesMapas := preload("res://main/Tool/editor_mapas/ui/lista/operaciones_mapas.gd")
##   var ops := OperacionesMapas.new(proyecto)
##   var ruta := ops.crear_mapa({"nombre": "ruta_2", "tileset": "res://data/tilesets/x.tres"})
##   if ruta.is_empty(): print(ops.error)
##
## Errores como en CONTRATOS.md 1.3: «error» con el mensaje para el usuario y un Error (o «»).
## Todo con rutas del proyecto (ProyectoMapas.a_abs / a_res); nada de load() de sus res://.

const SCRIPT_RPG_MAP := "res://addons/nova_rpg/rpg_map.gd"
const TILESET_PERMISOS := "res://data/tilesets/permissions.tres"
const CARPETA_MAPAS := "res://scenes/maps"
const CAPAS_NUEVAS: PackedStringArray = ["Bottom", "Middle", "Top"]
## Celda de Permissions de una casilla pasable a elevación 3 (fuente 0, atlas (colisión, elevación)).
const PERMISO_SUELO := Vector4i(0, 0, 3, 0)
const TAMANO_DEFECTO := Vector2i(20, 20)
const TAMANO_MAXIMO := 1024

var proyecto: ProyectoMapas
var error: String = ""
## true: borrar_mapa manda la escena a la papelera del sistema (OS.move_to_trash). Las pruebas lo
## ponen a false para no llenar la papelera del usuario con escenas temporales.
var usar_papelera: bool = true
## Mapas (ruta_res) que reescribió el último renombrar_mapa (los que lo nombraban).
var tocados: PackedStringArray = []


func _init(p: ProyectoMapas) -> void:
	proyecto = p


## Nombre de archivo a partir de lo que escribe el usuario: «Ruta 2» → «ruta_2». «» si no queda nada.
static func archivo_de(nombre: String) -> String:
	var t := nombre.strip_edges().to_lower().replace(" ", "_").replace("-", "_")
	var res := ""
	for ch in t:
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") or ch == "_":
			res += ch
	while res.contains("__"):
		res = res.replace("__", "_")
	return res.trim_prefix("_").trim_suffix("_")


## Nombre del nodo raíz para un archivo: «ruta_2» → «Ruta2».
static func nodo_de(archivo: String) -> String:
	var n := archivo.to_pascal_case()
	return n if not n.is_empty() else "Mapa"


## Los TileSet que sirven para pintar (sin el de permisos).
func tilesets_de_pintar() -> PackedStringArray:
	var res := PackedStringArray()
	for t in proyecto.tilesets():
		if t != TILESET_PERMISOS:
			res.append(t)
	return res


# --- Crear ------------------------------------------------------------------------------------

## opciones: {"nombre": String, "carpeta": String (res://), "grupo": String, "seccion": String,
##   "tileset": String, "tamano": Vector2i} (las de 8.5; «borde», «con_pks» y «con_jugador» aún no
## se usan). Escribe la escena con EscenasProtegidas.escribir_nueva (capas Bottom/Middle/Top con el
## tileset, Permissions toda pasable a elevación 3 y un nodo Objects), la mete en su grupo y su
## sección del índice y vuelve a descubrir. Devuelve la ruta_res o «» (con error).
func crear_mapa(opciones: Dictionary) -> String:
	error = ""
	var archivo := archivo_de(str(opciones.get("nombre", "")))
	if archivo.is_empty():
		error = "El mapa necesita un nombre (letras, números y «_»)."
		return ""
	var carpeta := str(opciones.get("carpeta", CARPETA_MAPAS)).strip_edges()
	if carpeta.is_empty():
		carpeta = CARPETA_MAPAS
	if not carpeta.begins_with("res://"):
		error = "La carpeta tiene que empezar por res://."
		return ""
	var tileset := str(opciones.get("tileset", ""))
	if tileset.is_empty() or not proyecto.existe(tileset):
		error = "Elige un tileset que exista."
		return ""
	var tam: Vector2i = opciones.get("tamano", TAMANO_DEFECTO)
	if tam.x < 1 or tam.y < 1 or tam.x > TAMANO_MAXIMO or tam.y > TAMANO_MAXIMO:
		error = "El tamaño tiene que estar entre 1 y %d casillas." % TAMANO_MAXIMO
		return ""
	var ruta := carpeta.trim_suffix("/").path_join(archivo + ".tscn")
	if proyecto.existe(ruta):
		error = "Ya existe %s." % ruta
		return ""
	var con_permisos := proyecto.existe(TILESET_PERMISOS)
	var err := EscenasProtegidas.escribir_nueva(proyecto.a_abs(ruta), _texto_mapa_nuevo(nodo_de(archivo), tileset, tam, con_permisos))
	if err != OK:
		error = "No se pudo escribir %s (%s)." % [ruta, error_string(err)]
		return ""
	if con_permisos:
		var m := MapaDoc.abrir(ruta, proyecto)
		if m.error.is_empty() and m.permisos != null:
			var celdas := {}
			for y in tam.y:
				for x in tam.x:
					celdas[Vector2i(x, y)] = PERMISO_SUELO
			m.poner_celdas(MapaDoc.PERMISOS, celdas)
			if m.guardar() != OK:
				error = "El mapa se creó, pero no se pudo rellenar la colisión: %s" % m.error
	_al_indice(ruta, str(opciones.get("grupo", "")), str(opciones.get("seccion", "")), -1)
	proyecto.descubrir()
	return ruta


func _texto_mapa_nuevo(nodo: String, tileset: String, tam: Vector2i, con_permisos: bool) -> String:
	var t := "[gd_scene format=3]\n\n"
	t += "[ext_resource type=\"Script\" path=%s id=\"1_mapa\"]\n" % TscnValor.escribir(SCRIPT_RPG_MAP)
	t += "[ext_resource type=\"TileSet\" path=%s id=\"2_tiles\"]\n" % TscnValor.escribir(tileset)
	if con_permisos:
		t += "[ext_resource type=\"TileSet\" path=%s id=\"3_permisos\"]\n" % TscnValor.escribir(TILESET_PERMISOS)
	t += "\n[node name=%s type=\"Node2D\"]\n" % TscnValor.escribir(nodo)
	t += "script = ExtResource(\"1_mapa\")\nmap_size = %s\n" % TscnValor.escribir(tam)
	for capa in CAPAS_NUEVAS:
		t += "\n[node name=\"%s\" type=\"TileMapLayer\" parent=\".\"]\ntile_set = ExtResource(\"2_tiles\")\n" % capa
	if con_permisos:
		t += "\n[node name=\"%s\" type=\"TileMapLayer\" parent=\".\"]\n" % MapaDoc.PERMISOS
		t += "modulate = Color(1, 1, 1, 0.5)\ntile_set = ExtResource(\"3_permisos\")\n"
	t += "\n[node name=\"Objects\" type=\"Node2D\" parent=\".\"]\n"
	return t


# --- Duplicar ---------------------------------------------------------------------------------

## Copia la escena con otro nombre de archivo en la misma carpeta: sin el uid de la cabecera (si
## no, Godot vería dos escenas con el mismo uid) y con la raíz renombrada. Queda justo debajo del
## original en su grupo y con su sección. Devuelve la ruta_res nueva o «».
func duplicar_mapa(ruta_res: String, nombre: String) -> String:
	error = ""
	var archivo := archivo_de(nombre)
	if archivo.is_empty():
		error = "El mapa necesita un nombre (letras, números y «_»)."
		return ""
	if not proyecto.existe(ruta_res):
		error = "No existe %s." % ruta_res
		return ""
	var nueva := ruta_res.get_base_dir().path_join(archivo + ".tscn")
	if proyecto.existe(nueva):
		error = "Ya existe %s." % nueva
		return ""
	var doc := TscnDocumento.leer(proyecto.a_abs(ruta_res))
	if not doc.error.is_empty() or doc.raiz() == null:
		error = "No se pudo leer %s: %s" % [ruta_res, doc.error]
		return ""
	doc.secciones[0].quitar_atributo("uid")
	doc.raiz().poner_atributo("name", nodo_de(archivo))
	var err := EscenasProtegidas.escribir_nueva(proyecto.a_abs(nueva), doc.texto())
	if err != OK:
		error = "No se pudo escribir %s (%s)." % [nueva, error_string(err)]
		return ""
	var indice := proyecto.indice
	var grupo := indice.grupo_de(ruta_res)
	var pos := indice.mapas_de(grupo).find(ruta_res) + 1 if not grupo.is_empty() else -1
	_al_indice(nueva, grupo, indice.seccion_de(ruta_res), pos)
	proyecto.descubrir()
	return nueva


# --- Renombrar --------------------------------------------------------------------------------

## Renombra el archivo (misma carpeta) y cambia la ruta en el índice y en los mapas que lo nombran
## (target_map de los warps, map de las conexiones, ext_resource de escenas instanciadas): quedan
## en «tocados». El nodo raíz no cambia. Los mapas abiertos con cambios sin guardar los debe
## guardar o descartar la pestaña antes (aquí se reescriben en disco).
func renombrar_mapa(ruta_res: String, nombre: String) -> Error:
	error = ""
	tocados = PackedStringArray()
	var archivo := archivo_de(nombre)
	if archivo.is_empty():
		error = "El mapa necesita un nombre (letras, números y «_»)."
		return ERR_INVALID_PARAMETER
	var nueva := ruta_res.get_base_dir().path_join(archivo + ".tscn")
	if nueva == ruta_res:
		return OK
	if not proyecto.existe(ruta_res):
		error = "No existe %s." % ruta_res
		return ERR_FILE_NOT_FOUND
	if proyecto.existe(nueva):
		error = "Ya existe %s." % nueva
		return ERR_ALREADY_EXISTS
	if DirAccess.rename_absolute(proyecto.a_abs(ruta_res), proyecto.a_abs(nueva)) != OK:
		error = "No se pudo renombrar %s." % ruta_res
		return ERR_FILE_CANT_WRITE
	var fallos := PackedStringArray()
	for e in proyecto.mapas:
		var r := nueva if e.ruta_res == ruta_res else e.ruta_res
		var doc := TscnDocumento.leer(proyecto.a_abs(r))
		if not doc.error.is_empty():
			continue
		if _cambiar_referencias(doc, ruta_res, nueva):
			if doc.guardar() == OK:
				tocados.append(r)
			else:
				fallos.append(r)
	proyecto.indice.renombrar_mapa(ruta_res, nueva)
	_guardar_indice()
	proyecto.descubrir()
	if not fallos.is_empty():
		error = "Renombrado, pero no se pudieron actualizar: %s" % ", ".join(fallos)
	return OK


## Mapas (ruta_res) que nombran a este (warps, conexiones, instancias). Para avisar al borrar.
func referencias(ruta_res: String) -> PackedStringArray:
	var res := PackedStringArray()
	for e in proyecto.mapas:
		if e.ruta_res == ruta_res:
			continue
		var doc := TscnDocumento.leer(proyecto.a_abs(e.ruta_res))
		if doc.error.is_empty() and _cambiar_referencias(doc, ruta_res, ""):
			res.append(e.ruta_res)
	return res


## Busca (y si nueva no es «», cambia) las referencias a vieja. true si hay alguna.
func _cambiar_referencias(doc: TscnDocumento, vieja: String, nueva: String) -> bool:
	var hay := false
	for s in doc.secciones:
		if s.cabecera == "ext_resource" and s.atributo("path") == vieja:
			hay = true
			if not nueva.is_empty():
				s.poner_atributo("path", nueva)
		if s.cabecera != "node" and s.cabecera != "sub_resource" and s.cabecera != "resource":
			continue
		for par in s.propiedades:
			var crudo: String = par[1]
			if not crudo.begins_with("\"") or not crudo.contains(vieja):
				continue
			var v: Variant = TscnValor.leer(crudo)
			if typeof(v) == TYPE_STRING and v == vieja:
				hay = true
				if not nueva.is_empty():
					s.poner(par[0], nueva)
	return hay


# --- Borrar -----------------------------------------------------------------------------------

## A la papelera del sistema (OS.move_to_trash; si usar_papelera es false, se borra) y fuera del
## índice. Las referencias de otros mapas no se tocan (se avisa antes con referencias()).
func borrar_mapa(ruta_res: String) -> Error:
	error = ""
	var abs_ruta := proyecto.a_abs(ruta_res)
	if not FileAccess.file_exists(abs_ruta):
		error = "No existe %s." % ruta_res
		return ERR_FILE_NOT_FOUND
	var err := OS.move_to_trash(abs_ruta) if usar_papelera else DirAccess.remove_absolute(abs_ruta)
	if err != OK:
		error = "No se pudo borrar %s (%s)." % [ruta_res, error_string(err)]
		return ERR_FILE_CANT_WRITE
	proyecto.indice.quitar_mapa(ruta_res)
	_guardar_indice()
	proyecto.descubrir()
	return OK


# --- Copiar tiles -----------------------------------------------------------------------------

## Comando que copia en «destino» las celdas de «origen» (mismas capas por ruta y Permissions),
## en la parte que tienen en común; las capas con otro tileset no se copian. Para deshacerlo con
## el historial: sesion.ejecutar(comando). null (y error) si no hay nada que copiar. Si el origen
## está abierto en la sesión, se pasa ese MapaDoc (con lo no guardado); si no, se lee del disco.
func copiar_tiles(destino: MapaDoc, origen_ruta: String, origen: MapaDoc = null) -> Comando:
	error = ""
	if destino == null:
		error = "No hay ningún mapa abierto."
		return null
	if origen_ruta == destino.ruta_res:
		error = "Elige otro mapa."
		return null
	if origen == null:
		origen = MapaDoc.abrir(origen_ruta, proyecto)
	if not origen.error.is_empty():
		error = "No se pudo abrir %s: %s" % [origen_ruta, origen.error]
		return null
	var comun := Vector2i(mini(destino.tamano.x, origen.tamano.x), mini(destino.tamano.y, origen.tamano.y))
	var comandos: Array[Comando] = []
	var saltadas := PackedStringArray()
	var capas: Array[CapaDoc] = destino.capas.duplicate()
	if destino.permisos != null:
		capas.append(destino.permisos)
	for c in capas:
		if c.instanciada:
			continue
		var o := origen.capa(c.ruta)
		if o == null:
			continue
		if o.tileset_ruta != c.tileset_ruta:
			saltadas.append(c.ruta)
			continue
		var celdas := {}
		for y in comun.y:
			for x in comun.x:
				var p := Vector2i(x, y)
				celdas[p] = o.celda(p)
		var cmd := CmdPintar.desde_mapa(destino, c.ruta, celdas, "Copiar tiles")
		if not cmd.vacio():
			comandos.append(cmd)
	if comandos.is_empty():
		error = "No hay tiles que copiar de %s%s." % [origen_ruta.get_file(),
			(" (otro tileset en: %s)" % ", ".join(saltadas)) if not saltadas.is_empty() else ""]
		return null
	if not saltadas.is_empty():
		error = "Sin copiar (otro tileset): %s." % ", ".join(saltadas)
	return CmdGrupo.de(comandos, "Copiar tiles de %s" % origen_ruta.get_file().get_basename())


# --- Privado ----------------------------------------------------------------------------------

func _al_indice(ruta: String, grupo: String, seccion: String, posicion: int) -> void:
	var indice := proyecto.indice
	if not grupo.is_empty():
		indice.poner_en_grupo(ruta, grupo, posicion)
	if not seccion.is_empty():
		indice.poner_seccion(ruta, seccion)
	if not grupo.is_empty() or not seccion.is_empty():
		_guardar_indice()


func _guardar_indice() -> void:
	if proyecto.indice.guardar() != OK and error.is_empty():
		error = proyecto.indice.error
