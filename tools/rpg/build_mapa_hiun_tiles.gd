extends SceneTree
## Genera `hiun_tiles` («Ciudad Hiún (tiles)»): Ciudad Hiún de B2W2 rehecha SOLO con tiles 3D del tileset
## Teselia, casilla a casilla, para comparar con el mapa original (aspertia_city, hecho con los trozos
## de B2W2) desde la misma casilla y la misma cámara (docs/EDITOR_MAPAS_3D_TILES.md, «Ciudad Hiún con
## tiles»). Los datos salen de los trozos de B2W2 con tools/rpg/extraer_casillas_bw2_probe.gd.txt
## (tools/rpg/datos/hiun_casillas.json: [x, z, altura, tipo, textura del suelo, árbol, calca, tejado, altura vista, ancla]):
##   - la altura de B2W2 (el agua, 8 más arriba: los tiles la hunden 8, RejillaTiles3D.HUNDIDO_AGUA);
##   - el tile, por la textura del suelo de B2W2 (TILES) y su tipo (hierba alta, agua);
##   - rampas donde el desnivel con la vecina es de 16 (y escaleras en los escalones de B2W2);
##   - los árboles de B2W2 (sus modelos: «Árbol de Hiún» y «Árbol de monte») en las casillas de árbol; lo demás que bloquea, con la colisión pintada;
##   - el decorado que B2W2 hornea en los trozos (barandillas, farolas, banco, jardineras, vallas, piedras,
##     calcas, fondo), como props: sus modelos los saca tools/rpg/build_bw2_decorado.py;
##   - los props de Ciudad Hiún (casas, gimnasio, Centro Pokémon, puerta, rocas, carteles, cielo): en B2W2
##     no son parte del suelo sino modelos sueltos, y un mapa de tiles los lleva igual (Props).
## La casilla (x, z) de B2W2 es la (x - ORIGEN.x, z - ORIGEN.y) de este mapa.
##   godot --headless --path . --script res://tools/rpg/build_mapa_hiun_tiles.gd

const BASE := "res://_templates/project_base"
const ZONA := "hiun_tiles"
const TILESET := "res://data/tiles3d/teselia.json"
const DATOS := "res://tools/rpg/datos/hiun_casillas.json"
const DECORADO := "res://tools/rpg/datos/hiun_decorado.json"
const ALZA_DECORADO := 0.1
const ORIGEN := Vector2i(32, 672)
const ANCHO := 64
const ALTO := 96
## La misma llegada que Ciudad Hiún (aspertia_city: [2, 47] desde el origen de sus trozos), en casillas de B2W2.
const LLEGADA := Vector2i(34, 719)
## Textura del suelo de B2W2 -> tile de Teselia.
const TILES := {
	"grass01ax": "Hierba", "gake1_1": "Hierba", "saku01a": "Hierba", "out_65_saku": "Hierba",
	"kusa_ec2": "Hierba alta",
	"michi01a": "Camino", "michi01b": "Camino", "michi_hibi": "Camino", "michi_hage": "Camino",
	"michi_hage02": "Camino", "michi_isi": "Camino",
	"out65_zimen1": "Sendero",
	"kaidan01a": "Camino de piedra", "c12_step": "Baldosa gris",
	"C12_tile": "Baldosa", "C12_tile04": "Baldosa", "C12_tile02": "Baldosa gris", "C12_tile06": "Baldosa lisa",
	"C12_tile06_b": "Baldosa lisa", "C12_tile03": "Baldosa clara", "C12_tile05": "Baldosa de plaza",
	"C12_tile07": "Baldosa oscura",
	"ike01": "Lago",
}
## Clases de casilla de B2W2 (los 16 bits de abajo del tipo).
const CLASE_HIERBA_ALTA := 4
const CLASES_AGUA := [0x3d, 0x41]
const FLAG_COLISION := 0x1
## Texturas de los escalones de B2W2: allí van escaleras (también en desniveles de 8).
const ESCALONES := ["kaidan01a", "c12_step"]

var r: RejillaTiles3D
var t := {}
## Casillas que ya son cuesta o escalera (_cuestas).
var hechas := {}
## Casillas dentro de la huella de un árbol con ancla.
var cubiertas := {}


