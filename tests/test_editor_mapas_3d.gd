extends Node
## Editor de mapas 3D (pestaña Mapas > Vista 3D; main/Tool/editor_mapas/tres_d/, docs/EDITOR_MAPAS_3D.md)
## sobre un proyecto nuevo desde la plantilla, con Ciudad Hiún (scenes/maps3d/aspertia_city.tscn):
##   - Mapa3DDoc: trozos y props; mover, crear, borrar y duplicar con Historial3D, y deshacer deja la
##     escena byte a byte; guardar y volver a leer;
##   - CatalogoModelos3D: los props de B2W2 por lote; importar un .glb con sus texturas;
##   - al guardar, el JSON apunta el modo de repetición del modelo importado;
##   - la interfaz: la casilla «Vista 3D», la vista con el mapa, elegir, girar, deshacer, el inspector
##     y el punto del terreno bajo el ratón;
##   - en el juego (tests/data/editor_mapas_3d_probe.gd.txt): el mapa editado carga con el prop
##     importado y su material de la DS, y --nova-mapa3d pone al jugador en la casilla pedida.
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_3d.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"
const ZONA := "aspertia_city"
const CASA := "res://graphics/bw2_campo/props/exterior/models/aspertia_city/c12_house_01/model.glb"
const FUENTE := "graphics/bw2_campo/props/exterior/models/aspertia_city/fountain_01/model.glb"

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "Editor3D") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		_nucleo()
		await _interfaz()
		_juego()
	if editor != null:
		editor.free()
	ModeloGlb.vaciar_cache()
	_borrar(_base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _nucleo() -> void:
	print("  -- núcleo")
	check(Mapa3DDoc.zonas(_proj) == PackedStringArray([ZONA]), "el proyecto tiene el mapa 3D de Ciudad Hiún")
	var doc := Mapa3DDoc.abrir(_proj, ZONA)
	check(doc.error.is_empty(), "abre la escena y sus datos")
	var original := FileAccess.get_file_as_string(doc.ruta_escena_abs())
	check(doc.texto() == original, "sin cambios, el texto es el del archivo")
	check(doc.trozos().size() == 4 and doc.props().size() == 27, "4 trozos y 27 props")
	var casas := doc.props().filter(func(p: Dictionary) -> bool: return p["modelo"] == CASA)
	check(casas.size() >= 1, "hay casas c12_house_01")
	var casa: String = casas[0]["nombre"]
	var t0: Transform3D = casas[0]["transform"]
	var h := Historial3D.new(doc)
	# Mover.
	var t1 := Transform3D(t0.basis, t0.origin + Vector3(16, 0, 0))
	check(h.ejecutar(Comando3D.Transformar.new({casa: t1})), "mover una casa")
	check(doc.prop(casa)["transform"].origin.is_equal_approx(t1.origin), "la casa está 16 más allá")
	check(h.sucio() and h.puede_deshacer(), "hay cambios sin guardar")
	h.deshacer()
	check(doc.texto() == original, "deshacer mover: la escena byte a byte")
	h.rehacer()
	check(doc.prop(casa)["transform"].origin.is_equal_approx(t1.origin), "rehacer mover")
	h.deshacer()
	# Crear un modelo que la escena no usaba (añade su ext_resource).
	var fuente := "res://" + FUENTE
	var crear := Comando3D.Crear.new(fuente, Transform3D(Basis.IDENTITY, Vector3(760, 16, 12200)))
	check(h.ejecutar(crear) and doc.props().size() == 28 and doc.prop(crear.creado)["modelo"] == fuente, "añadir una fuente (%s)" % crear.creado)
	h.deshacer()
	check(doc.texto() == original and doc.props().size() == 27, "deshacer añadir: la escena byte a byte")
	check(not h.ejecutar(Comando3D.Crear.new("res://no/existe.glb", Transform3D.IDENTITY)) and doc.texto() == original, "un modelo que no existe no se añade")
	# Borrar y duplicar.
	check(h.ejecutar(Comando3D.Borrar.new(PackedStringArray([casa]))) and not doc.tiene(casa), "borrar la casa")
	h.deshacer()
	check(doc.texto() == original and doc.tiene(casa), "deshacer borrar: la escena byte a byte")
	var dup := Comando3D.Duplicar.new(PackedStringArray([casa]), Vector3(32, 0, 0))
	check(h.ejecutar(dup) and dup.creados.size() == 1 and doc.props().size() == 28, "duplicar la casa (%s)" % ", ".join(dup.creados))
	check(doc.prop(dup.creados[0])["transform"].origin.is_equal_approx(t0.origin + Vector3(32, 0, 0)), "la copia, 32 más allá")
	h.deshacer()
	check(doc.texto() == original, "deshacer duplicar: la escena byte a byte")
	# Girar y guardar: se vuelve a leer igual.
	var tg := Transform3D(t0.basis.rotated(Vector3.UP, PI / 2.0), t0.origin)
	h.ejecutar(Comando3D.Transformar.new({casa: tg}, "Girar"))
	check(doc.guardar() == OK, "guardar")
	h.marcar_guardado()
	check(not h.sucio(), "guardado: sin cambios pendientes")
	var otra := Mapa3DDoc.abrir(_proj, ZONA)
	check(otra.prop(casa)["transform"].is_equal_approx(tg), "al volver a leer, la casa sigue girada")
	check(TscnDocumento.leer(doc.ruta_escena_abs()).error.is_empty(), "la escena guardada se vuelve a leer bien")
	# Transform3D en texto: ida y vuelta.
	var tx := Transform3D(Basis(Vector3.UP, 0.3), Vector3(1.5, -2, 3))
	check(Mapa3DDoc.leer_transform(Mapa3DDoc.escribir_transform(tx)).is_equal_approx(tx), "Transform3D: escribir y leer")
	# Catálogo e importar.
	var cat := CatalogoModelos3D.de(_proj)
	check(not cat.por_ruta(CASA).is_empty() and cat.por_ruta(CASA)["categoria"] == "aspertia_city", "el catálogo tiene la casa en «aspertia_city»")
	check(cat.filtrar("", "house").size() >= 2, "buscar «house»")
	var ruta := cat.importar(_proj.path_join(FUENTE), "Mi fuente")
	check(ruta == "res://graphics/modelos3d/Mi_fuente/Mi_fuente.glb", "importar un .glb: %s" % ruta)
	var gltf := ModeloGlb.leer_json(_proj.path_join(ruta.trim_prefix("res://")))
	var texturas_ok: bool = not (gltf.get("images", []) as Array).is_empty()
	for img: Dictionary in gltf.get("images", []):
		var f := _proj.path_join("graphics/modelos3d/Mi_fuente").path_join(str(img["uri"]))
		texturas_ok = texturas_ok and not str(img["uri"]).contains("/") and FileAccess.file_exists(f)
	check(texturas_ok, "con sus texturas al lado (las rutas del GLB, cambiadas)")
	check(cat.por_ruta(ruta).get("categoria", "") == "Importados", "sale en «Importados»")
	# Ponerlo en el mapa y guardar: el JSON apunta su modo de repetición.
	var c2 := Comando3D.Crear.new(ruta, Transform3D(Basis.IDENTITY, Vector3(760, 16, 12200)), "mi_fuente")
	h.ejecutar(c2)
	check(doc.guardar() == OK, "guardar con la fuente importada (%s)" % c2.creado)
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(doc.ruta_datos_abs()))
	check(info.get("repeticion", {}).has(ruta), "el JSON tiene el modo de repetición del modelo importado")
	check(info.get("trozos", []).size() == 4, "y el resto del JSON sigue igual")


