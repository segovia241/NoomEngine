extends Node
## Pestaña «Datos» de Nova (docs/NOVA_DATOS.md): editar los datos del juego sin el inspector de Godot.
## Sobre un proyecto pequeño en NovaTemp.dir() con los datos de la plantilla:
##   - Entrenadores: formato del equipo de Showdown ida y vuelta, abrir y guardar sin cambios deja el
##     archivo igual, cambiar todo (nombre, clase, sprite, equipo, IA, dificultad, premio, música,
##     frases, dobles), crear uno nuevo y que Godot lo cargue como TrainerData.
##   - Encuentros: huecos y probabilidades de B2W2, activar y quitar tipos, tasas, guardar sin
##     cambios igual, tabla nueva, ponerla en un mapa (todo el año y por estación) y buscar especies.
##   - Objetos: nombre, precio, descripción, icono, efecto y parámetros; objeto nuevo.
##   - Tiendas: los bloques mart de los .pks (leer, cambiar sin tocar el resto, compilar, nueva).
##   - Regalos: los givemon de los scripts (especie, nivel y objeto).
##   godot --headless --path . res://tests/test_nova_datos.tscn
var fails := 0
var base := ""
var proj := ""


func check(c: bool, label: String) -> void:
	print(("  OK   " if c else "  FAIL ") + label)
	if not c:
		fails += 1


func _ready() -> void:
	base = NovaTemp.dir().path_join("nova_datos_%d" % Time.get_ticks_usec())
	proj = base.path_join("juego")
	_crear_proyecto()
	NovaProject.path_project = proj

	var tool: DatosTool = load("res://main/Tool/datos/Datos.tscn").instantiate()
	add_child(tool)
	await get_tree().process_frame
	check(tool.proyecto != null and tool.proyecto.raiz_abs == proj, "abre el proyecto de NovaProject")

	await _entrenadores(tool)
	await _encuentros(tool)
	await _objetos(tool)
	await _tiendas(tool)
	await _regalos(tool)

	OS.execute("rm", ["-rf", base])
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if fails == 0 else "FALLA", fails])
	get_tree().quit(0 if fails == 0 else 1)


## Un proyecto con lo justo de la plantilla: datos, sprites de entrenador e iconos y scripts.
func _crear_proyecto() -> void:
	DirAccess.make_dir_recursive_absolute(proj)
	var f := FileAccess.open(proj.path_join("project.godot"), FileAccess.WRITE)
	f.store_string("config_version=5\n\n[application]\n\nconfig/name=\"Datos\"\n")
	f.close()
	var plantilla := ProjectSettings.globalize_path("res://_templates/project_base")
	DirAccess.make_dir_recursive_absolute(proj.path_join("addons"))
	OS.execute("cp", ["-r", ProjectSettings.globalize_path("res://addons/nova_rpg"), proj.path_join("addons/")])
	for d in ["data/trainers", "data/music", "data/encounters", "data/items", "graphics/items", "graphics/battle/trainers/front", "scripts",
			"scenes/maps", "data/tilesets", "graphics/tilesets", "addons/nova_rpg"]:
		DirAccess.make_dir_recursive_absolute(proj.path_join(d).get_base_dir())
		if d != "addons/nova_rpg":
			OS.execute("cp", ["-r", plantilla.path_join(d), proj.path_join(d).get_base_dir()])
	OS.execute("cp", [plantilla.path_join("data/trainer_classes.json"), proj.path_join("data/")])


func _texto(ruta: String) -> String:
	return FileAccess.get_file_as_string(ruta)


