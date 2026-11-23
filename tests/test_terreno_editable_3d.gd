extends Node
## Terreno editable de los mapas 3D (capa «TerrenoEditable»; docs/EDITOR_MAPAS_3D.md, «Terreno», y
## docs/MAPA_3D_BW2.md) sobre un proyecto nuevo desde la plantilla, con Ciudad Hiún:
##   - núcleo del editor (CapaTerreno3D, ComandoTerreno3D): subir una meseta, rampa, escalera, pintar
##     hierba alta y agua (tipo de B2W2), ampliar el mapa en una celda vacía de la matriz; cada trazo
##     es un paso de deshacer que deja la escena byte a byte; guardar y volver a leer; quitar la capa
##     entera deja la escena como estaba;
##   - bordes automáticos (FRANJAS y PIE): el pie gake01a de la meseta, la orilla shore01 / kawa_fuchi del
##     agua y la hierba michi01a sobre el camino salen donde tocan; las esquinas de fuera y de dentro sin
##     huecos ni solapes (áreas de las franjas y del pie en un estanque y una meseta en L); la casilla
##     «Bordes» (bordes = false en la escena, un paso de deshacer) y las texturas que falten;
##   - interfaz: la fila de pinceles, un trazo arrastrado de varias casillas = un paso de deshacer, la
##     malla en la vista, el cursor sobre la capa y los bordes de la capa «Colisiones»;
##   - en el juego (tests/data/terreno_editable_3d_probe.gd.txt): Mapa3DBW2 con la capa: alturas, tipo,
##     colisión del acantilado, rampa, malla con el material de la DS; y editor y juego dan lo mismo
##     (alturas, tipos, paso, número de triángulos de cada textura y la huella de todos sus vértices y uv,
##     también en los escenarios de bordes), y la orilla kawa_fuchi se anima con AnimacionesPatronBW2.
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
## Colisión pintada y recorte de lo horneado en los trozos (las pone _interfaz; las mira la sonda).
var bloqueada := Vector2i(-1, -1)
var recortada := Vector2i(-1, -1)


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = NovaTemp.dir().path_join("nova_terreno_3d_%d" % Time.get_ticks_usec())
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
	# La plantilla ya trae una capa pintada: la prueba empieza con la escena sin ella.
	if doc.tscn.nodo("TerrenoEditable") != null:
		var vacia_capa := CapaTerreno3D.new()
		vacia_capa.texturas = doc.terreno.capa.texturas
		vacia_capa.escribir(doc)
		check(doc.guardar() == OK, "quitar la capa de la plantilla para empezar")
		doc = Mapa3DDoc.abrir(_proj, ZONA)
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
	_nucleo_colisiones(doc, h)
	_nucleo_bordes(doc, h)
	_recorte_sintetico()


## Colisión pintada y recortes en la capa: van a la escena, se deshacen byte a byte y mandan sobre el tipo.
func _nucleo_colisiones(doc: Mapa3DDoc, h: Historial3D) -> void:
	var antes := doc.texto()
	var libre := meseta + Vector2i(-2, 3)
	check(not doc.terreno.bloquea(libre), "casilla libre para la colisión pintada")
	check(_trazo(h, func(c: CapaTerreno3D) -> void:
		c.colisiones[libre] = 1
		c.recortes[libre + Vector2i(1, 0)] = true, "Bloquear"), "bloquear una casilla y recortar otra")
	check(doc.terreno.bloquea(libre) and not doc.terreno.bloquea_sin_forzar(libre), "la colisión pintada bloquea sin cambiar el suelo")
	var t := doc.texto()
	check("colisiones = PackedInt32Array(%d, %d, 1)" % [libre.x, libre.y] in t and "recortes = PackedInt32Array(%d, %d)" % [libre.x + 1, libre.y] in t, "colisiones y recortes en la escena")
	check(CapaTerreno3D.leer(doc).firma() == doc.terreno.capa.firma(), "se vuelven a leer igual")
	h.deshacer()
	check(doc.texto() == antes and not doc.terreno.bloquea(libre), "deshacer: la escena byte a byte")
	# Liberar una casilla que bloquea en B2W2.
	var dura := Vector2i(-1, -1)
	for c in doc.terreno.casillas():
		if doc.terreno.bloquea(c) and not doc.terreno.terreno_en(Terreno3D.centro_casilla(c)).is_empty():
			dura = c
			break
	_trazo(h, func(c: CapaTerreno3D) -> void: c.colisiones[dura] = 0, "Liberar")
	check(not doc.terreno.bloquea(dura), "liberar una casilla que bloquea en B2W2 (%s)" % dura)
	h.deshacer()
	check(doc.texto() == antes, "y deshacerlo")
	# Solo con colisiones (sin casillas) el nodo se queda; sin nada, se quita.
	var sola := CapaTerreno3D.new()
	sola.colisiones[libre] = 1
	check(not sola.vacia() and CapaTerreno3D.new().vacia(), "una capa con solo colisiones no está vacía")