func _interfaz() -> void:
	print("  -- interfaz")
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	editor.size = Vector2(1400, 800)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	check(editor.check_3d != null and not editor.vista_3d(), "casilla «Vista 3D» en la barra, sin marcar")
	editor.check_3d.button_pressed = true
	await get_tree().process_frame
	var e3 := editor.editor_3d
	check(editor.vista_3d() and not editor.get_node("Division").visible, "marcada: se ve el editor 3D en lugar del 2D")
	check(e3.doc != null and e3.doc.zona == ZONA, "abre Ciudad Hiún")
	check(e3.vista.nodo_trozos.get_child_count() == 4 and e3.vista.nodos.size() == 28, "la vista tiene 4 trozos y los 28 props")
	check(e3.paleta.lista.item_count >= 36, "la paleta lista los 35 props de Ciudad Hiún y el importado (%d)" % e3.paleta.lista.item_count)
	var mallas := e3.vista.nodo_props.find_children("*", "MeshInstance3D", true, false)
	var ds := not mallas.is_empty()
	for mi: MeshInstance3D in mallas:
		for s in mi.mesh.get_surface_count():
			ds = ds and mi.mesh.surface_get_material(s) is ShaderMaterial
	check(ds, "con el material de la DS")
	# Elegir, girar y deshacer.
	var nombre: String = e3.doc.props()[0]["nombre"]
	e3.vista.elegir(PackedStringArray([nombre]))
	check((e3.inspector.get_node("Titulo") as Label).text == nombre, "el inspector enseña el prop elegido")
	var antes := e3.doc.texto()
	check(e3.girar(90.0), "girar 90°")
	var b: Basis = e3.doc.prop(nombre)["transform"].basis
	check(b.z.is_equal_approx(Basis(Vector3.UP, PI / 2.0).z), "girado en el documento")
	check((e3.vista.nodos[nombre] as Node3D).transform.basis.is_equal_approx(b), "y en la vista")
	check(not e3.boton_deshacer.disabled and e3.boton_guardar.text == "Guardar*", "Deshacer activo y Guardar*")
	e3.deshacer()
	check(e3.doc.texto() == antes, "deshacer")
	# Colocar con la paleta: se elige y se pide en un punto.
	e3.paleta.modelo_elegido.emit(CASA)
	check(e3.vista.herramienta == VistaMapa3D.Herramienta.COLOCAR and e3.boton_colocar.button_pressed, "elegir un modelo pone «Colocar»")
	e3.vista.pedir_colocar.emit(CASA, Transform3D(Basis.IDENTITY, Vector3(800, 16, 12100)))
	check(e3.doc.props().size() == 29 and e3.vista.seleccion.size() == 1, "colocado y elegido")
	e3.deshacer()
	# El ratón: el terreno bajo el centro de la vista es el pivote (la llegada).
	await get_tree().process_frame
	e3.vista.vista_bw2()
	var centro := e3.vista.camara.unproject_position(e3.vista.pivote)
	var escala := e3.vista.size / Vector2(e3.vista.vp.size)
	var hit: Variant = e3.vista.punto_en(centro * escala)
	check(hit != null and (hit as Vector3).distance_to(e3.vista.pivote) < 2.0, "punto del terreno bajo el ratón (%s)" % str(hit))
	var n3: Node3D = e3.vista.nodos[nombre]
	var centro_prop := (n3.global_transform * ModeloGlb.caja(n3)).get_center()
	check(e3.vista.prop_en(e3.vista.camara.unproject_position(centro_prop) * escala) != "", "elegir un prop con el ratón")
	editor.check_3d.button_pressed = false
	check(not editor.vista_3d() and editor.get_node("Division").visible, "quitar la casilla vuelve al 2D")


func _juego() -> void:
	print("  -- en el juego")
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/editor_mapas_3d_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(_proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", _proj], out, true)
	out = []
	var code := OS.execute("timeout", ["300", exe, "--headless", "--path", _proj, "res://probe.tscn", "--", "--nova-mapa3d=40,745,2"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)


func _borrar(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_borrar(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