func _entrenadores(tool: DatosTool) -> void:
	print("Entrenadores")
	# Defectos iguales a los del script.
	var td := TrainerData.new()
	var bien := true
	for k: String in EntrenadorDoc.DEFECTOS:
		if td.get(k) != EntrenadorDoc.DEFECTOS[k]:
			bien = false
			print("    defecto distinto: ", k)
	check(bien, "EntrenadorDoc.DEFECTOS = TrainerData.new()")

	# Equipo de Showdown: ida y vuelta.
	var equipo_teo := (load("res://_templates/project_base/data/trainers/joven_teo.tres") as TrainerData).team
	check(EquipoShowdown.escribir(EquipoShowdown.leer(equipo_teo)) == equipo_teo, "equipo de Showdown ida y vuelta")
	var raro := "Nemo (Lillipup) (F) @ Oran Berry\nAbility: Pickup\nLevel: 7\nShiny: Yes\nIVs: 0 Atk\nJolly Nature\n- Tackle\n- Bite"
	var leido := EquipoShowdown.leer(raro)
	check(leido.size() == 1 and leido[0]["mote"] == "Nemo" and leido[0]["especie"] == "Lillipup" and leido[0]["genero"] == "F"
		and leido[0]["objeto"] == "Oran Berry" and leido[0]["habilidad"] == "Pickup" and leido[0]["nivel"] == 7
		and leido[0]["naturaleza"] == "Jolly" and leido[0]["movimientos"] == ["Tackle", "Bite"] and leido[0]["extra"].size() == 2,
		"lee mote, género, objeto, habilidad, nivel, naturaleza, movimientos y extras")
	check(EquipoShowdown.escribir(leido) == raro, "y lo vuelve a escribir igual")

	var sec: SeccionEntrenadores = tool.seccion("Entrenadores")
	check(sec != null and sec.lista.item_count == 2, "lista los 2 entrenadores de la plantilla (%d)" % (sec.lista.item_count if sec else -1))
	var ruta_teo := proj.path_join("data/trainers/joven_teo.tres")
	var antes := _texto(ruta_teo)
	sec.seleccionar("joven_teo")
	await get_tree().process_frame
	check(sec.formulario.get_child_count() > 10, "formulario de Joven Teo (%d filas)" % sec.formulario.get_child_count())
	check(sec.guardar_todo() == 0 and _texto(ruta_teo) == antes, "guardar sin cambios deja el archivo igual")

	# Cambiar de todo desde el documento (lo mismo que hacen los campos).
	var d: EntrenadorDoc = sec.doc_actual()
	d.poner("trainer_name", "Teodoro")
	d.poner("class_id", "youngster")
	d.poner("sprite", "youngster")
	var eq := d.equipo()
	eq[0]["objeto"] = "Oran Berry"
	eq[0]["habilidad"] = "Run Away"
	eq[0]["naturaleza"] = "Adamant"
	var p := EquipoShowdown.vacio()
	p["especie"] = "Lillipup"
	p["nivel"] = 9
	p["movimientos"] = ["Tackle", "Leer", "Bite", "Take Down"]
	eq.append(p)
	d.poner_equipo(eq)
	d.poner("difficulty", 255)
	d.poner("ai_flags", 1 | 2 | 4)
	d.poner("base_money", 20)
	d.poner("double_battle", true)
	d.poner("intro_text", "¡Te he visto!\n¡Luchemos!")
	d.poner("lose_text", "¡Vaya!")
	d.poner("after_text", "Entrenaré más.")
	check(d.premio() == 9 * 20 * 4, "premio = nivel del último × base × 4 (%d)" % d.premio())
	check(d.modificado(), "queda modificado")
	check(sec.guardar_todo() == 0, "guarda")
	var t: TrainerData = ResourceLoader.load(ruta_teo, "", ResourceLoader.CACHE_MODE_IGNORE)
	check(t != null and t.trainer_name == "Teodoro" and t.class_id == "youngster" and t.sprite == "youngster", "Godot lo carga: nombre, clase y sprite")
	check(t != null and t.team.contains("Patrat @ Oran Berry") and t.team.contains("Ability: Run Away") and t.team.contains("Adamant Nature")
		and t.team.contains("Lillipup\nLevel: 9\n- Tackle\n- Leer\n- Bite\n- Take Down"), "equipo con objeto, habilidad, naturaleza y 4 movimientos")
	check(t != null and t.difficulty == 255 and t.ai_flags == 7 and t.double_battle and t.base_money == 20, "dificultad, IA, dobles y dinero")
	check(t != null and t.intro_text == "¡Te he visto!\n¡Luchemos!" and t.lose_text == "¡Vaya!" and t.after_text == "Entrenaré más.", "las tres frases")
	check(t != null and t.effective_format() == TrainerData.DOUBLE_FORMAT and t.battle_team().contains("IVs: 31 HP / 31 Atk"), "combate doble con los IV de su dificultad")
	check(t != null and t.prize() == 9 * 20 * 4, "TrainerData.prize igual que en Nova")

	# Música: un ExtResource a data/music del proyecto; y quitarla limpia el ext_resource.
	d.poner_musica("battle_music", "res://data/music/battle_trainer.tres")
	sec.guardar_todo()
	var texto := _texto(ruta_teo)
	check(texto.contains("path=\"res://data/music/battle_trainer.tres\"") and texto.contains("battle_music = ExtResource("), "pone la música de combate")
	d.poner_musica("battle_music", "")
	sec.guardar_todo()
	check(not _texto(ruta_teo).contains("battle_trainer.tres"), "y la quita")

	# Nuevo entrenador.
	sec.nuevo("Líder Prueba")
	check(sec.actual == "lider_prueba", "nuevo con id normalizado (%s)" % sec.actual)
	var nuevo: EntrenadorDoc = sec.doc_actual()
	nuevo.poner("trainer_class", "Líder")
	sec.guardar_todo()
	var ruta_nuevo := proj.path_join("data/trainers/%s.tres" % sec.actual)
	var tn: TrainerData = ResourceLoader.load(ruta_nuevo, "", ResourceLoader.CACHE_MODE_IGNORE) if FileAccess.file_exists(ruta_nuevo) else null
	check(tn != null and tn.trainer_class == "Líder" and not tn.team.is_empty(), "el nuevo se guarda y Godot lo carga")
	check(sec.lista.item_count == 3, "y sale en la lista (%d)" % sec.lista.item_count)
	sec.nuevo(sec.actual)
	check(sec.estado.text.contains("Ya existe"), "no deja crear uno que ya existe")


