extends Node
## Editor de mapas, criterios de aceptación de la fase 1 (docs/EDITOR_MAPAS_DISENO.md): la pestaña
## «Mapas» entera (editor_mapas.tscn con lienzo, paleta, herramientas y sesión de verdad) sobre un
## proyecto nuevo desde la plantilla.
##   - Lista → abrir emerald_town → el lienzo lo dibuja → la paleta busca y elige hierba alta
##     (MB_TALL_GRASS) → el lápiz de la sesión la pinta con el ratón en el lienzo → Ctrl+S: el
##     archivo cambia en una sola línea (el tile_map_data de una capa) y, cargado en el juego (otro
##     Godot sobre el proyecto temporal), esa casilla tiene MB_TALL_GRASS (hay encuentros).
##   - map_test: la paleta elige una celda de «Buildings» (tiles de 8 px) y el lápiz la pinta en
##     una celda de 8 px de la mitad derecha del mapa sin tocar las demás capas ni la colisión.
##   - Ctrl+Z en los dos mapas y Ctrl+S: los archivos quedan como al principio, byte a byte.
##   timeout 1200 godot --headless --path . res://tests/test_editor_mapas_fase1.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"
const TOWN := "res://scenes/maps/emerald_town.tscn"
const MAP_TEST := "res://scenes/maps/map_test.tscn"
const SONDA := """extends Node
func _ready() -> void:
	var map: RpgMap = load("%s").instantiate()
	map._collect_layers()
	var c := Vector2i(%d, %d)
	var b := RpgMap.behavior_in_layers(map.graphic_layers, c)
	var ok := b == RpgConst.MB_TALL_GRASS and RpgMetatileBehavior.MetatileBehavior_IsPokeGrass(b)
	print("SONDA ", "OK" if ok else "FAIL", " comportamiento ", b)
	map.free()
	get_tree().quit(0 if ok else 1)
"""

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_fase1_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "Fase1Mapas") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		await _probar()
	_terminar()