## Bordes automáticos sobre la capa de la prueba y en escenarios hechos a mano.
func _nucleo_bordes(doc: Mapa3DDoc, h: Historial3D) -> void:
	print("  -- bordes automáticos")
	var editor_txt := FileAccess.get_file_as_string("res://main/Tool/editor_mapas/tres_d/nucleo/capa_terreno_3d.gd")
	var juego_txt := FileAccess.get_file_as_string("res://_templates/project_base/scripts/maps3d/terreno_editable_bw2.gd")
	var iguales := true
	for tramo: Array in [["const MAT_HIERBA", "## Tamaño de las texturas"], ["# --- Malla", "## Triángulos de la geometría"]]:
		var a := _tramo(editor_txt, tramo[0], tramo[1])
		iguales = iguales and not a.is_empty() and a == _tramo(juego_txt, tramo[0], tramo[1])
	check(iguales, "materiales, bordes y malla: el editor es copia exacta del juego")
	var g := doc.terreno.capa.geometria_de(_proj)
	var agua := meseta + Vector2i(1, -1)
	# gake01a es también la tapa de la Roca (en lo alto de la meseta): el pie es lo de más abajo.
	var hm := doc.terreno.altura_en(Terreno3D.centro_casilla(meseta))
	var pie_fuera := true
	var n_pie := 0
	for v: Vector3 in (g["gake01a"][0] if g.has("gake01a") else PackedVector3Array()):
		if v.y > hm - 1.0:
			continue
		n_pie += 1
		var c := Terreno3D.casilla_de(v + Vector3(0.01, 0, 0.01))
		var c2 := Terreno3D.casilla_de(v - Vector3(0.01, 0, 0.01))
		pie_fuera = pie_fuera and not (doc.terreno.capa.tiene(c) and doc.terreno.capa.tiene(c2) and c == c2)
	check(n_pie > 0 and pie_fuera, "el pie de roca (gake01a) al pie de la meseta, fuera de ella")
	check(g.has("shore01") and g.has("kawa_fuchi.1") and _dentro(g["shore01"][0], [agua]) and _dentro(g["kawa_fuchi.1"][0], [agua]),
			"la orilla (shore01 y kawa_fuchi) solo en la casilla de agua")
	check(not g.has("michi01a"), "sin camino no hay borde de camino")
	var camino := meseta + Vector2i(-1, 0)
	check(_trazo(h, func(c: CapaTerreno3D) -> void: c.pintar(camino, CapaTerreno3D.MAT_CAMINO), "Pintar"), "pintar camino en la meseta")
	g = doc.terreno.capa.geometria_de(_proj)
	check(g.has("michi01a") and _dentro(g["michi01a"][0], [camino]), "la hierba sobre el camino (michi01a) solo en la casilla de camino")
	# Quitar los bordes: «bordes = false» en la escena, un paso de deshacer.
	var con_texto := doc.texto()
	var sin := doc.terreno.capa.duplicar()
	sin.bordes = false
	check(h.ejecutar(ComandoTerreno3D.new(sin, "Sin bordes")) and "bordes = false" in doc.texto() and not CapaTerreno3D.leer(doc).bordes, "quitar los bordes: «bordes = false» en la escena")
	var g0 := doc.terreno.capa.geometria_de(_proj)
	var ninguno := true
	for t in ["shore01", "kawa_fuchi.1", "michi01a"]:
		ninguno = ninguno and not g0.has(t)
	for v: Vector3 in (g0["gake01a"][0] if g0.has("gake01a") else PackedVector3Array()):
		ninguno = ninguno and v.y > hm - 1.0
	check(ninguno and g0.has("gake1_1") and g0.has("yamagake01"), "sin bordes: ni pie, ni orilla, ni borde de camino (la pared sigue: %s)" % ", ".join(g0.keys()))
	h.deshacer()
	check(doc.texto() == con_texto and doc.terreno.capa.bordes, "deshacerlo: vuelven y la escena byte a byte")
	var g1 := CapaTerreno3D.geometria(doc.terreno.capa.celdas, doc.terreno.capa.altura_base, true, func(t: String) -> bool: return t != "shore01")
	check(not g1.has("shore01") and g1.has("kawa_fuchi.1"), "una textura de borde que no está en el juego de texturas no se pone")
	check(doc.guardar() == OK, "guardar con el camino")
	# Esquinas de fuera y de dentro sin huecos ni solapes: el área de cada franja es la de la banda de
	# su ancho por dentro del borde (en L, la esquina de dentro cuenta lo mismo que una de fuera).
	var esc := _sinteticos()
	var ge := CapaTerreno3D.geometria(esc["estanque"], Callable())
	var a_shore := _area_llana(ge, "shore01")
	var a_kawa := _area_llana(ge, "kawa_fuchi.1")
	check(absf(a_shore - 704.0) < 0.01 and absf(a_kawa - 1008.0) < 0.01, "estanque en L: orilla sin huecos ni solapes (shore01 %.1f de 704, kawa_fuchi %.1f de 1008)" % [a_shore, a_kawa])
	var dentro_agua := true
	for t in ["shore01", "kawa_fuchi.1"]:
		var celdas_agua: Array = []
		for c: Vector2i in esc["estanque"]:
			if CapaTerreno3D.material(int(esc["estanque"][c][1])) == CapaTerreno3D.MAT_AGUA:
				celdas_agua.append(c)
		dentro_agua = dentro_agua and _dentro(ge[t][0], celdas_agua)
	check(dentro_agua, "la orilla, dentro del agua")
	var gm := CapaTerreno3D.geometria(esc["meseta"], Callable())
	var a_pie := _area_planta(gm, "gake01a")
	check(absf(a_pie - 832.0) < 0.01, "meseta en L: el pie rodea la pared sin huecos ni solapes (planta %.1f de 832)" % a_pie)
	var gc := CapaTerreno3D.geometria(esc["camino"], Callable())
	var celdas_camino: Array = []
	for c: Vector2i in esc["camino"]:
		if CapaTerreno3D.material(int(esc["camino"][c][1])) == CapaTerreno3D.MAT_CAMINO:
			celdas_camino.append(c)
	check(gc.has("michi01a") and _dentro(gc["michi01a"][0], celdas_camino) and _area_llana(gc, "michi01a") > 0.0, "camino en T: la hierba de michi01a solo sobre el camino")
	var sin_bordes := CapaTerreno3D.geometria(esc["camino"], Callable(), false)
	check(not sin_bordes.has("michi01a") and CapaTerreno3D.triangulos(sin_bordes) < CapaTerreno3D.triangulos(gc), "con_bordes = false: sin franjas")