func _encuentros(tool: DatosTool) -> void:
	print("Encuentros")
	var sec: SeccionEncuentros = tool.seccion("Encuentros")
	check(sec != null and sec.lista.item_count == 2, "lista las 2 tablas de la plantilla")
	check(sec.mapas != null and sec.mapas.es_mapa("res://scenes/maps/route_1.tscn"), "ve los mapas del proyecto (%d)" % sec.mapas.mapas.size())
	var ruta := proj.path_join("data/encounters/route_1.tres")
	var antes := _texto(ruta)
	sec.seleccionar("route_1")
	await get_tree().process_frame
	var d: EncuentrosDoc = sec.doc_actual()
	check(d.huecos("grass").size() == 12 and d.huecos("surf").size() == 5 and d.huecos("fishing").size() == 5, "12 huecos de hierba, 5 de surf y 5 de pesca")
	check(d.huecos("grass")[0] == {"species": "pidove", "min": 2, "max": 2} and d.tasa("fishing") == 50, "lee especie, niveles y tasa")
	check(EncuentrosDoc.probabilidades("grass") == EncounterTable.ODDS_12 and EncuentrosDoc.probabilidades("rippling_fishing") == EncounterTable.ODDS_FISHING, "probabilidades de B2W2")
	check(sec.guardar_todo() == 0 and _texto(ruta) == antes, "guardar sin cambios deja el archivo igual")
	var entrada := EncuentrosDoc.tablas_de_mapa(sec.mapas, "res://scenes/maps/route_1.tscn")
	check(entrada["base"] == "res://data/encounters/route_1.tres", "route_1.tscn usa route_1.tres")

	d.poner_hueco("grass", 0, {"species": "lillipup", "min": 3, "max": 5})
	d.poner_hueco("grass", 1, {"species": "patrat", "min": 9, "max": 4})
	d.quitar("rippling_fishing")
	d.poner_tasa("surf", 12)
	d.title = "Ruta 1 cambiada"
	sec.guardar_todo()
	var t: EncounterTable = ResourceLoader.load(ruta, "", ResourceLoader.CACHE_MODE_IGNORE)
	check(t != null and t.grass[0] == {"species": "lillipup", "min": 3, "max": 5} and t.grass[1]["max"] == 9, "Godot la carga con los huecos cambiados (máx ≥ mín)")
	check(t != null and not t.has("rippling_fishing") and t.rippling_fishing.is_empty() and t.rate("surf") == 12 and t.title == "Ruta 1 cambiada", "tipo quitado, tasa y título")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var sale := t.pick("grass", rng) if t != null else {}
	check(not sale.is_empty() and int(sale["level"]) >= 2, "y el juego saca Pokémon de ella (%s)" % [sale])

	# Tabla nueva, de cueva (hierba), en un mapa y por estación.
	sec.nuevo("Cueva Prueba")
	check(sec.actual == "cueva_prueba", "tabla nueva (%s)" % sec.actual)
	var n: EncuentrosDoc = sec.doc_actual()
	check(n.huecos("grass").size() == 12 and n.tasa("grass") > 0, "con 12 huecos de hierba")
	n.activar("surf", 5)
	for i in 12:
		n.poner_hueco("grass", i, {"species": "woobat", "min": 10, "max": 12})
	n.poner_hueco("surf", 0, {"species": "frillish", "min": 20, "max": 25})
	check(sec.guardar_todo() == 0, "se guarda")
	var tn: EncounterTable = ResourceLoader.load(proj.path_join("data/encounters/cueva_prueba.tres"), "", ResourceLoader.CACHE_MODE_IGNORE)
	check(tn != null and tn.has("grass") and tn.has("surf") and tn.surf.size() == 5 and tn.grass[11]["species"] == "woobat", "Godot carga la tabla nueva")
	check(EncuentrosDoc.asignar_a_mapa(sec.mapas, "res://scenes/maps/route_1.tscn", "res://data/encounters/cueva_prueba.tres", 3) == OK, "la pone en invierno en route_1")
	entrada = EncuentrosDoc.tablas_de_mapa(sec.mapas, "res://scenes/maps/route_1.tscn")
	check(entrada["base"] == "res://data/encounters/route_1.tres" and entrada["estaciones"][3] == "res://data/encounters/cueva_prueba.tres"
		and entrada["estaciones"][0] == "res://data/encounters/route_1.tres", "invierno con la nueva, el resto con la de siempre (%s)" % [entrada])
	var escena := _texto(proj.path_join("scenes/maps/route_1.tscn"))
	check(escena.contains("season_encounter_tables = Array[ExtResource("), "en la escena: season_encounter_tables")
	var encontrados := EncuentrosDoc.buscar_especie(sec.mapas, "woobat")
	check(encontrados.size() == 12 and encontrados[0]["mapa"] == "res://scenes/maps/route_1.tscn", "buscar especie: woobat en route_1 (%d)" % encontrados.size())
	check(EncuentrosDoc.asignar_a_mapa(sec.mapas, "res://scenes/maps/route_1.tscn", "", 3) == OK
		and not _texto(proj.path_join("scenes/maps/route_1.tscn")).contains("season_encounter_tables"), "quitarla de invierno deja el mapa sin tablas por estación")
	check(EncuentrosDoc.asignar_a_mapa(sec.mapas, "res://scenes/maps/route_1.tscn", "res://data/encounters/cueva_prueba.tres") == OK
		and EncuentrosDoc.tablas_de_mapa(sec.mapas, "res://scenes/maps/route_1.tscn")["base"] == "res://data/encounters/cueva_prueba.tres", "y como tabla de todo el año")