func _terminar() -> void:
	if editor != null:
		editor.free()
		editor = null
	LectorTileset.vaciar_cache()
	get_tree().set_auto_accept_quit(true)
	_borrar_carpeta(_base)
	check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada (también .godot)")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _probar() -> void:
	get_window().size = Vector2i(1600, 900)
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	editor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	var sesion := editor.sesion
	var lienzo := editor.lienzo
	var paleta := editor.paleta
	check(sesion != null and lienzo != null and paleta != null, "pestaña con sesión, lienzo y paleta")
	if sesion == null or lienzo == null or paleta == null:
		return
	var town_abs := editor.proyecto.a_abs(TOWN)
	var test_abs := editor.proyecto.a_abs(MAP_TEST)
	var town_antes := FileAccess.get_file_as_string(town_abs)
	var test_antes := FileAccess.get_file_as_string(test_abs)

	# --- emerald_town: hierba alta con el lápiz ---
	check(editor.lista.rutas_visibles().has(TOWN), "la lista tiene emerald_town")
	editor.lista.mapa_elegido.emit(TOWN)
	await _frames(3)
	var m := sesion.mapa
	check(m != null and m.ruta_res == TOWN, "elegirlo en la lista lo abre")
	if m == null:
		return
	check(lienzo.mapa == m and m.capa("Bottom").capa.is_inside_tree() and lienzo.is_ancestor_of(m.capa("Bottom").capa),
		"el lienzo dibuja sus capas")
	check(lienzo.size.x > 100 and lienzo.size.y > 100 and editor.estado_zoom.text.ends_with("%"),
		"lienzo con tamaño %s y zoom en la barra de estado («%s»)" % [lienzo.size, editor.estado_zoom.text])
	check(paleta.mapa == m and paleta.rejilla.es_metatiles, "la paleta enseña sus metatiles")
	var cat := m.tileset_metatiles.catalogo()
	var ids := paleta.buscar("TALL_GRASS")
	var hierba := -1
	var casilla := Vector2i(-1, -1)
	for id in ids:
		if cat.comportamiento(id) != RpgConst.MB_TALL_GRASS:
			continue
		casilla = _casilla_para(m, cat, id)
		if casilla.x >= 0:
			hierba = id
			break
	check(hierba >= 0, "la paleta encuentra hierba alta (0x%03X) y hay una casilla donde pintarla cambiando una sola capa %s" % [maxi(hierba, 0), casilla])
	if hierba < 0:
		return
	check(paleta.seleccionar_id(hierba), "elegir la hierba en la paleta")
	var s := sesion.seleccion
	check(s != null and s.tipo == SeleccionMetatiles.Tipo.BLOQUES and s.bloques.size() == 1 and s.bloques[0].metatile == hierba,
		"la selección de la sesión es la hierba")
	check(sesion.herramienta != null and sesion.herramienta.id() == &"lapiz", "herramienta: lápiz")
	_clic(lienzo, _centro(lienzo, casilla, Vector2i(16, 16)))
	check(m.bloque(casilla).metatile == hierba and cat.comportamiento(m.bloque(casilla).metatile) == RpgConst.MB_TALL_GRASS,
		"clic en el lienzo: la casilla %s es hierba alta" % casilla)
	check(m.sucio() and sesion.historial().entradas().size() == 1, "una entrada en el historial (%s)" % [sesion.historial().entradas()])
	editor.atajo(_tecla(KEY_S, true))
	check(not m.sucio(), "Ctrl+S guarda")
	var town_despues := FileAccess.get_file_as_string(town_abs)
	var dif := _diferencias(town_antes, town_despues)
	check(dif.size() == 1 and town_despues.split("\n")[dif[0] if not dif.is_empty() else 0].begins_with("tile_map_data = "),
		"el archivo cambió en una sola línea, un tile_map_data (%d líneas)" % dif.size())
	_sonda(casilla)

	# --- map_test: Buildings (8 px) ---
	editor.lista.mapa_elegido.emit(MAP_TEST)
	await _frames(3)
	var t := sesion.mapa
	check(t != null and t.ruta_res == MAP_TEST and lienzo.mapa == t, "abrir map_test desde la lista")
	if t == null or t.ruta_res != MAP_TEST:
		return
	var k := t.capa("Buildings")
	check(k != null and k.tileset != null and k.tileset.tam_tile == Vector2i(8, 8), "map_test tiene Buildings de 8 px")
	if k == null:
		return
	paleta.mostrar_capa("Buildings")
	s = sesion.seleccion
	check(sesion.opcion(&"capa_activa") == "Buildings" and s != null and s.tipo == SeleccionMetatiles.Tipo.CELDAS
		and s.capa == "Buildings" and s.celdas[0] != CapaDoc.VACIA, "la paleta elige una celda de Buildings")
	check(lienzo.tam_rejilla() == Vector2i(8, 8), "el lienzo trabaja en la rejilla de 8 px")
	var v: Vector4i = s.celdas[0]
	var celda := Vector2i(-1, -1)
	# Una celda de 8 px de la mitad derecha y de abajo (fuera de lo que serían casillas de 16 px).
	for y in range(t.tamano.y * 2 - 1, t.tamano.y, -1):
		for x in range(t.tamano.x * 2 - 1, t.tamano.x, -1):
			if celda.x < 0 and k.celda(Vector2i(x, y)) != v:
				celda = Vector2i(x, y)
	check(celda.x >= t.tamano.x, "celda de 8 px elegida %s (mapa de %s casillas)" % [celda, t.tamano])
	_clic(lienzo, _centro(lienzo, celda, Vector2i(8, 8)))
	check(k.celda(celda) == v, "clic en el lienzo: la celda %s de Buildings es la elegida" % celda)
	var otras := true
	for capa: CapaDoc in t.capas:
		if capa.ruta != "Buildings":
			otras = otras and not capa.cambiada()
	check(otras and not t.permisos.cambiada() and k.cambiada(), "solo cambió Buildings (ni otras capas ni colisión)")
	editor.atajo(_tecla(KEY_S, true))
	var test_despues := FileAccess.get_file_as_string(test_abs)
	dif = _diferencias(test_antes, test_despues)
	check(not t.sucio() and dif.size() == 1 and _seccion(test_antes, dif[0] if not dif.is_empty() else 0).contains('name="Buildings"'),
		"guardar map_test: una sola línea, la de Buildings (%d líneas)" % dif.size())

	# --- Deshacer todo y guardar: los archivos de antes ---
	editor.atajo(_tecla(KEY_Z, true))
	check(k.celda(celda) != v and t.sucio(), "Ctrl+Z en map_test")
	editor.atajo(_tecla(KEY_S, true))
	check(FileAccess.get_file_as_string(test_abs) == test_antes, "map_test guardado tras deshacer: igual byte a byte")
	editor.lista.mapa_elegido.emit(TOWN)
	await _frames(1)
	check(sesion.mapa == m, "volver a emerald_town (sigue abierto)")
	editor.atajo(_tecla(KEY_Z, true))
	check(m.bloque(casilla).metatile != hierba and m.sucio(), "Ctrl+Z en emerald_town")
	editor.atajo(_tecla(KEY_S, true))
	check(FileAccess.get_file_as_string(town_abs) == town_antes, "emerald_town guardado tras deshacer: igual byte a byte")
	# Atajo M (Mover) y arrastrar: desplaza la vista sin tocar el mapa.
	check(editor.atajo(_tecla(KEY_M, false)) and sesion.herramienta.id() == &"mover", "M: herramienta Mover")
	var antes_vista := lienzo.vista.desplazamiento
	var p := lienzo.size * 0.5
	var b := InputEventMouseButton.new()
	b.button_index = MOUSE_BUTTON_LEFT
	b.pressed = true
	b.position = p
	lienzo._gui_input(b)
	var mov := InputEventMouseMotion.new()
	mov.position = p + Vector2(40, 24)
	mov.relative = Vector2(40, 24)
	lienzo._gui_input(mov)
	b = b.duplicate()
	b.pressed = false
	lienzo._gui_input(b)
	check((lienzo.vista.desplazamiento - antes_vista - Vector2(40, 24)).length() < 1.0 and not m.sucio(),
		"arrastrar con Mover desplaza la vista (40, 24) y no cambia el mapa")
	check(sesion.sucios().is_empty(), "nada sin guardar")


