extends Node
## El mapa de demostración por tiles 3D, la Ruta de Teselia (ruta_tiles; tools/rpg/build_mapa_ruta_tiles.gd)
## y el tileset Teselia con texturas sueltas de pokebw2 (tools/rpg/build_tiles3d_teselia.gd), sobre un
## proyecto nuevo desde la plantilla (docs/EDITOR_MAPAS_3D_TILES.md, «Mapa de demostración»):
##   - el tileset: sus tiles (suelos, aguas, montaña, objetos, carteles, casa) con todos sus PNG; las flores
##     animadas;
##   - el mapa en el editor: solo tiles (sin trozos ni capa de terreno), varias alturas, agua, hierba alta,
##     NPC y carteles, y el warp al mapa de ejemplo con su vuelta;
##   - en el juego (tests/data/ruta_tiles3d_probe.gd.txt): andar, chocar con el bosque, rampa y escalera,
##     hierba alta, hablar, leer el cartel, surfear y el warp de ida y vuelta.
##   timeout 900 godot --headless --path . res://tests/test_ruta_tiles3d.tscn

var failures := 0
var _base := ""
var _proj := ""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = NovaTemp.dir().path_join("nova_ruta_tiles3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base.path_join("proyecto"), "RutaTiles3D") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		_tileset()
		_mapa()
		_villa_raiz()
		_ruta_101()
		_juego()
	ModeloGlb.vaciar_cache()
	Tileset3D.vaciar_cache()
	_borrar(_base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _tileset() -> void:
	print("  -- tileset Teselia (texturas sueltas de pokebw2)")
	var ts := Tileset3D.cargar("res://data/tiles3d/teselia.json", _proj)
	check(ts.error.is_empty() and ts.orden.size() >= 25, "el tileset Teselia (%d tiles)" % ts.orden.size())
	var nombres := {}
	var faltan: Array = []
	for id in ts.orden:
		var t := ts.tile(id)
		nombres[t["nombre"]] = t
		for campo in ["tapa", "borde", "pared", "cornisa", "sprite"]:
			if t.has(campo) and ts.textura(str(t[campo])) == null:
				faltan.append("%s.%s" % [t["nombre"], campo])
		for capa: Array in t.get("capas", []):
			if ts.textura(str(capa[0])) == null:
				faltan.append("%s.capa" % t["nombre"])
	check(faltan.is_empty(), "todos sus PNG están en graphics/tiles3d/teselia/ %s" % [faltan])
	for n in ["Hierba", "Hierba alta", "Flores", "Camino", "Camino de piedra", "Arena", "Puente", "Montaña", "Lago", "Río", "Mar",
			"Árbol", "Pino alto", "Arbusto", "Valla", "Roca grande", "Cartel", "Pared de casa", "Puerta de casa"]:
		check(nombres.has(n), "tiene «%s»" % n)
	if nombres.is_empty():
		return
	var flores: Array = nombres["Flores"]["capas"][0]
	check(flores.size() >= 4 and int(flores[2]) == 4, "las flores, animadas (4 fotogramas de hana01)")
	for agua in ["Lago", "Río", "Mar"]:
		check(int(nombres[agua].get("fotogramas", 1)) == 4 and nombres[agua].has("borde") and (int(nombres[agua]["tipo"]) >> 16) & Tileset3D.FLAG_AGUA != 0, "%s: animada, con orilla y de Surf" % agua)
	check(nombres["Pared de casa"]["forma"] == "bloque" and float(nombres["Pared de casa"]["alto"]) == 32.0, "la casa: bloques de 32 de alto con fachada y tejado de B2W2")


## Villa Raíz (tools/rpg/build_mapa_villa_raiz.gd): el pueblo de Esmeralda hecho solo con tiles 3D.
func _villa_raiz() -> void:
	print("  -- Villa Raíz (solo tiles 3D)")
	check(Mapa3DDoc.zonas(_proj).has("villa_raiz"), "Villa Raíz está en los mapas 3D")
	var doc := Mapa3DDoc.abrir(_proj, "villa_raiz")
	if doc == null or not doc.error.is_empty():
		check(false, "se abre Villa Raíz")
		return
	var r := doc.terreno.tiles
	check(r.celdas.size() == 32 * 32 and doc.props().is_empty() and doc.trozos().is_empty(), "32 × 32 casillas de tiles, sin props ni trozos")
	var cuenta := {}
	for c: Vector2i in r.celdas:
		var ob := r.objeto_en(c)
		if ob > 0:
			var n := str(r.tileset.tile(ob)["nombre"])
			cuenta[n] = int(cuenta.get(n, 0)) + 1
	check(int(cuenta.get("Casa de tejado azul", 0)) == 2 and int(cuenta.get("Casa de ladrillo", 0)) == 1, "dos casas iguales y el laboratorio, como tiles")
	check(int(cuenta.get("Puerta azul", 0)) == 2 and int(cuenta.get("Puerta de madera", 0)) == 1, "cada una con su puerta")
	check(int(cuenta.get("Buzón", 0)) == 2 and int(cuenta.get("Farola", 0)) >= 1 and int(cuenta.get("Árbol de Hiún", 0)) > 100, "buzones, farolas y el bosque %s" % [cuenta])
	# El árbol de 2 × 2 de la esquina del mapa bloquea sus cuatro casillas sin colisión pintada.
	var huella := true
	for v in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		huella = huella and r.bloquea(v) and r.colision_en(v) < 0
	check(huella, "un árbol de 2 × 2 bloquea toda su huella")
	var llegada: Array = doc.info.get("llegada", [0, 0])
	check(not r.bloquea(Vector2i(int(llegada[0]), int(llegada[1]))), "la llegada (delante de la casa) se pisa")
	check(r.bloquea(Vector2i(11, 14)) and not r.bloquea(Vector2i(11, 15)), "la puerta bloquea y el escalón del porche se pisa")
	# El estanque es agua nativa: se pinta como tile (Surf, canto) pero su superficie es una malla con shader.
	var agua := 0
	for c: Vector2i in r.celdas:
		if AguaTiles3D.es_nativa(r, r.tileset, c):
			agua += 1
	var nodos := AguaTiles3D.nodos(r, r.tileset)
	var mi: MeshInstance3D = nodos[0] if not nodos.is_empty() else null
	check(agua > 10 and nodos.size() == 1 and mi.mesh.get_faces().size() == agua * AguaTiles3D.PARTES * AguaTiles3D.PARTES * 2 * 3 and mi.material_override is ShaderMaterial,
			"el estanque (%d casillas) se dibuja con el agua nativa: una malla con su shader" % agua)
	var id_agua := r.suelo_en(Vector2i(21, 21))
	check(str(r.tileset.tile(id_agua).get("borde", "")).is_empty() and (r.tileset.tipo(id_agua) >> 16) & Tileset3D.FLAG_AGUA != 0, "y sigue siendo un tile de agua (Surf)")
	var colores: PackedColorArray = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] if mi != null else PackedColorArray()
	var hay_orilla := false
	var hay_centro := false
	for col in colores:
		hay_orilla = hay_orilla or col.r > 0.99
		hay_centro = hay_centro or col.r < 0.4
	var hay_playa := false
	for col in colores:
		hay_playa = hay_playa or col.g < 0.45
	check(hay_orilla and hay_centro, "con la orilla marcada en los vértices (espuma al borde, agua honda al centro)")
	check(hay_playa, "y la orilla redondeada: fuera del agua, talud y hierba")
	# El hoyo lo pone el agua: la malla sube del agua al suelo, y la tierra de al lado no pone canto.
	var ys := {}
	for v: Vector3 in (mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
		ys[snappedf(v.y, 0.5)] = true
	check(ys.has(-8.0) and ys.has(0.0), "la malla va del agua (-8) al suelo (0): el talud es suyo")
	var sin_canto := true
	for c: Vector2i in r.celdas:
		if AguaTiles3D.es_nativa(r, r.tileset, c):
			continue
		for l in 4:
			if AguaTiles3D.es_nativa(r, r.tileset, c + (RejillaTiles3D.LADOS[l][0] as Vector2i)):
				sin_canto = sin_canto and int(MallaTiles3D._lado(r, r.tileset, c, l)["modo"]) == MallaTiles3D.SIN_BORDE
	check(sin_canto, "la tierra de alrededor no pone canto contra el agua nativa")
	check(float(mi.get_meta("agua_reflejo", 0.0)) > 0.0 and mi.layers == 1, "pide el reflejo de la escena")
	var espejo := ReflejoAgua3D.espejo(Transform3D(Basis.IDENTITY.rotated(Vector3.RIGHT, -1.0), Vector3(10, 50, 20)), -8.0)
	check(is_equal_approx(espejo.origin.y, -66.0) and espejo.basis.determinant() > 0.0 and espejo.basis.z.y < 0.0, "la cámara espejo: bajo el agua, a derechas y mirando arriba")
	for n: Node in nodos:
		n.free()
	# Los modelos de los tiles llevan su modo de repetición (el portal de la casa va en espejo).
	var rep: Dictionary = doc.info.get("repeticion", {})
	var casa := "res://graphics/bw2_campo/props/exterior/aspertia_city/c12_build_01/model.glb"
	check(rep.has(casa) and (rep[casa] as Dictionary).get("c12_b_01_ento", [0, 0])[0] == 33648, "los modelos de los tiles guardan su modo de repetición")


## La Ruta 101 (tools/rpg/build_mapa_ruta_101.gd): la primera ruta de Esmeralda, con relieve y estanques.
func _ruta_101() -> void:
	print("  -- Ruta 101 (solo tiles 3D)")
	check(Mapa3DDoc.zonas(_proj).has("ruta_101"), "la Ruta 101 está en los mapas 3D")
	var doc := Mapa3DDoc.abrir(_proj, "ruta_101")
	if doc == null or not doc.error.is_empty():
		check(false, "se abre la Ruta 101")
		return
	var r := doc.terreno.tiles
	check(r.celdas.size() == 32 * 32 and doc.props().is_empty(), "32 × 32 casillas de tiles, sin props")
	var agua := 0
	var hierba_alta := 0
	var cuesta := 0
	for c: Vector2i in r.celdas:
		if AguaTiles3D.es_nativa(r, r.tileset, c):
			agua += 1
		elif str(r.tileset.tile(r.suelo_en(c))["nombre"]) == "Hierba alta":
			hierba_alta += 1
		if RejillaTiles3D.rampa(int(r.celdas[c][1])) > 0:
			cuesta += 1
	check(agua == 30 and hierba_alta > 60, "los claros de Esmeralda son estanques (%d casillas) y hay hierba alta (%d)" % [agua, hierba_alta])
	# El saliente es relieve: arriba (fila 5 de Esmeralda) a 16, abajo (fila 7) a 0, y no se cruza; se sube por la cuesta.
	check(r.altura_de(Vector2i(14, 11)) == 16 and r.altura_de(Vector2i(14, 13)) == 0 and not r.permite_paso(Vector2i(14, 12), Vector2i(14, 11)),
			"el saliente grande es un escalón de 16 que no se cruza")
	check(cuesta == 7 and r.permite_paso(Vector2i(22, 12), Vector2i(22, 11)), "y se sube por la cuesta del este (%d casillas)" % cuesta)
	check(r.bloquea(Vector2i(15, 19)) and r.altura_de(Vector2i(15, 19)) == 16, "el saliente corto es una loma que bloquea")
	# El escalón bajo va en talud (no en caja), con la esquina que sobresale y el rincón en diagonal.
	var lado_sur := MallaTiles3D._lado(r, r.tileset, Vector2i(14, 11), 2)
	check(MallaTiles3D._bajo(lado_sur) and is_equal_approx(float(lado_sur["meter"]), MallaTiles3D.BAJO_TAPA), "el escalón de 16 es un talud dentro de la casilla")
	var rincones := 0
	var esquinas := 0
	for c: Vector2i in r.celdas:
		var ls: Array = []
		for l in 4:
			ls.append(MallaTiles3D._lado(r, r.tileset, c, l))
		for k in 4:
			if not is_nan(MallaTiles3D._rincon_bajo(r, r.tileset, c, k, ls)):
				rincones += 1
			if MallaTiles3D._bajo(ls[(k + 3) % 4]) and MallaTiles3D._bajo(ls[k]):
				esquinas += 1
	check(rincones >= 1 and esquinas >= 1, "con rincones (%d) y esquinas (%d) en diagonal" % [rincones, esquinas])
	# Ida y vuelta con Villa Raíz.
	var ida: Array = doc.warps()
	var villa := Mapa3DDoc.abrir(_proj, "villa_raiz")
	var vuelta: Array = villa.warps() if villa != null else []
	check(ida.size() == 1 and str(ida[0]["zona"]) == "villa_raiz" and vuelta.size() == 1 and str(vuelta[0]["zona"]) == "ruta_101",
			"la salida del sur lleva a Villa Raíz y la del norte de Villa Raíz, aquí")
	if ida.size() == 1 and vuelta.size() == 1:
		check(int(ida[0]["casilla"][0]) == int(vuelta[0]["casilla"][0]) and int(ida[0]["ancho"]) == int(vuelta[0]["ancho"]), "por las mismas columnas")


func _mapa() -> void:
	print("  -- el mapa en el editor")
	check(Mapa3DDoc.zonas(_proj).has("ruta_tiles"), "la Ruta de Teselia está en los mapas 3D")
	var doc := Mapa3DDoc.abrir(_proj, "ruta_tiles")
	check(doc.error.is_empty() and doc.trozos().is_empty() and doc.terreno.capa.celdas.is_empty() and doc.props().is_empty(), "sin trozos, sin capa de terreno y sin modelos")
	var r := doc.terreno.tiles
	check(r.celdas.size() == 48 * 44 and r.tileset != null and r.tileset.ruta.ends_with("teselia.json"), "48 × 44 casillas de tiles (Teselia)")
	var alturas := {}
	var rampas := 0
	var escaleras := 0
	var agua := 0
	var alta := 0
	var objetos := 0
	for c: Vector2i in r.celdas:
		alturas[r.altura_de(c)] = true
		var s := int(r.celdas[c][1])
		if RejillaTiles3D.rampa(s) > 0:
			if RejillaTiles3D.escalera(s):
				escaleras += 1
			else:
				rampas += 1
		var tipo := r.tipo_en(c)
		if (tipo >> 16) & Tileset3D.FLAG_AGUA != 0:
			agua += 1
		if tipo == Tileset3D.TIPO_HIERBA_ALTA:
			alta += 1
		if r.objeto_en(c) > 0:
			objetos += 1
	check(alturas.has(0) and alturas.has(16) and alturas.has(32), "tres alturas (0, 16 y 32)")
	check(rampas >= 2 and escaleras >= 1, "rampas (%d) y escalera (%d)" % [rampas, escaleras])
	check(agua >= 150, "río y lago (%d casillas de agua)" % agua)
	check(alta >= 100, "hierba alta (%d casillas)" % alta)
	check(objetos >= 180, "árboles del bosque, casa, vallas, rocas y carteles (%d objetos)" % objetos)
	var pers := Personajes3D.lista(doc)
	var carteles := pers.filter(func(p: Dictionary) -> bool: return bool(p.get("cartel", false)))
	check(pers.size() - carteles.size() >= 4 and carteles.size() >= 2, "%d NPC y %d carteles" % [pers.size() - carteles.size(), carteles.size()])
	var w: Array = doc.warps()
	check(w.size() == 1 and w[0]["zona"] == "ejemplo_tiles", "el warp del sur al mapa de ejemplo")
	var ej := Mapa3DDoc.abrir(_proj, "ejemplo_tiles")
	check(ej.warps().size() == 1 and ej.warps()[0]["zona"] == "ruta_tiles", "y el mapa de ejemplo trae la vuelta")


func _juego() -> void:
	print("  -- en el juego")
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/ruta_tiles3d_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(_proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", _proj], out, true)
	out = []
	var code := OS.execute("timeout", ["400", exe, "--headless", "--path", _proj, "res://probe.tscn"], out, true)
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
