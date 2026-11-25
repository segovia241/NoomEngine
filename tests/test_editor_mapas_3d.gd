extends Node
## Editor de mapas 3D (pestaña Mapas > Vista 3D; main/Tool/editor_mapas/tres_d/, docs/EDITOR_MAPAS_3D.md)
## sobre un proyecto nuevo desde la plantilla, con Ciudad Hiún (scenes/maps3d/aspertia_city.tscn):
##   - Mapa3DDoc: trozos y props; mover, crear, borrar y duplicar con Historial3D, y deshacer deja la
##     escena byte a byte; guardar y volver a leer;
##   - CatalogoModelos3D: los props de B2W2 por lote; importar un .glb con sus texturas;
##   - al guardar, el JSON apunta el modo de repetición del modelo importado;
##   - la interfaz: la casilla «Vista 3D», la vista con el mapa, elegir, girar, deshacer, el inspector
##     y el punto del terreno bajo el ratón;
##   - modelos de Naturaleza (árboles, hierba, flores sacados de los trozos), contacto con el suelo
##     (Apoyo3D, «Al suelo»), pincel y goma (un trazo = un paso de deshacer) y el inspector sin nada
##     elegido;
##   - en el juego (tests/data/editor_mapas_3d_probe.gd.txt): el mapa editado carga con el prop
##     importado y su material de la DS, y --nova-mapa3d pone al jugador en la casilla pedida.
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_3d.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"
const ZONA := "aspertia_city"
const CASA := "res://graphics/bw2_campo/props/exterior/aspertia_city/c12_house_01/model.glb"
const NATURALEZA := ["arbol", "arbol_monte", "hierba_alta", "flores", "flores_ruta", "jardinera"]
const HIERBA := "res://graphics/bw2_campo/props/naturaleza/hierba_alta/model.glb"
const ARBOL := "res://graphics/bw2_campo/props/naturaleza/arbol/model.glb"
const FUENTE := "graphics/bw2_campo/props/exterior/mobiliario/fountain_01/model.glb"

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas
## Props de la escena de la plantilla al empezar (27 de B2W2 y los colocados desde Nova).
var n0_props := 27


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = NovaTemp.dir().path_join("nova_editor_mapas_3d_%d" % Time.get_ticks_usec())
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
	check(ZONA in Mapa3DDoc.zonas(_proj), "el proyecto tiene el mapa 3D de Ciudad Hiún (%s)" % ", ".join(Mapa3DDoc.zonas(_proj)))
	var doc := Mapa3DDoc.abrir(_proj, ZONA)
	check(doc.error.is_empty(), "abre la escena y sus datos")
	var original := FileAccess.get_file_as_string(doc.ruta_escena_abs())
	check(doc.texto() == original, "sin cambios, el texto es el del archivo")
	# Los 27 props de B2W2 y los que se hayan colocado en la plantilla desde Nova.
	var n0 := doc.props().size()
	n0_props = n0
	check(doc.trozos().size() == 4 and n0 >= 27, "4 trozos y %d props (27 de B2W2 o más)" % n0)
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
	check(h.ejecutar(crear) and doc.props().size() == n0 + 1 and doc.prop(crear.creado)["modelo"] == fuente, "añadir una fuente (%s)" % crear.creado)
	h.deshacer()
	check(doc.texto() == original and doc.props().size() == n0, "deshacer añadir: la escena byte a byte")
	check(not h.ejecutar(Comando3D.Crear.new("res://no/existe.glb", Transform3D.IDENTITY)) and doc.texto() == original, "un modelo que no existe no se añade")
	_naturaleza_y_pincel(doc, h, original)
	# Borrar y duplicar.
	check(h.ejecutar(Comando3D.Borrar.new(PackedStringArray([casa]))) and not doc.tiene(casa), "borrar la casa")
	h.deshacer()
	check(doc.texto() == original and doc.tiene(casa), "deshacer borrar: la escena byte a byte")
	var dup := Comando3D.Duplicar.new(PackedStringArray([casa]), Vector3(32, 0, 0))
	check(h.ejecutar(dup) and dup.creados.size() == 1 and doc.props().size() == n0 + 1, "duplicar la casa (%s)" % ", ".join(dup.creados))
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
	# La categoría de cada modelo es su carpeta (graphics/bw2_campo/props/<carpeta>/<nombre>/).
	var cat0 := CatalogoModelos3D.de(_proj, false)
	check(cat0.por_ruta(CASA).get("categoria", "") == "aspertia_city" and cat0.por_ruta(fuente).get("categoria", "") == "mobiliario", "categoría = carpeta (aspertia_city, mobiliario)")
	check(cat0.categorias().has("naturaleza") and cat0.categorias().has("puertas"), "carpetas naturaleza y puertas")
	# El decorado que B2W2 hornea en los trozos (tools/rpg/build_bw2_decorado.py): farolas, barandillas,
	# banco, jardineras… como modelos sueltos de la carpeta «decorado», que se instancian con sus mallas.
	var decorado := cat0.filtrar("decorado", "")
	var familias := {}
	for d: Dictionary in decorado:
		familias[String(d["nombre"]).rsplit("_", true, 1)[0]] = true
	check(decorado.size() >= 100 and ["farola", "barandilla", "banco", "jardinera", "valla", "sombra", "mata", "fondo"].all(func(f: String) -> bool: return familias.has(f)),
			"carpeta «decorado»: %d modelos de las familias %s" % [decorado.size(), familias.keys()])
	var farola := ModeloGlb.instanciar(_proj.path_join("graphics/bw2_campo/props/decorado/farola_00/model.glb"))
	check(farola != null and not farola.find_children("*", "MeshInstance3D", true, false).is_empty(), "farola_00 se carga con su malla")
	if farola != null:
		farola.free()
	# La biblioteca de Nova (extraido/bw2/mapas3d, si está extraída): al traer un modelo se copia al
	# proyecto con sus texturas.
	var catb := CatalogoModelos3D.de(_proj)
	if catb.biblioteca_abs.is_empty():
		print("  (sin biblioteca extraída: tools/rpg/extraer_bw2_mapas.py; se salta)")
	else:
		var de_bib: Dictionary = {}
		for m in catb.modelos:
			if m["biblioteca"] and String(m["ruta"]).contains("/puertas/"):
				de_bib = m
				break
		check(not de_bib.is_empty() and catb.modelos.size() > 600, "la biblioteca en la paleta (%d modelos)" % catb.modelos.size())
		if not de_bib.is_empty():
			var r: String = de_bib["ruta"]
			check(catb.traer(r) == OK and FileAccess.file_exists(_proj.path_join(r.trim_prefix("res://"))), "traer %s al proyecto" % r)
			var g := ModeloGlb.leer_json(_proj.path_join(r.trim_prefix("res://")))
			var tex_ok := not (g.get("images", []) as Array).is_empty()
			for img: Dictionary in g.get("images", []):
				tex_ok = tex_ok and FileAccess.file_exists(_proj.path_join(r.trim_prefix("res://")).get_base_dir().path_join(str(img["uri"])).simplify_path())
			check(tex_ok, "con sus texturas")
			check(ModeloGlb.instanciar(_proj.path_join(r.trim_prefix("res://"))) != null, "y carga")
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
	check(cat.por_ruta(ruta).get("categoria", "") == "modelos3d", "sale en la carpeta «modelos3d»")
	# Ponerlo en el mapa y guardar: el JSON apunta su modo de repetición.
	var c2 := Comando3D.Crear.new(ruta, Transform3D(Basis.IDENTITY, Vector3(760, 16, 12200)), "mi_fuente")
	h.ejecutar(c2)
	check(doc.guardar() == OK, "guardar con la fuente importada (%s)" % c2.creado)
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(doc.ruta_datos_abs()))
	check(info.get("repeticion", {}).has(ruta), "el JSON tiene el modo de repetición del modelo importado")
	check(info.get("trozos", []).size() == 4, "y el resto del JSON sigue igual")


