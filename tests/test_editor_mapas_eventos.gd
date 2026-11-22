extends Node
## Editor de mapas, fase 2 (paquete 2A, eventos del núcleo): modelo de eventos (ObjetoDoc,
## JugadorDoc, WarpDoc, DisparadorDoc y sus campos = propiedades reales del motor, con sus valores
## por defecto), comandos con deshacer (crear, mover, cambiar propiedad, duplicar, copiar/pegar,
## renombrar, borrar) y las herramientas de eventos (puntero y lápiz), sobre un proyecto nuevo
## desde la plantilla:
##   - con el lápiz de eventos se crea un PNJ con un sprite de data/characters/bw2/ y un script
##     .pks, se mueve con el puntero (uno y varios, y rectángulo de selección), se cambian sus
##     propiedades (y la cabecera), se duplica, se copia y pega, se renombra y se borra;
##   - deshacer todo deja el documento y el archivo guardado igual byte a byte;
##   - rehacer todo y guardar: otro Godot carga la escena y el PNJ está en su casilla con su
##     sprite, su script, su dirección y su texto (y lo borrado ya no está).
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_eventos.tscn

const TOWN := "res://scenes/maps/emerald_town.tscn"
const MAP_TEST := "res://scenes/maps/map_test.tscn"
const SPRITE := "res://data/characters/bw2/youngster.tres"
const PKS := "res://scripts/maps/emerald_town.pks"
const ETIQUETA := "EmeraldTown_EventScript_Joven"
const SCRIPT_PKS := """

// PNJ creado por la prueba del editor de mapas (test_editor_mapas_eventos.gd)
script EmeraldTown_EventScript_Joven {
    lock
    faceplayer
    msgbox("¡Hola! Me han puesto aquí con el editor de mapas.")
    release
    end
}
"""
const SONDA := """extends Node
func _ready() -> void:
	var map: Node = load("%s").instantiate()
	var fallos := []
	var joven: ObjectEvent = map.get_node_or_null("Objects/Joven")
	if joven == null:
		fallos.append("no hay Objects/Joven")
	else:
		if joven.graphics == null or joven.graphics.resource_path != "%s":
			fallos.append("gráfico " + str(joven.graphics.resource_path if joven.graphics != null else null))
		if joven.script_label != "%s":
			fallos.append("script_label " + joven.script_label)
		if Vector2i((joven.position / 16).floor()) != Vector2i(%d, %d):
			fallos.append("casilla " + str(joven.position / 16))
		if joven.movement_type != %d or ObjectEvent.initial_facing_direction(joven.movement_type) != 4:
			fallos.append("movimiento " + str(joven.movement_type))
		if joven.local_id != %d:
			fallos.append("local_id " + str(joven.local_id))
		if joven.message != "Primera línea\\nsegunda línea":
			fallos.append("mensaje " + joven.message)
	for borrado in ["Objects/Vecino", "Objects/Joven2"]:
		if map.get_node_or_null(borrado) != null:
			fallos.append("sigue " + borrado)
	var pegado: ObjectEvent = map.get_node_or_null("Objects/Pescador2")
	if pegado == null or Vector2i((pegado.position / 16).floor()) != Vector2i(%d, %d):
		fallos.append("pegado " + str(pegado.position / 16 if pegado != null else null))
	if map.map_name != "Pueblo de prueba":
		fallos.append("map_name " + map.map_name)
	var prog := PksProgram.from_source(FileAccess.get_file_as_string("%s"))
	if not prog.labels.has("%s"):
		fallos.append("el .pks no tiene la etiqueta (" + prog.error + ")")
	print("SONDA ", "OK" if fallos.is_empty() else "FAIL " + ", ".join(fallos))
	map.free()
	get_tree().quit(0 if fallos.is_empty() else 1)
"""

var failures := 0
var _base := ""
var _proj := ""
var _sesion: SesionEditor


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_eventos_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "EventosMapas") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		_probar()
	_terminar()


