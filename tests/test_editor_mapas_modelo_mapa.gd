extends Node
## Modelo de mapa del editor de mapas (paquete 0E; main/Tool/editor_mapas/nucleo/mapa/): en un
## proyecto nuevo abre las 6 escenas de la plantilla con MapaDoc y comprueba que guardar sin
## cambios no cambia nada; que en emerald_town las capas «Middle» y «Border/Middle» no se mezclan
## (capas por ruta), el borde deducido, los eventos, las conexiones y la cabecera; que pintar una
## casilla y guardar solo cambia el tile_map_data de esa capa (una línea), que deshacer deja el
## texto como estaba, los bloques, la colisión, ERR_BUSY y que Godot carga la escena guardada y
## RpgMap lee el tile pintado.
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_modelo_mapa.tscn

var failures := 0
var base := ""

const MAPAS := ["map_test", "route_1", "pokecenter", "emerald_town", "emerald_pokecenter", "emerald_mart"]
const TOWN := "res://scenes/maps/emerald_town.tscn"

const SONDA := """extends Node
func _ready() -> void:
	var map: RpgMap = load("%s").instantiate()
	map._collect_layers()
	var mid: TileMapLayer = map.get_node("Middle")
	var bmid: TileMapLayer = map.get_node("Border/Middle")
	var ok := map.graphic_layers.size() == 3 and not bmid in map.graphic_layers
	ok = ok and mid.get_cell_source_id(Vector2i(%d, %d)) == %d and mid.get_cell_atlas_coords(Vector2i(%d, %d)) == Vector2i(%d, %d)
	ok = ok and bmid.get_used_cells().size() == %d
	print("SONDA ", "OK" if ok else "FAIL", " ", mid.get_cell_atlas_coords(Vector2i(%d, %d)), " ", bmid.get_used_cells().size())
	map.free()
	get_tree().quit(0 if ok else 1)
"""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	base = OS.get_temp_dir().path_join("nova_editor_mapas_modelo_mapa_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "ModeloMapa") == OK, "proyecto creado")
	var proj := manager.project_path
	var proyecto := ProyectoMapas.abrir(proj)
	check(proyecto.error.is_empty(), "ProyectoMapas abierto")

	_sin_cambios(proyecto)
	_emerald_town(proyecto)
	_cabecera_y_defectos(proyecto)
	_pintar_y_guardar(proyecto, proj)
	_bloques(proyecto)
	_eventos(proyecto)
	_map_test(proyecto)
	_en_disco(proyecto)
	_terminar()


# --- Las 6 escenas: abrir y guardar sin cambios no toca nada ---------------------------------------

func _sin_cambios(proyecto: ProyectoMapas) -> void:
	for n: String in MAPAS:
		var ruta := "res://scenes/maps/%s.tscn" % n
		var antes := FileAccess.get_file_as_string(proyecto.a_abs(ruta))
		var m := MapaDoc.abrir(ruta, proyecto)
		check(m.error.is_empty(), "%s: abre sin error %s" % [n, m.error])
		check(m.tamano != Vector2i.ZERO, "%s: tamaño de map_size %s" % [n, m.tamano])
		check(m.guardar() == OK, "%s: guarda sin cambios" % n)
		check(FileAccess.get_file_as_string(proyecto.a_abs(ruta)) == antes, "%s: el archivo queda byte a byte igual" % n)


# --- emerald_town: capas por ruta, borde, eventos, conexiones --------------------------------------

func _emerald_town(proyecto: ProyectoMapas) -> void:
	var m := MapaDoc.abrir(TOWN, proyecto)
	check(m.error.is_empty(), "emerald_town abierto")
	check(m.clase_raiz != &"" and m.tamano == Vector2i(30, 26), "raíz %s, tamaño %s" % [m.clase_raiz, m.tamano])
	check(_rutas(m.capas) == ["Bottom", "Middle", "Top"], "capas del mapa = hijas directas sin Permissions: %s" % [_rutas(m.capas)])
	check(m.permisos != null and m.permisos.ruta == "Permissions" and m.permisos.es_permisos, "Permissions aparte")
	check(_rutas(m.capas_borde) == ["Border/Middle", "Border/Top"], "capas del borde: %s" % [_rutas(m.capas_borde)])
	var mid := m.capa("Middle")
	var bmid := m.capa("Border/Middle")
	check(mid != null and bmid != null and mid != bmid and mid.capa != bmid.capa, "«Middle» y «Border/Middle» son capas distintas")
	check(not mid.es_borde and bmid.es_borde, "solo «Border/Middle» es del borde")
	var dentro_mid := true
	for c: Vector2i in mid.usadas():
		dentro_mid = dentro_mid and m.dentro(c)
	var fuera_borde := true
	for c: Vector2i in bmid.usadas():
		fuera_borde = fuera_borde and not m.dentro(c)
	check(dentro_mid and mid.usadas().size() > 0, "las celdas de Middle están dentro del mapa (%d)" % mid.usadas().size())
	check(fuera_borde and bmid.usadas().size() > 0, "las de Border/Middle, todas fuera (%d)" % bmid.usadas().size())
	check(m.celda("Middle", Vector2i(-8, 0)) == CapaDoc.VACIA and m.celda("Border/Middle", Vector2i(-8, 0)) != CapaDoc.VACIA,
		"(-8, 0): vacía en Middle, con tile en Border/Middle")
	check(m.es_de_metatiles() and m.tileset_metatiles.ruta_res.ends_with("pokeemerald_general_petalburg.tres"), "tileset de metatiles")

	# Borde deducido (sin metadata/nova_borde): 2×2 con el patrón de GetBorderBlockAt.
	check(m.borde.origen == BordeDoc.Origen.DEDUCIDO, "borde deducido de las celdas (origen %d)" % m.borde.origen)
	check(m.borde.tam == Vector2i(2, 2) and m.borde.bloques.size() == 4 and not m.borde.bloques.has(-1), "4 bloques: %s" % m.borde.bloques)
	check(m.borde.margen == 8, "margen 8 (%d)" % m.borde.margen)
	var cat := m.tileset_metatiles.catalogo()
	var c_b := Vector2i(-3, 5)
	check(cat.celdas(m.borde.bloque_en(c_b))["Middle"] == m.celda("Border/Middle", c_b), "bloque_en cuadra con Border/Middle")
	check(not m.doc.raiz().tiene(BordeDoc.CLAVE), "sin metadata/nova_borde mientras no se edite")

	# Eventos: en Objects y Warps, sin el jugador; mensajes de varias líneas.
	check(m.eventos.size() == 9, "9 eventos (%d)" % m.eventos.size())
	check(m.jugador != null and m.jugador.clase == &"PlayerAvatar" and m.jugador.casilla() == Vector2i(13, 3), "jugador en (13, 3)")
	var vecina := m.evento_por_ruta("Objects/Vecina")
	check(vecina != null and vecina.clase == &"ObjectEvent" and vecina.casilla() == Vector2i(10, 11), "Vecina en (10, 11)")
	check(m.evento_en(Vector2i(10, 11)) == vecina, "evento_en encuentra a Vecina")
	check(m.evento_en(Vector2i(13, 3)) == m.jugador, "evento_en encuentra al jugador")
	var warp := m.evento_por_ruta("Warps/Warp_pc_door")
	check(warp != null and warp.clase == &"RpgWarp" and warp.script_ruta == "res://addons/nova_rpg/rpg_warp.gd", "warp con su script")
	var cartel := m.evento_por_ruta("Objects/Cartel")
	check(cartel != null and str(cartel.valor(&"message")).count("\n") == 2, "mensaje de tres líneas leído entero")
	check(m.eventos_en(Rect2i(0, 0, 30, 26)).size() == 10, "eventos_en todo el mapa (con el jugador)")
	check(not m.casilla_libre(Vector2i(10, 11)), "la casilla de Vecina no está libre")

	# Conexiones.
	check(m.conexiones.size() == 1, "una conexión")
	if m.conexiones.size() == 1:
		var cx := m.conexiones[0]
		check(cx.direccion == ConexionDoc.NORTE and cx.mapa == "res://scenes/maps/map_test.tscn" and cx.offset == -21 and cx.sub_id == "Resource_1",
			"conexión al norte con map_test, offset -21")
		check(cx.espejo() == {"direccion": ConexionDoc.SUR, "offset": 21}, "espejo: sur, +21")


# --- Cabecera: propiedades de RpgMap, defectos de los scripts --------------------------------------

func _cabecera_y_defectos(proyecto: ProyectoMapas) -> void:
	var rpg := RpgMap.new()
	var jug := PlayerAvatar.new()
	var mal: PackedStringArray = []
	for p: StringName in CabeceraDoc.PROPIEDADES + CabeceraDoc.PROPIEDADES_JUGADOR:
		var obj: Object = jug if p in CabeceraDoc.PROPIEDADES_JUGADOR else rpg
		var real: Variant = obj.get(p)
		var d: Variant = CabeceraDoc.DEFECTOS.get(p)
		if not CabeceraDoc.DEFECTOS.has(p):
			mal.append(String(p) + " (falta)")
		elif CabeceraDoc.RECURSOS.has(p) or p == &"season_encounter_tables":
			if not (real == null or (real is Array and real.is_empty())) or not (MapaDoc.iguales(d, "") or MapaDoc.iguales(d, [])):
				mal.append(String(p))
		elif not MapaDoc.iguales(real, d):
			mal.append("%s (%s ≠ %s)" % [p, real, d])
	rpg.free()
	jug.free()
	check(mal.is_empty(), "DEFECTOS = valores de RpgMap.new() y PlayerAvatar.new() %s" % [mal])

	var ruta_abs := proyecto.a_abs(TOWN)
	var antes := FileAccess.get_file_as_string(ruta_abs)
	var m := MapaDoc.abrir(TOWN, proyecto)
	var cab := m.cabecera
	check(cab.valor(&"map_name") == "Pueblo Esmeralda", "map_name leído")
	check(cab.valor(&"music") == "res://data/music/nuvema_town.tres", "music como ruta_res")
	check(cab.valor(&"encounter_table") == "res://data/encounters/pueblo_prueba.tres", "encounter_table como ruta_res")
	check(cab.valor(&"weather") == 0 and cab.valor(&"environment") == "ground", "sin línea: el valor por defecto")
	check(cab.valor(&"map_allows_running") == true, "map_allows_running del Player (por defecto)")
	check(cab.es_recurso(&"music") and not cab.es_recurso(&"weather"), "es_recurso")
	var vistas: Array[StringName] = []
	m.cabecera_cambiada.connect(func(p: StringName) -> void: vistas.append(p))
	cab.poner(&"weather", 3)
	check(m.doc.raiz().crudo("weather") == "3" and cab.valor(&"weather") == 3, "poner weather = 3 añade la línea")
	cab.poner(&"weather", 0)
	check(not m.doc.raiz().tiene("weather"), "volver al defecto quita la línea")
	cab.poner(&"map_allows_cycling", false)
	check(m.jugador.seccion.crudo("map_allows_cycling") == "false", "map_allows_cycling va al nodo Player")
	cab.poner(&"map_allows_cycling", true)
	check(vistas == [&"weather", &"weather", &"map_allows_cycling", &"map_allows_cycling"], "una señal por cambio %s" % [vistas])
	check(m.guardar() == OK and FileAccess.get_file_as_string(ruta_abs) == antes, "ida y vuelta: el archivo queda igual")
	cab.poner_metadata("autor", "Nova")
	check(cab.metadata() == {"autor": "Nova"}, "metadata personalizada")
	cab.poner_metadata("autor", null)
	check(cab.metadata().is_empty() and m.guardar() == OK and FileAccess.get_file_as_string(ruta_abs) == antes, "quitar metadata: igual que antes")


# --- Pintar 1 casilla y guardar: solo cambia el tile_map_data de esa capa ---------------------------

func _pintar_y_guardar(proyecto: ProyectoMapas, proj: String) -> void:
	var ruta_abs := proyecto.a_abs(TOWN)
	var antes := FileAccess.get_file_as_string(ruta_abs)
	var m := MapaDoc.abrir(TOWN, proyecto)
	var c := Vector2i(5, 5)
	var viejo := m.celda("Middle", c)
	var nuevo := Vector4i(0, 3, 7, 0)
	if nuevo == viejo:
		nuevo = Vector4i(0, 2, 7, 0)
	var senales: Array = []
	m.celdas_cambiadas.connect(func(capa: String, rect: Rect2i) -> void: senales.append([capa, rect]))
	var n_borde := m.capa("Border/Middle").usadas().size()
	m.poner_celdas("Middle", {c: nuevo})
	check(senales == [["Middle", Rect2i(c, Vector2i.ONE)]], "una señal celdas_cambiadas(Middle, 1×1) %s" % [senales])
	check(m.celda("Middle", c) == nuevo and m.celda("Border/Middle", c) == CapaDoc.VACIA, "pinta en Middle, no en Border/Middle")
	check(m.capa("Middle").cambiada() and not m.capa("Border/Middle").cambiada() and not m.capa("Top").cambiada(), "solo Middle cambiada")
	check(m.guardar() == OK, "guardar")
	var despues := FileAccess.get_file_as_string(ruta_abs)
	var dif := _diferencias(antes, despues)
	check(dif.size() == 1, "una sola línea distinta (%d)" % dif.size())
	if dif.size() == 1:
		var la := antes.split("\n")
		var i: int = dif[0]
		check(despues.split("\n")[i].begins_with("tile_map_data = PackedByteArray(\""), "es un tile_map_data")
		var sec := ""
		for j in range(i, -1, -1):
			if la[j].begins_with("["):
				sec = la[j]
				break
		check(sec == '[node name="Middle" type="TileMapLayer" parent="."]', "de la capa Middle de la raíz (%s)" % sec)

	var m2 := MapaDoc.abrir(TOWN, proyecto)
	check(m2.celda("Middle", c) == nuevo, "al reabrir, la celda pintada")
	check(m2.capa("Border/Middle").usadas().size() == n_borde and m2.celda("Border/Middle", c) == CapaDoc.VACIA, "Border/Middle intacta")

	# Godot carga la escena guardada y RpgMap lee el tile (sin mezclar el borde).
	var f := FileAccess.open(proj.path_join("sonda.gd"), FileAccess.WRITE)
	f.store_string(SONDA % [TOWN, c.x, c.y, nuevo.x, c.x, c.y, nuevo.y, nuevo.z, n_borde, c.x, c.y])
	f.close()
	f = FileAccess.open(proj.path_join("sonda.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://sonda.gd" id="1"]\n\n[node name="Sonda" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["120", exe, "--headless", "--path", proj, "res://sonda.tscn"], out, true)
	var log_text := "".join(out)
	check(code == 0 and "SONDA OK" in log_text, "Godot carga la escena y RpgMap lee el tile pintado (código %d)" % code)
	if code != 0 or not "SONDA OK" in log_text:
		print(log_text.right(1500))
	DirAccess.remove_absolute(proj.path_join("sonda.gd"))
	DirAccess.remove_absolute(proj.path_join("sonda.tscn"))

	# Deshacer (volver a la celda de antes) y guardar: el texto original, byte a byte.
	m.poner_celdas("Middle", {c: viejo})
	check(m.capa("Middle").cambiada(), "tras guardar, lo guardado es la referencia: reponer cuenta como cambio")
	check(m.guardar() == OK and FileAccess.get_file_as_string(ruta_abs) == antes, "reponer la celda y guardar: el archivo original")
	var m3 := MapaDoc.abrir(TOWN, proyecto)
	m3.poner_celdas("Middle", {c: nuevo})
	m3.poner_celdas("Middle", {c: viejo})
	check(not m3.capa("Middle").cambiada() and m3.guardar() == OK and FileAccess.get_file_as_string(ruta_abs) == antes,
		"pintar y deshacer sin guardar: la capa conserva su texto")


# --- Bloques (modo metatile) y colisión ----------------------------------------------------------

func _bloques(proyecto: ProyectoMapas) -> void:
	var ruta_abs := proyecto.a_abs(TOWN)
	var antes := FileAccess.get_file_as_string(ruta_abs)
	var m := MapaDoc.abrir(TOWN, proyecto)
	var b0 := m.bloque(Vector2i(0, 0))
	check(b0.metatile >= 0, "bloque (0, 0): metatile %d, colisión %d, elevación %d" % [b0.metatile, b0.colision, b0.elevacion])
	var cat := m.tileset_metatiles.catalogo()
	var destino := Vector2i(12, 12)
	var b_dest := m.bloque(destino)
	# Un metatile distinto del de destino y de otro tipo de capa si hay.
	var otro := -1
	for id in cat.ids():
		if id != b_dest.metatile and cat.arriba(id) != CapaDoc.VACIA:
			otro = id
			break
	var nuevo := Bloque.crear(otro, 1, 4)
	var rutas: Array = []
	m.celdas_cambiadas.connect(func(capa: String, _r: Rect2i) -> void: rutas.append(capa))
	m.poner_bloques({destino: nuevo}, true)
	check(m.bloque(destino).igual(nuevo), "poner_bloques + bloque: %d con colisión 1, elevación 4" % otro)
	check(m.colision(destino) == 1 and m.elevacion(destino) == 4, "colision / elevacion de Permissions")
	check("Permissions" in rutas and not rutas.has("Border/Middle"), "señales de capas tocadas %s" % [rutas])
	check(m.colision(Vector2i(-1, 0)) == 1 and m.elevacion(Vector2i(-1, 0)) == 0, "fuera del mapa: bloqueado")
	check(m.guardar() == OK, "guardar bloques")
	var despues := FileAccess.get_file_as_string(ruta_abs)
	var dif := _diferencias(antes, despues)
	var solo_datos := not dif.is_empty()
	for i: int in dif:
		solo_datos = solo_datos and despues.split("\n")[i].begins_with("tile_map_data = ")
	check(solo_datos and dif.size() <= 4, "solo cambian líneas de tile_map_data (%d)" % dif.size())
	m.poner_bloques({destino: b_dest}, true)
	check(m.guardar() == OK and FileAccess.get_file_as_string(ruta_abs) == antes, "reponer el bloque: el archivo original")


# --- Eventos: mover y valores por defecto ---------------------------------------------------------

func _eventos(proyecto: ProyectoMapas) -> void:
	var ruta_abs := proyecto.a_abs(TOWN)
	var antes := FileAccess.get_file_as_string(ruta_abs)
	var m := MapaDoc.abrir(TOWN, proyecto)
	var vecina := m.evento_por_ruta("Objects/Vecina")
	var vistas: Array = []
	m.evento_cambiado.connect(func(e: EventoDoc, p: StringName) -> void: vistas.append([e.nombre, p]))
	vecina.poner_casilla(Vector2i(11, 12))
	check(vecina.seccion.crudo("position") == "Vector2(176, 192)" and vecina.casilla() == Vector2i(11, 12), "mover a (11, 12)")
	check(vistas == [["Vecina", &"casilla"]], "señal evento_cambiado(&\"casilla\") %s" % [vistas])
	check(m.guardar() == OK and _diferencias(antes, FileAccess.get_file_as_string(ruta_abs)).size() == 1, "guardar: una línea distinta")
	vecina.poner_casilla(Vector2i(10, 11))
	check(m.guardar() == OK and FileAccess.get_file_as_string(ruta_abs) == antes, "volver a (10, 11): el archivo original")
	vecina.poner_casilla(Vector2i.ZERO)
	check(not vecina.seccion.tiene("position"), "en (0, 0) la línea position se quita, como Godot")
	check(vecina is ObjetoDoc and not vecina.campos().is_empty() and vecina.tamano() == Vector2i.ONE, "ObjetoDoc (2A): con campos, 1×1")


# --- map_test: capa extra Buildings, unique_id, script propio en la raíz ----------------------------

func _map_test(proyecto: ProyectoMapas) -> void:
	var ruta := "res://scenes/maps/map_test.tscn"
	var ruta_abs := proyecto.a_abs(ruta)
	var antes := FileAccess.get_file_as_string(ruta_abs)
	var m := MapaDoc.abrir(ruta, proyecto)
	check(_rutas(m.capas) == ["Bottom", "Middle", "Buildings", "Top"], "map_test: capas %s" % [_rutas(m.capas)])
	check(not m.es_de_metatiles() and m.capas_borde.is_empty() and m.borde.origen == BordeDoc.Origen.NINGUNO, "map_test: por capa, sin borde")
	check(m.clase_raiz != &"RpgMap" and m.clase_raiz != &"", "map_test: la raíz es un script propio (%s)" % m.clase_raiz)
	var c := Vector2i(1, 1)
	var v := m.celda("Buildings", c)
	m.poner_celdas("Buildings", {c: Vector4i(0, 1, 0, 0) if v != Vector4i(0, 1, 0, 0) else Vector4i(0, 2, 0, 0)})
	check(m.guardar() == OK, "map_test: guardar")
	var despues := FileAccess.get_file_as_string(ruta_abs)
	var dif := _diferencias(antes, despues)
	check(dif.size() == 1 and despues.split("\n")[dif[0] if dif.size() == 1 else 0].begins_with("tile_map_data"), "map_test: una línea (tile_map_data)")
	check(despues.count("unique_id=") == antes.count("unique_id="), "map_test: se conservan los unique_id")


# --- Cambio en disco: ERR_BUSY y forzar -----------------------------------------------------------

func _en_disco(proyecto: ProyectoMapas) -> void:
	var ruta := "res://scenes/maps/emerald_mart.tscn"
	var ruta_abs := proyecto.a_abs(ruta)
	var m := MapaDoc.abrir(ruta, proyecto)
	OS.delay_msec(1100)
	var f := FileAccess.open(ruta_abs, FileAccess.READ_WRITE)
	f.seek_end()
	f.store_string("\n")
	f.close()
	check(m.guardar() == ERR_BUSY and not m.error.is_empty(), "cambió en disco: ERR_BUSY (%s)" % m.error)
	check(m.guardar(true) == OK, "guardar(true) sobrescribe")
	check(m.recargar() == OK and m.error.is_empty(), "recargar")
	var sucios: Array = []
	m.sucio_cambiado.connect(func(s: bool) -> void: sucios.append(s))
	m.marcar_sucio(true)
	m.marcar_sucio(true)
	m.marcar_sucio(false)
	check(sucios == [true, false] and not m.sucio(), "marcar_sucio emite solo al cambiar")


# --- Utilidades ------------------------------------------------------------------------------------

func _rutas(capas: Array[CapaDoc]) -> Array:
	var r: Array = []
	for c: CapaDoc in capas:
		r.append(c.ruta)
	return r


## Índices de las líneas distintas (mismo número de líneas; si no, todas).
func _diferencias(a: String, b: String) -> Array:
	var la := a.split("\n")
	var lb := b.split("\n")
	var r: Array = []
	if la.size() != lb.size():
		for i in maxi(la.size(), lb.size()):
			r.append(i)
		return r
	for i in la.size():
		if la[i] != lb[i]:
			r.append(i)
	return r


func _terminar() -> void:
	LectorTileset.vaciar_cache()   # la caché estática retiene texturas hasta la salida
	_borrar_carpeta(base)
	check(not DirAccess.dir_exists_absolute(base), "carpeta temporal borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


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
	for fl in d.get_files():
		DirAccess.remove_absolute(ruta.path_join(fl))
	DirAccess.remove_absolute(ruta)
