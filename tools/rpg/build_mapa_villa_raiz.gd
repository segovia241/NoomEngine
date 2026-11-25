extends SceneTree
## Genera `villa_raiz` («Villa Raíz»): el primer pueblo de Pokémon Esmeralda (Littleroot Town) rehecho con el
## aspecto de B2W2, con tiles 3D del tileset Teselia y modelos de B2W2 (docs/EDITOR_MAPAS_3D_TILES.md,
## «Villa Raíz»). El DISEÑO sale del propio mapa de pokeemerald (data/layouts/LittlerootTown/map.bin, 20 × 20
## bloques: u16 con el metatile en los bits 0-9 y la colisión en 10-11), casilla a casilla:
##   - el suelo, hierba de B2W2; las flores de Esmeralda (metatile 0x004), el tile «Flores» (animado);
##   - los parches de arena de delante de las puertas (0x201), una casilla de «Camino» (el autotile la redondea);
##   - cada árbol de Esmeralda (2 × 2, su esquina de arriba a la izquierda es 0x1D4 o 0x1D6), un árbol de
##     Ciudad Hiún (modelo de 2 × 2) en la misma casilla;
##   - las dos casas (iguales, como en Esmeralda) y el laboratorio (la casa de ladrillo con el letrero de la
##     Poké Ball), casas de Pueblo Arenisca de B2W2 con la puerta en la misma
##     casilla que en Esmeralda; los buzones y carteles, carteles de B2W2 que se leen;
##   - los tres vecinos, donde están en Esmeralda.
## Alrededor, donde Esmeralda repite su borde de árboles, un bosque de MARGEN casillas como los que cierran
## los pueblos de B2W2, abierto al norte (la salida a la Ruta 101, con su hierba alta).
## La casilla (x, y) de Esmeralda es la (x + MARGEN, y + MARGEN) de este mapa.
##   godot --headless --path . --script res://tools/rpg/build_mapa_villa_raiz.gd
## Necesita pokeemerald al lado del repositorio (o en POKEEMERALD).

const BASE := "res://_templates/project_base"
const ZONA := "villa_raiz"
const TILESET := "res://data/tiles3d/teselia.json"
const LAYOUT := "data/layouts/LittlerootTown/map.bin"
const LADO := 20
const MARGEN := 6
const TILE := 16.0
## Metatiles de Esmeralda (General + Petalburg) que deciden algo.
const M_FLOR := 0x004
const M_ARENA := 0x201
const M_ARBOL := [0x1D4, 0x1D6]
## La salida al norte (columnas de Esmeralda) y la llegada (delante de la casa del jugador).
const SALIDA := [10, 11]
const LLEGADA := Vector2i(5, 9)
const PROPS := "res://graphics/bw2_campo/props/exterior/"
## Edificios: modelo, casilla de la puerta en Esmeralda y caja del modelo en planta (x0, z0, x1, z1 desde
## su origen). La puerta de estas casas queda una casilla al sur de su origen (así están en Pueblo Arenisca).
const EDIFICIOS := [
	{"nombre": "CasaJugador", "modelo": "compartidos/t06_house_01", "puerta": Vector2i(5, 8), "caja": [-30, -43, 54, 34]},
	{"nombre": "CasaRival", "modelo": "compartidos/t06_house_01", "puerta": Vector2i(14, 8), "caja": [-30, -43, 54, 34]},
	{"nombre": "Laboratorio", "modelo": "compartidos/t06_house_02", "puerta": Vector2i(7, 16), "caja": [-35, -40, 58, 29]},
]
## Carteles: casilla (de Esmeralda, movida donde la casa de B2W2 es más ancha), modelo y texto.
const CARTELES := [
	{"nombre": "BuzonJugador", "casilla": Vector2i(2, 9), "modelo": "carteles/sign03", "mensaje": "Casa de {nombre}."},
	{"nombre": "BuzonRival", "casilla": Vector2i(11, 9), "modelo": "carteles/sign03", "mensaje": "Casa de los vecinos."},
	{"nombre": "CartelPueblo", "casilla": Vector2i(15, 13), "modelo": "carteles/sign01",
		"mensaje": "VILLA RAÍZ\nUn pueblo que no se tiñe de ningún color."},
	{"nombre": "CartelLaboratorio", "casilla": Vector2i(6, 17), "modelo": "carteles/sign03", "mensaje": "LABORATORIO POKéMON\ndel PROFESOR."},
]

