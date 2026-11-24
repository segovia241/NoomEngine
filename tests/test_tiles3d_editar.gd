extends Node
## Editar, borrar e importar tiles 3D (docs/EDITOR_MAPAS_3D_TILES.md, «Editar, borrar e importar tiles»):
##   - núcleo: importar un autotile de RPG Maker (A2, por cuartos de casilla como MV) y un atlas de 16
##     piezas (Tiled) al formato de Nova;
##   - editor (proyecto nuevo): «Nuevo tile…» importando un autotile de RPG Maker, «Editar tile…» (otra
##     textura y otro tipo: los mapas que lo usan lo ven), «Borrar tile…» cambiándolo por otro en el mapa
##     abierto (con deshacer) y en otro mapa guardado;
##   - juego (tests/data/tiles3d_editar_probe.gd.txt): la malla tiene el autotile importado y el tile
##     cambiado, y el tipo nuevo vale.
##   timeout 900 godot --headless --path . res://tests/test_tiles3d_editar.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = NovaTemp.dir().path_join("nova_tiles3d_editar_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base.path_join("fuentes"))
	_nucleo()
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base.path_join("proyecto"), "Tiles3DEditar") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		await _editor()
		_juego()
	if editor != null:
		editor.free()
	ModeloGlb.vaciar_cache()
	Tileset3D.vaciar_cache()
	_borrar(_base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


## Una hoja A2 de RPG Maker de casillas de `t` px: cada media casilla (x 0-3, y 0-5) de un color propio.
func _a2(t: int) -> Image:
	var h := t / 2
	var img := Image.create_empty(t * 2, t * 3, false, Image.FORMAT_RGBA8)
	for y in 6:
		for x in 4:
			img.fill_rect(Rect2i(x * h, y * h, h, h), _color(x, y))
	return img


func _color(x: int, y: int) -> Color:
	return Color(x / 4.0, y / 6.0, 0.5)


## Colores iguales con 8 bits por canal (la imagen los guarda así).
func _igual(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.01 and absf(a.g - b.g) < 0.01 and absf(a.b - b.b) < 0.01


func _png(nombre: String, img: Image) -> String:
	var ruta := _base.path_join("fuentes").path_join(nombre + ".png")
	img.save_png(ruta)
	return ruta


func _nucleo() -> void:
	print("  -- importar atlas")
	var a2 := _a2(32)
	var atlas := Autotile3D.importar(a2, "rpgmaker_a2")
	check(Autotile3D.lado_pieza(a2, "rpgmaker_a2") == 32 and atlas.get_size() == Vector2i(8 * 32, 6 * 32), "RPG Maker A2 de 32 px: atlas de 47 piezas de 32")
	var pz := func(m: int, qx: int, qy: int) -> Color:
		var c := Autotile3D.celda(Autotile3D.pieza(m)) * 32 + Vector2i(qx * 16 + 8, qy * 16 + 8)
		return atlas.get_pixelv(c)
	# Suelta: las cuatro esquinas de fuera del marco (medias casillas (0,2), (3,2), (0,5), (3,5)).
	check(_igual(pz.call(0, 0, 0), _color(0, 2)) and _igual(pz.call(0, 1, 0), _color(3, 2))
			and _igual(pz.call(0, 0, 1), _color(0, 5)) and _igual(pz.call(0, 1, 1), _color(3, 5)), "pieza suelta: las cuatro esquinas del marco")
	# Rodeada: el centro del marco ((2,4), (1,4), (2,3), (1,3), como FLOOR_AUTOTILE_TABLE[0] de MV).
	check(_igual(pz.call(0xff, 0, 0), _color(2, 4)) and _igual(pz.call(0xff, 1, 0), _color(1, 4))
			and _igual(pz.call(0xff, 0, 1), _color(2, 3)) and _igual(pz.call(0xff, 1, 1), _color(1, 3)), "pieza rodeada: el centro del marco (como MV)")
	# Esquina de dentro NE (todo igual menos la diagonal NE): ese cuarto, de la casilla de arriba a la derecha.
	check(_igual(pz.call(0xff & ~Autotile3D.NE, 1, 0), _color(3, 0)) and _igual(pz.call(0xff & ~Autotile3D.NE, 0, 0), _color(2, 4)), "esquina de dentro: el cuarto de las esquinas de dentro (arriba a la derecha de la hoja)")
	# Borde de arriba (todo igual menos N, NE, NO): los cuartos de arriba, de la fila de arriba del marco.
	var arriba := 0xff & ~(Autotile3D.N | Autotile3D.NE | Autotile3D.NO)
	check(_igual(pz.call(arriba, 0, 0), _color(2, 2)) and _igual(pz.call(arriba, 1, 0), _color(1, 2)), "borde de arriba: la fila de arriba del marco")
	var t16 := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	check(Autotile3D.importar(t16, "nova16").get_size() == Vector2i(64, 64) and Autotile3D.piezas_de("nova16") == 16 and Autotile3D.lado_pieza(t16, "nova16") == 16, "atlas de 16 piezas (Tiled): tal cual, piezas de 16")


func _editor() -> void:
	print("  -- editor")
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	editor.size = Vector2(1500, 900)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	editor.check_3d.button_pressed = true
	await get_tree().process_frame
	var e3 := editor.editor_3d
	# Otro mapa (guardado) que usa las flores, para ver que borrar un tile lo cambia también.
	check(NuevoMapa3D.crear_con_tiles(_proj, "otro", "Otro", 4, 4) == OK, "otro mapa por tiles")
	var ts := Tiles3DDoc.tileset(_proj, Tiles3DDoc.TILESET_DEFECTO)
	var t := {}
	for id in ts.orden:
		t[ts.tile(id)["nombre"]] = id
	var otro := Mapa3DDoc.abrir(_proj, "otro")
	var ro := otro.terreno.tiles.duplicar()
	ro.pintar(Vector2i(1, 1), t["Flores"])
	Historial3D.new(otro).ejecutar(ComandoTiles3D.new(ro))
	otro.guardar()
	check(e3.abrir("ejemplo_tiles") == OK, "abrir el mapa de ejemplo")
	var pt := e3.paleta_tiles
	var dt := e3.dialogo_tile
	# Importar un autotile de RPG Maker (A2) como tile nuevo.
	pt.boton_nuevo.pressed.emit()
	dt.hide()
	dt.lista_piezas.select(4)
	dt.lista_piezas.item_selected.emit(4)
	dt.campo_nombre.text = "Suelo RPG Maker"
	dt.campo_nombre.text_changed.emit(dt.campo_nombre.text)
	dt.poner_png("borde", _png("a2", _a2(32)))
	check(not dt.get_ok_button().disabled, "importando un autotile, la textura no hace falta")
	var nid := dt.crear()
	ts = Tiles3DDoc.tileset(_proj, Tiles3DDoc.TILESET_DEFECTO)
	var tn := ts.tile(nid)
	check(nid > 0 and int(tn.get("piezas", 0)) == 47 and is_equal_approx(float(tn.get("texels", 1)), 2.0) and tn.has("tapa") and tn.has("borde"),
			"tile importado: 47 piezas, 2 texels por unidad (casillas de 32), tapa = la pieza rodeada (%s)" % tn)
	check(e3.herr_tiles.trazo([Vector2i(8, 8), Vector2i(9, 8), Vector2i(10, 8)]), "y se pinta")
	# Editar el camino: otra textura y tipo arena; los mapas que lo usan lo ven.
	var camino: int = t["Camino"]
	pt.marcar(camino)
	check(not pt.boton_editar.disabled, "«Editar tile…» con un tile elegido")
	pt.boton_editar.pressed.emit()
	check(dt.visible and dt.editando == camino and dt.campo_nombre.text == "Camino" and dt.lista_clase.disabled, "abre el tile con sus datos")
	dt.hide()
	var nueva := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	nueva.fill(Color(0.9, 0.2, 0.7))
	dt.poner_png("tapa", _png("camino_rosa", nueva))
	dt.lista_tipo.select(2)
	var borde_antes := String(ts.tile(camino)["borde"])
	check(dt.crear() == camino, "guardar el tile cambiado (mismo id)")
	ts = Tiles3DDoc.tileset(_proj, Tiles3DDoc.TILESET_DEFECTO)
	var tc := ts.tile(camino)
	check(String(tc["tapa"]) != "camino.png" and int(tc["tipo"]) == Tileset3D.TIPO_ARENA and String(tc["borde"]) == borde_antes and tc.has("cornisa"),
			"textura y tipo nuevos; el borde y la cornisa se quedan (%s)" % tc)
	var superficies := {}
	for mi: MeshInstance3D in e3.herr_tiles._mallas.get_children():
		for s in mi.mesh.get_surface_count():
			superficies[mi.mesh.surface_get_name(s)] = true
	check(superficies.has(tc["tapa"]) and superficies.has(tn["borde"]), "la vista se redibuja con la textura nueva y el autotile importado")
	check(e3.doc.terreno.terreno_en(Terreno3D.centro_casilla(Vector2i(13, 15)))["tipo"] == Tileset3D.TIPO_ARENA, "el camino del mapa ya es arena")
	# Borrar las flores cambiándolas por hierba.
	var flores: int = t["Flores"]
	pt.marcar(flores)
	pt.boton_borrar.pressed.emit()
	var db := e3.dialogo_borrar_tile
	check(db.visible and db.etiqueta.text.contains("ejemplo_tiles") and db.etiqueta.text.contains("otro"), "«Borrar tile…» dice qué mapas lo usan")
	db.hide()
	var ih := -1
	for i in db._opciones.size():
		if db._opciones[i] == t["Hierba"]:
			ih = i
	db.lista_nuevo.select(ih)
	db.confirmed.emit()
	ts = Tiles3DDoc.tileset(_proj, Tiles3DDoc.TILESET_DEFECTO)
	check(not ts.tiene(flores) and e3.doc.terreno.tiles.suelo_en(Vector2i(4, 4)) == t["Hierba"], "fuera del tileset; en el mapa abierto, hierba")
	check(Mapa3DDoc.abrir(_proj, "otro").terreno.tiles.suelo_en(Vector2i(1, 1)) == t["Hierba"], "y en el otro mapa guardado")
	e3.deshacer()
	check(e3.doc.terreno.tiles.suelo_en(Vector2i(4, 4)) == flores, "deshacer devuelve las casillas del mapa abierto")
	e3.rehacer()
	check(e3.guardar() == OK, "guardar")
	editor.check_3d.button_pressed = false
	var f := FileAccess.open(_proj.path_join("editar_esperado.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"importado": tn["borde"], "camino_tapa": tc["tapa"]}))
	f.close()


func _juego() -> void:
	print("  -- en el juego")
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/tiles3d_editar_probe.gd.txt"))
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
