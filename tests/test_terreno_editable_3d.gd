extends Node
## Terreno editable de los mapas 3D (capa «TerrenoEditable»; docs/EDITOR_MAPAS_3D.md, «Terreno», y
## docs/MAPA_3D_BW2.md) sobre un proyecto nuevo desde la plantilla, con Ciudad Hiún:
##   - núcleo del editor (CapaTerreno3D, ComandoTerreno3D): subir una meseta, rampa, escalera, pintar
##     hierba alta y agua (tipo de B2W2), ampliar el mapa en una celda vacía de la matriz; cada trazo
##     es un paso de deshacer que deja la escena byte a byte; guardar y volver a leer; quitar la capa
##     entera deja la escena como estaba;
##   - interfaz: la fila de pinceles, un trazo arrastrado de varias casillas = un paso de deshacer, la
##     malla en la vista, el cursor sobre la capa y los bordes de la capa «Colisiones»;
##   - en el juego (tests/data/terreno_editable_3d_probe.gd.txt): Mapa3DBW2 con la capa: alturas, tipo,
##     colisión del acantilado, rampa, malla con el material de la DS; y editor y juego dan lo mismo
##     (alturas, tipos, paso y número de triángulos de cada textura).
##   timeout 900 godot --headless --path . res://tests/test_terreno_editable_3d.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"
const ZONA := "aspertia_city"
const Pincel := HerrTerreno3D.Pincel

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas
## Casillas de la prueba (las calcula _nucleo; la sonda del juego las vuelve a mirar).
var meseta := Vector2i.ZERO
var rampa_c := Vector2i.ZERO
var vacia := Vector2i(20, 690)


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_terreno_3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "Terreno3D") == OK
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


## Un trazo de pincel sobre la capa del documento, como lo hace HerrTerreno3D: copia, cambia y un
## ComandoTerreno3D.
func _trazo(h: Historial3D, f: Callable, nombre: String) -> bool:
	var c := h.doc.terreno.capa.duplicar()
	f.call(c)
	return h.ejecutar(ComandoTerreno3D.new(c, nombre))


