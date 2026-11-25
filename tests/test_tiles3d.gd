extends Node
## Tiles 3D (addon nova_tiles3d; docs/EDITOR_MAPAS_3D_TILES.md):
##   - autotile: las 47 piezas (16 sin diagonales), su máscara y el atlas generado desde un PNG de borde;
##   - generador: un tileset desde PNG (suelo con borde, agua animada con orilla, montaña, objetos),
##     guardar y volver a leer, miniaturas;
##   - rejilla: pintar, goma, relleno, rectángulo, alturas, rampa, colisión; altura, tipo (agua, hierba
##     alta, bloquea) y paso (acantilado no, escalón y rampa sí);
##   - malla: tapas, piezas de borde según las vecinas, paredes con cornisa, objetos;
##   - editor (proyecto nuevo desde la plantilla): el tileset Básico, un mapa nuevo por tiles, pintar con
##     las herramientas de la vista (pincel con autotile, relleno, rectángulo, subir, rampa, objeto,
##     colisión, goma), deshacer y guardar;
##   - juego (tests/data/tiles3d_probe.gd.txt): el mapa se carga con su malla, el jugador anda, choca con
##     el árbol y el acantilado, sube por la rampa y surfea en el agua; y el mapa de ejemplo.
##   timeout 900 godot --headless --path . res://tests/test_tiles3d.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas
var esperado := {}


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = NovaTemp.dir().path_join("nova_tiles3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	_autotile()
	var ts := _generador()
	if ts != null:
		_rejilla(ts)
	var solo_nucleo := OS.get_cmdline_user_args().has("--solo-nucleo")
	if not solo_nucleo:
		var manager := NovaProjectManager.new()
		var ok := manager.create_project(_base.path_join("proyecto"), "Tiles3D") == OK
		check(ok, "proyecto creado desde la plantilla")
		if ok:
			_proj = manager.project_path
			await _editor()
			await _interfaz()
			_juego()
	if editor != null:
		editor.free()
	ModeloGlb.vaciar_cache()
	Tileset3D.vaciar_cache()
	_borrar(_base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


# --- Autotile -----------------------------------------------------------------------------------------

func _autotile() -> void:
	print("  -- autotile")
	var l := Autotile3D.lista_47()
	check(l.size() == 47 and l[0] == 0 and l[46] == 255, "47 piezas (de la suelta a la rodeada)")
	check(Autotile3D.pieza(0xff) == 46 and Autotile3D.pieza(0) == 0, "rodeada y suelta")
	# Una diagonal sin sus dos lados no cuenta: N + NE = N.
	check(Autotile3D.pieza(Autotile3D.N | Autotile3D.NE) == Autotile3D.pieza(Autotile3D.N), "la diagonal sin sus lados no cuenta")
	var unicas := {}
	for m in 256:
		unicas[Autotile3D.pieza(m, 16)] = true
	check(unicas.size() == 16, "16 piezas sin diagonales")
	# Un borde de 4 de ancho: filas 0-3 marrones (la fila 0, oscura), el resto transparente.
	var borde := Image.create_empty(16, 4, false, Image.FORMAT_RGBA8)
	for y in 4:
		for x in 16:
			borde.set_pixel(x, y, Color(0.3 + y * 0.1, 0.2, 0.1))
	var atlas := Autotile3D.generar_atlas([[borde, 4]], 16)
	check(atlas.get_size() == Vector2i(128, 96), "atlas de 8 × 6 piezas de 16 (%s)" % atlas.get_size())
	var suelta := atlas.get_region(Rect2i(Vector2i.ZERO, Vector2i(16, 16)))
	check(suelta.get_pixel(8, 0).a > 0.9 and suelta.get_pixel(0, 8).a > 0.9 and suelta.get_pixel(15, 8).a > 0.9 and suelta.get_pixel(8, 15).a > 0.9, "la pieza suelta tiene borde por los cuatro lados")
	check(suelta.get_pixel(8, 8).a == 0.0, "y el centro transparente (se ve la tapa)")
	check(absf(suelta.get_pixel(8, 0).r - 0.3) < 0.02 and absf(suelta.get_pixel(8, 3).r - 0.6) < 0.02, "fila 0 del borde en el canto, la 3 hacia dentro")
	var c := Autotile3D.celda(46) * 16
	var rodeada := atlas.get_region(Rect2i(c, Vector2i(16, 16)))
	var vacia := true
	for y in 16:
		for x in 16:
			vacia = vacia and rodeada.get_pixel(x, y).a == 0.0
	check(vacia, "la pieza rodeada no tiene borde")
	# Esquina de dentro: todo igual menos el NE: borde solo en el rincón de arriba a la derecha.
	var m := 0xff & ~Autotile3D.NE
	var ci := Autotile3D.celda(Autotile3D.pieza(m)) * 16
	var rincon := atlas.get_region(Rect2i(ci, Vector2i(16, 16)))
	# Redondeado (un cuarto de círculo de radio 4, como B2W2), no un cuadrado de 4 × 4: el píxel de la
	# diagonal (12, 3) queda fuera; los de los cantos (12, 0) y (15, 3), dentro.
	check(rincon.get_pixel(15, 0).a > 0.9 and rincon.get_pixel(12, 0).a > 0.9 and rincon.get_pixel(15, 3).a > 0.9 and rincon.get_pixel(12, 3).a == 0.0 and rincon.get_pixel(11, 3).a == 0.0 and rincon.get_pixel(0, 0).a == 0.0, "esquina de dentro: solo el rincón NE, redondeado")


# --- Generador ----------------------------------------------------------------------------------------

func _png(nombre: String, w: int, h: int, color: Color, alfa_desde := -1) -> String:
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var c := color
			c.r = clampf(c.r + float((x + y) % 4) * 0.02, 0.0, 1.0)
			if alfa_desde >= 0 and y >= alfa_desde:
				c.a = 0.0
			img.set_pixel(x, y, c)
	var ruta := _base.path_join("fuentes").path_join(nombre + ".png")
	DirAccess.make_dir_recursive_absolute(ruta.get_base_dir())
	img.save_png(ruta)
	return ruta


var ids := {}


func _generador() -> Tileset3D:
	print("  -- generador de tiles desde PNG")
	var raiz := _base.path_join("solo_tiles")
	var ts := GeneradorTiles3D.nuevo_tileset(raiz, "prueba", "Prueba")
	GeneradorTiles3D.poner_por_defecto(ts, _png("pared", 16, 32, Color(0.5, 0.45, 0.4)), _png("cornisa", 16, 8, Color(0.2, 0.6, 0.2)))
	check(ts.pared == "_pared.png" and ts.cornisa == "_cornisa.png", "pared y cornisa del tileset")
	ids["hierba"] = GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Hierba", "tapa": _png("hierba", 32, 32, Color(0.2, 0.7, 0.2))})
	ids["camino"] = GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Camino", "tapa": _png("camino", 16, 16, Color(0.8, 0.7, 0.5)),
			"borde": _png("borde_camino", 16, 8, Color(0.25, 0.6, 0.2), 4)})
	ids["agua"] = GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Agua", "tapa": _png("agua", 16, 16, Color(0.2, 0.4, 0.9)), "desplazar": 4,
			"borde": [[_png("sombra", 16, 8, Color(0.1, 0.2, 0.5)), 6], [_png("orilla", 16, 16, Color(0.7, 0.7, 0.7)), 4]]}, true)
	ids["alta"] = GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Hierba alta", "tapa": _png("hierba", 32, 32, Color(0.2, 0.7, 0.2)),
			"capas": [[_png("kusa", 16, 16, Color(0.1, 0.5, 0.1)), 4.0]], "tipo": Tileset3D.TIPO_HIERBA_ALTA})
	ids["montana"] = GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Montaña", "tapa": _png("monte", 16, 16, Color(0.4, 0.6, 0.3)),
			"pared": _png("roca", 16, 16, Color(0.45, 0.4, 0.35)), "cornisa": _png("cornisa_m", 16, 8, Color(0.3, 0.5, 0.2))})
	ids["arbol"] = GeneradorTiles3D.anadir_objeto(ts, {"nombre": "Árbol", "sprite": _png("arbol", 32, 64, Color(0.1, 0.5, 0.2)), "forma": "cruz", "bloquea": true})
	ids["valla"] = GeneradorTiles3D.anadir_objeto(ts, {"nombre": "Valla", "sprite": _png("valla", 16, 32, Color(0.6, 0.5, 0.3)), "forma": "plano", "alto": 16.0})
	ids["pena"] = GeneradorTiles3D.anadir_objeto(ts, {"nombre": "Peña", "sprite": _png("pena", 16, 16, Color(0.5, 0.5, 0.5)), "forma": "bloque"})
	check(not ids.values().has(0), "8 tiles creados (%s)" % GeneradorTiles3D.error)
	check(GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Nada"}) == 0 and not GeneradorTiles3D.error.is_empty(), "sin PNG no se crea y avisa")
	var agua := ts.tile(ids["agua"])
	check(ts.clase(ids["agua"]) == Tileset3D.CLASE_AGUA and int(agua["fotogramas"]) == 4 and int(agua["tipo"]) == Tileset3D.TIPO_AGUA, "agua: 4 fotogramas y el tipo del Surf")
	var tira := Image.load_from_file(ts.a_abs(ts.ruta_png(agua["tapa"])))
	check(tira != null and tira.get_size() == Vector2i(64, 16), "la tapa del agua es una tira de 4 fotogramas desplazados")
	var atlas := Image.load_from_file(ts.a_abs(ts.ruta_png(agua["borde"])))
	check(atlas != null and atlas.get_size() == Vector2i(128, 96) and int(agua["piezas"]) == 47, "la orilla: atlas de 47 piezas")
	check(ts.tile(ids["valla"])["forma"] == "plano" and bool(ts.tile(ids["valla"])["bloquea"]), "la valla es un plano y bloquea (por defecto, lo que no es cruz)")
	check(ts.guardar() == OK and FileAccess.file_exists(raiz.path_join("data/tiles3d/prueba.json")), "guardar data/tiles3d/prueba.json")
	var leido := Tileset3D.cargar("res://data/tiles3d/prueba.json", raiz)
	check(leido.error.is_empty() and leido.orden.size() == 8 and leido.pared == "_pared.png" and leido.nombre == "Prueba", "se vuelve a leer igual")
	check(Tileset3D.del_proyecto(raiz) == PackedStringArray(["res://data/tiles3d/prueba.json"]), "tilesets del proyecto")
	check(leido.textura(leido.tile(ids["hierba"])["tapa"]) != null, "las texturas se cargan del disco (Nova)")
	var mini := leido.miniatura(ids["camino"], 32)
	check(mini.get_size() == Vector2i(32, 32) and mini.get_pixel(16, 16).a > 0.9 and mini.get_pixel(16, 0).r < mini.get_pixel(16, 16).r, "miniatura: la tapa con el borde suelto")
	check(leido.miniatura(ids["arbol"], 32).get_pixel(16, 31).a > 0.9, "miniatura del árbol (el sprite encajado)")
	return leido


# --- Rejilla y malla ----------------------------------------------------------------------------------

func _rejilla(ts: Tileset3D) -> void:
	print("  -- rejilla, altura, paso y malla")
	var r := RejillaTiles3D.new()
	r.tileset = ts
	for c in RejillaTiles3D.rectangulo(Vector2i(0, 0), Vector2i(9, 7)):
		r.pintar(c, ids["hierba"])
	check(r.celdas.size() == 80, "rectángulo de 10 × 8 de hierba")
	# Un estanque de 3 × 2 con el relleno: primero se pinta su contorno de camino y se rellena dentro.
	for c in RejillaTiles3D.rectangulo(Vector2i(1, 1), Vector2i(3, 2)):
		r.pintar(c, ids["agua"])
	check(r.relleno(Vector2i(2, 1), Rect2i(0, 0, 10, 8)).size() == 6, "relleno: las 6 casillas de agua unidas")
	check(r.relleno(Vector2i(0, 0), Rect2i(0, 0, 10, 8)).size() == 74, "relleno: las 74 de hierba alrededor")
	check(r.relleno(Vector2i(12, 0), Rect2i(10, 0, 4, 2)).size() == 8, "relleno en el vacío: dentro del límite")
	# Una meseta de montaña de 2 × 2 a 16, con una rampa al sur.
	for c in RejillaTiles3D.rectangulo(Vector2i(6, 2), Vector2i(7, 3)):
		r.pintar(c, ids["montana"])
		r.poner_altura(c, 16)
	var rampa := Vector2i(6, 4)
	check(r.direccion_rampa(rampa) == 1, "la rampa sube hacia el norte (la meseta)")
	r.poner_rampa(rampa, r.direccion_rampa(rampa), false)
	r.pintar(Vector2i(8, 5), ids["arbol"])
	r.pintar(Vector2i(4, 6), ids["alta"])
	r.pintar(Vector2i(20, 20), ids["arbol"])
	check(not r.tiene(Vector2i(20, 20)), "un objeto no se pone en el vacío")
	r.colisiones[Vector2i(9, 7)] = 1
	var dentro := Vector3(2.5 * 16, 0, 1.5 * 16)
	check(absf(float(r.terreno_en(Vector3(6.5 * 16, 0, 2.5 * 16))["altura"]) - 16.0) < 0.01, "la meseta está a 16")
	check(absf(float(r.terreno_en(Vector3(6.5 * 16, 0, 4.5 * 16))["altura"]) - 8.0) < 0.01, "la rampa, a 8 en medio")
	var tipo_agua := int(r.terreno_en(dentro)["tipo"])
	check((tipo_agua >> 16) & Tileset3D.FLAG_AGUA != 0 and not r.bloquea(Vector2i(2, 1)), "el agua tiene el flag de agua (Surf) y no bloquea")
	check(int(r.terreno_en(Vector3(4.5 * 16, 0, 6.5 * 16))["tipo"]) == Tileset3D.TIPO_HIERBA_ALTA, "hierba alta: tipo con encuentros")
	check(r.bloquea(Vector2i(8, 5)) and not r.bloquea(Vector2i(7, 5)), "el árbol bloquea su casilla")
	check(r.bloquea(Vector2i(9, 7)) and r.bloquea(Vector2i(30, 30)), "colisión pintada y el vacío bloquean")
	check(not r.permite_paso(Vector2i(5, 2), Vector2i(6, 2)), "acantilado de 16: no se sube andando")
	check(r.permite_paso(Vector2i(6, 5), rampa) and r.permite_paso(rampa, Vector2i(6, 3)), "por la rampa sí (de abajo a la meseta)")
	check(not r.permite_paso(Vector2i(5, 4), rampa), "la rampa no se sube por el lado")
	r.poner_altura(Vector2i(0, 7), 8)
	check(r.permite_paso(Vector2i(1, 7), Vector2i(0, 7)), "un escalón de 8 se anda")
	# Goma: primero el objeto, después la casilla.
	var r2 := r.duplicar()
	r2.borrar(Vector2i(8, 5))
	check(r2.objeto_en(Vector2i(8, 5)) == 0 and r2.tiene(Vector2i(8, 5)), "goma: quita el árbol y deja el suelo")
	r2.borrar(Vector2i(8, 5))
	check(not r2.tiene(Vector2i(8, 5)) and r.objeto_en(Vector2i(8, 5)) == ids["arbol"], "otra vez: quita la casilla (la copia no toca el original)")
	var datos := r.datos()
	var vuelta := RejillaTiles3D.desde_datos(datos, r.datos_colisiones())
	check(datos.size() == 80 * 5 and vuelta.datos() == datos and vuelta.colisiones == r.colisiones, "datos de la escena ida y vuelta")
	# Malla.
	var g := MallaTiles3D.geometria(r, ts)
	var tri := func(png: String) -> int:
		var n := 0
		for k: String in g:
			if g[k]["png"] == png:
				n += (g[k]["v"] as Array).size() / 3
		return n
	var agua := ts.tile(ids["agua"])
	check(tri.call(agua["borde"]) == 12, "el estanque lleva su orilla (una pieza en cada una de sus 6 casillas)")
	check(tri.call(ts.tile(ids["camino"])["tapa"]) == 0, "sin camino, nada del camino")
	var montana := ts.tile(ids["montana"])
	check(tri.call(montana["pared"]) > 0 and tri.call(montana["cornisa"]) > 0, "la meseta tiene paredes de roca con cornisa")
	check(tri.call(ts.tile(ids["arbol"])["sprite"]) == 4, "el árbol: dos planos cruzados")
	check(tri.call(ts.tile(ids["alta"])["capas"][0][0]) == 2, "la hierba alta: su capa encima")
	check(tri.call(ts.pared) > 0, "las paredes del borde del mapa (al vacío) con la pared del tileset")
	var mallas := MallaTiles3D.mallas(r, ts)
	check(mallas.size() == 1 and (mallas[Vector2i.ZERO] as ArrayMesh).get_surface_count() > 5, "una malla por bloque de 16 × 16 (%d superficies)" % (mallas[Vector2i.ZERO] as ArrayMesh).get_surface_count())
	var m0 := mallas[Vector2i.ZERO] as ArrayMesh
	var hay_animado := false
	for s in m0.get_surface_count():
		var mat := m0.surface_get_material(s) as ShaderMaterial
		hay_animado = hay_animado or (mat != null and int(mat.get_shader_parameter("fotogramas")) == 4)
	check(hay_animado and "texelFetch" in MaterialTiles3D.shader().code, "el agua con 4 fotogramas en el material de la DS")
	# Cada casilla de agua del borde del estanque: su pieza según sus vecinas (la del rincón NO: abierta
	# al N y al O).
	var m := Autotile3D.mascara_de(Vector2i(1, 1), func(v: Vector2i) -> bool: return r.igual_para_borde(Vector2i(1, 1), v))
	check(Autotile3D.reducir(m) == Autotile3D.E | Autotile3D.SE | Autotile3D.S, "la esquina NO del estanque: iguales al E, SE y S")


# --- Editor y juego (proyecto desde la plantilla) -----------------------------------------------------

func _editor() -> void:
	print("  -- editor (proyecto nuevo)")
	check(FileAccess.file_exists(_proj.path_join("data/tiles3d/basico.json")), "la plantilla trae el tileset Básico")
	var ts := Tiles3DDoc.tileset(_proj, Tiles3DDoc.TILESET_DEFECTO)
	check(ts.error.is_empty() and ts.orden.size() >= 10, "con sus tiles (%d)" % ts.orden.size())
	var por_nombre := {}
	for id in ts.orden:
		por_nombre[ts.tile(id)["nombre"]] = id
	check(FileAccess.file_exists(_proj.path_join("addons/nova_tiles3d/capa_tiles_3d.gd")), "el proyecto lleva el addon nova_tiles3d")
	check(NuevoMapa3D.crear_con_tiles(_proj, "prado_tiles", "Prado", 12, 10) == OK, "mapa nuevo por tiles de 12 × 10 (%s)" % NuevoMapa3D.error)
	var doc := Mapa3DDoc.abrir(_proj, "prado_tiles")
	check(doc.error.is_empty() and doc.trozos().is_empty() and doc.terreno.capa.celdas.is_empty(), "sin trozos ni capa de terreno")
	check(doc.terreno.tiles.celdas.size() == 120 and doc.terreno.tiles.suelo_en(Vector2i(0, 0)) == por_nombre["Hierba"], "120 casillas de hierba")
	check(not doc.terreno.bloquea(Vector2i(3, 3)) and doc.terreno.bloquea(Vector2i(-1, 3)), "se pisa dentro; fuera, no")
	# Con las herramientas: estanque (rectángulo de agua), meseta (subir), rampa, árbol, colisión.
	var h := Historial3D.new(doc)
	var r := doc.terreno.tiles.duplicar()
	for c in RejillaTiles3D.rectangulo(Vector2i(2, 2), Vector2i(4, 4)):
		r.pintar(c, por_nombre["Agua"])
	for c in RejillaTiles3D.rectangulo(Vector2i(8, 1), Vector2i(10, 3)):
		r.pintar(c, por_nombre["Montaña"])
		r.poner_altura(c, 16)
	r.poner_rampa(Vector2i(9, 4), r.direccion_rampa(Vector2i(9, 4)), false)
	r.pintar(Vector2i(6, 7), por_nombre["Árbol"])
	check(h.ejecutar(ComandoTiles3D.new(r, "Pintar")), "pintar los tiles (un paso de deshacer)")
	check(doc.terreno.tiles.suelo_en(Vector2i(3, 3)) == por_nombre["Agua"] and doc.tscn.nodo("Tiles3D") != null, "la escena tiene los tiles nuevos")
	check(h.deshacer() and doc.terreno.tiles.suelo_en(Vector2i(3, 3)) == por_nombre["Hierba"], "deshacer")
	check(h.rehacer() and doc.terreno.tiles.suelo_en(Vector2i(3, 3)) == por_nombre["Agua"], "rehacer")
	check(doc.guardar() == OK, "guardar")
	esperado = {"zona": "prado_tiles", "agua": [3, 3], "orilla_desde": [1, 3], "meseta": [9, 2], "rampa": [9, 4],
			"arbol": [6, 7], "llegada": [6, 5]}


## La interfaz reorganizada: barra de herramientas por grupos, paleta de tiles, pintar con las
## herramientas de la vista, cuentagotas, atajos, «Nuevo tile…» y «Nuevo…» por tiles.
func _interfaz() -> void:
	print("  -- interfaz")
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	editor.size = Vector2(1500, 850)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	editor.check_3d.button_pressed = true
	await get_tree().process_frame
	var e3 := editor.editor_3d
	# Barra: un grupo por cosa, con todas las herramientas de tiles y las de antes.
	var textos := []
	for n in e3.barra_herr.fila.get_children():
		if n is Button or n is Label:
			textos.append((n as Control).get("text"))
	for t in ["Tiles:", "Pincel", "Goma", "Relleno", "Rectángulo", "Cuentagotas", "Altura:", "Subir", "Rampa", "Colisión:", "Bloquear", "Eventos:", "Personajes", "Modelos:", "Colocar", "B2W2…"]:
		check(textos.has(t), "la barra de herramientas tiene «%s»" % t)
	check(not e3.herr_terreno.visible and e3.boton_b2w2 != null, "las de B2W2 (capa de terreno, recortar) van plegadas en «B2W2…»")
	e3.boton_b2w2.button_pressed = true
	e3.boton_b2w2.pressed.emit()
	check(e3.herr_terreno.visible, "«B2W2…» las enseña")
	e3._ver_b2w2(false)
	# «Nuevo…»: por tiles por defecto, con el tileset Básico y su suelo.
	e3.nuevo_mapa()
	var d := e3.dialogo_nuevo
	check(d.modo() == DialogoNuevoMapa3D.MODO_TILES and d.lista_tileset.item_count >= 1 and d.lista_tile.item_count >= 5, "Nuevo…: por tiles, con el tileset y sus suelos")
	d.campo_zona.text = "lago"
	d.campo_zona.text_changed.emit("lago")
	d.campo_ancho.value = 10
	d.campo_alto.value = 8
	check(not d.get_ok_button().disabled, "se puede crear")
	d.hide()
	d.confirmed.emit()
	await get_tree().process_frame
	check(e3.doc != null and e3.doc.zona == "lago" and e3.doc.terreno.tiles.celdas.size() == 80, "crea el mapa por tiles de 10 × 8 y lo abre")
	check(e3.vista.herramienta == VistaMapa3D.Herramienta.TILES and e3.botones_tiles[HerrTiles3D.Herr.PINCEL].button_pressed, "un mapa sin trozos empieza con el Pincel de tiles")
	check(not e3.derecha.visible and e3.paleta_tiles.visible, "con los tiles: la paleta a la izquierda y sin panel a la derecha")
	var pt := e3.paleta_tiles
	var n_suelos := (pt.listas[Tileset3D.CLASE_SUELO] as ItemList).item_count
	var n_objetos := (pt.listas[Tileset3D.CLASE_OBJETO] as ItemList).item_count
	check(n_suelos >= 7 and (pt.listas[Tileset3D.CLASE_AGUA] as ItemList).item_count == 1 and n_objetos >= 4, "paleta: %d suelos, el agua y %d objetos, con miniatura" % [n_suelos, n_objetos])
	check((pt.listas[Tileset3D.CLASE_SUELO] as ItemList).get_item_icon(0) != null, "cada tile con su miniatura")
	check(e3.herr_tiles._mallas.get_child_count() > 0, "la vista dibuja los tiles")
	var ts := e3.herr_tiles.tileset()
	var t := {}
	for id in ts.orden:
		t[ts.tile(id)["nombre"]] = id
	var elegir := func(nombre: String) -> void:
		for clase: String in pt.listas:
			var l: ItemList = pt.listas[clase]
			for i in l.item_count:
				if int(l.get_item_metadata(i)) == int(t[nombre]):
					l.select(i)
					l.item_selected.emit(i)
	# Pincel: un camino (sale el borde de hierba solo).
	elegir.call("Camino")
	check(e3.herr_tiles.tile_sel == t["Camino"], "elegir un tile en la paleta lo pone en el pincel")
	var h := e3.herr_tiles
	var r0 := e3.historial.entradas().size()
	check(h.trazo([Vector2i(0, 6), Vector2i(1, 6), Vector2i(2, 6), Vector2i(3, 6)]), "pintar un camino arrastrando")
	var r := e3.doc.terreno.tiles
	check(r.suelo_en(Vector2i(2, 6)) == t["Camino"] and e3.historial.entradas().size() == r0 + 1, "4 casillas de camino en un paso de deshacer")
	var superficies := {}
	for mi: MeshInstance3D in h._mallas.get_children():
		for s in mi.mesh.get_surface_count():
			superficies[mi.mesh.surface_get_name(s)] = true
	check(superficies.has(ts.tile(t["Camino"])["borde"]), "el camino lleva su borde de hierba (autotile)")
	# Rectángulo de agua (sale la orilla).
	elegir.call("Agua")
	e3.herramienta_tiles(HerrTiles3D.Herr.RECTANGULO)
	h.empezar(Vector2i(5, 1))
	h.seguir(Vector2i(6, 2))
	check(e3.doc.terreno.tiles.suelo_en(Vector2i(6, 2)) != t["Agua"], "el rectángulo se pinta al soltar")
	h.seguir(Vector2i(7, 3))
	check(h.terminar() and e3.doc.terreno.tiles.suelo_en(Vector2i(7, 3)) == t["Agua"] and e3.doc.terreno.tiles.suelo_en(Vector2i(5, 1)) == t["Agua"], "rectángulo de 3 × 3 de agua")
	# Cuentagotas (y vuelve al pincel).
	e3.herramienta_tiles(HerrTiles3D.Herr.CUENTAGOTAS)
	e3.vista.trazo_tiles.emit(0, Vector2i(1, 6), false)
	check(h.tile_sel == t["Camino"] and pt.elegido() == t["Camino"] and h.herr == HerrTiles3D.Herr.PINCEL, "cuentagotas: elige el camino y vuelve al pincel")
	# Relleno: el resto de la fila 7 de hierba pasa a arena.
	elegir.call("Arena")
	e3.herramienta_tiles(HerrTiles3D.Herr.RELLENO)
	check(h.trazo([Vector2i(0, 0)]), "relleno")
	check(e3.doc.terreno.tiles.suelo_en(Vector2i(9, 7)) == t["Arena"] and e3.doc.terreno.tiles.suelo_en(Vector2i(6, 2)) == t["Agua"], "el relleno cambia la hierba unida y no toca el agua")
	# Subir (montaña) y rampa.
	e3.herramienta_tiles(HerrTiles3D.Herr.SUBIR)
	e3.paleta_tiles.lista_paso.select(0)
	check(h.trazo([Vector2i(0, 0), Vector2i(1, 0)]) and e3.doc.terreno.tiles.altura_de(Vector2i(1, 0)) == 16, "subir: una meseta a 16")
	e3.herramienta_tiles(HerrTiles3D.Herr.RAMPA)
	check(h.trazo([Vector2i(1, 1)]) and RejillaTiles3D.rampa(int(e3.doc.terreno.tiles.celdas[Vector2i(1, 1)][1])) == 1, "rampa hacia la meseta")
	# Objeto y goma.
	elegir.call("Árbol")
	check(h.herr == HerrTiles3D.Herr.PINCEL and h.trazo([Vector2i(8, 6)]) and e3.doc.terreno.tiles.objeto_en(Vector2i(8, 6)) == t["Árbol"], "pintar un árbol")
	check(e3.doc.terreno.bloquea(Vector2i(8, 6)), "el árbol bloquea en el editor")
	e3.herramienta_tiles(HerrTiles3D.Herr.GOMA)
	check(h.trazo([Vector2i(8, 6)]) and e3.doc.terreno.tiles.objeto_en(Vector2i(8, 6)) == 0 and e3.doc.terreno.tiles.tiene(Vector2i(8, 6)), "goma: quita el árbol, deja el suelo")
	# Colisión.
	e3.herramienta_tiles(HerrTiles3D.Herr.BLOQUEAR)
	check(e3.check_colisiones.button_pressed, "las herramientas de colisión enseñan las colisiones")
	check(h.trazo([Vector2i(4, 4)]) and e3.doc.terreno.bloquea(Vector2i(4, 4)), "bloquear una casilla")
	e3.herramienta_tiles(HerrTiles3D.Herr.POR_TILE)
	check(h.trazo([Vector2i(4, 4)]) and not e3.doc.terreno.bloquea(Vector2i(4, 4)), "«Por tile» la devuelve")
	# Deshacer.
	e3.deshacer()
	check(e3.doc.terreno.bloquea(Vector2i(4, 4)), "deshacer vuelve a bloquearla")
	e3.rehacer()
	# Atajos con la vista enfocada.
	e3.vista.grab_focus()
	var tecla := func(k: Key) -> bool:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.pressed = true
		return e3.atajo(ev)
	check(tecla.call(KEY_E) and h.herr == HerrTiles3D.Herr.GOMA, "E: goma")
	check(tecla.call(KEY_L) and h.herr == HerrTiles3D.Herr.RELLENO, "L: relleno")
	check(tecla.call(KEY_Q) and h.herr == HerrTiles3D.Herr.RECTANGULO, "Q: rectángulo")
	check(tecla.call(KEY_P) and h.herr == HerrTiles3D.Herr.PINCEL, "P: pincel")
	check(tecla.call(KEY_1) and e3.vista.herramienta == VistaMapa3D.Herramienta.SELECCIONAR and e3.derecha.visible and e3.paleta.visible, "1: modelos (a la derecha, la paleta de modelos)")
	# «Nuevo tile…»: un suelo nuevo con borde desde PNG.
	var dt := e3.dialogo_tile
	pt.boton_nuevo.pressed.emit()
	check(dt.visible and dt.tileset != null and dt.get_ok_button().disabled, "Nuevo tile…: el diálogo, sin PNG no deja crear")
	dt.hide()
	dt.poner_png("tapa", _png("baldosa_roja", 16, 16, Color(0.7, 0.2, 0.2)))
	dt.poner_png("borde", _png("bordillo", 16, 4, Color(0.9, 0.9, 0.85)))
	check(dt.campo_nombre.text == "Baldosa Roja" and not dt.get_ok_button().disabled, "con la textura: nombre propuesto y se puede crear")
	var nid := dt.crear()
	check(nid > 0 and e3.herr_tiles.tile_sel == nid and pt.elegido() == nid, "crea el tile y lo pone en el pincel")
	check(Tiles3DDoc.tileset(_proj, ts.ruta).tiene(nid) and FileAccess.file_exists(_proj.path_join("graphics/tiles3d/basico/baldosa_roja_borde47.png")), "guardado en el tileset con su atlas de borde")
	check(h.trazo([Vector2i(3, 3), Vector2i(3, 4)]) and e3.doc.terreno.tiles.suelo_en(Vector2i(3, 4)) == nid, "y se pinta en el mapa")
	# Un objeto nuevo.
	dt.lista_clase.select(2)
	dt.lista_clase.item_selected.emit(2)
	dt.poner_png("sprite", _png("farola", 16, 48, Color(0.3, 0.3, 0.35)))
	dt.lista_forma.select(1)
	var oid := dt.crear()
	check(oid > 0 and Tiles3DDoc.tileset(_proj, ts.ruta).tile(oid)["forma"] == "plano" and bool(Tiles3DDoc.tileset(_proj, ts.ruta).tile(oid)["bloquea"]), "un objeto nuevo desde un sprite (plano, bloquea)")
	check(e3.guardar() == OK, "guardar")
	editor.check_3d.button_pressed = false


func _juego() -> void:
	print("  -- en el juego")
	var f := FileAccess.open(_proj.path_join("tiles_esperado.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(esperado))
	f.close()
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/tiles3d_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(_proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", _proj], out, true)
	out = []
	var code := OS.execute("timeout", ["300", exe, "--headless", "--path", _proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check("PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)


func _borrar(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_borrar(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
