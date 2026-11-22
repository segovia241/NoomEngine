extends Node
## Editor de mapas, criterios de aceptación de la fase 2 (docs/EDITOR_MAPAS_DISENO.md, «Fase 2»),
## de punta a punta sobre un proyecto nuevo desde la plantilla, con las herramientas de Nova de
## verdad (main/Tool/Tool.tscn: la pestaña Mapas y la pestaña Jugar):
##   - pestaña Mapas > Eventos en emerald_town: N (lápiz de eventos) y clic crean un PNJ; con el
##     selector de sprite se le pone uno de B2W2 (data/characters/bw2/…) y la dirección (Este);
##     «Nuevo…» le crea un script con un msgbox propio en emerald_town.pks;
##   - un disparador de 3×1 con su script nuevo; el warp del Centro (pc_door) se arrastra con el
##     Puntero a la casilla de al lado;
##   - Ctrl+F5 con el cursor encima del PNJ guarda y lanza el juego en la pestaña Jugar
##     (RpgInicioDepuracion): una sonda (autoload del proyecto) ve el PNJ con ese graphics y
##     mirando al Este y, al pulsar A, el msgbox con ese texto;
##   - en el juego (otro Godot): se entra al Centro por el warp movido y se sale por él, y el
##     disparador salta al pisar cada una de sus tres casillas;
##   - en un mapa sin .pks, «Nuevo…» pone script_file y script_label en una sola entrada (CmdGrupo);
##   - Supr / Ctrl+D / Ctrl+C / Ctrl+V en Eventos; abrir el destino de un warp elige su warp;
##   - deshacer todo y guardar deja emerald_town.tscn igual byte a byte.
##   timeout 1800 godot --headless --path . res://tests/test_editor_mapas_fase2.tscn
## Con ventana y -- --capturas=<carpeta>: guarda la pestaña Eventos con el selector de sprite abierto.

const TOWN := "res://scenes/maps/emerald_town.tscn"
const PC := "res://scenes/maps/emerald_pokecenter.tscn"
const SIN_PKS := "res://scenes/maps/pokecenter.tscn"
const TEXTO_PNJ := "¡Hola! Soy el PNJ de la fase 2 del editor de mapas."
const TEXTO_DISPARADOR := "Has pisado el disparador de la fase 2."