func _nucleo() -> void:
	print("  -- núcleo del editor")
	var doc := Mapa3DDoc.abrir(_proj, ZONA)
	check(doc.error.is_empty(), "abre Ciudad Hiún")
	var original := doc.texto()
	var capa := doc.terreno.capa
	check(capa.celdas.is_empty() and doc.tscn.nodo("TerrenoEditable") == null, "sin capa de terreno al empezar")
	check(capa.texturas == "res://graphics/bw2_campo/mapas/texturas/aspertia_city", "juego de texturas del área (%s)" % capa.texturas)
	var llegada := Vector2i(int(doc.info["llegada"][0]), int(doc.info["llegada"][1]))
	meseta = _zona_llana(doc.terreno, llegada)
	check(meseta != Vector2i(-1, -1), "hay una zona llana (±1) de 4×6 cerca de la llegada (%s)" % meseta)
	rampa_c = meseta + Vector2i(0, 2)
	var base := capa.altura_de(meseta)
	var suelo := doc.terreno.altura_en(Terreno3D.centro_casilla(meseta))
	check(absf(base - suelo) <= 4.0, "altura de partida = la del suelo redondeada a 8 (%d, suelo %.2f)" % [base, suelo])
	var h := Historial3D.new(doc)
	# Subir una meseta de 3×3 (un trazo).
	check(_trazo(h, func(c: CapaTerreno3D) -> void:
		for k in CapaTerreno3D.pincel(meseta, 3):
			c.poner_altura(k, c.altura_de(k) + 16, CapaTerreno3D.MAT_HIERBA), "Subir"), "subir una meseta 3×3")
	check(h.entradas().size() == 1, "un paso de deshacer")
	var texto_meseta := doc.texto()
	check("[node name=\"TerrenoEditable\" type=\"Node3D\" parent=\".\"]" in texto_meseta and "casillas = PackedInt32Array(" in texto_meseta and "scripts/maps3d/terreno_editable_bw2.gd" in texto_meseta, "la capa va en la escena (nodo TerrenoEditable con su script)")
	check(doc.terreno.capa.celdas.size() == 9, "9 casillas en la capa")
	var hm := doc.terreno.altura_en(Terreno3D.centro_casilla(meseta))
	check(is_equal_approx(hm, base + 16.0), "la meseta, 16 más arriba (%.1f)" % hm)
	check(not doc.terreno.bloquea(meseta), "se puede estar encima")
	var borde_sur := meseta + Vector2i(0, 1)
	var fuera := meseta + Vector2i(1, 2)
	check(not doc.terreno.puede_pasar(fuera, fuera + Vector2i(0, -1)), "acantilado: no se sube andando (desnivel 16)")
	check(not doc.terreno.puede_pasar(borde_sur, borde_sur + Vector2i(0, 1)), "ni se baja")
	check(doc.terreno.puede_pasar(meseta, meseta + Vector2i(1, 0)), "por encima se anda")
	var g := CapaTerreno3D.geometria(doc.terreno.capa.celdas, doc.terreno.capa.altura_base)
	check(g.has("grass01ax") and g.has("yamagake01") and g.has("gake1_1"), "malla: hierba, pared de roca y su borde de hierba (%s)" % ", ".join(g.keys()))
	h.deshacer()
	check(doc.texto() == original and doc.terreno.capa.celdas.is_empty(), "deshacer el trazo: la escena byte a byte")
	h.rehacer()
	check(doc.texto() == texto_meseta and doc.terreno.capa.celdas.size() == 9, "rehacer")
	# Rampa al sur de la meseta: sube hacia el norte, de la altura del suelo a la de la meseta.
	var dir := doc.terreno.capa.direccion_rampa(rampa_c)
	check(dir == 1, "la rampa mira a la vecina más alta (norte: %d)" % dir)
	check(_trazo(h, func(c: CapaTerreno3D) -> void: c.poner_rampa(rampa_c, dir, false, CapaTerreno3D.MAT_HIERBA), "Rampa"), "poner una rampa")
	var hr := doc.terreno.altura_en(Terreno3D.centro_casilla(rampa_c))
	check(is_equal_approx(hr, base + 8.0), "a media rampa, a media altura (%.1f)" % hr)
	check(doc.terreno.puede_pasar(rampa_c, borde_sur) and doc.terreno.puede_pasar(borde_sur, rampa_c), "por la rampa se sube y se baja")
	check(doc.terreno.puede_pasar(rampa_c + Vector2i(0, 1), rampa_c), "se entra por abajo")
	check(not doc.terreno.puede_pasar(rampa_c + Vector2i(1, 0), rampa_c), "por el lado de la rampa no")
	# Escalera al oeste: sube hacia el este.
	var esc := meseta + Vector2i(-2, 0)
	check(_trazo(h, func(c: CapaTerreno3D) -> void: c.poner_rampa(esc, c.direccion_rampa(esc), true, CapaTerreno3D.MAT_HIERBA), "Escalera"), "poner una escalera")
	check(CapaTerreno3D.rampa(int(doc.terreno.capa.celdas[esc][1])) == 2 and CapaTerreno3D.escalera(int(doc.terreno.capa.celdas[esc][1])), "escalera hacia el este")
	check(CapaTerreno3D.geometria(doc.terreno.capa.celdas, doc.terreno.capa.altura_base).has("kaidan01a"), "con la textura de escalones (kaidan01a)")
	# Pintar hierba alta y agua.
	var alta := meseta + Vector2i(-1, -1)
	var agua := meseta + Vector2i(1, -1)
	check(_trazo(h, func(c: CapaTerreno3D) -> void:
		c.pintar(alta, CapaTerreno3D.MAT_HIERBA_ALTA)
		c.pintar(agua, CapaTerreno3D.MAT_AGUA), "Pintar"), "pintar hierba alta y agua")
	var ta := int(doc.terreno.terreno_en(Terreno3D.centro_casilla(alta))["tipo"])
	var tw := int(doc.terreno.terreno_en(Terreno3D.centro_casilla(agua))["tipo"])
	check(ta & 0xffff == 0x04 and (ta >> 16) & 0x4 != 0, "hierba alta: clase TILE_CLASS_GRASS y flag de encuentro (%x)" % ta)
	check((tw >> 16) & 0x2 != 0 and tw & 0xffff == 0x3d and not doc.terreno.bloquea(agua), "agua: flag de agua (la entiende el surf) (%x)" % tw)
	check(is_equal_approx(doc.terreno.altura_en(Terreno3D.centro_casilla(alta)), base + 16.0), "pintar no cambia la altura")
	# Roca: bloquea (flag de colisión).
	var roca := meseta + Vector2i(1, 1)
	_trazo(h, func(c: CapaTerreno3D) -> void: c.pintar(roca, CapaTerreno3D.MAT_ROCA), "Pintar")
	check(doc.terreno.bloquea(roca), "roca: bloquea")
	# Ampliar el mapa: una celda vacía de la matriz (sin trozo).
	var vt := Terreno3D.centro_casilla(vacia)
	check(doc.terreno.terreno_en(vt).is_empty() and doc.terreno.bloquea(vacia), "la celda vacía no tiene suelo")
	_trazo(h, func(c: CapaTerreno3D) -> void:
		for k in CapaTerreno3D.pincel(vacia, 3):
			c.poner_altura(k, c.altura_de(k) + 16, CapaTerreno3D.MAT_ARENA), "Subir")
	check(is_equal_approx(doc.terreno.altura_en(vt), 16.0) and not doc.terreno.bloquea(vacia) and doc.terreno.dentro(vt), "con la capa ya tiene suelo (arena, altura 16)")
	check(int(doc.terreno.terreno_en(vt)["tipo"]) & 0xffff == 0x0b, "de clase TILE_CLASS_SAND")
	check(doc.terreno.casillas().has(vacia), "y sale en las casillas (para la capa de colisiones)")
	check(doc.terreno.rayo(Vector3(vt.x, 300, vt.z + 100), Vector3(0, -300, -100)) != null, "el rayo del ratón la encuentra")
	# Aplanar a la altura de donde empieza el trazo.
	_trazo(h, func(c: CapaTerreno3D) -> void:
		var ini := c.altura_de(meseta)
		for k in [meseta + Vector2i(0, -2), meseta + Vector2i(1, -2)]:
			c.poner_altura(k, ini, CapaTerreno3D.MAT_HIERBA), "Aplanar")
	check(is_equal_approx(doc.terreno.altura_en(Terreno3D.centro_casilla(meseta + Vector2i(0, -2))), base + 16.0), "aplanar: a la altura de la meseta")
	# Deshacer todo, rehacer todo.
	var final := doc.texto()
	var pasos := h.entradas().size()
	for i in pasos:
		h.deshacer()
	check(doc.texto() == original, "deshacer los %d trazos: la escena byte a byte" % pasos)
	for i in pasos:
		h.rehacer()
	check(doc.texto() == final, "rehacerlos")
	# Guardar y volver a leer.
	check(doc.guardar() == OK, "guardar")
	var otra := Mapa3DDoc.abrir(_proj, ZONA)
	check(otra.terreno.capa.datos() == doc.terreno.capa.datos() and otra.texto() == final, "al volver a leer, la misma capa")
	check(TscnDocumento.leer(doc.ruta_escena_abs()).error.is_empty(), "la escena guardada se lee bien")
	# Quitar la capa entera: la escena como estaba.
	var copia := doc.terreno.capa.duplicar()
	copia.celdas.clear()
	h.ejecutar(ComandoTerreno3D.new(copia, "Quitar"))
	check(doc.texto() == original and doc.tscn.nodo("TerrenoEditable") == null, "quitar toda la capa: la escena como estaba")
	h.deshacer()
	check(doc.texto() == final, "y deshacerlo")
	# El tipo con el bit alto (32 bits con signo en el PackedInt32Array) vuelve igual.
	var neg := CapaTerreno3D.new()
	neg.celdas[Vector2i(1, 2)] = [8, 0, 0x80000001]
	check(CapaTerreno3D.celdas_de(neg.datos())[Vector2i(1, 2)][2] == 0x80000001, "tipo de 32 bits: ida y vuelta")


