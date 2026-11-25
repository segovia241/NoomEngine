extends SceneTree
## Genera el mapa de demostración `ruta_tiles` («Ruta de Teselia», 48 × 44 casillas) de la plantilla, hecho
## SOLO con el sistema de tiles 3D y las herramientas del editor de mapas 3D (NuevoMapa3D.crear_con_tiles,
## RejillaTiles3D: rectángulo, pincel, subir, rampa, escalera, objetos; Personajes3D para los NPC y los
## carteles; Mapa3DDoc para los warps), sin trozos de B2W2, sin capa de terreno y sin modelos: el bosque
## que cierra la ruta, un río con su puente, un lago con playa (Surf), una montaña de dos pisos (48 y 80,
## como los acantilados de B2W2) con rampa y escalera, caminos, hierba alta (encuentros), flores, una casa, vallas, rocas, NPC, carteles y la salida
## al sur hacia el mapa de ejemplo (ejemplo_tiles), que trae la vuelta. Usa el tileset Teselia
## (tools/rpg/build_tiles3d_teselia.gd). Sale en DEBUG > Mapas 3D. docs/EDITOR_MAPAS_3D_TILES.md,
## «Mapa de demostración».
##   godot --headless --path . --script res://tools/rpg/build_mapa_ruta_tiles.gd

const BASE := "res://_templates/project_base"
const ZONA := "ruta_tiles"
const TILESET := "res://data/tiles3d/teselia.json"
const ANCHO := 48
const ALTO := 44
## La salida al sur (dos casillas) y la llegada del mapa.
const SALIDA := Vector2i(22, 43)
const LLEGADA := Vector2i(22, 40)
const DESTINO := "ejemplo_tiles"
## Los dos pisos de la montaña (alturas de los acantilados de B2W2).
const PISO_1 := 48
const PISO_2 := 80

var r: RejillaTiles3D
var t := {}


func _init() -> void:
	var raiz := ProjectSettings.globalize_path(BASE)
	for f in [raiz.path_join(Mapa3DDoc.DATOS).path_join(ZONA + ".json"), raiz.path_join(Mapa3DDoc.ESCENAS).path_join(ZONA + ".tscn")]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	if NuevoMapa3D.crear_con_tiles(raiz, ZONA, "Ruta de Teselia", ANCHO, ALTO, TILESET) != OK:
		push_error(NuevoMapa3D.error)
		quit(1)
		return
	var doc := Mapa3DDoc.abrir(raiz, ZONA)
	r = doc.terreno.tiles.duplicar()
	var ts := r.tileset
	for id in ts.orden:
		t[ts.tile(id)["nombre"]] = id
	_pintar()
	var h := Historial3D.new(doc)
	h.ejecutar(ComandoTiles3D.new(r, "Ruta de Teselia"))
	_personajes(h)
	# La llegada y la salida al sur (warp de pisar hacia el mapa de ejemplo, que trae la vuelta).
	doc.info["llegada"] = [LLEGADA.x, LLEGADA.y]
	doc.info["efecto_transicion"] = 0
	doc.poner_warps([{"casilla": [SALIDA.x, SALIDA.y], "ancho": 2, "alto": 1, "zona": DESTINO, "warp": 0,
			"direccion": 1, "tipo": "ninguno"}])
	if doc.guardar() != OK or doc.guardar_datos() != OK:
		push_error("No se pudo guardar el mapa: %s" % doc.error)
		quit(1)
		return
	print("Mapa %s: %d casillas de tiles, %d personajes" % [ZONA, r.celdas.size(), Personajes3D.lista(doc).size()])
	quit(0)


func rect(a: Vector2i, b: Vector2i, nombre: String) -> void:
	for c in RejillaTiles3D.rectangulo(a, b):
		r.pintar(c, t[nombre])


func altura(a: Vector2i, b: Vector2i, h: int) -> void:
	for c in RejillaTiles3D.rectangulo(a, b):
		r.poner_altura(c, h)


## Rampa (o escalera) de `ancho` casillas hacia el norte que sube de `desde` a `hasta`: una casilla por
## cada 16, empezando en `c` (la de abajo) y metida hacia el norte.
func subida(c: Vector2i, ancho: int, desde: int, hasta: int, suelo: String, escalones: bool) -> void:
	var n := (hasta - desde) / 16
	for i in n:
		for x in ancho:
			var cc := c + Vector2i(x, -i)
			r.pintar(cc, t[suelo])
			r.poner_altura(cc, desde + 16 * i)
			r.poner_rampa(cc, 1, escalones)