## Escenarios de bordes (casillas de la capa, sin trozos): un estanque en L, una meseta en L y un camino en T,
## en un prado de 7 × 7 a altura 0. La L: 3 × 3 sin la casilla del noreste.
static func _sinteticos() -> Dictionary:
	var out := {}
	for nombre in ["estanque", "meseta", "camino"]:
		var celdas := {}
		for z in 7:
			for x in 7:
				celdas[Vector2i(x, z)] = [0, CapaTerreno3D.forma_de(CapaTerreno3D.MAT_HIERBA), 0x800000]
		for z in range(2, 5):
			for x in range(2, 5):
				if Vector2i(x, z) == Vector2i(4, 2):
					continue
				if nombre == "estanque":
					celdas[Vector2i(x, z)] = [0, CapaTerreno3D.forma_de(CapaTerreno3D.MAT_AGUA), 0x56003d]
				elif nombre == "meseta":
					celdas[Vector2i(x, z)] = [16, CapaTerreno3D.forma_de(CapaTerreno3D.MAT_HIERBA), 0x800000]
		if nombre == "camino":
			for k: Vector2i in [Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(3, 4), Vector2i(3, 5)]:
				celdas[k] = [0, CapaTerreno3D.forma_de(CapaTerreno3D.MAT_CAMINO), 0x800000]
		out[nombre] = celdas
	return out