const SONDA_GD := """extends Node
## Sonda de test_editor_mapas_fase2: con res://zz_caso.json, cuando el mapa está en marcha hace el
## caso (pnj, warp o disparador), escribe lo que vio en res://zz_sonda.json (y por stdout) y cierra.

func cur() -> RpgMap:
	return get_tree().current_scene as RpgMap

func phys(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func hold_until(keys: int, cond: Callable, max_frames := 600) -> bool:
	for i in max_frames:
		var m := cur()
		if m != null and is_instance_valid(m):
			m.forced_held_keys = keys
		await get_tree().physics_frame
		if cond.call():
			var m2 := cur()
			if m2 != null:
				m2.forced_held_keys = 0
			return true
	return false

func wait_until(cond: Callable, max_frames := 600) -> bool:
	for i in max_frames:
		var m := cur()
		if m != null and is_instance_valid(m):
			m.forced_held_keys = 0
		await get_tree().physics_frame
		if cond.call():
			return true
	return false

func on_map(path: String) -> bool:
	var m := cur()
	return m != null and is_instance_valid(m) and m.scene_file_path == path and m.is_node_ready() and m.player != null

func press(keys: int) -> void:
	cur().forced_held_keys = keys
	await phys(2)
	cur().forced_held_keys = 0
	await phys(2)

func texto() -> String:
	var m := cur()
	return m.message_box._label.text if m != null and m.message_box != null and m.message_box.is_open() else ""

func coords() -> Array:
	return [cur().player.current_coords.x, cur().player.current_coords.y]

## Pasa los mensajes con A hasta que no quede script en marcha.
func acabar() -> void:
	for i in 60:
		var m := cur()
		if m.message_box.is_open():
			await press(RpgInput.A)
			await phys(6)
		elif m.tasks.is_empty() and not m.player_controls_locked:
			return
		else:
			await phys(4)

func _ready() -> void:
	if not FileAccess.file_exists("res://zz_caso.json"):
		return
	var caso: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://zz_caso.json"))
	var listo := 0
	for i in 2400:
		await get_tree().physics_frame
		var m := cur()
		if m != null and m.player != null and m.message_box != null and not m.player_controls_locked and m.tasks.is_empty():
			listo += 1
			if listo >= 20:
				break
		else:
			listo = 0
	var r := {"caso": caso["caso"], "user": OS.get_user_data_dir()}
	if cur() == null or cur().player == null:
		r["error"] = "sin mapa"
	else:
		r["mapa"] = cur().scene_file_path
		r["inicio"] = coords()
		r["inicio_dir"] = cur().player.facing_direction
		match caso["caso"]:
			"pnj":
				await _pnj(caso, r)
			"warp":
				await _warp(caso, r)
			"disparador":
				await _disparador(caso, r)
	var f := FileAccess.open("res://zz_sonda.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(r))
	f.close()
	print("SONDA " + JSON.stringify(r))
	get_tree().quit()

func _pnj(caso: Dictionary, r: Dictionary) -> void:
	var npc := cur().get_node_or_null(caso["npc"]) as ObjectEvent
	if npc == null:
		r["error"] = "no está " + caso["npc"]
		return
	r["grafico"] = npc.graphics.resource_path if npc.graphics != null else ""
	r["dir_antes"] = npc.facing_direction
	r["npc_casilla"] = [npc.current_coords.x, npc.current_coords.y]
	await press(RpgInput.A)
	var abierto := await wait_until(func() -> bool: return cur().message_box.is_open() and cur().message_box.is_printed(), 600)
	r["texto"] = texto() if abierto else ""
	r["dir_despues"] = npc.facing_direction
	await acabar()

func _warp(caso: Dictionary, r: Dictionary) -> void:
	var town: String = r["mapa"]
	r["entro"] = await hold_until(RpgInput.UP, func() -> bool: return on_map(caso["destino"]), 600)
	if not r["entro"]:
		return
	await wait_until(func() -> bool: return not cur().player_controls_locked, 400)
	r["en_destino"] = coords()
	r["salio"] = await hold_until(RpgInput.DOWN, func() -> bool: return on_map(town), 600)
	if not r["salio"]:
		return
	await wait_until(func() -> bool: return not cur().player_controls_locked and not cur().player.invisible, 600)
	r["fuera"] = coords()
	r["fuera_dir"] = cur().player.facing_direction

func _disparador(caso: Dictionary, r: Dictionary) -> void:
	var vistos: Array = []
	for c: Array in caso["desde"]:
		var m := cur()
		m.forced_held_keys = 0
		await phys(3)
		m.player.move_to_map_coords(int(c[0]), int(c[1]))
		m.player.object_event_turn(RpgConst.DIR_NORTH)
		await phys(3)
		var abierto := await hold_until(RpgInput.UP, func() -> bool: return cur().message_box.is_open(), 240)
		if abierto:
			await wait_until(func() -> bool: return cur().message_box.is_printed(), 300)
		vistos.append({"casilla": coords(), "texto": texto()})
		await acabar()
	r["vistos"] = vistos
"""

var failures := 0
var _base := ""
var _proj := ""
var _capturas := ""
var _user_dirs := {}
var tool: ToolManager
var editor: EditorMapas
var play: PlayTool
var _prev_project := ""
var _had_sandbox := false


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capturas="):
			_capturas = a.substr(11)
	if DisplayServer.get_name() == "headless":
		_capturas = ""
	_had_sandbox = SceneRunnerTool.sandbox_enabled()
	SceneRunnerTool.set_sandbox_enabled(false)
	_prev_project = NovaProject.path_project
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_fase2_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var nombre := "ZzFase2Mapas%d" % (Time.get_ticks_usec() % 1000000)
	var ok := manager.create_project(_base, nombre) == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		_preparar_sonda()
		await _probar()
	await _terminar()


