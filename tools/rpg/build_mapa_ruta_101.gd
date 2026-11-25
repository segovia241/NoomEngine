extends SceneTree
## Genera `ruta_101` («Ruta 101»): la primera ruta de Pokémon Esmeralda rehecha con el aspecto de B2W2, solo
## con tiles 3D del tileset Teselia (docs/EDITOR_MAPAS_3D_TILES.md, «Ruta 101»). Como Villa Raíz
## (build_mapa_villa_raiz.gd), el DISEÑO sale del mapa de pokeemerald (data/layouts/Route101/map.bin, 20 × 20
## bloques), casilla a casilla:
##   - hierba, y la hierba alta de Esmeralda (0x00D) con el tile «Hierba alta»;
##   - cada árbol (2 × 2: su esquina de arriba a la izquierda es 0x1D4 o 0x1D6), un «Árbol de Hiún»;
##   - el cartel de la ruta, un «Cartel de madera» que se lee; los dos chicos, donde están en Esmeralda.
## La remasterización (lo que cambia para que parezca B2W2):
##   - los SALIENTES de Esmeralda (los escalones que se saltan hacia abajo) son relieve de verdad: todo lo
##     que queda al norte del saliente grande está un piso (16) más alto, con su canto de hierba y roca, y
##     se sube y se baja por una cuesta ancha al este, por donde en Esmeralda se rodea el saliente. (Aquí
##     no se salta: el escalón de 16 no se cruza.) El saliente corto del sur es una loma de monte;
##   - los claros de hierba clara de Esmeralda son ESTANQUES de agua nativa (AguaTiles3D: orilla redonda,
##     ondas y reflejo), con su misma forma; el claro de la salida norte, un camino de tierra;
##   - flores, rocas y el bosque de alrededor (MARGEN casillas, un escalón por encima), abierto al norte
##     (hacia Pueblo Escaso, sin mapa todavía) y al sur (Villa Raíz: warp de ida y vuelta).
## La casilla (x, y) de Esmeralda es la (x + MARGEN, y + MARGEN) de este mapa.
##   godot --headless --path . --script res://tools/rpg/build_mapa_ruta_101.gd
## Necesita pokeemerald al lado del repositorio (o en POKEEMERALD).

const BASE := "res://_templates/project_base"
const ZONA := "ruta_101"
const TILESET := "res://data/tiles3d/teselia.json"
const LAYOUT := "data/layouts/Route101/map.bin"
const LADO := 20
const MARGEN := 6
const M_HIERBA_ALTA := 0x00D
const M_ARBOL := [0x1D4, 0x1D6]
## Los claros de hierba clara de Esmeralda (su autotile de 3 × 3).
const M_CLARO := [0x1D0, 0x1D1, 0x1D2, 0x1D8, 0x1D9, 0x1DA, 0x1E0, 0x1E1, 0x1E2]
## Las salidas (columnas de Esmeralda): al norte, Pueblo Escaso; al sur, Villa Raíz.
const SALIDA_NORTE := [8, 9, 10, 11]
const SALIDA_SUR := [10, 11]
const DESTINO_SUR := "villa_raiz"
## Alto de un piso (el saliente) y del escalón del bosque de alrededor.
const PISO := 16
## La cuesta por la que se sube al piso de arriba: fila y columnas de Esmeralda.
const CUESTA_FILA := 6
const CUESTA := [13, 19]
## El saliente corto del sur: una loma (fila y columnas de Esmeralda).
const LOMA_FILA := 13
const LOMA := [8, 11]
const CARTEL := Vector2i(5, 9)
const FLORES := [Vector2i(4, 8), Vector2i(10, 9), Vector2i(4, 12), Vector2i(15, 12), Vector2i(8, 15), Vector2i(6, 3), Vector2i(11, 4), Vector2i(17, 14)]
const OBJETOS := [["Peñasco", Vector2i(10, 12)], ["Piedra", Vector2i(15, 9)], ["Piedra", Vector2i(5, 14)], ["Piedra", Vector2i(9, 3)]]

var r: RejillaTiles3D
var t := {}


## ¿Está la casilla de Esmeralda (x, y) en el piso de arriba? (al norte del saliente grande, que va por la
## fila 6 de la columna 6 a la 10 y por la fila 7 de la 2 a la 6).
func _arriba(x: int, y: int) -> bool:
	return y <= 5 or (y == 6 and x <= 5)