## El texto entre dos marcas (la primera incluida).
static func _tramo(texto: String, desde: String, hasta: String) -> String:
	var a := texto.find(desde)
	var b := texto.find(hasta, a)
	return "" if a < 0 or b < 0 else texto.substr(a, b - a)


## ¿Todos los vértices caen dentro de (o en el borde de) esas casillas?
static func _dentro(v: PackedVector3Array, celdas: Array) -> bool:
	for p: Vector3 in v:
		var ok := false
		for c: Vector2i in celdas:
			ok = ok or (p.x >= c.x * 16.0 - 0.001 and p.x <= c.x * 16.0 + 16.001 and p.z >= c.y * 16.0 - 0.001 and p.z <= c.y * 16.0 + 16.001)
		if not ok:
			return false
	return not v.is_empty()


## Área de los triángulos llanos de una textura (sin los cantos verticales).
static func _area_llana(g: Dictionary, tex: String) -> float:
	var a := 0.0
	if not g.has(tex):
		return a
	var v: PackedVector3Array = g[tex][0]
	for i in range(0, v.size(), 3):
		if absf(v[i].y - v[i + 1].y) < 0.001 and absf(v[i].y - v[i + 2].y) < 0.001:
			a += absf((v[i + 1] - v[i]).cross(v[i + 2] - v[i]).y) * 0.5
	return a


## Área en planta (proyectada en x, z) de los triángulos de una textura.
static func _area_planta(g: Dictionary, tex: String) -> float:
	var a := 0.0
	if not g.has(tex):
		return a
	var v: PackedVector3Array = g[tex][0]
	for i in range(0, v.size(), 3):
		a += absf((v[i + 1] - v[i]).cross(v[i + 2] - v[i]).y) * 0.5
	return a


## Huella de una geometría (texturas, vértices y uv redondeados) para comparar el editor y el juego.
static func huella(g: Dictionary) -> String:
	var nombres: Array = g.keys()
	nombres.sort()
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	for t: String in nombres:
		ctx.update(t.to_utf8_buffer())
		var v: PackedVector3Array = g[t][0]
		var uv: PackedVector2Array = g[t][1]
		var trozo := PackedStringArray()
		for i in v.size():
			trozo.append("%.3f,%.3f,%.3f,%.3f,%.3f" % [v[i].x, v[i].y, v[i].z, uv[i].x, uv[i].y])
		ctx.update(";".join(trozo).to_utf8_buffer())
	return ctx.finish().hex_encode()