## Una casilla de m donde pintar el metatile id solo cambia la celda de una capa (y ni su colisión ni
## su elevación) y que no es ya hierba alta; (-1, -1) si no hay.
func _casilla_para(m: MapaDoc, cat: CatalogoMetatiles, id: int) -> Vector2i:
	var por_capa: Dictionary = cat.celdas(id)
	var perm := Vector4i(0, cat.colision(id), cat.elevacion(id), 0)
	for y in m.tamano.y:
		for x in m.tamano.x:
			var c := Vector2i(x, y)
			if cat.comportamiento(m.bloque(c).metatile) == RpgConst.MB_TALL_GRASS or m.permisos.celda(c) != perm:
				continue
			var distintas := 0
			for nombre in CatalogoMetatiles.CAPAS:
				var k := m.capa(nombre)
				if k != null and k.celda(c) != por_capa.get(nombre, CapaDoc.VACIA):
					distintas += 1
			if distintas == 1:
				return c
	return Vector2i(-1, -1)


## Otro Godot carga la escena guardada en el proyecto temporal y mira el comportamiento de la casilla.
func _sonda(c: Vector2i) -> void:
	var f := FileAccess.open(_proj.path_join("sonda.gd"), FileAccess.WRITE)
	f.store_string(SONDA % [TOWN, c.x, c.y])
	f.close()
	f = FileAccess.open(_proj.path_join("sonda.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://sonda.gd" id="1"]\n\n[node name="Sonda" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", _proj], out, true)
	out = []
	var code := OS.execute("timeout", ["120", exe, "--headless", "--path", _proj, "res://sonda.tscn"], out, true)
	var texto := "".join(out)
	check(code == 0 and "SONDA OK" in texto, "en el juego la casilla %s es MB_TALL_GRASS (hierba con encuentros; código %d)" % [c, code])
	if code != 0 or not "SONDA OK" in texto:
		print(texto.right(1500))
	DirAccess.remove_absolute(_proj.path_join("sonda.gd"))
	DirAccess.remove_absolute(_proj.path_join("sonda.tscn"))


## Píxel del lienzo en el centro de la celda c de una rejilla de tam píxeles.
func _centro(lienzo: LienzoMapa, c: Vector2i, tam: Vector2i) -> Vector2:
	return lienzo.vista.mundo_a_pantalla(Vector2(c * tam) + Vector2(tam) * 0.5)


## Mover, pulsar y soltar el botón izquierdo en p (como el ratón).
func _clic(lienzo: LienzoMapa, p: Vector2) -> void:
	var mov := InputEventMouseMotion.new()
	mov.position = p
	mov.relative = Vector2(1, 1)
	lienzo._gui_input(mov)
	for pulsado in [true, false]:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = pulsado
		b.position = p
		lienzo._gui_input(b)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _tecla(codigo: Key, ctrl: bool, shift: bool = false) -> InputEventKey:
	var k := InputEventKey.new()
	k.keycode = codigo
	k.pressed = true
	k.ctrl_pressed = ctrl
	k.shift_pressed = shift
	return k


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


## Cabecera de la sección ([node …]) que contiene la línea i.
func _seccion(texto: String, i: int) -> String:
	var lineas := texto.split("\n")
	for j in range(mini(i, lineas.size() - 1), -1, -1):
		if lineas[j].begins_with("["):
			return lineas[j]
	return ""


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