func _terminar() -> void:
	if _sesion != null:
		_sesion.liberar()
		_sesion = null
	LectorTileset.vaciar_cache()
	_borrar_carpeta(_base)
	check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada (también .godot)")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _probar() -> void:
	var proyecto := ProyectoMapas.abrir(_proj)
	check(proyecto.error.is_empty(), "proyecto abierto (%s)" % proyecto.error)
	_campos_del_motor()
	_sesion = SesionEditor.new(proyecto)
	_sesion.registrar_herramientas_base()
	_sesion.registrar_herramienta(HerrEventoPuntero.new())
	_sesion.registrar_herramienta(HerrEventoLapiz.new())
	check(_sesion.herramienta_por_id(&"puntero") is HerrEventoPuntero, "HerrEventoPuntero sustituye al puntero (mismo id)")
	_modelo(proyecto)
	_editar(proyecto)


# --- Campos = propiedades reales del motor, con sus valores por defecto ---------------------------

func _campos_del_motor() -> void:
	var casos := [
		[ObjetoDoc.new(), ObjectEvent.new()],
		[JugadorDoc.new(), PlayerAvatar.new()],
		[WarpDoc.new(), RpgWarp.new()],
		[DisparadorDoc.new(), RpgCoordEvent.new()],
	]
	for caso in casos:
		var doc: EventoDoc = caso[0]
		var nodo: Node = caso[1]
		doc.seccion = TscnSeccion.new()
		var props := {}
		for p in nodo.get_property_list():
			props[p["name"]] = p
		var mal := PackedStringArray()
		for c: CampoEvento in doc.campos():
			if not props.has(String(c.prop)):
				mal.append("%s no existe" % c.prop)
				continue
			var real: Variant = nodo.get(c.prop)
			var esperado: Variant = c.defecto
			if c.tipo == CampoEvento.Tipo.RECURSO:
				if real != null or esperado != null:
					mal.append("%s: %s ≠ %s" % [c.prop, esperado, real])
				if c.tipo_recurso.is_empty():
					mal.append("%s sin tipo_recurso" % c.prop)
			elif not MapaDoc.iguales(esperado, real) or typeof(esperado) != typeof(real):
				mal.append("%s: %s (%s) ≠ %s (%s)" % [c.prop, esperado, type_string(typeof(esperado)), real, type_string(typeof(real))])
			if c.tipo == CampoEvento.Tipo.ENUM and c.opciones.is_empty():
				mal.append("%s sin opciones" % c.prop)
		check(mal.is_empty(), "%s: %d campos con la propiedad y el valor por defecto de %s %s" % [
			doc.get_script().get_global_name(), doc.campos().size(), nodo.get_class() if nodo.get_script() == null else nodo.get_script().get_global_name(), mal])
		nodo.free()
	check(ObjetoDoc.movimiento("INVISIBLE") == 76 and EventosMapa.TIPOS[&"cartel"]["props"][&"movement_type"] == 76,
		"carteles y objetos ocultos: ObjectEvent INVISIBLE (76)")
	check(ObjetoDoc.movimiento_mirando(4) == RpgConst.MOVEMENT_TYPE_FACE_RIGHT and ObjectEvent.initial_facing_direction(ObjetoDoc.movimiento_mirando(3)) == 3,
		"movimiento_mirando: FACE_* para cada dirección")


# --- Lectura -----------------------------------------------------------------------------------