var r: RejillaTiles3D
var t := {}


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
	if NuevoMapa3D.crear_con_tiles(raiz, ZONA, "Villa Raíz", lado, lado, TILESET) != OK:
		push_error(NuevoMapa3D.error)
		quit(1)
		return
	var doc := Mapa3DDoc.abrir(raiz, ZONA)
	r = doc.terreno.tiles.duplicar()
	for id in r.tileset.orden:
		t[r.tileset.tile(id)["nombre"]] = id
	var m := Vector2i(MARGEN, MARGEN)
	var arboles := {}
	for c: Vector2i in r.celdas.keys():
		r.pintar(c, t["Hierba"])
	# El pueblo, bloque a bloque.
	for y in LADO:
		for x in LADO:
			var bloque := bytes.decode_u16((y * LADO + x) * 2)
			var metatile := bloque & 0x3ff
			var c := Vector2i(x, y) + m
			if metatile == M_FLOR:
				r.pintar(c, t["Flores"])
			elif metatile == M_ARENA:
				r.pintar(c, t["Camino"])
			elif metatile in M_ARBOL:
				arboles[c] = true
	# El bosque de alrededor (árboles de 2 × 2 en la misma rejilla que los de Esmeralda), abierto al norte.
	for y in range(0, lado, 2):
		for x in range(0, lado, 2):
			var dentro := x >= MARGEN and x < MARGEN + LADO and y >= MARGEN and y < MARGEN + LADO
			var salida := y < MARGEN and (x - MARGEN) in SALIDA
			if not dentro and not salida:
				arboles[Vector2i(x, y)] = true
	for c: Vector2i in arboles:
		r.pintar(c, t["Árbol de Hiún"])
		for v: Vector2i in [c, c + Vector2i(1, 0), c + Vector2i(0, 1), c + Vector2i(1, 1)]:
			if r.celdas.has(v):
				r.colisiones[v] = 1
	# La salida a la Ruta 101: hierba alta al fondo del pasillo del norte.
	for y in range(0, MARGEN - 2):
		for x: int in SALIDA:
			r.pintar(Vector2i(x + MARGEN, y), t["Hierba alta"])
	var h := Historial3D.new(doc)
	# Los edificios (su caja en planta bloquea) y los carteles.
	for e: Dictionary in EDIFICIOS:
		var puerta: Vector2i = (e["puerta"] as Vector2i) + m
		var origen := Vector3(puerta.x * TILE, 0.0, (puerta.y - 1) * TILE)
		var caja: Array = e["caja"]
		for c: Vector2i in r.celdas:
			var cx := (c.x + 0.5) * TILE - origen.x
			var cz := (c.y + 0.5) * TILE - origen.z
			if cx > float(caja[0]) and cx < float(caja[2]) and cz > float(caja[1]) and cz < float(caja[3]):
				r.colisiones[c] = 1
		if doc.anadir(str(e["nombre"]), PROPS + str(e["modelo"]) + "/model.glb", Transform3D(Basis(), origen)).is_empty():
			push_error(doc.error)
	for d: Dictionary in CARTELES:
		var c: Vector2i = (d["casilla"] as Vector2i) + m
		r.colisiones[c] = 1
		if doc.anadir(str(d["nombre"]), PROPS + str(d["modelo"]) + "/model.glb",
				Transform3D(Basis(), Vector3((c.x + 0.5) * TILE, 0.0, (c.y + 0.5) * TILE))).is_empty():
			push_error(doc.error)
	h.ejecutar(ComandoTiles3D.new(r, "Villa Raíz"))
	_personajes(h, m)
	doc.info["llegada"] = [LLEGADA.x + MARGEN, LLEGADA.y + MARGEN]
	doc.info["efecto_transicion"] = 0
	# La cámara, el cielo y el clima de un pueblo de B2W2 (los de Ciudad Hiún).
	var hiun := Mapa3DDoc.abrir(raiz, "aspertia_city")
	if hiun != null:
		for k in ["camara", "fondo", "clima", "icono_nombre"]:
			if hiun.info.has(k):
				doc.info[k] = hiun.info[k]
	if doc.guardar() != OK or doc.guardar_datos() != OK:
		push_error("No se pudo guardar el mapa: %s" % doc.error)
		quit(1)
		return
	print("Mapa %s: %d casillas de tiles, %d árboles, %d personajes" % [ZONA, r.celdas.size(), arboles.size(), Personajes3D.lista(doc).size()])
	quit(0)


func _personajes(h: Historial3D, m: Vector2i) -> void:
	var g := "res://data/characters/bw2/%s.tres"
	var lista: Array = [
		{"nombre": "Nina", "graficos": g % "lass", "casilla": Vector2i(16, 10), "mirando": 1,
			"mensaje": "¡Si sales a la hierba alta sin un Pokémon, te pueden atacar los salvajes!"},
		{"nombre": "Vecino", "graficos": g % "hiker", "casilla": Vector2i(12, 13), "mirando": 1, "comportamiento": 1,
			"mensaje": "En el laboratorio del PROFESOR investigan a los Pokémon.\n\nÉl casi nunca está: siempre anda por el campo."},
		{"nombre": "Chico", "graficos": g % "youngster", "casilla": Vector2i(14, 17), "mirando": 1,
			"mensaje": "Este pueblo es el de Pokémon Esmeralda, rehecho con los tiles 3D y los modelos de B2W2."},
	]
	for d: Dictionary in CARTELES:
		lista.append({"nombre": str(d["nombre"]) + "Texto", "casilla": d["casilla"], "cartel": true, "estilo": "cartel_0", "mensaje": d["mensaje"]})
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