## Una casilla con una zona de 4×6 casillas (x -2..1, z -2..3) de suelo de B2W2 llano (todas a la misma altura y sin colisión)
## cerca de la llegada, para que los desniveles de la prueba sean solo los de la capa.
func _zona_llana(t: Terreno3D, desde: Vector2i) -> Vector2i:
	for r in range(0, 24):
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var c := desde + Vector2i(dx, dz)
				var h := t.altura_en(Terreno3D.centro_casilla(c))
				var ok := true
				var zona: Array[Vector2i] = []
				for z in range(-2, 4):
					for x in range(-2, 2):
						zona.append(c + Vector2i(x, z))
				for k in zona:
					var p := Terreno3D.centro_casilla(k)
					if t.bloquea(k) or absf(t.altura_en(p) - h) > 1.0 or absf(t.altura_en(p + Vector3(7.5, 0, 7.5)) - h) > 1.0 or absf(t.altura_en(p - Vector3(7.5, 0, 7.5)) - h) > 1.0:
						ok = false
						break
				if ok:
					return c
	return Vector2i(-1, -1)


func _interfaz() -> void:
	print("  -- interfaz")
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	editor.size = Vector2(1400, 800)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	editor.check_3d.button_pressed = true
	await get_tree().process_frame
	var e3 := editor.editor_3d
	var ht := e3.herr_terreno
	check(ht != null and ht.botones.size() == 7 and ht.lista_material.item_count == CapaTerreno3D.MATERIALES.size(), "fila de pinceles: 7 botones y los materiales")
	check(e3.doc.terreno.capa.celdas.size() > 9, "abre la capa guardada (%d casillas)" % e3.doc.terreno.capa.celdas.size())
	check(ht._malla.mesh != null and ht._malla.mesh.get_surface_count() >= 5, "la vista dibuja la capa (%d superficies)" % ht._malla.mesh.get_surface_count())
	var mat_ok := true
	for s in ht._malla.mesh.get_surface_count():
		mat_ok = mat_ok and ht._malla.mesh.surface_get_material(s) is ShaderMaterial
	check(mat_ok, "con el material de la DS")
	check(ht._bordes.mesh != null and ht._bordes.mesh.get_surface_count() == 1, "la capa «Colisiones» enseña los bordes del acantilado")
	ht.elegir(Pincel.SUBIR)
	check(e3.vista.herramienta == VistaMapa3D.Herramienta.TERRENO and ht.botones[Pincel.SUBIR].button_pressed and not e3.boton_seleccionar.button_pressed, "elegir Subir pone la herramienta Terreno")
	# Un trazo arrastrado por tres casillas con pincel 3×3, por las señales de la vista.
	ht.lista_tamano.select(1)
	ht.lista_tamano.item_selected.emit(1)
	var antes := e3.doc.texto()
	var n := e3.historial.entradas().size()
	var c0 := meseta + Vector2i(6, 0)
	var previas := {}
	for k in range(-2, 5):
		for z in range(-1, 2):
			previas[c0 + Vector2i(k, z)] = e3.doc.terreno.capa.altura_de(c0 + Vector2i(k, z))
	e3.vista.trazo_terreno.emit(0, c0)
	e3.vista.trazo_terreno.emit(1, c0 + Vector2i(1, 0))
	e3.vista.trazo_terreno.emit(1, c0 + Vector2i(2, 0))
	check(e3.doc.texto() == antes, "mientras se arrastra, la escena no cambia (solo la vista previa)")
	e3.vista.trazo_terreno.emit(2, c0 + Vector2i(2, 0))
	check(e3.historial.entradas().size() == n + 1, "el trazo entero es un paso de deshacer")
	var subidas := 0
	var bien := true
	for k: Vector2i in previas:
		var ahora := e3.doc.terreno.capa.altura_de(k)
		var dentro := k.x >= c0.x - 1 and k.x <= c0.x + 3
		bien = bien and ahora == int(previas[k]) + (16 if dentro else 0)
		subidas += 1 if dentro else 0
	check(bien and subidas == 15, "3×3 a lo largo del trazo (15 casillas), cada una subida una vez")
	e3.deshacer()
	check(e3.doc.texto() == antes, "deshacer el trazo: la escena byte a byte")
	# El ratón cae sobre la meseta: el cursor y «Al suelo» se apoyan en la capa.
	await get_tree().process_frame
	var cm := Terreno3D.centro_casilla(meseta)
	cm.y = e3.doc.terreno.altura_en(cm)
	e3.vista.pivote = cm
	e3.vista.vista_bw2()
	var escala := e3.vista.size / Vector2(e3.vista.vp.size)
	var hit: Variant = e3.vista.punto_en(e3.vista.camara.unproject_position(cm) * escala)
	check(hit != null and (hit as Vector3).distance_to(cm) < 2.0, "el punto bajo el ratón está encima de la meseta (%s)" % str(hit))
	ht.elegir(Pincel.PINTAR)
	check(not ht.trazo([] as Array[Vector2i]), "un trazo vacío no hace nada")
	e3.herramienta(VistaMapa3D.Herramienta.SELECCIONAR)
	check(not ht.botones[Pincel.PINTAR].button_pressed and e3.vista.herramienta == VistaMapa3D.Herramienta.SELECCIONAR, "Seleccionar suelta el pincel")
	editor.check_3d.button_pressed = false


