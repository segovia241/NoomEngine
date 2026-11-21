extends Node
## Editor de mapas, fase 0D (proyecto): en un proyecto nuevo desde la plantilla, ProyectoMapas
## encuentra los mapas (los de scenes/maps/ y los que extienden RpgMap por class_name, por ruta o
## por herencia de escena) y no las escenas que no son mapas; ClasesProyecto sigue la cadena de
## extends; IndiceMapas (data/mapas/indice.json) se lee y escribe; la migración de los
## map_entity / layout_entity antiguos; y que EscenasProtegidas y las herramientas de tools/
## (build_town_maps.gd, build_map_test.gd y escribir_escena_nueva del convertidor de pokeemerald)
## no reescriben una escena que ya existe.
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_modelo_proyecto.tscn

const MAPAS_PLANTILLA := ["emerald_mart", "emerald_pokecenter", "emerald_town", "map_test", "pokecenter", "route_1"]

var failures := 0
var _base := ""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_modelo_proyecto_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "ProyectoMapas") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		var proj := manager.project_path
		_escribir_extras(proj)
		_probar_descubrir(proj)
		_probar_indice(proj)
		_probar_migracion(proj)
		_probar_escenas_protegidas(proj)
		_probar_herramientas(proj)
	_terminar()


func _terminar() -> void:
	_borrar_carpeta(_base)
	check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


# --- Escenas y scripts extra del proyecto temporal ------------------------------------------