func _objetos(tool: DatosTool) -> void:
	print("Objetos")
	var it := GameItem.new()
	var bien := true
	for k: String in ObjetoJuegoDoc.DEFECTOS:
		if not TscnValor.iguales(it.get(k), ObjetoJuegoDoc.DEFECTOS[k]):
			bien = false
			print("    defecto distinto: ", k)
	check(bien, "ObjetoJuegoDoc.DEFECTOS = GameItem.new()")
	var sec: SeccionObjetos = tool.seccion("Objetos")
	check(sec.lista.item_count > 700, "lista los objetos de la plantilla (%d)" % sec.lista.item_count)
	var ruta := proj.path_join("data/items/potion.tres")
	var antes := _texto(ruta)
	sec.seleccionar("potion")
	await get_tree().process_frame
	check(sec.guardar_todo() == 0 and _texto(ruta) == antes, "guardar sin cambios deja el archivo igual")
	var d: ObjetoJuegoDoc = sec.doc_actual()
	check(d.textura() != null, "icono por defecto de graphics/items")
	d.poner("name", "Poción Mejor")
	d.poner("price", 350)
	d.poner("description", "Cura 30 PS.\nDe prueba.")
	check(d.poner_parametros_texto("{\"amount\": 30}") == "", "parámetros del efecto en JSON")
	check(d.poner_parametros_texto("{roto") != "", "y avisa si el JSON está mal")
	d.poner_parametros_texto("{\"amount\": 30}")
	sec.guardar_todo()
	var g: GameItem = ResourceLoader.load(ruta, "", ResourceLoader.CACHE_MODE_IGNORE)
	check(g != null and g.name == "Poción Mejor" and g.price == 350 and g.description == "Cura 30 PS.\nDe prueba.", "Godot lo carga: nombre, precio y descripción")
	check(g != null and g.effect == &"heal_hp" and g.effect_params == {"amount": 30} and typeof(g.effect_params["amount"]) == TYPE_INT, "efecto y parámetros (enteros)")
	# Icono propio (solo en el texto: Nova no tiene las rutas res:// del proyecto para cargarlo).
	d.poner_icono("res://graphics/items/superpotion.png")
	sec.guardar_todo()
	check(_texto(ruta).contains("path=\"res://graphics/items/superpotion.png\"") and _texto(ruta).contains("icon = ExtResource("), "icono propio")
	d.poner_icono("")
	sec.guardar_todo()
	check(not _texto(ruta).contains("superpotion"), "y quitarlo vuelve al de graphics/items")
	var efectos := ObjetoJuegoDoc.efectos_conocidos(tool.proyecto)
	check(efectos.has("heal_hp") and efectos.has("poke_ball") and efectos.has("repel"), "efectos existentes para el desplegable (%d)" % efectos.size())
	sec.nuevo("Baya Nova")
	check(sec.actual == "bayanova", "objeto nuevo (%s)" % sec.actual)
	var n: ObjetoJuegoDoc = sec.doc_actual()
	n.poner("pocket", 5)
	n.poner("price", 80)
	n.poner("effect", "heal_hp")
	n.poner_parametros_texto("{\"amount\": 10}")
	sec.guardar_todo()
	var gn: GameItem = ResourceLoader.load(proj.path_join("data/items/bayanova.tres"), "", ResourceLoader.CACHE_MODE_IGNORE)
	check(gn != null and gn.id == &"bayanova" and gn.name == "Baya Nova" and gn.pocket == 5 and gn.price == 80 and gn.effect == &"heal_hp", "Godot carga el objeto nuevo")