func _terminar() -> void:
	if play != null and is_instance_valid(play):
		play.stop()
	if tool != null and is_instance_valid(tool):
		tool.free()
	tool = null
	LectorTileset.vaciar_cache()
	PksEtiquetas.limpiar_cache()
	get_tree().set_auto_accept_quit(true)
	SceneRunnerTool.set_sandbox_enabled(_had_sandbox)
	NovaProject.path_project = _prev_project
	await get_tree().process_frame
	_borrar_carpeta(_base)
	check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada (también .godot)")
	for d: String in _user_dirs:
		if d.contains("ZzFase2Mapas"):
			OS.execute("rm", ["-rf", d])
			check(not DirAccess.dir_exists_absolute(d), "carpeta user:// del juego borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


## La sonda como autoload del proyecto temporal (solo actúa si hay res://zz_caso.json) e importar.
func _preparar_sonda() -> void:
	_put(_proj.path_join("zz_sonda.gd"), SONDA_GD)
	var godot_file := _proj.path_join("project.godot")
	var text := FileAccess.get_file_as_string(godot_file)
	text = text.replace("[autoload]\n", "[autoload]\n\nZzSonda=\"*res://zz_sonda.gd\"\n") if text.contains("[autoload]") \
		else text + "\n[autoload]\n\nZzSonda=\"*res://zz_sonda.gd\"\n"
	_put(godot_file, text)
	var out: Array = []
	OS.execute("timeout", ["600", OS.get_executable_path(), "--headless", "--import", "--path", _proj], out, true)


func _probar() -> void:
	get_window().size = Vector2i(1600, 900)
	# Las herramientas de Nova sin proyecto (así no se apunta el temporal en la lista de recientes).
	NovaProject.path_project = ""
	tool = (load("res://main/Tool/Tool.tscn") as PackedScene).instantiate() as ToolManager
	add_child(tool)
	tool.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _frames(2)
	NovaProject.path_project = _proj
	play = PlayTool.abrir_pestana(tool)
	check(play != null, "la pestaña Jugar está")
	if play == null:
		return
	play.extra_engine_args = PackedStringArray(["--headless"])
	play.runner.import_before_run = false   # ya importado
	editor = _abrir_pestana_mapas()
	check(editor != null, "la pestaña Mapas está")
	if editor == null:
		return
	editor.abrir_proyecto(_proj)
	await _frames(2)
	var sesion := editor.sesion
	var lienzo := editor.lienzo
	check(sesion != null and lienzo != null and editor.inspector != null and editor.capa_eventos != null,
		"la pestaña tiene sesión, lienzo, capa de eventos e inspector")
	if sesion == null:
		return

	await _grupo_sin_pks(sesion, lienzo)

	check(editor.abrir_mapa(TOWN) == OK and sesion.mapa != null and sesion.mapa.ruta_res == TOWN, "abrir emerald_town")
	var m := sesion.mapa
	if m == null or m.ruta_res != TOWN:
		return
	var town_abs := editor.proyecto.a_abs(TOWN)
	var town_antes := FileAccess.get_file_as_string(town_abs)
	var h := sesion.historial()

	# --- Pestaña Eventos ---
	editor.atajo(_tecla(KEY_2, true))
	await _frames(2)
	check(sesion.modo == SesionEditor.Modo.EVENTOS and editor.zona_lienzo.visible and editor.inspector.visible
		and not editor.paleta.visible, "Ctrl+2: Eventos con el lienzo y el inspector a la derecha")
	check(editor.capa_eventos.se_ve() and editor.capa_eventos.dibujo_de(m.evento_por_ruta("Objects/Vecina")).get("grafico", "") != "",
		"la capa de eventos dibuja a la Vecina con su sprite")

	# Casillas: PNJ (con el jugador encima), disparador 3×1 (pisable desde abajo) y el warp movido.
	var libres := _casillas_libres(m)
	var warp := m.evento_por_ruta("Warps/Warp_pc_door")
	check(warp != null and str(warp.valor(&"target_map")) == PC, "emerald_town tiene el warp del Centro (pc_door)")
	if warp == null:
		return
	var warp_antes := warp.casilla()
	var warp_nuevo := Vector2i(-1, -1)
	for dx in [1, -1, 2, -2]:
		var n := warp_antes + Vector2i(dx, 0)
		if m.dentro(n) and m.colision(n) == 1 and m.evento_en(n) == null and libres.has(n + Vector2i(0, 1)):
			warp_nuevo = n
			break
	check(warp_nuevo.x >= 0, "casilla para el warp movido: %s (pared del Centro con suelo debajo)" % warp_nuevo)
	var reservadas := {}
	for c in [warp_antes, warp_antes + Vector2i(0, 1), warp_nuevo, warp_nuevo + Vector2i(0, 1)]:
		for dx in range(-1, 2):
			reservadas[c + Vector2i(dx, 0)] = true
	var pnj_c := Vector2i(-1, -1)
	var disp_c := Vector2i(-1, -1)
	for y in range(1, m.tamano.y - 1):
		for x in range(1, m.tamano.x - 3):
			var c := Vector2i(x, y)
			if pnj_c.x < 0 and _todas(libres, reservadas, [c, c + Vector2i(0, -1)]):
				pnj_c = c
				for d in [c, c + Vector2i(0, -1), c + Vector2i(0, 1), c + Vector2i(1, 0), c + Vector2i(-1, 0)]:
					reservadas[d] = true
				continue
			if pnj_c.x >= 0 and disp_c.x < 0 and _todas(libres, reservadas, [c, c + Vector2i(1, 0), c + Vector2i(2, 0),
					c + Vector2i(0, 1), c + Vector2i(1, 1), c + Vector2i(2, 1)]):
				disp_c = c
	check(pnj_c.x >= 0 and disp_c.x >= 0, "casillas libres y sin hierba: PNJ en %s, disparador en %s" % [pnj_c, disp_c])
	if pnj_c.x < 0 or disp_c.x < 0:
		return

	# --- PNJ: N + clic ---
	check(editor.atajo(_tecla(KEY_N, false)) and sesion.herramienta.id() == &"evento_lapiz",
		"N en Eventos: el lápiz de eventos (no el de pintar)")
	lienzo.centrar_en(pnj_c)
	await _frames(1)
	var n_antes := h.indice()
	_clic(lienzo, pnj_c)
	var pnj: EventoDoc = sesion.eventos_elegidos[0] if not sesion.eventos_elegidos.is_empty() else null
	check(pnj != null and pnj.clase == &"ObjectEvent" and pnj.casilla() == pnj_c and pnj.ruta == "Objects/Pnj"
		and h.indice() == n_antes + 1, "clic: PNJ «%s» creado en %s y elegido (una entrada)" % [pnj.ruta if pnj else "-", pnj_c])
	if pnj == null:
		return
	await _frames(1)
	var insp := editor.inspector
	check(insp.evento == pnj and insp.selector_grafico != null, "el inspector enseña el PNJ con el selector de sprite")
	# Selector de sprite: todos los del proyecto, los de B2W2 incluidos.
	var sel_g: Variant = insp.selector_grafico
	sel_g.abrir()
	await _frames(2)
	var bw2: Array = []
	for r: String in sel_g.opciones():
		if r.begins_with("res://data/characters/bw2/"):
			bw2.append(r)
	check(bw2.size() >= 10 and sel_g.popup.visible, "selector de sprite abierto con los %d de B2W2" % bw2.size())
	var sprite: String = "res://data/characters/bw2/rosa.tres" if bw2.has("res://data/characters/bw2/rosa.tres") else (bw2[0] if not bw2.is_empty() else "")
	if not _capturas.is_empty():
		await _capturar("eventos_selector_sprite")
	var idx := -1
	for i in (sel_g.lista as ItemList).item_count:
		if str((sel_g.lista as ItemList).get_item_metadata(i)) == sprite:
			idx = i
	check(idx >= 0, "en la rejilla está %s" % sprite)
	(sel_g.lista as ItemList).item_clicked.emit(idx, Vector2.ZERO, MOUSE_BUTTON_LEFT)
	await _frames(1)
	check(str(pnj.valor(&"graphics")) == sprite and not sel_g.popup.visible, "el PNJ lleva el sprite %s" % sprite.get_file())
	check(editor.capa_eventos.dibujo_de(pnj).get("grafico", "") == sprite, "y el lienzo lo dibuja con él")
	var botones_dir := insp.control_de(&"_direccion")
	(botones_dir.get_child(3) as Button).pressed.emit()   # Este
	await _frames(1)
	check((pnj as ObjetoDoc).direccion() == RpgConst.DIR_EAST and int(editor.capa_eventos.dibujo_de(pnj).get("direccion", 0)) == RpgConst.DIR_EAST,
		"dirección: Este (movement_type %d), también en el lienzo" % int(pnj.valor(&"movement_type")))
	# «Nuevo…» script con un msgbox propio.
	var sel_s := insp.control_de(&"script_label") as SelectorScriptPks
	check(sel_s != null, "el campo Script es el selector de .pks (2C)")
	if sel_s == null:
		return
	n_antes = h.indice()
	sel_s.abrir_dialogo_nuevo()
	await _frames(1)
	sel_s.dialogo.campo_texto.text = TEXTO_PNJ
	sel_s.dialogo.confirmed.emit()
	await _frames(1)
	var etiqueta_pnj := str(pnj.valor(&"script_label"))
	var pks_abs := editor.proyecto.a_abs("res://scripts/maps/emerald_town.pks")
	var pk := PksEtiquetas.de_archivo(editor.proyecto, "res://scripts/maps/emerald_town.pks")
	check(etiqueta_pnj == "EmeraldTown_EventScript_Pnj" and pk.existe(etiqueta_pnj) and FileAccess.get_file_as_string(pks_abs).contains(TEXTO_PNJ)
		and h.indice() == n_antes + 1, "«Nuevo…»: script %s con el msgbox en emerald_town.pks (una entrada)" % etiqueta_pnj)
	check(sel_s.aviso_actual().is_empty(), "sin aviso de etiqueta inexistente")

	# --- Disparador 3×1 ---
	editor.inspector.tipo_nuevo.select(EventosMapa.TIPOS.keys().find(&"disparador"))
	editor.inspector.tipo_nuevo.item_selected.emit(EventosMapa.TIPOS.keys().find(&"disparador"))
	check(sesion.herramienta.id() == &"evento_lapiz" and (sesion.herramienta as HerrEventoLapiz).tipo == &"disparador",
		"elegir «Disparador» en el inspector pone el lápiz de eventos con ese tipo")
	lienzo.centrar_en(disp_c)
	await _frames(1)
	_clic(lienzo, disp_c)
	var disp: EventoDoc = sesion.eventos_elegidos[0] if not sesion.eventos_elegidos.is_empty() else null
	check(disp != null and disp.clase == &"RpgCoordEvent" and disp.casilla() == disp_c, "disparador creado en %s" % disp_c)
	if disp == null:
		return
	await _frames(1)
	var tam := insp.control_de(&"size")
	(tam.get_child(0) as SpinBox).value = 3
	await _frames(1)
	check(disp.tamano() == Vector2i(3, 1) and m.evento_en(disp_c + Vector2i(2, 0)) == disp, "tamaño 3×1 desde el inspector")
	var sel_d := insp.control_de(&"script_label") as SelectorScriptPks
	check(sel_d != null and sel_d.plantilla == PksEtiquetas.Plantilla.DISPARADOR, "su selector propone la plantilla de disparador")
	if sel_d == null:
		return
	check(sel_d.crear_script(PksEtiquetas.Plantilla.DISPARADOR, "", TEXTO_DISPARADOR) == OK
		and str(disp.valor(&"script_label")) == "EmeraldTown_EventScript_Disparador", "«Nuevo…» script del disparador")

	# --- Mover el warp del Centro con el Puntero ---
	check(editor.atajo(_tecla(KEY_P, false)) and sesion.herramienta.id() == &"puntero", "P: Puntero")
	lienzo.centrar_en(warp_antes)
	await _frames(1)
	n_antes = h.indice()
	_arrastrar(lienzo, warp_antes, warp_nuevo)
	check(warp.casilla() == warp_nuevo and h.indice() == n_antes + 1, "arrastrar el warp pc_door de %s a %s (una entrada)" % [warp_antes, warp_nuevo])

	# --- Ctrl+F5: guardar y jugar en la pestaña Jugar delante del PNJ ---
	_caso({"caso": "pnj", "npc": "Objects/Pnj"})
	sesion.mover_cursor(pnj_c + Vector2i(0, -1))
	check(editor.atajo(_tecla(KEY_F5, true)), "Ctrl+F5")
	check(not m.sucio() and FileAccess.get_file_as_string(town_abs) != town_antes, "Ctrl+F5 guarda el mapa antes de jugar")
	var arg := RpgInicioDepuracion.argumento(TOWN, pnj_c + Vector2i(0, -1), RpgConst.DIR_SOUTH)
	check(play.launched_scene == TOWN and play.launched_inicio == PackedStringArray([arg]),
		"lanza emerald_town en la pestaña Jugar con %s" % arg)
	check(tool.tab_bar_manager_tool.get_tab_title(tool.tab_bar_manager_tool.current_tab) == "Jugar", "y enseña la pestaña Jugar")
	var visto := await _esperar(func() -> bool: return play.console.text.contains("SONDA "), 60 * 180)
	var r := _sonda()
	check(visto and r.get("mapa", "") == TOWN and r.get("inicio", []) == [pnj_c.x, pnj_c.y - 1] and int(r.get("inicio_dir", 0)) == RpgConst.DIR_SOUTH,
		"el juego arranca en emerald_town encima del PNJ, mirando al sur (%s)" % [r])
	check(r.get("grafico", "") == sprite and int(r.get("dir_antes", 0)) == RpgConst.DIR_EAST,
		"en el juego el PNJ tiene graphics %s y mira al Este" % r.get("grafico", "-"))
	check(str(r.get("texto", "")).contains(TEXTO_PNJ), "al pulsar A dice su msgbox («%s»)" % r.get("texto", ""))
	check(int(r.get("dir_despues", 0)) == RpgConst.DIR_NORTH, "y se gira hacia el jugador (faceplayer)")
	await _esperar(func() -> bool: return play.state == PlayTool.State.STOPPED, 60 * 10)
	play.stop()
	editor = _abrir_pestana_mapas()

	# --- En el juego: entrar y salir por el warp movido ---
	_caso({"caso": "warp", "destino": PC})
	r = _jugar(TOWN, warp_nuevo + Vector2i(0, 1), RpgConst.DIR_NORTH)
	check(r.get("entro", false), "arriba ante el warp movido %s: se entra al Centro (%s)" % [warp_nuevo, r])
	check(r.get("salio", false) and r.get("fuera", []) == [warp_nuevo.x, warp_nuevo.y + 1] and int(r.get("fuera_dir", 0)) == RpgConst.DIR_SOUTH,
		"y al salir del Centro se aparece bajo el warp movido %s (%s)" % [warp_nuevo + Vector2i(0, 1), r.get("fuera", [])])

	# --- En el juego: el disparador 3×1 salta en sus tres casillas ---
	var desde: Array = []
	for i in 3:
		desde.append([disp_c.x + i, disp_c.y + 1])
	_caso({"caso": "disparador", "desde": desde})
	r = _jugar(TOWN, disp_c + Vector2i(0, 1), RpgConst.DIR_NORTH)
	var vistos: Array = r.get("vistos", [])
	check(vistos.size() == 3, "tres pasos sobre el disparador (%s)" % [r])
	for i in vistos.size():
		var v: Dictionary = vistos[i]
		check(v["casilla"] == [disp_c.x + i, disp_c.y] and str(v["texto"]).contains(TEXTO_DISPARADOR),
			"pisar la casilla %d del disparador lo hace saltar («%s»)" % [i + 1, v["texto"]])
	DirAccess.remove_absolute(_proj.path_join("zz_caso.json"))

	# --- Atajos de eventos: Ctrl+D, Supr, Ctrl+C / Ctrl+V ---
	var n_eventos := m.eventos.size()
	var solo: Array[EventoDoc] = [pnj]
	sesion.elegir_eventos(solo)
	check(editor.atajo(_tecla(KEY_D, true)) and m.eventos.size() == n_eventos + 1 and sesion.eventos_elegidos.size() == 1
		and sesion.eventos_elegidos[0] != pnj and sesion.eventos_elegidos[0].casilla() == pnj_c + Vector2i(1, 0),
		"Ctrl+D duplica el PNJ al lado y elige la copia")
	check(editor.atajo(_tecla(KEY_DELETE, false)) and m.eventos.size() == n_eventos and sesion.eventos_elegidos.is_empty(),
		"Supr borra la copia")
	sesion.elegir_eventos(solo)
	check(editor.atajo(_tecla(KEY_C, true)) and not editor.portapapeles_eventos.is_empty(), "Ctrl+C copia el PNJ")
	var destino := Vector2i(-1, -1)
	for c: Vector2i in libres:
		if not reservadas.has(c) and m.evento_en(c) == null and c != pnj_c:
			destino = c
			break
	sesion.mover_cursor(destino)
	check(editor.atajo(_tecla(KEY_V, true)) and m.eventos.size() == n_eventos + 1 and sesion.eventos_elegidos.size() == 1
		and sesion.eventos_elegidos[0].casilla() == destino and str(sesion.eventos_elegidos[0].valor(&"graphics")) == sprite,
		"Ctrl+V lo pega en la casilla del cursor %s, con su sprite" % destino)

	# --- Deshacer todo: el archivo como estaba ---
	var vueltas := 0
	while h.puede_deshacer() and vueltas < 100:
		editor.atajo(_tecla(KEY_Z, true))
		vueltas += 1
	check(m.evento_por_ruta("Objects/Pnj") == null and warp.casilla() == warp_antes, "Ctrl+Z hasta el principio (%d veces)" % vueltas)
	check(editor.guardar() == OK and FileAccess.get_file_as_string(town_abs) == town_antes,
		"deshacer todo y guardar: emerald_town.tscn igual byte a byte")

	# --- Abrir el destino de un warp: elige su warp de llegada ---
	editor.abrir_destino(PC, &"exit")
	await _frames(1)
	check(sesion.mapa != null and sesion.mapa.ruta_res == PC and sesion.eventos_elegidos.size() == 1
		and str(sesion.eventos_elegidos[0].valor(&"id")) == "exit", "abrir el destino del warp: emerald_pokecenter con «exit» elegido")
	check(sesion.sucios().is_empty(), "nada sin guardar")


## En un mapa sin .pks (pokecenter): «Nuevo…» pone script_file y script_label en una sola entrada.
func _grupo_sin_pks(sesion: SesionEditor, lienzo: LienzoMapa) -> void:
	if editor.abrir_mapa(SIN_PKS) != OK:
		check(false, "abrir %s" % SIN_PKS)
		return
	var m := sesion.mapa
	check(str(m.cabecera.valor(&"script_file")).is_empty(), "%s no tiene script_file" % SIN_PKS.get_file())
	editor.poner_pestana(EditorMapas.PESTANA_EVENTOS)
	editor.crear_pedido(&"pnj")
	var c := Vector2i(-1, -1)
	for y in range(1, m.tamano.y):
		for x in m.tamano.x:
			if c.x < 0 and m.casilla_libre(Vector2i(x, y)) and m.evento_en(Vector2i(x, y)) == null:
				c = Vector2i(x, y)
	lienzo.centrar_en(c)
	await _frames(1)
	_clic(lienzo, c)
	var e: EventoDoc = sesion.eventos_elegidos[0] if not sesion.eventos_elegidos.is_empty() else null
	await _frames(1)
	var sel := editor.inspector.control_de(&"script_label") as SelectorScriptPks
	var h := sesion.historial()
	var n := h.indice()
	check(e != null and sel != null and sel.crear_script(PksEtiquetas.Plantilla.PNJ, "", "Hola") == OK, "«Nuevo…» en un PNJ de %s" % SIN_PKS.get_file())
	check(h.indice() == n + 1 and str(m.cabecera.valor(&"script_file")) == "res://scripts/maps/pokecenter.pks"
		and not str(e.valor(&"script_label")).is_empty() and h.entradas()[n] == "Nuevo script",
		"script_file + script_label en una sola entrada del historial («%s»)" % (h.entradas()[n] if h.entradas().size() > n else "-"))
	sesion.deshacer()
	check(str(m.cabecera.valor(&"script_file")).is_empty() and str(e.valor(&"script_label")).is_empty(), "un Ctrl+Z quita los dos")
	sesion.deshacer()
	check(not m.sucio(), "y otro, el PNJ: el mapa sin cambios")
	sesion.cerrar_mapa(SIN_PKS, true)
	editor.poner_pestana(EditorMapas.PESTANA_MAPA)


# --- Ayudas ---------------------------------------------------------------------------------------

func _abrir_pestana_mapas() -> EditorMapas:
	for i in tool.tools.size():
		if tool.tools[i] != null and tool.tools[i].title == "Mapas":
			var tab := tool.tab_tool_indices.find(i)
			if tab >= 0 and tool.tab_bar_manager_tool.current_tab != tab:
				tool.tab_bar_manager_tool.current_tab = tab
			elif tool.current_tool_index != i:
				tool.open_tool(i)
			return tool.tool_instances[i] as EditorMapas
	return null


## Casillas pasables, sin eventos, sin hierba ni agua (comportamiento normal) del mapa.
func _casillas_libres(m: MapaDoc) -> Dictionary:
	var r := {}
	var cat := m.tileset_metatiles.catalogo() if m.es_de_metatiles() else null
	for y in m.tamano.y:
		for x in m.tamano.x:
			var c := Vector2i(x, y)
			if not m.casilla_libre(c) or m.evento_en(c) != null:
				continue
			if cat != null and cat.comportamiento(m.bloque(c).metatile) != RpgConst.MB_NORMAL:
				continue
			r[c] = true
	return r


func _todas(libres: Dictionary, reservadas: Dictionary, casillas: Array) -> bool:
	for c: Vector2i in casillas:
		if not libres.has(c) or reservadas.has(c):
			return false
	return true


func _caso(d: Dictionary) -> void:
	_put(_proj.path_join("zz_caso.json"), JSON.stringify(d))
	DirAccess.remove_absolute(_proj.path_join("zz_sonda.json"))


## Otro Godot sobre el proyecto: el mapa con la petición de RpgInicioDepuracion.
func _jugar(scene: String, c: Vector2i, dir: int) -> Dictionary:
	var out: Array = []
	OS.execute("timeout", ["240", OS.get_executable_path(), "--headless", "--path", _proj, scene, "--",
		RpgInicioDepuracion.argumento(scene, c, dir)], out, true)
	var r := _sonda()
	if r.is_empty():
		print("  (salida del juego:\n%s)" % "".join(out).right(3000))
	return r


func _sonda() -> Dictionary:
	var t := FileAccess.get_file_as_string(_proj.path_join("zz_sonda.json"))
	var v: Variant = JSON.parse_string(t) if not t.is_empty() else null
	if not v is Dictionary:
		return {}
	var d: Dictionary = v
	if d.has("user"):
		_user_dirs[d["user"]] = true
	# JSON da números reales: las casillas a enteros.
	for k in ["inicio", "fuera", "en_destino", "npc_casilla"]:
		if d.has(k):
			d[k] = [int(d[k][0]), int(d[k][1])]
	if d.has("vistos"):
		for x: Dictionary in d["vistos"]:
			x["casilla"] = [int(x["casilla"][0]), int(x["casilla"][1])]
	return d


func _capturar(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var ruta := _capturas.path_join(nombre + ".png")
	img.save_png(ruta)
	print("  (captura: %s)" % ruta)


func _esperar(cond: Callable, frames: int) -> bool:
	for i in frames:
		if cond.call():
			return true
		await get_tree().process_frame
	return cond.call()


func _pixel(lienzo: LienzoMapa, c: Vector2i) -> Vector2:
	return lienzo.vista.mundo_a_pantalla(Vector2(c * 16) + Vector2(8, 8))


func _clic(lienzo: LienzoMapa, c: Vector2i) -> void:
	var p := _pixel(lienzo, c)
	lienzo._gui_input(_mov(p, Vector2(1, 1)))
	for pulsado in [true, false]:
		lienzo._gui_input(_boton(p, pulsado))


func _arrastrar(lienzo: LienzoMapa, desde: Vector2i, hasta: Vector2i) -> void:
	var p := _pixel(lienzo, desde)
	var q := _pixel(lienzo, hasta)
	lienzo._gui_input(_mov(p, Vector2(1, 1)))
	lienzo._gui_input(_boton(p, true))
	lienzo._gui_input(_mov((p + q) * 0.5, (q - p) * 0.5, MOUSE_BUTTON_MASK_LEFT))
	lienzo._gui_input(_mov(q, (q - p) * 0.5, MOUSE_BUTTON_MASK_LEFT))
	lienzo._gui_input(_boton(q, false))


func _boton(p: Vector2, pulsado: bool) -> InputEventMouseButton:
	var b := InputEventMouseButton.new()
	b.button_index = MOUSE_BUTTON_LEFT
	b.pressed = pulsado
	b.position = p
	if pulsado:
		b.button_mask = MOUSE_BUTTON_MASK_LEFT
	return b


func _mov(p: Vector2, rel: Vector2, mascara: int = 0) -> InputEventMouseMotion:
	var mv := InputEventMouseMotion.new()
	mv.position = p
	mv.relative = rel
	mv.button_mask = mascara
	return mv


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


func _put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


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