func _init() -> void:
	var raiz := ProjectSettings.globalize_path(BASE)
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATOS))
	if not datos is Array:
		push_error("No se pueden leer %s" % DATOS)
		quit(1)
		return
	for f in [raiz.path_join(Mapa3DDoc.DATOS).path_join(ZONA + ".json"), raiz.path_join(Mapa3DDoc.ESCENAS).path_join(ZONA + ".tscn")]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	if NuevoMapa3D.crear_con_tiles(raiz, ZONA, "Ciudad Hiún (tiles)", ANCHO, ALTO, TILESET) != OK:
		push_error(NuevoMapa3D.error)
		quit(1)
		return
	var doc := Mapa3DDoc.abrir(raiz, ZONA)
	r = doc.terreno.tiles.duplicar()
	for id in r.tileset.orden:
		t[r.tileset.tile(id)["nombre"]] = id
	var casillas := {}
	for d: Array in datos:
		casillas[Vector2i(int(d[0]), int(d[1])) - ORIGEN] = d
	# Fuera de los trozos de B2W2 no hay suelo: se quitan las casillas que el rectángulo crea de más.
	for c: Vector2i in r.celdas.keys():
		if not casillas.has(c):
			r.quitar(c)
	# Los árboles van donde están en B2W2 (el ancla: la casilla del noroeste de su huella de 2 × 2).
	for c: Vector2i in casillas:
		var d: Array = casillas[c]
		if d.size() > 9 and not str(d[9]).is_empty():
			# El pie del tronco (el modelo empieza 3 por encima de su origen), a múltiplos de 8.
			var pie := snappedi(int(str(d[9]).get_slice("@", 1)) - 3, 8)
			for v in [c, c + Vector2i(1, 0), c + Vector2i(0, 1), c + Vector2i(1, 1)]:
				cubiertas[v] = pie
	for c: Vector2i in casillas:
		_casilla(c, casillas[c])
	_pies(casillas)
	_cuestas(casillas)
	_rampas(casillas)

	var original := Mapa3DDoc.abrir(raiz, "aspertia_city")
	var h := Historial3D.new(doc)
	h.ejecutar(ComandoTiles3D.new(r, "Ciudad Hiún con tiles"))
	# Los props de Ciudad Hiún, en el mismo sitio (movidos al origen de este mapa).
	var mover := Vector3(ORIGEN.x * RejillaTiles3D.TILE, 0.0, ORIGEN.y * RejillaTiles3D.TILE)
	for p: Dictionary in original.props():
		var tp: Transform3D = p["transform"]
		tp.origin -= mover
		if doc.anadir(str(p["nombre"]), str(p["modelo"]), tp).is_empty():
			push_error(doc.error)
	# El decorado que en B2W2 va dentro de los trozos (barandillas, farolas, banco, jardineras, vallas,
	# piedras, calcas del suelo, fondo): sus modelos y dónde va cada uno (build_bw2_decorado.py). Un pelo
	# por encima (ALZA_DECORADO) para que lo que va a ras del suelo no pelee con la tapa de los tiles.
	var decorado: Variant = JSON.parse_string(FileAccess.get_file_as_string(DECORADO))
	var puestos := 0
	if decorado is Array:
		for p: Dictionary in decorado:
			var pos: Array = p["posicion"]
			var td := Transform3D(Basis(Vector3.UP, PI / 2.0 * int(p["giro"])),
					Vector3(float(pos[0]), float(pos[1]) + ALZA_DECORADO, float(pos[2])) - mover)
			var nombre := doc.nombre_libre(str(p["modelo"]).get_base_dir().get_file())
			if doc.anadir(nombre, str(p["modelo"]), td).is_empty():
				push_error(doc.error)
			else:
				puestos += 1
	print("Decorado: %d piezas" % puestos)
	doc.info["llegada"] = [LLEGADA.x - ORIGEN.x, LLEGADA.y - ORIGEN.y]
	# Lo mismo que Ciudad Hiún: cartel, icono y animaciones de patrón.
	var datos_hiun := original.info
	for k in ["cartel", "icono_nombre", "animacion_patron", "camara", "fondo", "clima"]:
		if datos_hiun.has(k):
			doc.info[k] = datos_hiun[k]
	doc.info["efecto_transicion"] = 0
	if doc.guardar() != OK or doc.guardar_datos() != OK:
		push_error("No se pudo guardar el mapa: %s" % doc.error)
		quit(1)
		return
	print("Mapa %s: %d casillas de tiles (Ciudad Hiún de B2W2, origen %s)" % [ZONA, r.celdas.size(), ORIGEN])
	quit(0)