func _init() -> void:
	var raiz := ProjectSettings.globalize_path(BASE)
	var pe := _pokeemerald()
	var bytes := FileAccess.get_file_as_bytes(pe.path_join(LAYOUT)) if not pe.is_empty() else PackedByteArray()
	if bytes.size() != LADO * LADO * 2:
		push_error("No se encuentra el mapa de pokeemerald (%s): pon pokeemerald al lado del repositorio o en POKEEMERALD" % LAYOUT)
		quit(1)
		return
	for f in [raiz.path_join(Mapa3DDoc.DATOS).path_join(ZONA + ".json"), raiz.path_join(Mapa3DDoc.ESCENAS).path_join(ZONA + ".tscn")]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	var lado := LADO + 2 * MARGEN
	if NuevoMapa3D.crear_con_tiles(raiz, ZONA, "Ruta 101", lado, lado, TILESET) != OK:
		push_error(NuevoMapa3D.error)
		quit(1)
		return
	var doc := Mapa3DDoc.abrir(raiz, ZONA)
	r = doc.terreno.tiles.duplicar()
	for id in r.tileset.orden:
		t[r.tileset.tile(id)["nombre"]] = id
	var m := Vector2i(MARGEN, MARGEN)
	var arboles := {}
	# El relieve y el bosque de alrededor.
	for c: Vector2i in r.celdas.keys():
		r.pintar(c, t["Hierba"])
		var e := c - m
		var dentro := e.x >= 0 and e.x < LADO and e.y >= 0 and e.y < LADO
		var norte := e.y < 0 and e.x in SALIDA_NORTE
		var sur := e.y >= LADO and e.x in SALIDA_SUR
		var alto := PISO if _arriba(clampi(e.x, 0, LADO - 1), clampi(e.y, 0, LADO - 1)) else 0
		if not dentro and not norte and not sur:
			alto += PISO
			if c.x % 2 == 0 and c.y % 2 == 0:
				arboles[c] = true
		r.poner_altura(c, alto)
	# La ruta, bloque a bloque.
	var estanque := 0
	for y in LADO:
		for x in LADO:
			var metatile := bytes.decode_u16((y * LADO + x) * 2) & 0x3ff
			var c := Vector2i(x, y) + m
			if metatile == M_HIERBA_ALTA:
				r.pintar(c, t["Hierba alta"])
			elif metatile in M_ARBOL:
				arboles[c] = true
			elif metatile in M_CLARO:
				if y <= 1:
					r.pintar(c, t["Camino"])
				else:
					r.pintar(c, t["Estanque"])
					estanque += 1
	# La cuesta al piso de arriba (hierba: en una cuesta no hay hierba alta).
	for x in range(CUESTA[0], CUESTA[1] + 1):
		var c := Vector2i(x, CUESTA_FILA) + m
		r.pintar(c, t["Hierba"])
		r.poner_altura(c, 0)
		r.poner_rampa(c, 1, false)
	# La loma del saliente del sur.
	for x in range(LOMA[0], LOMA[1] + 1):
		var c := Vector2i(x, LOMA_FILA) + m
		r.pintar(c, t["Montaña"])
		r.poner_altura(c, PISO)
		r.colisiones[c] = 1
	# Los caminos de las salidas (por el bosque) y lo demás.
	for y in range(0, MARGEN):
		for x in [8, 9, 10]:
			r.pintar(Vector2i(x + MARGEN, y), t["Camino"])
	for y in range(MARGEN + 17, lado):
		for x: int in SALIDA_SUR:
			r.pintar(Vector2i(x + MARGEN, y), t["Camino"])
	for c: Vector2i in FLORES:
		r.pintar(c + m, t["Flores"])
	for o: Array in OBJETOS:
		r.pintar((o[1] as Vector2i) + m, t[str(o[0])])
	r.pintar(CARTEL + m, t["Cartel de madera"])
	for c: Vector2i in arboles:
		r.pintar(c, t["Árbol de Hiún"])
	var h := Historial3D.new(doc)
	h.ejecutar(ComandoTiles3D.new(r, "Ruta 101"))
	_personajes(h, m)
	# La llegada (viniendo de Villa Raíz) y la salida al sur: warp de pisar, con la vuelta en Villa Raíz.
	doc.info["llegada"] = [SALIDA_SUR[0] + MARGEN, lado - 3]
	doc.info["efecto_transicion"] = 0
	doc.poner_warps([{"casilla": [SALIDA_SUR[0] + MARGEN, lado - 1], "ancho": 2, "alto": 1, "zona": DESTINO_SUR, "warp": 0,
			"direccion": 1, "tipo": "ninguno"}])
	var hiun := Mapa3DDoc.abrir(raiz, "aspertia_city")
	if hiun != null:
		for k in ["camara", "fondo", "clima"]:
			if hiun.info.has(k):
				doc.info[k] = hiun.info[k]
	if doc.guardar() != OK or doc.guardar_datos() != OK:
		push_error("No se pudo guardar el mapa: %s" % doc.error)
		quit(1)
		return
	print("Mapa %s: %d casillas de tiles, %d árboles, %d casillas de estanque, %d personajes" % [ZONA, r.celdas.size(), arboles.size(), estanque, Personajes3D.lista(doc).size()])
	quit(0)


func _personajes(h: Historial3D, m: Vector2i) -> void:
	var g := "res://data/characters/bw2/%s.tres"
	var lista: Array = [
		{"nombre": "Joven", "graficos": g % "youngster", "casilla": Vector2i(15, 8), "mirando": 2,
			"mensaje": "¡En la hierba alta saltan Pokémon salvajes!\n\nSi quieres evitarlos, ve por donde no hay hierba."},
		{"nombre": "Chico", "graficos": g % "lass", "casilla": Vector2i(2, 13), "mirando": 1, "comportamiento": 1,
			"mensaje": "Los estanques de esta ruta son agua de verdad: mira cómo se refleja el bosque."},
		{"nombre": "CartelTexto", "casilla": CARTEL, "cartel": true, "estilo": "cartel_0",
			"mensaje": "RUTA 101\n↑ PUEBLO ESCASO\n↓ VILLA RAÍZ"},
	]
	for d: Dictionary in lista:
		d["casilla"] = (d["casilla"] as Vector2i) + m
		var p := Personajes3D.nuevo(d["casilla"], d.get("graficos", ""))
		p.merge(d, true)
		h.ejecutar(Personajes3D.Crear.new(p))


## La carpeta de pokeemerald: POKEEMERALD, o la primera «pokeemerald» con data/layouts subiendo desde el repositorio.
func _pokeemerald() -> String:
	var env := OS.get_environment("POKEEMERALD")
	if not env.is_empty() and DirAccess.dir_exists_absolute(env.path_join("data/layouts")):
		return env
	var dir := ProjectSettings.globalize_path("res://").trim_suffix("/")
	for i in 8:
		dir = dir.get_base_dir()
		if DirAccess.dir_exists_absolute(dir.path_join("pokeemerald/data/layouts")):
			return dir.path_join("pokeemerald")
	return ""