func _tiendas(tool: DatosTool) -> void:
	print("Tiendas")
	var sec: SeccionTiendas = tool.seccion("Tiendas")
	# Los objetos cambiaron en la sección de objetos: vuelve a abrir el proyecto en esta sección.
	sec.usar_proyecto(tool.proyecto)
	var ids := sec._ids()
	check(ids.has("map_test:MapTest_Mart") and ids.has("emerald_town:EmeraldTown_Mart"), "las tiendas de los .pks (%s)" % [ids])
	var ruta := proj.path_join("scripts/maps/map_test.pks")
	var antes := _texto(ruta)
	sec.seleccionar("map_test:MapTest_Mart")
	await get_tree().process_frame
	var t: TiendaDoc = sec.doc_actual()
	check(t.objetos.size() == 7 and t.objetos[0] == "pokeball" and t.objetos[2] == "potion", "lee sus objetos (%s)" % [t.objetos])
	check(sec._lista_obj.item_count == 7 and sec._lista_obj.get_item_text(2).contains("Poción Mejor") and sec._lista_obj.get_item_text(2).contains("350"), "con nombre y precio del objeto")
	check(sec.guardar_todo() == 0 and _texto(ruta) == antes, "sin cambios no toca el script")
	sec.anadir_objeto(t, "bayanova")
	t.objetos.remove_at(1)
	sec.guardar_todo()
	var texto := _texto(ruta)
	check(texto.contains("    ITEM_POKE_BALL\n    ITEM_POTION\n") and texto.contains("    ITEM_BAYANOVA\n    ITEM_NONE\n}"), "guarda el bloque mart (conserva ITEM_POKE_BALL)")
	check(texto.count("\n") == antes.count("\n") and texto.count("mart ") == antes.count("mart "), "y nada más del script")
	var prog := PksProgram.from_source(texto, "res://scripts/maps/map_test.pks")
	check(prog != null and prog.error.is_empty() and prog.mart("MapTest_Mart").size() == 7 and prog.mart("MapTest_Mart")[-1] == "ITEM_BAYANOVA", "el script compila y pokemart ve la tienda nueva")
	var releida: TiendaDoc = TiendaDoc.listar(tool.proyecto).filter(func(x: TiendaDoc) -> bool: return x.nombre == "MapTest_Mart")[0]
	check(releida.objetos.size() == 7 and releida.objetos[-1] == "bayanova" and not releida.objetos.has("greatball"), "se vuelve a leer igual")
	sec._scripts.select(0)
	var script_nuevo := String(sec._scripts.get_item_metadata(0))
	sec.nuevo("Tienda_Nueva")
	var tn: TiendaDoc = sec.doc_actual()
	check(tn != null and tn.nombre == "Tienda_Nueva" and tn.error.is_empty(), "tienda nueva")
	sec.anadir_objeto(tn, "potion")
	sec.guardar_todo()
	check(_texto(tool.proyecto.a_abs(script_nuevo)).contains("mart Tienda_Nueva {\n    ITEM_POTION\n    ITEM_NONE\n}"), "se añade al final de %s" % script_nuevo.get_file())
	sec.nuevo("Tienda_Nueva")
	check(sec.estado.text.contains("Ya hay"), "no deja dos con el mismo nombre")


func _regalos(tool: DatosTool) -> void:
	print("Regalos")
	var sec: SeccionRegalos = tool.seccion("Regalos")
	var ids := sec._ids()
	var eevee := ""
	for id in ids:
		if (sec.docs[id] as RegaloDoc).especie == "eevee":
			eevee = id
	check(not eevee.is_empty(), "encuentra el givemon de Eevee (%s)" % [ids])
	if eevee.is_empty():
		return
	sec.seleccionar(eevee)
	await get_tree().process_frame
	var r: RegaloDoc = sec.doc_actual()
	check(r.nivel == 5 and r.objeto.is_empty(), "nivel 5, sin objeto")
	r.especie = "snivy"
	r.nivel = 7
	r.objeto = "oranberry"
	sec.guardar_todo()
	var texto := _texto(proj.path_join("scripts/maps/map_test.pks"))
	check(texto.contains("            givemon(SPECIES_SNIVY, 7, ITEM_ORANBERRY)\n"), "cambia la llamada givemon en su línea")
	check(not texto.contains("SPECIES_EEVEE, 5"), "y ya no está la de antes")