func _pintar() -> void:
	# El bosque que cierra la ruta, dos casillas de árboles como en B2W2 (menos la salida al sur).
	for c: Vector2i in r.celdas.keys():
		if c.x < 2 or c.x >= ANCHO - 2 or c.y < 2 or c.y >= ALTO - 2:
			if c.x in [SALIDA.x, SALIDA.x + 1] and c.y >= ALTO - 2:
				continue
			r.pintar(c, t["Hierba del bosque"])
			r.pintar(c, t["Pino alto"] if (c.x + c.y) % 2 == 0 else t["Árbol redondo"])
	# La montaña del noreste, con las alturas de B2W2 (sus acantilados miden 48 y 80): un piso a 48 y otro a
	# 80. Se sube por rampas de una casilla por cada 16 metidas en la montaña (al sur, al primer piso) y
	# por una escalera de dos casillas al segundo.
	rect(Vector2i(26, 2), Vector2i(45, 14), "Montaña")
	altura(Vector2i(26, 2), Vector2i(45, 14), PISO_1)
	altura(Vector2i(33, 4), Vector2i(41, 8), PISO_2)
	rect(Vector2i(26, 7), Vector2i(28, 11), "Hierba alta")
	for c in [Vector2i(27, 4), Vector2i(43, 13), Vector2i(35, 12), Vector2i(44, 3)]:
		r.pintar(c, t["Peña"])
	for c in [Vector2i(42, 5), Vector2i(43, 7), Vector2i(29, 3)]:
		r.pintar(c, t["Pino"])
	subida(Vector2i(29, 15), 2, 0, PISO_1, "Camino", false)
	subida(Vector2i(37, 10), 1, PISO_1, PISO_2, "Camino de piedra", true)
	# El río del oeste, de norte a sur, con su puente.
	rect(Vector2i(6, 2), Vector2i(8, ALTO - 3), "Río")
	rect(Vector2i(6, 20), Vector2i(8, 21), "Puente")
	# El lago del sureste con su playa (las esquinas las redondea el autotile).
	rect(Vector2i(29, 26), Vector2i(42, 38), "Arena")
	rect(Vector2i(30, 27), Vector2i(41, 37), "Lago")
	r.pintar(Vector2i(36, 32), t["Roca grande"])
	r.pintar(Vector2i(37, 32), t["Roca"])
	# Caminos: de la salida al norte, al puente y a la rampa de la montaña.
	rect(Vector2i(SALIDA.x, 16), Vector2i(SALIDA.x + 1, ALTO - 1), "Camino")
	rect(Vector2i(9, 20), Vector2i(SALIDA.x, 21), "Camino")
	rect(Vector2i(2, 20), Vector2i(5, 21), "Sendero")
	rect(Vector2i(SALIDA.x, 16), Vector2i(31, 17), "Camino")
	# La casa (fachada y puerta de B2W2), su camino de piedra, su jardín de flores y su valla.
	rect(Vector2i(12, 4), Vector2i(16, 6), "Hierba")
	for c in RejillaTiles3D.rectangulo(Vector2i(12, 4), Vector2i(16, 6)):
		r.pintar(c, t["Pared de casa"])
	r.pintar(Vector2i(14, 6), t["Puerta de casa"])
	rect(Vector2i(13, 7), Vector2i(15, 8), "Camino de piedra")
	rect(Vector2i(14, 9), Vector2i(15, 19), "Camino de piedra")
	rect(Vector2i(10, 7), Vector2i(12, 9), "Flores")
	rect(Vector2i(16, 7), Vector2i(18, 9), "Flores")
	for x in range(10, 19):
		if x != 14 and x != 15:
			r.pintar(Vector2i(x, 10), t["Valla"])
	# Hierba alta (encuentros) y flores sueltas.
	rect(Vector2i(10, 26), Vector2i(19, 35), "Hierba alta")
	rect(Vector2i(2, 24), Vector2i(5, 30), "Flores")
	for c in [Vector2i(20, 6), Vector2i(21, 9), Vector2i(4, 12), Vector2i(26, 22), Vector2i(17, 23), Vector2i(3, 35)]:
		r.pintar(c, t["Flores rosas"])
	for c in [Vector2i(19, 13), Vector2i(10, 15), Vector2i(25, 33), Vector2i(4, 16)]:
		r.pintar(c, t["Arbusto"])
	for c in [Vector2i(11, 38), Vector2i(16, 39), Vector2i(26, 28)]:
		r.pintar(c, t["Árbol"])
	# Los carteles (el dibujo; lo que pone va en su personaje «cartel»).
	r.pintar(Vector2i(21, 39), t["Cartel"])
	r.pintar(Vector2i(10, 22), t["Cartel"])


func _personajes(h: Historial3D) -> void:
	var g := "res://data/characters/bw2/%s.tres"
	var lista := [
		{"nombre": "Excursionista", "graficos": g % "hiker", "casilla": Vector2i(37, 6), "mirando": 1,
			"mensaje": "¡Desde aquí arriba se ve toda la ruta!\n\nLa montaña es solo un montón de casillas subidas con la herramienta Subir."},
		{"nombre": "Chica", "graficos": g % "lass", "casilla": Vector2i(28, 25), "mirando": 1,
			"mensaje": "El lago es de agua de verdad: si tu Pokémon sabe Surf, puedes nadar en él."},
		{"nombre": "Joven", "graficos": g % "youngster", "casilla": Vector2i(12, 22), "mirando": 1,
			"mensaje": "¡En la hierba alta salen Pokémon salvajes! Ten cuidado, {nombre}."},
		{"nombre": "Cientifico", "graficos": g % "scientist_m", "casilla": Vector2i(17, 11), "mirando": 1, "comportamiento": 1,
			"mensaje": "Esta ruta no usa ningún trozo de B2W2: todo son tiles 3D pintados en Nova."},
		{"nombre": "Cartel", "casilla": Vector2i(21, 39), "cartel": true, "estilo": "cartel_0",
			"mensaje": "RUTA DE TESELIA\nHecha solo con tiles 3D."},
		{"nombre": "CartelRio", "casilla": Vector2i(10, 22), "cartel": true, "estilo": "cartel_0",
			"mensaje": "Puente del río.\nAl oeste: el sendero de las flores."},
	]
	for d: Dictionary in lista:
		var p := Personajes3D.nuevo(d["casilla"], d.get("graficos", ""))
		p.merge(d, true)
		h.ejecutar(Personajes3D.Crear.new(p))