func _juego() -> void:
	print("  -- en el juego")
	var doc := Mapa3DDoc.abrir(_proj, ZONA)
	var capa := doc.terreno.capa
	# Lo que calcula el editor, para compararlo con el juego.
	var puntos := []
	var pares := []
	var claves := CapaTerreno3D.ordenadas(capa.celdas)
	for c: Vector2i in claves:
		for d in [Vector2(0.5, 0.5), Vector2(0.1, 0.9), Vector2(0.9, 0.2)]:
			var p := Vector3((c.x + d.x) * 16.0, 0, (c.y + d.y) * 16.0)
			var t := doc.terreno.terreno_en(p)
			puntos.append([p.x, p.z, t.get("altura", null), t.get("tipo", null)])
		for v: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
			pares.append([c.x, c.y, c.x + v.x, c.y + v.y, capa.permite_paso(c, c + v)])
	var g := CapaTerreno3D.geometria(capa.celdas, capa.altura_base)
	var tris := {}
	for tex: String in g:
		tris[tex] = (g[tex][0] as PackedVector3Array).size() / 3
	var esperado := {"puntos": puntos, "pares": pares, "triangulos": tris,
		"meseta": [meseta.x, meseta.y], "rampa": [rampa_c.x, rampa_c.y], "vacia": [vacia.x, vacia.y]}
	var f := FileAccess.open(_proj.path_join("terreno_esperado.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(esperado))
	f.close()
	check(CapaTerreno3D.triangulos(g) > 100, "el editor genera %d triángulos" % CapaTerreno3D.triangulos(g))
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/terreno_editable_3d_probe.gd.txt"))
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
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or "SCRIPT ERROR" in line or "Parse Error" in line or "ERROR" in line or "WARNING" in line:
			print("    ", line.left(300))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)


func _borrar(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_borrar(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