func _modelo(proyecto: ProyectoMapas) -> void:
	var t := MapaDoc.abrir(MAP_TEST, proyecto)
	var vig := t.evento_por_ruta("Eventos/DisparadorVigilante")
	check(vig is DisparadorDoc and vig.tamano() == Vector2i(1, 6) and vig.valor(&"done_flag") == "FLAG_MAPTEST_VIGILANTE",
		"map_test: DisparadorDoc de 1×6 con su flag")
	var w := t.evento_por_ruta("Warps/Warp_pokecenter_door")
	check(w is WarpDoc and w.valor(&"id") == &"pokecenter_door" and w.valor(&"kind") == 0 and w.valor(&"enter_direction") == 2,
		"map_test: WarpDoc con id, tipo y dirección (las que no están valen lo del script)")
	check(WarpDoc.warps_de(proyecto, "res://scenes/maps/pokecenter.tscn").has("exit"), "warps_de: los id del mapa de destino (pokecenter: exit)")

	var m := MapaDoc.abrir(TOWN, proyecto)
	check(m.jugador is JugadorDoc, "emerald_town: el jugador es un JugadorDoc")
	var vecina := m.evento_por_ruta("Objects/Vecina") as ObjetoDoc
	check(vecina != null and vecina.valor(&"graphics") == "res://data/characters/pokedestiny_player_ow_b.tres"
		and vecina.valor(&"range_x") == 2 and vecina.valor(&"elevation") == 3 and vecina.valor(&"local_id") == 1,
		"Vecina: gráfico como ruta_res, range_x 2, elevación por defecto 3, local_id 1")
	var variantes := {}
	for e: EventoDoc in m.eventos:
		if e is ObjetoDoc:
			variantes[e.nombre] = (e as ObjetoDoc).variante()
	check(variantes.get("Cartel") == ObjetoDoc.Variante.CARTEL and variantes.get("ObjetoOculto") == ObjetoDoc.Variante.OCULTO
		and variantes.get("SuperBall") == ObjetoDoc.Variante.OBJETO and variantes.get("Entrenadora") == ObjetoDoc.Variante.ENTRENADOR
		and variantes.get("Vecino") == ObjetoDoc.Variante.PNJ, "variantes: cartel, objeto oculto, objeto, entrenador, PNJ")
	var sp := vecina.sprite()
	var gr := ObjetoDoc.grafico(proyecto, "res://data/characters/pokedestiny_player_ow_b.tres")
	check(sp.get("textura") is Texture2D and gr != null and (sp["region"] as Rect2).size == Vector2(gr.frame_size),
		"sprite(): textura y fotograma de la Vecina (%s)" % [sp.get("region")])


# --- Edición con la sesión y las herramientas ------------------------------------------------------

