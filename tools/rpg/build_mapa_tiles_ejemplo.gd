extends SceneTree
## Genera el mapa de ejemplo por tiles de la plantilla, `ejemplo_tiles` (scenes/maps3d/ejemplo_tiles.tscn y
## data/mapas3d/ejemplo_tiles.json), hecho SOLO con las herramientas del editor de mapas 3D por tiles
## (NuevoMapa3D.crear_con_tiles, RejillaTiles3D: rectángulo, pincel, subir, rampa, escalera, objetos;
## ComandoTiles3D y Mapa3DDoc para guardarlo), sin trozos de B2W2 ni modelos: un lago con orilla de
## arena, una montaña de dos pisos con su rampa y su escalera, un camino, hierba alta, flores, árboles,
## vallas y peñas, y la salida al sur hacia la Ruta de Teselia (ruta_tiles). Necesita el tileset Básico (tools/rpg/build_tiles3d_basico.gd). Sale en DEBUG > Mapas 3D.
## docs/EDITOR_MAPAS_3D_TILES.md, «Mapa de ejemplo».
##   godot --headless --path . --script res://tools/rpg/build_mapa_tiles_ejemplo.gd

const BASE := "res://_templates/project_base"
const ZONA := "ejemplo_tiles"
const ANCHO := 28
const ALTO := 24


func _init() -> void:
	var raiz := ProjectSettings.globalize_path(BASE)
	# Desde cero (lo generado no se edita a mano).
	for f in [raiz.path_join(Mapa3DDoc.DATOS).path_join(ZONA + ".json"), raiz.path_join(Mapa3DDoc.ESCENAS).path_join(ZONA + ".tscn")]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	if NuevoMapa3D.crear_con_tiles(raiz, ZONA, "Prado de ejemplo", ANCHO, ALTO, Tiles3DDoc.TILESET_DEFECTO) != OK:
		push_error(NuevoMapa3D.error)
		quit(1)
		return
	var doc := Mapa3DDoc.abrir(raiz, ZONA)
	var r := doc.terreno.tiles.duplicar()
	var ts := r.tileset
	var t := {}
	for id in ts.orden:
		t[ts.tile(id)["nombre"]] = id
	var rect := func(a: Vector2i, b: Vector2i, id: int) -> void:
		for c in RejillaTiles3D.rectangulo(a, b):
			r.pintar(c, id)
	# El lago: arena alrededor y agua dentro (las esquinas las redondea el autotile).
	rect.call(Vector2i(2, 12), Vector2i(11, 21), t["Arena"])
	rect.call(Vector2i(3, 13), Vector2i(10, 20), t["Agua"])
	rect.call(Vector2i(11, 16), Vector2i(12, 17), t["Agua"])   # una cala hacia el camino
	# La montaña, con las alturas de los acantilados de B2W2: un piso a 48 y otro a 80. Se sube por una
	# rampa de tres casillas (una por cada 16) metida en la montaña y por una escalera de dos al segundo.
	for c in RejillaTiles3D.rectangulo(Vector2i(16, 2), Vector2i(25, 9)):
		r.pintar(c, t["Montaña"])
		r.poner_altura(c, 48)
	for c in RejillaTiles3D.rectangulo(Vector2i(19, 3), Vector2i(23, 5)):
		r.poner_altura(c, 80)
	var subida := func(c: Vector2i, ancho: int, desde: int, hasta: int, escalones: bool) -> void:
		for i in (hasta - desde) / 16:
			for x in ancho:
				var cc := c + Vector2i(x, -i)
				r.pintar(cc, t["Camino"])
				r.poner_altura(cc, desde + 16 * i)
				r.poner_rampa(cc, 1, escalones)
	subida.call(Vector2i(18, 10), 2, 0, 48, false)
	subida.call(Vector2i(21, 7), 1, 48, 80, true)
	# El camino: de la llegada a la rampa y bajando hacia el lago.
	rect.call(Vector2i(13, 11), Vector2i(20, 12), t["Camino"])
	rect.call(Vector2i(13, 13), Vector2i(14, ALTO - 1), t["Camino"])
	# Hierba alta (encuentros) y flores.
	rect.call(Vector2i(17, 15), Vector2i(23, 20), t["Hierba alta"])
	rect.call(Vector2i(3, 3), Vector2i(6, 6), t["Flores"])
	# Árboles en el borde del mapa, vallas junto al lago, peñas en la montaña.
	for x in range(0, ANCHO, 2):
		r.pintar(Vector2i(x, 0), t["Árbol"])
	for z in range(2, ALTO, 2):
		r.pintar(Vector2i(0, z), t["Pino"])
		r.pintar(Vector2i(ANCHO - 1, z), t["Pino"])
	for z in range(12, 16):
		r.pintar(Vector2i(15, z + 4), t["Valla"])
	for c in [Vector2i(17, 3), Vector2i(24, 8), Vector2i(20, 4)]:
		r.pintar(c, t["Peña"])
	# La salida al sur (warp de pisar) hacia la Ruta de Teselia (tools/rpg/build_mapa_ruta_tiles.gd), que
	# trae la vuelta a este.
	doc.info["efecto_transicion"] = 0
	doc.poner_warps([{"casilla": [13, ALTO - 1], "ancho": 2, "alto": 1, "zona": "ruta_tiles", "warp": 0,
			"direccion": 1, "tipo": "ninguno"}])
	var h := Historial3D.new(doc)
	if not h.ejecutar(ComandoTiles3D.new(r, "Mapa de ejemplo")) or doc.guardar() != OK or doc.guardar_datos() != OK:
		push_error("No se pudo guardar el mapa de ejemplo: %s" % doc.error)
		quit(1)
		return
	print("Mapa de ejemplo %s: %d casillas de tiles" % [ZONA, r.celdas.size()])
	quit(0)