func _escribir(proj: String, rel: String, texto: String) -> void:
	var r := proj.path_join(rel)
	DirAccess.make_dir_recursive_absolute(r.get_base_dir())
	var f := FileAccess.open(r, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func _escena(script_res: String, nombre: String, tipo: String = "Node2D") -> String:
	return ("[gd_scene format=3]\n\n[ext_resource type=\"Script\" path=\"%s\" id=\"1_a\"]\n\n" +
		"[node name=\"%s\" type=\"%s\"]\nscript = ExtResource(\"1_a\")\n\n" +
		"[node name=\"Hijo\" type=\"Node2D\" parent=\".\"]\n") % [script_res, nombre, tipo]


func _escribir_extras(proj: String) -> void:
	# Cadena: hijo.gd --class_name--> MiMapaBase --ruta relativa--> map_test.gd --class_name--> RpgMap
	_escribir(proj, "scripts/maps/mi_mapa_base.gd",
		"@tool\nclass_name MiMapaBase extends \"map_test.gd\" # comentario\n\nfunc _x() -> void:\n\tpass\n")
	_escribir(proj, "scripts/maps/hijo.gd", "# un mapa propio\n@tool\nextends MiMapaBase\n\nclass Interna extends Node:\n\tpass\n")
	_escribir(proj, "scripts/otros/no_mapa.gd", "extends Node2D\nclass_name NoEsMapa\n")
	_escribir(proj, "scripts/otros/mi_vecino.gd", "extends ObjectEvent\n")
	_escribir(proj, "scenes/extra/mapa_propio.tscn", _escena("res://scripts/maps/hijo.gd", "MapaPropio"))
	_escribir(proj, "scenes/extra/no_mapa.tscn", _escena("res://scripts/otros/no_mapa.gd", "NoMapa"))
	_escribir(proj, "scenes/extra/sin_script.tscn",
		"[gd_scene format=3]\n\n[node name=\"Suelto\" type=\"Node2D\"]\n")
	# Escena heredada de un mapa (raíz con instance=): también es un mapa
	_escribir(proj, "scenes/extra/heredado.tscn",
		"[gd_scene format=3]\n\n[ext_resource type=\"PackedScene\" path=\"res://scenes/maps/route_1.tscn\" id=\"1_b\"]\n\n" +
		"[node name=\"Heredado\" instance=ExtResource(\"1_b\")]\nposition = Vector2(0, 0)\n")
	# Un mapa dentro de addons/ (excluida) y otro en una carpeta con .gdignore: no se toman
	_escribir(proj, "addons/mio/mapa_addon.tscn", _escena("res://addons/nova_rpg/rpg_map.gd", "MapaAddon"))
	_escribir(proj, "ignorada/.gdignore", "")
	_escribir(proj, "ignorada/mapa_ignorado.tscn", _escena("res://addons/nova_rpg/rpg_map.gd", "MapaIgnorado"))
	# Una sección
	_escribir(proj, "data/locations/ruta_uno.tres",
		"[gd_resource type=\"Resource\" script_class=\"location_entity\" format=3]\n\n" +
		"[ext_resource type=\"Script\" path=\"res://addons/NovaTest/location_entity.gd\" id=\"1_l\"]\n\n" +
		"[resource]\nscript = ExtResource(\"1_l\")\nlocation_name = \"RUTA_1\"\n")


# --- Descubrir y clases ---------------------------------------------------------------------

func _probar_descubrir(proj: String) -> void:
	print("-- descubrir mapas")
	var avisos := [0]
	var p := ProyectoMapas.abrir(proj)
	check(p.error.is_empty(), "abrir sin error (%s)" % p.error)
	check(p.raiz_abs == proj.simplify_path(), "raiz_abs")
	var rutas := PackedStringArray()
	for e in p.mapas:
		rutas.append(e.ruta_res)
	print("     mapas: ", ", ".join(rutas))
	for m in MAPAS_PLANTILLA:
		check(rutas.has("res://scenes/maps/%s.tscn" % m), "encuentra %s" % m)
	check(rutas.has("res://scenes/extra/mapa_propio.tscn"), "encuentra un mapa con script propio (cadena class_name + ruta relativa)")
	check(rutas.has("res://scenes/extra/heredado.tscn"), "encuentra una escena heredada de un mapa")
	check(rutas.size() == MAPAS_PLANTILLA.size() + 2, "solo esos mapas (%d)" % rutas.size())
	for no in ["res://scenes/extra/no_mapa.tscn", "res://scenes/extra/sin_script.tscn",
			"res://scenes/system/title_screen.tscn", "res://scenes/battle/battle_scene.tscn",
			"res://addons/mio/mapa_addon.tscn", "res://ignorada/mapa_ignorado.tscn"]:
		check(not rutas.has(no), "no toma %s" % no.get_file())
	check(not p.es_mapa("res://scenes/system/title_screen.tscn"), "es_mapa(title_screen) = false")
	check(p.es_mapa("res://scenes/maps/map_test.tscn"), "es_mapa(map_test) = true")

	var town := p.entrada("res://scenes/maps/emerald_town.tscn")
	check(town != null and town.nombre == "EmeraldTown" and town.archivo == "emerald_town", "entrada de emerald_town")
	var test := p.entrada("res://scenes/maps/map_test.tscn")
	check(test != null and test.script_raiz == "res://scripts/maps/map_test.gd" and test.clase_raiz == &"",
		"map_test: script propio sin class_name")
	var propio := p.entrada("res://scenes/extra/mapa_propio.tscn")
	check(propio != null and propio.clase_raiz == &"" and propio.nombre == "MapaPropio", "mapa propio")
	var heredado := p.entrada("res://scenes/extra/heredado.tscn")
	check(heredado != null and heredado.script_raiz == "res://scripts/maps/map_test.gd", "heredado: script de la base")
	check(p.entrada("res://scenes/extra/no_mapa.tscn") == null, "entrada de una no-mapa = null")
	check(town != null and town.grupo.is_empty() and town.estado == EntradaMapa.Estado.SIN_CARGAR, "sin grupo, sin cargar")

	# Caché y redescubrir: una escena nueva aparece, la misma entrada se conserva
	p.mapas_cambiados.connect(func() -> void: avisos[0] += 1)
	_escribir(proj, "scenes/extra/nuevo.tscn", _escena("res://addons/nova_rpg/rpg_map.gd", "Nuevo"))
	p.descubrir()
	check(avisos[0] == 1, "mapas_cambiados al descubrir")
	check(p.entrada("res://scenes/extra/nuevo.tscn") != null, "encuentra una escena nueva al redescubrir")
	var nuevo := p.entrada("res://scenes/extra/nuevo.tscn")
	check(nuevo != null and nuevo.clase_raiz == &"RpgMap", "clase_raiz RpgMap")
	check(p.entrada("res://scenes/maps/emerald_town.tscn") == town, "la entrada se conserva al redescubrir")
	DirAccess.remove_absolute(proj.path_join("scenes/extra/nuevo.tscn"))
	p.descubrir()
	check(p.entrada("res://scenes/extra/nuevo.tscn") == null, "desaparece al borrarla")

	print("-- rutas")
	check(p.a_abs("res://scenes/maps/map_test.tscn") == proj.path_join("scenes/maps/map_test.tscn"), "a_abs")
	check(p.a_res(proj.path_join("scenes/maps/map_test.tscn")) == "res://scenes/maps/map_test.tscn", "a_res")
	check(p.a_res("/otra/carpeta/x.tscn") == "", "a_res fuera del proyecto = «»")
	check(p.existe("res://scenes/maps") and p.existe("res://project.godot") and not p.existe("res://nada.tscn"), "existe")
	check(p.leer_texto("res://scripts/maps/hijo.gd").begins_with("# un mapa propio"), "leer_texto")
	check(p.leer_texto("res://nada.txt") == "", "leer_texto de lo que no existe = «»")
	var png := _primer_png(proj)
	var tex := p.textura(png)
	check(tex != null and tex.get_width() > 0, "textura %s" % png)
	check(p.textura(png) == tex, "textura con caché")
	check(p.textura("res://nada.png") == null, "textura de lo que no existe = null")

	print("-- clases")
	var c := p.clases
	check(c.class_name_de("res://addons/nova_rpg/rpg_map.gd") == &"RpgMap", "class_name_de(rpg_map)")
	check(c.class_name_de("res://scripts/maps/mi_mapa_base.gd") == &"MiMapaBase", "class_name y extends en la misma línea")
	check(c.padre_de("res://scripts/maps/map_test.gd") == "res://addons/nova_rpg/rpg_map.gd", "padre_de(map_test) por class_name")
	check(c.padre_de("res://scripts/maps/mi_mapa_base.gd") == "res://scripts/maps/map_test.gd", "padre_de por ruta relativa")
	check(c.padre_de("res://scripts/maps/hijo.gd") == "res://scripts/maps/mi_mapa_base.gd", "padre_de por class_name propio")
	check(c.padre_de("res://addons/nova_rpg/rpg_map.gd") == "", "padre_de de una nativa = «»")
	check(c.clase_motor("res://scripts/maps/hijo.gd") == &"RpgMap", "clase_motor(hijo) = RpgMap")
	check(c.clase_motor("res://addons/nova_rpg/player_avatar.gd") == &"PlayerAvatar", "clase_motor(player_avatar)")
	check(c.clase_motor("res://scripts/otros/mi_vecino.gd") == &"ObjectEvent", "clase_motor de un ObjectEvent propio")
	check(c.clase_motor("res://scripts/otros/no_mapa.gd") == &"", "clase_motor de un Node2D = «»")
	check(c.extiende("res://scripts/maps/hijo.gd", &"RpgMap"), "extiende(hijo, RpgMap)")
	check(c.extiende("res://scripts/maps/hijo.gd", &"Node2D") and c.extiende("res://scripts/maps/hijo.gd", &"Node"),
		"extiende(hijo, Node2D/Node) por la jerarquía nativa")
	check(not c.extiende("res://scripts/otros/no_mapa.gd", &"RpgMap"), "no_mapa no extiende RpgMap")
	check(not c.extiende("res://scripts/maps/hijo.gd", &"Control"), "hijo no extiende Control")
	check(c.extiende("res://addons/nova_rpg/player_avatar.gd", &"ObjectEvent"), "PlayerAvatar extiende ObjectEvent")
	# Caché por fecha: cambiar el extends cambia la respuesta
	OS.delay_msec(1100)
	_escribir(proj, "scripts/otros/no_mapa.gd", "extends RpgMap\nclass_name NoEsMapa\n")
	check(c.extiende("res://scripts/otros/no_mapa.gd", &"RpgMap"), "la caché se renueva al cambiar el archivo")
	_escribir(proj, "scripts/otros/no_mapa.gd", "extends Node2D\nclass_name NoEsMapa\n")
	OS.delay_msec(1100)
	_escribir(proj, "scripts/otros/no_mapa.gd", "extends Node2D\nclass_name NoEsMapa\n\n")
	c.vaciar_cache()
	check(not c.extiende("res://scripts/otros/no_mapa.gd", &"RpgMap"), "vaciar_cache")

	print("-- listas")
	var ts := p.tilesets()
	check(ts.has("res://data/tilesets/permissions.tres") and ts.has("res://data/tilesets/pokeemerald_general_petalburg.tres"),
		"tilesets (%d)" % ts.size())
	check(not ts.has("res://data/locations/ruta_uno.tres"), "tilesets: solo TileSet")
	check(p.scripts_pks().has("res://scripts/maps/map_test.pks"), "scripts_pks")
	check(p.tablas_encuentros().has("res://data/encounters/pueblo_prueba.tres"), "tablas_encuentros")
	check(p.pistas_musica().size() > 0 and p.pistas_musica()[0].begins_with("res://data/music/"), "pistas_musica")
	check(p.graficos_personajes().has("res://data/characters/player_normal.tres"), "graficos_personajes")
	check(p.secciones_disponibles() == PackedStringArray(["RUTA_1"]), "secciones_disponibles")


func _primer_png(proj: String) -> String:
	var carpeta := "graphics/tilesets/pokeemerald/general_petalburg"
	for f in DirAccess.get_files_at(proj.path_join(carpeta)):
		if f.ends_with(".png"):
			return "res://%s/%s" % [carpeta, f]
	return "res://nada.png"


# --- Índice ---------------------------------------------------------------------------------

func _probar_indice(proj: String) -> void:
	print("-- índice")
	var ruta := proj.path_join("data/mapas/indice.json")
	var p := ProyectoMapas.abrir(proj)
	var ind := p.indice
	check(ind.error.is_empty() and ind.grupos.is_empty() and ind.ruta_abs == ruta, "sin índice: vacío y sin error")
	var cambios := [0, 0]
	ind.cambiado.connect(func() -> void: cambios[0] += 1)
	p.indice_cambiado.connect(func() -> void: cambios[1] += 1)
	check(ind.crear_grupo("Pueblos") == OK, "crear_grupo")
	check(ind.crear_grupo("Interiores") == OK, "crear otro grupo")
	check(ind.crear_grupo("Pueblos") == ERR_ALREADY_EXISTS and not ind.error.is_empty(), "grupo repetido: ERR_ALREADY_EXISTS")
	check(ind.crear_grupo("Rutas", 0) == OK and ind.nombres_grupos() == PackedStringArray(["Rutas", "Pueblos", "Interiores"]),
		"crear_grupo en una posición")
	ind.poner_en_grupo("res://scenes/maps/map_test.tscn", "Pueblos")
	ind.poner_en_grupo("res://scenes/maps/emerald_town.tscn", "Pueblos")
	ind.poner_en_grupo("res://scenes/maps/route_1.tscn", "Pueblos", 0)
	ind.poner_en_grupo("res://scenes/maps/route_1.tscn", "Rutas")   # se mueve: como mucho en un grupo
	ind.poner_en_grupo("res://scenes/maps/pokecenter.tscn", "Interiores")
	check(ind.mapas_de("Pueblos") == PackedStringArray(["res://scenes/maps/map_test.tscn", "res://scenes/maps/emerald_town.tscn"]),
		"mapas_de en orden")
	check(ind.grupo_de("res://scenes/maps/route_1.tscn") == "Rutas", "un mapa en un solo grupo")
	check(ind.grupo_de("res://scenes/maps/emerald_mart.tscn") == "", "sin grupo = «»")
	ind.poner_seccion("res://scenes/maps/map_test.tscn", "PUEBLO_PRUEBA")
	check(ind.seccion_de("res://scenes/maps/map_test.tscn") == "PUEBLO_PRUEBA", "poner_seccion")
	check(p.entrada("res://scenes/maps/map_test.tscn").grupo == "Pueblos"
		and p.entrada("res://scenes/maps/map_test.tscn").seccion == "PUEBLO_PRUEBA", "la entrada sigue al índice")
	check(cambios[0] > 0 and cambios[1] == cambios[0], "señales cambiado e indice_cambiado")
	ind.mover_grupo("Rutas", 2)
	check(ind.nombres_grupos() == PackedStringArray(["Pueblos", "Interiores", "Rutas"]), "mover_grupo")
	check(ind.borrar_grupo("Interiores") == ERR_BUSY, "borrar un grupo con mapas: ERR_BUSY")
	check(ind.renombrar_grupo("Interiores", "Pueblos") == ERR_ALREADY_EXISTS, "renombrar a uno que existe")
	check(ind.renombrar_grupo("Nada", "X") == ERR_DOES_NOT_EXIST, "renombrar uno que no existe")
	check(ind.renombrar_grupo("Interiores", "Edificios") == OK and ind.grupo_de("res://scenes/maps/pokecenter.tscn") == "Edificios",
		"renombrar_grupo")
	check(ind.guardar() == OK, "guardar")
	check(FileAccess.file_exists(ruta) and not FileAccess.file_exists(ruta + ".tmp"), "data/mapas/indice.json creado (sin .tmp)")
	var texto := FileAccess.get_file_as_string(ruta)
	check(texto.ends_with("}\n") and texto.find("\"version\"") < texto.find("\"grupos\"")
		and texto.find("\"grupos\"") < texto.find("\"secciones\"") and texto.contains("\n\t\"grupos\""),
		"formato: claves en orden, tabuladores y salto final")
	check(texto.find("\"nombre\"") < texto.find("\"mapas\""), "formato: nombre antes que mapas")

	# Releer
	var otro := IndiceMapas.leer(ruta)
	check(otro.error.is_empty() and otro.version == 1, "releer sin error")
	check(otro.nombres_grupos() == ind.nombres_grupos() and otro.mapas_de("Pueblos") == ind.mapas_de("Pueblos")
		and otro.secciones == ind.secciones, "releer da lo mismo")
	check(ProyectoMapas.abrir(proj).entrada("res://scenes/maps/route_1.tscn").grupo == "Rutas", "abrir lee el índice")

	# Renombrar y quitar mapas; quitar sección
	ind.renombrar_mapa("res://scenes/maps/map_test.tscn", "res://scenes/maps/map_test2.tscn")
	check(ind.grupo_de("res://scenes/maps/map_test2.tscn") == "Pueblos" and ind.seccion_de("res://scenes/maps/map_test2.tscn") == "PUEBLO_PRUEBA"
		and ind.grupo_de("res://scenes/maps/map_test.tscn") == "", "renombrar_mapa")
	ind.renombrar_mapa("res://scenes/maps/map_test2.tscn", "res://scenes/maps/map_test.tscn")
	check(ind.mapas_de("Pueblos")[0] == "res://scenes/maps/map_test.tscn", "renombrar_mapa conserva el orden")
	ind.quitar_mapa("res://scenes/maps/pokecenter.tscn")
	check(ind.grupo_de("res://scenes/maps/pokecenter.tscn") == "" and ind.borrar_grupo("Edificios") == OK, "quitar_mapa y borrar el grupo vacío")
	ind.poner_seccion("res://scenes/maps/map_test.tscn", "")
	check(ind.seccion_de("res://scenes/maps/map_test.tscn") == "", "quitar sección")

	# Claves desconocidas, duplicados y JSON roto
	_escribir(proj, "data/mapas/indice.json", "{\"version\": 1, \"grupos\": [{\"nombre\": \"A\", \"mapas\": [\"res://x.tscn\"], \"color\": \"rojo\"}, " +
		"{\"nombre\": \"B\", \"mapas\": [\"res://x.tscn\", \"res://y.tscn\"]}], \"secciones\": {}, " +
		"\"generados\": {\"res://x.tscn\": \"tools/x.py\"}, \"otra\": [1, 2]}")
	var raro := IndiceMapas.leer(ruta)
	check(raro.error.is_empty() and raro.mapas_de("B") == PackedStringArray(["res://y.tscn"]), "un mapa repetido se queda en el primer grupo")
	check(raro.guardar() == OK, "guardar con claves desconocidas")
	var datos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	check(datos.has("generados") and datos.has("otra") and datos["grupos"][0].get("color", "") == "rojo",
		"conserva las claves desconocidas (también «generados»)")
	_escribir(proj, "data/mapas/indice.json", "{ esto no es json")
	var roto := ProyectoMapas.abrir(proj)
	check(not roto.indice.error.is_empty() and roto.indice.grupos.is_empty(), "JSON roto: error relleno, índice vacío")
	check(not roto.error.is_empty() and roto.mapas.size() > 0, "JSON roto: el proyecto se abre igual con el error")
	DirAccess.remove_absolute(ruta)


# --- Migración ------------------------------------------------------------------------------

const _MAPA := """[gd_resource type="Resource" script_class="map_entity" format=3]

[ext_resource type="Script" path="res://addons/NovaTest/map_entity.gd" id="1_m"]
%s
[resource]
script = ExtResource("1_m")
map_name = "%s"
%s"""


func _probar_migracion(proj: String) -> void:
	print("-- migración de map_entity / layout_entity")
	# Grupo y sección como recursos externos o internos; layout como externo
	_escribir(proj, "data/groups/rutas.tres",
		"[gd_resource type=\"Resource\" script_class=\"group_map_entity\" format=3]\n\n[resource]\ngroup_name = \"Rutas\"\n")
	_escribir(proj, "data/layouts/ruta1.tres",
		"[gd_resource type=\"Resource\" script_class=\"layout_entity\" format=3]\n\n[ext_resource type=\"Script\" path=\"res://addons/NovaTest/layout_entity.gd\" id=\"1_k\"]\n\n" +
		"[resource]\nscript = ExtResource(\"1_k\")\nlayout_name = \"ruta1\"\nsize_map = Vector2i(20, 20)\nscene_path = \"res://scenes/maps/route_1.tscn\"\n")
	_escribir(proj, "data/maps/ruta1.tres", _MAPA % [
		"[ext_resource type=\"Resource\" path=\"res://data/groups/rutas.tres\" id=\"2_g\"]\n" +
		"[ext_resource type=\"Resource\" path=\"res://data/locations/ruta_uno.tres\" id=\"3_l\"]\n" +
		"[ext_resource type=\"Resource\" path=\"res://data/layouts/ruta1.tres\" id=\"4_y\"]\n",
		"Ruta 1", "layout = ExtResource(\"4_y\")\ngroup = ExtResource(\"2_g\")\nlocation = ExtResource(\"3_l\")\n"])
	# Sin layout: por el nombre (archivo de la escena); grupo como sub_resource
	_escribir(proj, "data/maps/centro.tres", _MAPA % [
		"\n[sub_resource type=\"Resource\" id=\"Resource_g\"]\ngroup_name = \"Interiores\"\n",
		"pokecenter", "group = SubResource(\"Resource_g\")\n"])
	# Ya está en el índice: no se toca
	_escribir(proj, "data/maps/pueblo.tres", _MAPA % [
		"\n[sub_resource type=\"Resource\" id=\"Resource_g\"]\ngroup_name = \"Otro\"\n",
		"map_test", "group = SubResource(\"Resource_g\")\n"])
	# El de la plantilla (MAP_NAME, sin escena) y uno que no es map_entity: nada
	_escribir(proj, "data/maps/MAP_NAME.tres", _MAPA % ["", "MAP_NAME", ""])
	_escribir(proj, "data/maps/otra_cosa.tres", "[gd_resource type=\"Resource\" format=3]\n\n[resource]\nmap_name = \"route_1\"\ngroup_name = \"X\"\n")

	var p := ProyectoMapas.abrir(proj)
	p.indice.poner_en_grupo("res://scenes/maps/map_test.tscn", "Pueblos")
	var n := p.migrar_entidades_antiguas()
	check(n == 2, "coloca 2 mapas (%d)" % n)
	check(p.indice.grupo_de("res://scenes/maps/route_1.tscn") == "Rutas", "grupo por layout.scene_path (ExtResource)")
	check(p.indice.seccion_de("res://scenes/maps/route_1.tscn") == "RUTA_1", "sección por location_name")
	check(p.indice.grupo_de("res://scenes/maps/pokecenter.tscn") == "Interiores", "grupo por nombre (SubResource)")
	check(p.indice.grupo_de("res://scenes/maps/map_test.tscn") == "Pueblos", "no mueve un mapa que ya está en el índice")
	check(p.entrada("res://scenes/maps/route_1.tscn").grupo == "Rutas", "la entrada se actualiza")
	check(FileAccess.file_exists(proj.path_join("data/mapas/indice.json")), "guarda el índice")
	check(FileAccess.file_exists(proj.path_join("data/maps/ruta1.tres")) and FileAccess.file_exists(proj.path_join("data/layouts/ruta1.tres")),
		"no borra los .tres antiguos")
	var otra := ProyectoMapas.abrir(proj)
	check(otra.indice.grupo_de("res://scenes/maps/route_1.tscn") == "Rutas", "el índice guardado se relee")
	check(otra.migrar_entidades_antiguas() == 0, "una segunda vez no coloca nada")
	DirAccess.remove_absolute(proj.path_join("data/mapas/indice.json"))


# --- Escenas protegidas ---------------------------------------------------------------------

func _probar_escenas_protegidas(proj: String) -> void:
	print("-- escenas protegidas (decisión 6)")
	var town := proj.path_join("scenes/maps/emerald_town.tscn")
	var antes := FileAccess.get_file_as_string(town)
	check(not EscenasProtegidas.puede_escribir(town), "una .tscn que existe no se puede escribir")
	check(EscenasProtegidas.puede_escribir(proj.path_join("scenes/maps/nueva.tscn")), "una .tscn nueva sí")
	check(EscenasProtegidas.puede_escribir(proj.path_join("data/tilesets/permissions.tres")), "un .tres que existe sí")
	check(EscenasProtegidas.escribir_nueva(town, "roto") == ERR_ALREADY_EXISTS, "escribir_nueva sobre una existente: ERR_ALREADY_EXISTS")
	check(FileAccess.get_file_as_string(town) == antes, "la existente no cambia")
	var nueva := proj.path_join("scenes/nuevas/sub/nueva.tscn")
	check(EscenasProtegidas.escribir_nueva(nueva, "[gd_scene format=3]\n") == OK, "escribir_nueva crea la carpeta y la escena")
	check(FileAccess.get_file_as_string(nueva) == "[gd_scene format=3]\n" and not FileAccess.file_exists(nueva + ".tmp"), "contenido y sin .tmp")
	check(EscenasProtegidas.escribir_nueva(nueva, "otra") == ERR_ALREADY_EXISTS, "una segunda vez no la reescribe")


func _probar_herramientas(proj: String) -> void:
	print("-- herramientas de tools/ (no reescriben escenas existentes)")
	# build_town_maps.gd y build_map_test.gd: la copia a la plantilla salta las .tscn existentes
	var src := proj.path_join("_herr/src")
	var dst := proj.path_join("_herr/dst")
	_escribir(proj, "_herr/src/mapa.tscn", "[gd_scene format=3]\n; nuevo\n")
	_escribir(proj, "_herr/src/otro.tscn", "[gd_scene format=3]\n; otro nuevo\n")
	_escribir(proj, "_herr/src/ts.tres", "[gd_resource type=\"TileSet\" format=3]\n; nuevo\n")
	for herramienta in ["town", "map_test"]:
		_escribir(proj, "_herr/dst/mapa.tscn", "[gd_scene format=3]\n; a mano\n")
		_escribir(proj, "_herr/dst/ts.tres", "viejo")
		DirAccess.remove_absolute(dst.path_join("otro.tscn"))
		if herramienta == "town":
			load("res://tools/rpg/build_town_maps.gd")._copy_files(src, dst, ["mapa.tscn", "otro.tscn", "ts.tres"])
		else:
			load("res://tools/rpg/build_map_test.gd")._copy_dir(src, dst)
		check(FileAccess.get_file_as_string(dst.path_join("mapa.tscn")).ends_with("; a mano\n"), "%s: no reescribe la .tscn existente" % herramienta)
		check(FileAccess.get_file_as_string(dst.path_join("otro.tscn")).ends_with("; otro nuevo\n"), "%s: copia la .tscn nueva" % herramienta)
		check(FileAccess.get_file_as_string(dst.path_join("ts.tres")).ends_with("; nuevo\n"), "%s: el .tres se sigue copiando" % herramienta)

	# Convertidor de pokeemerald (Python): escribir_escena_nueva
	var tools_dir := ProjectSettings.globalize_path("res://tools/emerald")
	var town := proj.path_join("scenes/maps/emerald_town.tscn")
	var antes := FileAccess.get_file_as_string(town)
	var codigo := "import sys; sys.path.insert(0, sys.argv[1]); import convert_emerald_tileset as cv; " + \
		"print('R1', cv.escribir_escena_nueva(sys.argv[2], 'res://scenes/maps/emerald_town.tscn', 'roto')); " + \
		"print('R2', cv.escribir_escena_nueva(sys.argv[2], 'res://scenes/maps/nueva_py.tscn', '[gd_scene format=3]\\n'))"
	var salida: Array = []
	var code := OS.execute("timeout", ["60", "python3", "-c", codigo, tools_dir, proj], salida, true)
	var texto := "".join(salida)
	if code == 127 or texto.contains("No such file") and not texto.contains("R1"):
		print("  SALTADA sin python3 (%s)" % texto.strip_edges())
		return
	check(code == 0, "python3 termina bien (%d)" % code)
	check(texto.contains("ya existe, no se reescribe") and texto.contains("R1 None"), "escribir_escena_nueva: None si existe")
	check(FileAccess.get_file_as_string(town) == antes, "escribir_escena_nueva no toca la existente")
	check(texto.contains("R2 " + proj.path_join("scenes/maps/nueva_py.tscn")), "escribir_escena_nueva devuelve la ruta de la nueva")
	check(FileAccess.get_file_as_string(proj.path_join("scenes/maps/nueva_py.tscn")) == "[gd_scene format=3]\n", "y la escribe")


# --- Limpieza -------------------------------------------------------------------------------

func _borrar_carpeta(ruta: String) -> void:
	if not ruta.begins_with(OS.get_temp_dir()):
		push_error("Solo se borran carpetas temporales: " + ruta)
		return
	var d := DirAccess.open(ruta)
	if d == null:
		return
	d.include_hidden = true
	for sub in d.get_directories():
		_borrar_carpeta(ruta.path_join(sub))
	for f in d.get_files():
		DirAccess.remove_absolute(ruta.path_join(f))
	DirAccess.remove_absolute(ruta)