func _editar(proyecto: ProyectoMapas) -> void:
	var s := _sesion
	check(s.abrir_mapa(TOWN) == OK, "abrir emerald_town en la sesión")
	var m := s.mapa
	var ruta_abs := proyecto.a_abs(TOWN)
	var original := FileAccess.get_file_as_string(ruta_abs)
	check(m.doc.texto() == original, "sin cambios, el documento es el archivo")
	var h := s.historial()
	var n_eventos := m.eventos.size()

	# Una casilla libre lejos de los demás, con otra libre a la derecha y dos más abajo.
	var c := Vector2i(-1, -1)
	for y in range(2, m.tamano.y - 4):
		for x in range(2, m.tamano.x - 4):
			if c.x < 0 and m.casilla_libre(Vector2i(x, y)) and m.casilla_libre(Vector2i(x + 1, y)) \
					and m.casilla_libre(Vector2i(x + 1, y + 2)) and m.eventos_en(Rect2i(x - 2, y - 2, 7, 8)).is_empty():
				c = Vector2i(x, y)
	check(c.x >= 0, "casilla libre para el PNJ: %s" % c)

	# Lápiz de eventos: crear un PNJ con el sprite de B2W2 y arrastrarlo una casilla a la derecha.
	s.poner_modo(SesionEditor.Modo.EVENTOS)
	s.poner_herramienta(&"evento_lapiz")
	var lapiz := s.herramienta as HerrEventoLapiz
	check(lapiz != null, "herramienta: lápiz de eventos")
	lapiz.tipo = &"pnj"
	lapiz.props = {&"graphics": SPRITE}
	lapiz.pulsar(c, MOUSE_BUTTON_LEFT, 0)
	lapiz.arrastrar(c + Vector2i(1, 0), 0)
	lapiz.soltar(c + Vector2i(1, 0), 0)
	var pnj := m.evento_por_ruta("Objects/Pnj") as ObjetoDoc
	check(pnj != null and m.eventos.size() == n_eventos + 1 and pnj.casilla() == c + Vector2i(1, 0),
		"el lápiz crea Objects/Pnj y lo deja donde se suelta (%s)" % [pnj.casilla() if pnj != null else null])
	if pnj == null:
		return
	check(pnj.valor(&"graphics") == SPRITE and pnj.script_ruta == ObjetoDoc.SCRIPT and s.eventos_elegidos.size() == 1 and s.eventos_elegidos[0] == pnj,
		"con el sprite de data/characters/bw2/, el script del motor y elegido")
	var local := int(pnj.valor(&"local_id"))
	check(local == 7, "local_id nuevo: el siguiente libre (%d)" % local)
	check(h.entradas().size() == 1, "crear y arrastrar: una entrada en el historial (%s)" % [h.entradas()])
	check(pnj.sprite().get("textura") is Texture2D and (pnj.sprite()["region"] as Rect2).size == Vector2(32, 32), "sprite() del joven de B2W2 (32×32)")

	# Propiedades (con fusión: escribir en un campo es una entrada).
	h.abrir_fusion()
	s.ejecutar(CmdPropiedad.de(pnj, &"script_label", "EmeraldTown_EventScript_Jo"))
	s.ejecutar(CmdPropiedad.de(pnj, &"script_label", ETIQUETA))
	h.cerrar_fusion()
	check(pnj.valor(&"script_label") == ETIQUETA and h.entradas().size() == 2, "script .pks: dos cambios seguidos, una entrada")
	s.ejecutar(CmdPropiedad.de(pnj, &"movement_type", ObjetoDoc.movimiento_mirando(4)))
	check(pnj.direccion() == 4, "dirección: mira al este (FACE_RIGHT)")
	s.ejecutar(CmdPropiedad.de(pnj, &"message", "Primera línea\nsegunda línea"))
	s.ejecutar(CmdPropiedad.de(pnj, &"range_x", 0))
	check(CmdPropiedad.de(pnj, &"range_x", 0) == null, "CmdPropiedad con el mismo valor: null")
	s.ejecutar(CmdPropiedad.de(pnj, &"elevation", 3))
	check(not pnj.seccion.tiene("elevation"), "el valor por defecto no se escribe")
	s.ejecutar(CmdPropiedad.de(m.cabecera, &"map_name", "Pueblo de prueba"))
	s.ejecutar(CmdPropiedad.de(m.cabecera, &"map_allows_running", false))
	check(m.cabecera.valor(&"map_name") == "Pueblo de prueba" and m.jugador.valor(&"map_allows_running") == false,
		"CmdPropiedad en la cabecera (map_name) y en el jugador (map_allows_running)")
	# Un recurso que no estaba en la escena: añade su ext_resource; deshacer lo quita.
	var vecina := m.evento_por_ruta("Objects/Vecina")
	var ext_antes := m.doc.secciones.size()
	var cmd_g := CmdPropiedad.de(vecina, &"graphics", "res://data/characters/bw2/nurse.tres")
	s.ejecutar(cmd_g)
	check(m.doc.secciones.size() == ext_antes + 1 and vecina.valor(&"graphics") == "res://data/characters/bw2/nurse.tres",
		"gráfico nuevo para la Vecina: un ext_resource más")
	s.deshacer()
	check(m.doc.secciones.size() == ext_antes and vecina.valor(&"graphics") == "res://data/characters/pokedestiny_player_ow_b.tres",
		"deshacer: el ext_resource se va y vuelve el gráfico de antes")
	s.rehacer()
	s.deshacer()

	# Puntero: arrastrar el PNJ dos casillas hacia abajo (una entrada).
	s.poner_herramienta(&"puntero")
	var puntero := s.herramienta as HerrEventoPuntero
	var antes_mover := h.indice()
	var p0 := pnj.casilla()
	puntero.pulsar(p0, MOUSE_BUTTON_LEFT, 0)
	puntero.arrastrar(p0 + Vector2i(0, 1), 0)
	puntero.arrastrar(p0 + Vector2i(0, 2), 0)
	puntero.soltar(p0 + Vector2i(0, 2), 0)
	check(pnj.casilla() == p0 + Vector2i(0, 2) and h.indice() == antes_mover + 1,
		"puntero: arrastrar mueve el PNJ dos casillas en una entrada (%s)" % [h.entradas().slice(antes_mover)])
	# Rectángulo de selección desde vacío y mover dos a la vez.
	var otro := CmdEventoCrear.de(m, &"cartel", pnj.casilla() + Vector2i(1, 0))
	s.ejecutar(otro)
	var cartel := otro.creados(m)[0]
	check(cartel is ObjetoDoc and (cartel as ObjetoDoc).variante() == ObjetoDoc.Variante.CARTEL and cartel.nombre == "Cartel2",
		"CmdEventoCrear de un cartel (nombre libre: %s)" % cartel.nombre)
	var esquina := pnj.casilla() - Vector2i(1, 1)
	puntero.pulsar(esquina, MOUSE_BUTTON_LEFT, 0)
	puntero.arrastrar(esquina + Vector2i(3, 2), 0)
	puntero.soltar(esquina + Vector2i(3, 2), 0)
	check(s.eventos_elegidos.size() == 2 and pnj in s.eventos_elegidos and cartel in s.eventos_elegidos,
		"rectángulo de selección: el PNJ y el cartel")
	var antes_dos := h.indice()
	puntero.pulsar(pnj.casilla(), MOUSE_BUTTON_LEFT, 0)
	puntero.arrastrar(pnj.casilla() + Vector2i(0, -1), 0)
	puntero.soltar(pnj.casilla(), 0)
	check(pnj.casilla() == p0 + Vector2i(0, 1) and cartel.casilla() == p0 + Vector2i(1, 1) and h.indice() == antes_dos + 1,
		"arrastrar mueve los dos elegidos (una entrada)")
	check(CmdEventoMover.de(m, _l([pnj]), Vector2i(-1000, 0)).delta.x == -pnj.casilla().x,
		"CmdEventoMover no saca eventos del mapa")

	# Duplicar, copiar y pegar, renombrar, borrar.
	var dup := CmdEventoDuplicar.de_eventos(m, _l([pnj]))
	s.ejecutar(dup)
	var copia := dup.creados(m)[0]
	check(copia.nombre == "Pnj2" and copia.valor(&"graphics") == SPRITE and int(copia.valor(&"local_id")) == local + 1
		and copia.casilla() == pnj.casilla() + Vector2i(1, 0) and copia.valor(&"script_label") == ETIQUETA,
		"duplicar: Pnj2 al lado, mismo sprite y script, local_id nuevo")
	var pescador := m.evento_por_ruta("Objects/Pescador")
	var datos := EventosMapa.copiar(m, _l([pescador]))
	var destino := c + Vector2i(0, 3)
	var pegar := CmdEventoPegar.de(m, datos, destino)
	s.ejecutar(pegar)
	var pegado := pegar.creados(m)[0]
	check(pegado.nombre == "Pescador2" and pegado.casilla() == destino and pegado.valor(&"graphics") == pescador.valor(&"graphics"),
		"copiar y pegar el Pescador en %s" % destino)
	check(not pegado.seccion.atributos.has("unique_id") or pegado.seccion.atributos["unique_id"] != pescador.seccion.atributos.get("unique_id"),
		"lo pegado no repite unique_id")
	var ren := CmdEventoRenombrar.de(m, pnj, "Joven")
	s.ejecutar(ren)
	check(pnj.ruta == "Objects/Joven" and m.evento_por_ruta("Objects/Joven") == pnj, "renombrar: Objects/Joven (el mismo EventoDoc)")
	check(CmdEventoRenombrar.de(m, pnj, "Vecina") == null, "renombrar a un nombre ocupado: null")
	var ren2 := CmdEventoRenombrar.de(m, copia, "Joven2")
	s.ejecutar(ren2)
	var vecino := m.evento_por_ruta("Objects/Vecino")
	var borrar := CmdEventoBorrar.de(m, _l([copia, vecino, m.jugador]))
	check(borrar.rutas.size() == 2 and borrar.local_ids(m) == PackedInt32Array([local + 1, 4]), "borrar: Joven2 y Vecino (el jugador no)")
	s.ejecutar(borrar)
	check(m.evento_por_ruta("Objects/Vecino") == null and m.evento_por_ruta("Objects/Joven2") == null and not copia in m.eventos,
		"borrados")
	s.deshacer()
	check(m.evento_por_ruta("Objects/Vecino") == vecino and vecino.seccion != null, "deshacer el borrado: vuelve el mismo EventoDoc")
	s.rehacer()
	# El cartel de prueba fuera (para que la sonda vea lo de arriba).
	s.ejecutar(CmdEventoBorrar.de(m, _l([cartel])))
	check(m.doc.texto() != original, "el documento cambió")

	# Guardar a mitad y deshacer todo: el archivo vuelve a ser el de antes, byte a byte.
	check(s.guardar() == OK, "guardar con los cambios")
	var con_cambios := FileAccess.get_file_as_string(ruta_abs)
	var hechas := h.indice()
	while h.puede_deshacer():
		s.deshacer()
	check(m.eventos.size() == n_eventos and m.evento_por_ruta("Objects/Pnj") == null and m.cabecera.valor(&"map_name") != "Pueblo de prueba",
		"deshacer todo (%d entradas): los eventos y la cabecera de antes" % hechas)
	check(m.doc.texto() == original, "deshacer todo: el documento es el archivo original byte a byte")
	check(s.guardar() == OK and FileAccess.get_file_as_string(ruta_abs) == original, "guardar tras deshacer todo: archivo igual byte a byte")
	while h.puede_rehacer():
		s.rehacer()
	check(m.doc.texto() == con_cambios, "rehacer todo: el mismo texto que se guardó con los cambios")
	check(s.guardar() == OK and FileAccess.get_file_as_string(ruta_abs) == con_cambios, "guardar tras rehacer")
	var joven := m.evento_por_ruta("Objects/Joven")
	check(joven == pnj, "rehacer: el mismo EventoDoc")

	# Releído de cero, igual.
	var r := MapaDoc.abrir(TOWN, proyecto)
	var j2 := r.evento_por_ruta("Objects/Joven")
	check(j2 is ObjetoDoc and j2.valor(&"graphics") == SPRITE and j2.valor(&"script_label") == ETIQUETA and j2.casilla() == pnj.casilla(),
		"la escena guardada se relee con el PNJ")

	# El script .pks del PNJ (lo que haría «Nuevo script» de 2C) y Godot carga la escena.
	var pks := FileAccess.open(proyecto.a_abs(PKS), FileAccess.READ_WRITE)
	pks.seek_end()
	pks.store_string(SCRIPT_PKS)
	pks.close()
	_sonda(pnj.casilla(), local, pegado.casilla())


func _sonda(c: Vector2i, local: int, pegado: Vector2i) -> void:
	var f := FileAccess.open(_proj.path_join("sonda.gd"), FileAccess.WRITE)
	f.store_string(SONDA % [TOWN, SPRITE, ETIQUETA, c.x, c.y, ObjetoDoc.movimiento_mirando(4), local, pegado.x, pegado.y, PKS, ETIQUETA])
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
	check(code == 0 and "SONDA OK" in texto, "Godot carga la escena: el PNJ en %s con su sprite, script, dirección, local_id y texto (código %d)" % [c, code])
	if code != 0 or not "SONDA OK" in texto:
		print(texto.right(2000))


func _l(a: Array) -> Array[EventoDoc]:
	var r: Array[EventoDoc] = []
	r.assign(a)
	return r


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