func _naturaleza_y_pincel(doc: Mapa3DDoc, h: Historial3D, original: String) -> void:
	print("  -- naturaleza, suelo y pincel")
	var cat := CatalogoModelos3D.de(_proj)
	var nat := cat.filtrar("naturaleza", "")
	check(nat.size() == NATURALEZA.size(), "el catálogo tiene %d modelos en la carpeta «naturaleza» (%d)" % [NATURALEZA.size(), nat.size()])
	for n: String in NATURALEZA:
		var ruta := "res://graphics/bw2_campo/props/naturaleza/%s/model.glb" % n
		var inst := ModeloGlb.instanciar(_proj.path_join(ruta.trim_prefix("res://")))
		var ok: bool = inst != null and cat.por_ruta(ruta).get("categoria", "") == "naturaleza"
		var caja := ModeloGlb.caja(inst) if inst != null else AABB()
		var ds := inst != null
		if inst != null:
			for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
				for s in mi.mesh.get_surface_count():
					ds = ds and mi.mesh.surface_get_material(s) is ShaderMaterial
			inst.free()
		# El origen en el suelo y en el centro de la huella.
		check(ok and ds and caja.position.y > -0.01 and caja.position.y < 4.0 and absf(caja.get_center().x) < 4.0,
			"%s: carga con ModeloGlb, material de la DS, origen en el suelo (caja %s)" % [n, caja])
	check(not ModeloGlb.repeticion(ModeloGlb.leer_json(_proj.path_join(ARBOL.trim_prefix("res://")))).is_empty(), "el árbol conserva sus samplers (modo de repetición)")
	# Contacto con el suelo: la casa de B2W2 está apoyada (el origen en el suelo, la malla 3 más arriba).
	var casa_p: Dictionary = doc.props().filter(func(p: Dictionary) -> bool: return p["modelo"] == CASA)[0]
	var casa := ModeloGlb.instanciar(_proj.path_join(CASA.trim_prefix("res://")))
	var caja_casa := ModeloGlb.caja(casa)
	casa.free()
	var t: Transform3D = casa_p["transform"]
	check(int(Apoyo3D.medir(doc.terreno, t, caja_casa)["estado"]) == Apoyo3D.Estado.APOYADO, "la casa en su sitio: apoyada")
	var arriba := Transform3D(t.basis, t.origin + Vector3(0, 6, 0))
	var m := Apoyo3D.medir(doc.terreno, arriba, caja_casa)
	check(int(m["estado"]) == Apoyo3D.Estado.FLOTANDO and Apoyo3D.texto(m) == "flotando +6", "subida 6: %s" % Apoyo3D.texto(m))
	m = Apoyo3D.medir(doc.terreno, Transform3D(t.basis, t.origin - Vector3(0, 2.5, 0)), caja_casa)
	check(int(m["estado"]) == Apoyo3D.Estado.ENTERRADO and Apoyo3D.texto(m) == "enterrado −2,5", "bajada 2,5: %s" % Apoyo3D.texto(m))
	check(is_equal_approx(Apoyo3D.al_suelo(doc.terreno, arriba, caja_casa).origin.y, doc.terreno.altura_en(t.origin)), "«Al suelo» pone su origen en el terreno")
	# Un modelo con el origen en el centro (caja de −5 a 5): apoya la base.
	var centrada := AABB(Vector3(-5, -5, -5), Vector3(10, 10, 10))
	var tc := Apoyo3D.al_suelo(doc.terreno, Transform3D(Basis.IDENTITY, t.origin + Vector3(0, 20, 0)), centrada)
	check(is_equal_approx(tc.origin.y, doc.terreno.altura_en(t.origin) + 5.0), "con el origen en el centro, «Al suelo» apoya la base de la caja")
	# Pincel: 3 × 3 celdas de hierba (16) = 9 instancias en un solo paso de deshacer.
	var pincel := Pincel3D.new()
	pincel.tam = 3
	var caja_h := AABB(Vector3(-8, 2, -6), Vector3(16, 6, 16))
	var lado := Pincel3D.celda_del_modelo(doc, HIERBA, caja_h)
	check(lado == 16.0 and Pincel3D.celda_del_modelo(doc, ARBOL, AABB()) == 32.0, "celda del modelo: 16 la hierba, 32 el árbol")
	var punto := Vector3(900, 16, 11060)
	var c := ComandoPincel3D.new()
	var ocupadas := Pincel3D.ocupadas(doc, HIERBA, lado)
	for cel in pincel.celdas_bajo(punto, lado):
		if not ocupadas.has(cel):
			c.nuevos.append([HIERBA, pincel.transform_en(doc, cel, lado, caja_h)])
	check(h.ejecutar(c) and c.creados.size() == 9 and doc.props().size() == n0_props + 9, "pintar 3 × 3 de hierba: 9 instancias (%s…)" % c.creados[0])
	h.deshacer()
	check(doc.texto() == original, "un trazo es un solo paso de deshacer")
	h.rehacer()
	var p0: Transform3D = doc.prop(c.creados[0])["transform"]
	check(is_equal_approx(p0.origin.y, doc.terreno.altura_en(p0.origin)) and is_equal_approx(fposmod(p0.origin.x, 16.0), 8.0), "en el centro de la celda, sobre el terreno")
	check(Pincel3D.ocupadas(doc, HIERBA, lado).size() == ocupadas.size() + 9, "las celdas pintadas cuentan como ocupadas (el siguiente trazo las salta)")
	# Goma: borra las 9 (solo ese modelo) en un paso.
	pincel.solo_modelo = true
	var borrar := pincel.a_borrar(doc, pincel.celdas_bajo(punto, lado), lado, HIERBA)
	var g := ComandoPincel3D.new()
	g.borrar = borrar
	check(borrar.size() == 9 and h.ejecutar(g) and doc.props().size() == n0_props, "la goma quita las 9")
	h.deshacer()
	check(doc.props().size() == n0_props + 9, "deshacer la goma")
	h.deshacer()
	check(doc.texto() == original, "deshacer el trazo: la escena byte a byte")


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
	check(e3.vista.nodo_trozos.get_child_count() == 4 and e3.vista.nodos.size() == n0_props + 1, "la vista tiene 4 trozos y los %d props" % (n0_props + 1))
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
	check(e3.doc.props().size() == n0_props + 2 and e3.vista.seleccion.size() == 1, "colocado y elegido")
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
	# Inspector sin nada elegido: sin los valores del último prop.
	e3.vista.elegir(PackedStringArray([nombre]))
	check((e3.inspector.get_node("Suelo") as Label).text.begins_with("Sobre el suelo: "), "el inspector dice si toca el suelo (%s)" % (e3.inspector.get_node("Suelo") as Label).text)
	e3.vista.elegir(PackedStringArray())
	check((e3.inspector.get_node("Titulo") as Label).text == "Nada elegido" and not e3.inspector.get_node("Campos").visible \
		and (e3.inspector.get_node("Suelo") as Label).text.is_empty() and (e3.inspector.get_node("Modelo") as Label).text.is_empty(), "sin nada elegido, el inspector se vacía")
	# Pincel en la vista: un trazo arrastrando = un comando; la paleta cambia el modelo sin salir del pincel.
	e3.herramienta(VistaMapa3D.Herramienta.PINCEL)
	check(e3.boton_pincel.button_pressed and e3.barra_pincel.visible, "Pincel: botón y opciones")
	e3.paleta.modelo_elegido.emit(HIERBA)
	check(e3.vista.herramienta == VistaMapa3D.Herramienta.PINCEL and e3.vista.pincel.modelo == HIERBA, "elegir un modelo con el pincel puesto: sigue en el pincel")
	var n_props := e3.doc.props().size()
	var antes_trazo := e3.doc.texto()
	var v := e3.vista
	check(v.pincel.empezar(true, Vector3(900, 16, 11060)), "empieza el trazo")
	for k in 4:
		v.pincel.mover(true, Vector3(900, 16, 11060 + 16 * k))
	check(v.pincel._previas.get_child_count() == 4 and e3.doc.props().size() == n_props, "mientras se pinta solo hay vista previa (4)")
	v.pincel.terminar()
	var tras_trazo := e3.doc.texto()
	e3.deshacer()
	var un_paso := e3.doc.texto() == antes_trazo
	e3.rehacer()
	check(e3.doc.props().size() == n_props + 4 and un_paso, "al soltar: 4 instancias en un paso de deshacer")
	v.pincel.empezar(true, Vector3(900, 16, 11060))
	v.pincel.mover(true, Vector3(900, 16, 11108))
	check(v.pincel.terminar() == null and e3.doc.texto() == tras_trazo, "repasar no pone otra encima (celdas ocupadas)")
	e3.herramienta(VistaMapa3D.Herramienta.GOMA)
	v.pincel.empezar(true, Vector3(900, 16, 11076))
	v.pincel.terminar()
	check(e3.doc.props().size() == n_props + 3, "la goma quita una")
	e3.deshacer()
	e3.deshacer()
	check(e3.doc.props().size() == n_props, "deshacer goma y trazo")
	e3.herramienta(VistaMapa3D.Herramienta.SELECCIONAR)
	check(not e3.barra_pincel.visible, "sin pincel, sin sus opciones")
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