func _casilla(c: Vector2i, d: Array) -> void:
	var altura := snappedi(int(round(float(d[2]))), 8)
	# A la altura del suelo que se ve: el terreno de B2W2 (por donde se anda) no siempre coincide con lo
	# dibujado (las casillas que bloquean, y algunas que se pisan: z=680-681 de Ciudad Hiún).
	if int(d[3]) >= 0 and d.size() > 8 and float(d[8]) >= 0.0:
		altura = snappedi(int(round(float(d[8]))), 8)
	var tipo := int(d[3])
	# Fuera del terreno de B2W2 (tipo -1): lo que se ve alrededor, que no se pisa.
	var fuera := tipo < 0
	var clase := tipo & 0xffff if not fuera else 0
	var flags := (tipo >> 16) & 0xffff if not fuera else FLAG_COLISION
	var textura := str(d[4])
	var arbol := str(d[5]) if d[5] is String else ("arbol" if bool(d[5]) else "")
	var calca := str(d[6]) if d.size() > 6 else ""
	var nombre := str(TILES.get(textura, "Hierba"))
	if not fuera and clase in CLASES_AGUA:
		nombre = "Lago"
	elif not fuera and clase == CLASE_HIERBA_ALTA and nombre in ["Hierba", "Hierba alta"]:
		nombre = "Hierba alta"
	elif nombre == "Hierba" and calca in ["hana01_1", "kisetu_hana"]:
		nombre = "Flores"
	if nombre == "Lago":
		# Los tiles hunden el agua 8: se sube 8 para que quede a la altura de B2W2.
		altura += int(RejillaTiles3D.HUNDIDO_AGUA)
	r.pintar(c, t[nombre])
	r.poner_altura(c, altura)
	var ancla := str(d[9]).get_slice("@", 0) if d.size() > 9 else ""
	# Bajo un árbol, si no se pisa, el suelo va a la altura donde está plantado.
	if cubiertas.has(c) and flags & FLAG_COLISION != 0 and nombre != "Lago":
		r.poner_altura(c, int(cubiertas[c]))
	if not ancla.is_empty():
		r.pintar(c, t["Árbol de monte" if ancla == "arbol_monte" else "Árbol de Hiún"])
	if flags & FLAG_COLISION == 0 or nombre == "Lago":
		return
	# Lo que bloquea: árbol (uno cada dos casillas, como los de B2W2, que ocupan 2 × 2) o edificio.
	if not arbol.is_empty():
		# Árbol sin tronco propio (la copa de un bosquecillo): uno cada dos casillas si la suya no es de
		# la huella de un árbol con ancla (en un bosque se solapan, como en B2W2); las otras, con su colisión.
		var libre := not cubiertas.has(c)
		if not ancla.is_empty():
			pass
		elif libre and posmod(c.x, 2) == 0 and posmod(c.y, 2) == 0:
			r.pintar(c, t["Árbol de monte" if arbol == "arbol_monte" else "Árbol de Hiún"])
		else:
			r.colisiones[c] = 1
	else:
		r.colisiones[c] = 1


## Las casillas que en B2W2 son la cara de un acantilado (bloquean, lo más alto que se ve es una cuesta y su
## suelo es el labio gake1_* o no tienen suelo llano): no son meseta sino su PIE. Van a la altura de su vecina más baja, para que el
## talud de la meseta caiga sobre ellas, donde B2W2 tiene el labio y la pared.
func _es_cara(d: Array) -> bool:
	var tex := str(d[4])
	return (tex.begins_with("gake1_") or tex.is_empty()) and d.size() > 8 and float(d[8]) < 0.0 and int(d[3]) >= 0 \
			and (int(d[3]) >> 16) & FLAG_COLISION != 0 and not (int(d[3]) & 0xffff) in CLASES_AGUA