## RecorteTrozos3D sobre una malla hecha a mano: suelo y un plano vertical que cruza dos casillas.
func _recorte_sintetico() -> void:
	var editor_txt := FileAccess.get_file_as_string("res://main/Tool/editor_mapas/tres_d/nucleo/recorte_trozos_3d.gd")
	var juego_txt := FileAccess.get_file_as_string("res://_templates/project_base/scripts/maps3d/recorte_trozos_bw2.gd")
	check(not editor_txt.is_empty() and editor_txt.replace("class_name RecorteTrozos3D", "class_name RecorteTrozosBW2") == juego_txt, "el recorte del editor es copia exacta del del juego")
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	# Suelo de 32 × 16 (casillas (0,0) y (1,0)) a altura 0 y un plano vertical en z = 8 de x 0 a 32, alto 16.
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(0, 0, 0), Vector3(32, 0, 0), Vector3(32, 0, 16), Vector3(0, 0, 0), Vector3(32, 0, 16), Vector3(0, 0, 16),
		Vector3(0, 0, 8), Vector3(32, 0, 8), Vector3(32, 16, 8), Vector3(0, 0, 8), Vector3(32, 16, 8), Vector3(0, 16, 8)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1),
		Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(0, 0)])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var suelo := func(_p: Vector3) -> Variant: return 0.0
	check(RecorteTrozos3D.recortar(m, Transform3D.IDENTITY, {Vector2i(5, 5): true}, suelo) == null, "sin tocar casillas recortadas: nada que hacer")
	var r := RecorteTrozos3D.recortar(m, Transform3D.IDENTITY, {Vector2i(1, 0): true}, suelo)
	check(r != null and r.get_surface_count() == 1, "recorta la malla")
	var v: PackedVector3Array = r.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = r.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	var arriba_dentro := 0
	var arriba_fuera := 0
	var area_suelo := 0.0
	var uv_ok := true
	for i in range(0, v.size(), 3):
		var c := (v[i] + v[i + 1] + v[i + 2]) / 3.0
		if c.y > 1.0:
			if c.x > 16.0:
				arriba_dentro += 1
			else:
				arriba_fuera += 1
				for j in 3:
					# u = x / 32 en el plano.
					uv_ok = uv_ok and absf(uv[i + j].x - v[i + j].x / 32.0) < 0.001
		else:
			area_suelo += ((v[i + 1] - v[i]).cross(v[i + 2] - v[i])).length() / 2.0
	check(arriba_dentro == 0 and arriba_fuera > 0, "quita el plano en la casilla recortada y deja el de la otra")
	check(uv_ok, "lo cortado conserva la UV interpolada")
	check(absf(area_suelo - 512.0) < 0.5, "el suelo se queda entero (área %.1f)" % area_suelo)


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
	check(ht != null and ht.botones.size() == 11 and ht.lista_material.item_count == CapaTerreno3D.MATERIALES.size(), "fila de pinceles: 11 botones (terreno y colisión) y los materiales")
	check(e3.doc.terreno.capa.celdas.size() > 9, "abre la capa guardada (%d casillas)" % e3.doc.terreno.capa.celdas.size())
	check(ht._malla.mesh != null and ht._malla.mesh.get_surface_count() >= 5, "la vista dibuja la capa (%d superficies)" % ht._malla.mesh.get_surface_count())
	var mat_ok := true
	for s in ht._malla.mesh.get_surface_count():
		mat_ok = mat_ok and ht._malla.mesh.surface_get_material(s) is ShaderMaterial
	check(mat_ok, "con el material de la DS")
	check(ht._bordes.mesh != null and ht._bordes.mesh.get_surface_count() == 1, "la capa «Colisiones» enseña los bordes del acantilado")
	# La casilla «Bordes»: quitarlos y ponerlos es un paso de deshacer y la vista cambia.
	var con_bordes := ht._malla.mesh.get_surface_count()
	var texto_bordes := e3.doc.texto()
	var n_bordes := e3.historial.entradas().size()
	check(ht.casilla_bordes != null and ht.casilla_bordes.button_pressed, "casilla «Bordes» marcada")
	ht.casilla_bordes.button_pressed = false
	check(not e3.doc.terreno.capa.bordes and "bordes = false" in e3.doc.texto() and e3.historial.entradas().size() == n_bordes + 1, "desmarcarla quita los bordes (un paso de deshacer)")
	check(ht._malla.mesh.get_surface_count() < con_bordes, "la vista, sin las texturas de borde (%d de %d superficies)" % [ht._malla.mesh.get_surface_count(), con_bordes])
	e3.deshacer()
	check(e3.doc.texto() == texto_bordes and ht.casilla_bordes.button_pressed and ht._malla.mesh.get_surface_count() == con_bordes, "deshacer: vuelven y la casilla se marca")
	# Rehacer y volver a marcarla (sin dejar nada por rehacer para lo que sigue).
	e3.rehacer()
	check(not ht.casilla_bordes.button_pressed, "rehacer: la casilla se desmarca")
	ht.casilla_bordes.button_pressed = true
	check(e3.doc.texto() == texto_bordes and e3.doc.terreno.capa.bordes, "volver a marcarla: la escena como estaba")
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
	_interfaz_colisiones(e3, ht)
	e3.herramienta(VistaMapa3D.Herramienta.SELECCIONAR)
	check(not ht.botones[Pincel.PINTAR].button_pressed and e3.vista.herramienta == VistaMapa3D.Herramienta.SELECCIONAR, "Seleccionar suelta el pincel")
	editor.check_3d.button_pressed = false