func _pies(casillas: Dictionary) -> void:
	var cambios := {}
	for c: Vector2i in casillas:
		var d: Array = casillas[c]
		if int(d[3]) < 0 or (int(d[3]) >> 16) & FLAG_COLISION == 0 or not _es_cara(d):
			continue
		var baja := r.altura_de(c)
		for l in 4:
			var v: Vector2i = c + (RejillaTiles3D.LADOS[l][0] as Vector2i)
			if r.celdas.has(v) and not (casillas.has(v) and _es_cara(casillas[v])):
				baja = mini(baja, int(r.altura_real(v)))
		if baja < r.altura_de(c):
			cambios[c] = baja
	for c: Vector2i in cambios:
		r.poner_altura(c, int(cambios[c]))


## Las cuestas y escaleras de B2W2: una casilla cuyo centro queda a media altura (8 sobre un múltiplo de 16)
## entre una vecina más alta y la de enfrente más baja es una pendiente de 16 por casilla (las escaleras de
## la plaza bajan 32 en dos casillas). Se pone su base 8 más abajo y una rampa hacia la alta; con la textura
## de escalones de B2W2, escalera.
func _cuestas(casillas: Dictionary) -> void:
	for c: Vector2i in casillas:
		var d: Array = casillas[c]
		if int(d[3]) < 0 or not r.celdas.has(c) or r.tileset.clase(r.suelo_en(c)) == Tileset3D.CLASE_AGUA:
			continue
		var h := float(d[2])
		if not is_equal_approx(fposmod(h, 16.0), 8.0):
			continue
		# Una casilla bloqueada con suelo llano a la vista (junto a la escalera: el monte o el bosque de
		# abajo) no es cuesta: va a esa altura.
		if (int(d[3]) >> 16) & FLAG_COLISION and d.size() > 8 and float(d[8]) >= 0.0:
			continue
		for dir in range(1, 5):
			var paso: Vector2i = RejillaTiles3D.LADOS[dir - 1][0]
			if not casillas.has(c + paso) or not casillas.has(c - paso):
				continue
			if float(casillas[c + paso][2]) > h and float(casillas[c - paso][2]) < h:
				r.poner_altura(c, int(h) - 8)
				r.poner_rampa(c, dir, str(d[4]) in ESCALONES)
				hechas[c] = dir
				break
	# Una escalera lo es a todo lo ancho: las casillas que se pisan al lado de un peldaño, también.
	for vuelta in 3:
		for c: Vector2i in hechas:
			var suelo := int(r.celdas[c][1])
			if RejillaTiles3D.escalera(suelo) or r.bloquea(c):
				continue
			var dir := int(hechas[c])
			var lateral: Vector2i = RejillaTiles3D.LADOS[dir % 4][0]
			for v: Vector2i in [c + lateral, c - lateral]:
				if hechas.has(v) and int(hechas[v]) == dir and RejillaTiles3D.escalera(int(r.celdas[v][1])):
					r.poner_rampa(c, dir, true)
					break


## Rampas donde una casilla queda por debajo de una vecina (16, la cuesta de B2W2; u 8 en los escalones de
## B2W2) y la de enfrente no está más alta. En los escalones, escalera.
func _rampas(casillas: Dictionary) -> void:
	for c: Vector2i in casillas:
		if not r.celdas.has(c) or r.tileset.clase(r.suelo_en(c)) == Tileset3D.CLASE_AGUA:
			continue
		var h := r.altura_de(c)
		var escalon := str(casillas[c][4]) in ESCALONES
		for dir in range(1, 5):
			var paso: Vector2i = RejillaTiles3D.LADOS[dir - 1][0]
			var arriba := c + paso
			var atras := c - paso
			if not r.celdas.has(arriba) or r.tileset.clase(r.suelo_en(arriba)) == Tileset3D.CLASE_AGUA:
				continue
			var sube := r.altura_de(arriba) - h
			if sube != 16 or hechas.has(c) or hechas.has(arriba) or (r.celdas.has(atras) and r.altura_de(atras) > h):
				continue
			if r.bloquea(c) or r.bloquea(arriba):
				continue
			r.poner_rampa(c, dir, escalon)
			break