## Triángulos de las mallas de los trozos de la vista que sobresalen del suelo, por casilla.
func _sobresalen(e3: EditorMapas3D) -> Dictionary:
	var out := {}
	var t := e3.doc.terreno
	for mi: MeshInstance3D in e3.vista.nodo_trozos.find_children("*", "MeshInstance3D", true, false):
		var xf := Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != e3.vista.nodo_trozos:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var cuenta := idx.size() if not idx.is_empty() else v.size()
			for i in range(0, cuenta, 3):
				var p := Vector3.ZERO
				for j in 3:
					p += xf * v[idx[i + j] if not idx.is_empty() else i + j]
				p /= 3.0
				var h: Variant = t._altura_base(p)
				if h != null and p.y > float(h) + 1.0:
					var c := Terreno3D.casilla_de(p)
					out[c] = int(out.get(c, 0)) + 1
	return out


## Bloquear y Recortar desde la interfaz: la colisión se ve y lo horneado en los trozos desaparece de la vista.
func _interfaz_colisiones(e3: EditorMapas3D, ht: HerrTerreno3D) -> void:
	var t := e3.doc.terreno
	bloqueada = meseta + Vector2i(-2, 3)
	ht.lista_tamano.select(0)
	ht.lista_tamano.item_selected.emit(0)
	ht.elegir(Pincel.BLOQUEAR)
	check(e3.check_colisiones.button_pressed, "elegir Bloquear enciende «Colisiones»")
	check(ht.trazo([bloqueada] as Array[Vector2i]) and t.bloquea(bloqueada), "Bloquear: la casilla bloquea")
	# Una casilla con algo horneado que sobresale del suelo (un árbol, un seto…) y bloquea.
	var antes := _sobresalen(e3)
	var llegada := Vector2i(int(e3.doc.info["llegada"][0]), int(e3.doc.info["llegada"][1]))
	var mejor := INF
	for c: Vector2i in antes:
		if int(antes[c]) >= 4 and t.bloquea_sin_forzar(c) and not t.capa.tiene(c):
			var d := Vector2(c - llegada).length()
			if d < mejor:
				mejor = d
				recortada = c
	check(recortada != Vector2i(-1, -1), "hay algo horneado en los trozos que bloquea (%s, %d triángulos)" % [recortada, int(antes.get(recortada, 0))])
	ht.elegir(Pincel.RECORTAR)
	check(ht.trazo([recortada] as Array[Vector2i]), "Recortar: un trazo")
	var despues := _sobresalen(e3)
	check(int(despues.get(recortada, 0)) == 0, "ya no sobresale nada en la casilla recortada")
	var vecinas_ok := true
	for c: Vector2i in antes:
		if c != recortada and maxi(absi(c.x - recortada.x), absi(c.y - recortada.y)) >= 2:
			vecinas_ok = vecinas_ok and int(despues.get(c, 0)) >= int(antes[c])
	check(vecinas_ok, "lo de las otras casillas sigue")
	check(not t.bloquea(recortada) and t.capa.colisiones.get(recortada) == 0, "«y su colisión»: se puede pisar")
	e3.deshacer()
	check(int(_sobresalen(e3).get(recortada, 0)) == int(antes[recortada]) and t.bloquea(recortada), "deshacer: vuelve lo horneado y su colisión")
	e3.rehacer()
	check(e3.guardar() == OK, "guardar con colisiones y recortes")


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
	var g := capa.geometria_de(_proj)
	var tris := {}
	for tex: String in g:
		tris[tex] = (g[tex][0] as PackedVector3Array).size() / 3
	var sinteticos := []
	var esc := _sinteticos()
	for nombre: String in esc:
		var c := CapaTerreno3D.new()
		c.celdas = esc[nombre]
		sinteticos.append([nombre, Array(c.datos()), huella(CapaTerreno3D.geometria(c.celdas, Callable()))])
	check(g.has("michi01a") and g.has("shore01") and g.has("gake01a"), "la capa guardada tiene sus bordes (%s)" % ", ".join(g.keys()))
	var esperado := {"puntos": puntos, "pares": pares, "triangulos": tris, "huella": huella(g), "sinteticos": sinteticos,
		"meseta": [meseta.x, meseta.y], "rampa": [rampa_c.x, rampa_c.y], "vacia": [vacia.x, vacia.y],
		"bloqueada": [bloqueada.x, bloqueada.y], "recortada": [recortada.x, recortada.y]}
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
