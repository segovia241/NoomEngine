class_name TerrenoEditableBW2
extends Node3D
## Capa de terreno editable de un mapa 3D de B2W2 (hijo «TerrenoEditable» de un Mapa3DBW2): casillas
## con su altura, su material y su tipo de casilla, encima de los trozos de B2W2 (que son una malla
## fija) o en celdas vacías de la matriz para ampliar el mapa. La pinta el editor de mapas 3D de Nova
## (pincel Subir, Bajar, Aplanar, Pintar, Rampa, Escalera; docs/EDITOR_MAPAS_3D.md).
##
## Al cargar genera su malla con las texturas del juego de texturas del área (tapas, paredes de
## acantilado donde la vecina es más baja, rampas y escaleras), los bordes automáticos de B2W2 (orilla
## del agua, hierba sobre el camino, bordillo, pie de las paredes; se quitan con `bordes`) y el material de la DS
## (Mapa3DBW2.material_ds). Mapa3DBW2.terreno_en la usa antes que los trozos: altura y tipo de las
## casillas que tenga, y Mapa3DBW2.puede_pasar no deja cruzar un desnivel de más de 8.
##
## Datos (`casillas`), 5 enteros por casilla, ordenadas por fila (z) y columna (x):
##   x, z     casilla del mundo (como Mapa3DBW2.casilla_de);
##   altura   altura de la tapa en unidades de la DS (múltiplo de 8; una casilla mide 16);
##   forma    bits 0-7 material (MATERIALES), bits 8-10 rampa hacia (0 ninguna, 1 norte -z, 2 este +x,
##            3 sur +z, 4 oeste -x), bit 11 escalera (la rampa con escalones);
##   tipo     tipo de casilla de B2W2: clase en los 16 bits bajos y flags en los altos (colisión 0x1,
##            agua 0x2, encuentro 0x4; include/field/field_map.h).
## Además, sin tapar el suelo de los trozos:
##   colisiones  3 enteros por casilla (x, z, valor): 1 la casilla bloquea, 0 se puede pisar aunque el
##               tipo de B2W2 diga que bloquea (Mapa3DBW2.bloquea lo mira antes que el tipo);
##   recortes    2 enteros por casilla (x, z): se quita de las mallas de los trozos lo que sobresale del
##               suelo en ella (árboles y adornos horneados; RecorteTrozosBW2).
## El editor de Nova tiene una copia de este cálculo (main/Tool/editor_mapas/tres_d/nucleo/
## capa_terreno_3d.gd); si cambia uno, cambia el otro (tests/test_terreno_editable_3d.gd los compara).

const TILE := 16.0
## Unidades por nivel del pincel (Subir / Bajar suben de 8 o de 16).
const NIVEL := 8
## Desnivel máximo que se cruza andando entre dos casillas (en cada esquina del borde común).
const DESNIVEL_MAX := 8.0
## Lo que baja la pared de una casilla junto a una celda vacía (sin trozo ni capa).
const FALDON := 16.0
const CAMPOS := 5

const MAT_HIERBA := 0
const MAT_HIERBA_ALTA := 1
const MAT_CAMINO := 2
const MAT_ARENA := 3
const MAT_BALDOSA := 4
const MAT_AGUA := 5
const MAT_ROCA := 6
## Materiales: [nombre, textura de la tapa, capas por encima [[textura, altura]], tira de arriba de la
## pared ("" ninguna), tipo de casilla de B2W2 por defecto]. Texturas del juego del área, sin .png.
const MATERIALES := [
	["Hierba", "grass01ax", [], "gake1_1", 0x800000],
	["Hierba alta", "grass01ax", [["kusa_ec2", 3.0], ["kusa_ec1", 6.0]], "gake1_1", 0x240004],
	["Camino", "michi01b", [], "gake1_3", 0x800000],
	["Arena", "out65_zimen1", [], "", 0x80000b],
	["Baldosa", "C12_tile", [], "", 0x800000],
	["Agua", "ike01", [], "", 0x56003d],
	["Roca", "gake01a", [], "", 0x810001],
]
const PARED := "yamagake01"
const ESCALON := "kaidan01a"
## Alto de la tira de arriba de la pared (gake1_1: la hierba que asoma por el borde).
const TIRA := 8.0
## Bordes automáticos (`bordes`; docs/EDITOR_MAPAS_3D.md, «Bordes automáticos»), sacados de cómo los
## montan los trozos de B2W2. Lo que se levantan las franjas sobre la tapa, por capa (el borde de fuera
## baja hasta la tapa con un canto de la fila v del borde, para que no se vea la rendija).
const ALZA := 0.125
## Franjas de borde sobre la tapa: [material de la casilla, materiales de la vecina que la ponen ([] = la
## orilla: cualquier suelo que no sea agua, también el de los trozos), textura, ancho hacia dentro, texels
## por unidad a lo largo del borde, v en el borde, v al final, capa (la 2 va encima de la 1)].
const FRANJAS := [
	# La hierba que asoma sobre el camino (michi01a, 2 texels por unidad a lo largo, como en los trozos).
	[MAT_CAMINO, [MAT_HIERBA, MAT_HIERBA_ALTA], "michi01a", 8.0, 2.0, 0.0, 8.0, 1],
	# Sobre la arena, solo el flequillo de hierba y la línea de tierra de michi01a.
	[MAT_ARENA, [MAT_HIERBA, MAT_HIERBA_ALTA], "michi01a", 5.0, 2.0, 0.0, 5.0, 1],
	# El bordillo de la plaza de Ciudad Hiún (C12_tile04, 4 de ancho junto al resto de suelos).
	[MAT_BALDOSA, [MAT_HIERBA, MAT_HIERBA_ALTA, MAT_CAMINO, MAT_ARENA, MAT_ROCA], "C12_tile04", 4.0, 1.0, 0.0, 8.0, 1],
	# La orilla: la sombra del borde en el agua (kawa_fuchi, 6 de ancho, animada por AnimacionesPatronBW2)
	# y encima la orilla de piedra del estanque de Ciudad Hiún (shore01, 4 de ancho, v 0 a 16).
	[MAT_AGUA, [], "kawa_fuchi.1", 6.0, 1.0, 0.0, 8.0, 1],
	[MAT_AGUA, [], "shore01", 4.0, 1.0, 0.0, 16.0, 2],
]
## Pie de las paredes: la roca gake01a que en B2W2 baja de yamagake01 hacia fuera hasta el suelo (alto,
## lo que sale, la pared que tiene que quedar bajo la tira para ponerlo y las v de arriba y de abajo: la
## mitad de abajo de la textura, que se deshace en el suelo).
const PIE := "gake01a"
const PIE_ALTO := 4.0
const PIE_SALIENTE := 4.0
const PIE_MINIMO := 8.0
const PIE_V := [8.0, 16.0]
## Lados: dirección de la vecina y las dos esquinas de la casilla en ese lado (0 NO, 1 NE, 2 SE, 3 SO).
const LADOS := [[Vector2i(0, -1), 0, 1], [Vector2i(1, 0), 1, 2], [Vector2i(0, 1), 2, 3], [Vector2i(-1, 0), 3, 0]]
## Tamaño de las texturas si no se pueden leer (en texels; 1 texel = 1 unidad de la DS).
const TAMANO_DEFECTO := Vector2(16, 16)

## Las casillas de la capa (ver arriba).
@export var casillas := PackedInt32Array()
## Colisión forzada por casilla (x, z, 1 bloquea / 0 libre), sin tocar el suelo.
@export var colisiones := PackedInt32Array()
## Casillas donde se quita lo que sobresale del suelo de los trozos (x, z).
@export var recortes := PackedInt32Array()
## Juego de texturas del área (la carpeta de graphics/bw2_campo/mapas/texturas/<juego>).
@export_dir var texturas := "res://graphics/bw2_campo/mapas/texturas/aspertia_city"
## Bordes automáticos al generar la malla (orilla del agua, hierba sobre el camino, bordillo, pie de
## las paredes; FRANJAS y PIE). En la escena solo se escribe si se quitan (bordes = false).
@export var bordes := true

## Vector2i -> [altura, forma, tipo].
var _celdas: Dictionary = {}
## Vector2i -> 0 / 1 (colisiones) y Vector2i -> true (recortes).
var _colisiones: Dictionary = {}
var _recortes: Dictionary = {}
## Altura del terreno de B2W2 bajo un punto (null fuera de los trozos); la pone el mapa.
var altura_base: Callable
var malla: MeshInstance3D


func _ready() -> void:
	leer()


## Lee `casillas`.
func leer() -> void:
	_celdas = celdas_de(casillas)
	_colisiones = colisiones_de(colisiones)
	_recortes = recortes_de(recortes)


static func colisiones_de(datos: PackedInt32Array) -> Dictionary:
	var out := {}
	for i in range(0, datos.size() - 2, 3):
		out[Vector2i(datos[i], datos[i + 1])] = 1 if datos[i + 2] != 0 else 0
	return out


static func recortes_de(datos: PackedInt32Array) -> Dictionary:
	var out := {}
	for i in range(0, datos.size() - 1, 2):
		out[Vector2i(datos[i], datos[i + 1])] = true
	return out


## Colisión forzada de la casilla: 1 bloquea, 0 libre, -1 la del terreno.
func colision_en(c: Vector2i) -> int:
	return int(_colisiones.get(c, -1))


func recortadas() -> Dictionary:
	return _recortes


## Quita de las mallas de los trozos (bajo `trozos`, hijos de `raiz`) lo que sobresale del suelo en las
## casillas recortadas (lo llama Mapa3DBW2 al cargar, antes de poner los materiales de la DS).
func recortar_trozos(raiz: Node3D, trozos: Node, base: Callable) -> void:
	if _recortes.is_empty() and not recortes.is_empty():
		leer()
	if _recortes.is_empty() or trozos == null:
		return
	for mi: MeshInstance3D in trozos.find_children("*", "MeshInstance3D", true, false):
		var xf := Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != raiz:
			if n is Node3D:
				xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var nueva := RecorteTrozosBW2.recortar(mi.mesh, xf, _recortes, base)
		if nueva != null:
			mi.mesh = nueva


static func celdas_de(datos: PackedInt32Array) -> Dictionary:
	var out := {}
	for i in range(0, datos.size() - CAMPOS + 1, CAMPOS):
		out[Vector2i(datos[i], datos[i + 1])] = [datos[i + 2], datos[i + 3], datos[i + 4] & 0xffffffff]
	return out


func tiene(c: Vector2i) -> bool:
	return _celdas.has(c)


func celdas() -> Dictionary:
	return _celdas


## Genera la malla (la llama Mapa3DBW2 al cargar, con la altura de sus trozos).
func construir(base: Callable = Callable()) -> void:
	altura_base = base
	if _celdas.is_empty() and not (casillas.is_empty() and colisiones.is_empty() and recortes.is_empty()):
		leer()
	if malla != null:
		malla.free()
	malla = MeshInstance3D.new()
	malla.name = "Malla"
	malla.mesh = malla_de(geometria_capa(), texturas)
	add_child(malla)


## La geometría de la capa tal como se ve (con sus bordes si `bordes`, solo con las texturas de borde
## que tenga el juego de texturas).
func geometria_capa() -> Dictionary:
	var carpeta := texturas
	return geometria(_celdas, altura_base, bordes,
			func(tex: String) -> bool: return ResourceLoader.exists(carpeta.path_join(tex + ".png")))


# --- Altura, tipo y paso --------------------------------------------------------------------------

static func material(forma: int) -> int:
	return clampi(forma & 0xff, 0, MATERIALES.size() - 1)


static func rampa(forma: int) -> int:
	return (forma >> 8) & 0x7


static func escalera(forma: int) -> bool:
	return (forma >> 11) & 1 == 1


static func forma_de(mat: int, dir_rampa: int = 0, con_escalones: bool = false) -> int:
	return (mat & 0xff) | ((dir_rampa & 0x7) << 8) | ((1 if con_escalones else 0) << 11)


## Lo que sube la rampa de la casilla: hasta la altura de la vecina de la capa hacia la que mira (0 si
## no es rampa o la vecina no está más alta).
static func subida(celdas_capa: Dictionary, c: Vector2i) -> float:
	var d := rampa(int(celdas_capa[c][1]))
	if d == 0:
		return 0.0
	var v: Variant = celdas_capa.get(c + LADOS[d - 1][0])
	if v == null:
		return 0.0
	return maxf(0.0, float(v[0]) - float(celdas_capa[c][0]))


## Altura de las cuatro esquinas de la tapa (NO, NE, SE, SO).
static func esquinas(celdas_capa: Dictionary, c: Vector2i) -> PackedFloat32Array:
	var h := float(celdas_capa[c][0])
	var e := PackedFloat32Array([h, h, h, h])
	var d := rampa(int(celdas_capa[c][1]))
	var s := subida(celdas_capa, c)
	if d > 0 and s > 0.0:
		e[LADOS[d - 1][1]] = h + s
		e[LADOS[d - 1][2]] = h + s
	return e


## {"altura", "tipo", "normal"} de la capa bajo el punto; vacío si la casilla no es de la capa.
func terreno_en(pos: Vector3) -> Dictionary:
	return terreno_de(_celdas, pos)


static func terreno_de(celdas_capa: Dictionary, pos: Vector3) -> Dictionary:
	var c := Vector2i(floori(pos.x / TILE), floori(pos.z / TILE))
	if not celdas_capa.has(c):
		return {}
	var dato: Array = celdas_capa[c]
	var h := float(dato[0])
	var d := rampa(int(dato[1]))
	var s := subida(celdas_capa, c)
	var normal := Vector3.UP
	if d > 0 and s > 0.0:
		var fx := clampf((pos.x - c.x * TILE) / TILE, 0.0, 1.0)
		var fz := clampf((pos.z - c.y * TILE) / TILE, 0.0, 1.0)
		var t: float = [1.0 - fz, fx, fz, 1.0 - fx][d - 1]
		h += s * t
		var dir: Vector2i = LADOS[d - 1][0]
		normal = Vector3(-dir.x * s / TILE, 1.0, -dir.y * s / TILE).normalized()
	return {"altura": h, "tipo": int(dato[2]), "normal": normal}


## Altura de una esquina de la casilla `c` del lado de la casilla (para el paso y las paredes): la de la
## capa si la casilla es suya, si no la de los trozos un poco hacia dentro; null si es una celda vacía.
static func esquina_de(celdas_capa: Dictionary, base: Callable, c: Vector2i, esquina: int) -> Variant:
	if celdas_capa.has(c):
		return esquinas(celdas_capa, c)[esquina]
	if not base.is_valid():
		return null
	var dx: float = [0.5, 15.5, 15.5, 0.5][esquina]
	var dz: float = [0.5, 0.5, 15.5, 15.5][esquina]
	return base.call(Vector3(c.x * TILE + dx, 0.0, c.y * TILE + dz))


## ¿Se puede andar de `desde` a `hacia` (vecinas) sin cruzar un desnivel de más de DESNIVEL_MAX? Solo
## decide si alguna de las dos es de la capa (los desniveles de B2W2 ya los marca su colisión). Una rampa
## o una escalera se sube por sus extremos; por los lados no (salvo a otra rampa igual a su lado).
func permite_paso(desde: Vector2i, hacia: Vector2i) -> bool:
	return paso_de(_celdas, altura_base, desde, hacia)


static func paso_de(celdas_capa: Dictionary, base: Callable, desde: Vector2i, hacia: Vector2i) -> bool:
	if not celdas_capa.has(desde) and not celdas_capa.has(hacia):
		return true
	var d := hacia - desde
	for l in LADOS.size():
		if LADOS[l][0] != d:
			continue
		var o: Array = LADOS[(l + 2) % 4]
		var pares := [[LADOS[l][1], o[2]], [LADOS[l][2], o[1]]]
		for par in pares:
			var a: Variant = esquina_de(celdas_capa, base, desde, par[0])
			var b: Variant = esquina_de(celdas_capa, base, hacia, par[1])
			if a == null or b == null:
				return true
			if absf(float(a) - float(b)) > DESNIVEL_MAX:
				return false
		return true
	return true


# --- Malla ----------------------------------------------------------------------------------------

## La geometría de la capa: {textura: [PackedVector3Array vértices, PackedVector2Array uv en texels]},
## triángulos sueltos. Tapas (con la textura del material o de escalones), capas por encima (hierba
## alta) y paredes de acantilado (tira de arriba y roca) donde la vecina queda más baja. Con
## `con_bordes`, los bordes automáticos de B2W2 (FRANJAS: orilla del agua, hierba sobre el camino,
## bordillo de la baldosa; y el pie gake01a de las paredes). `hay` (textura -> bool) dice si el juego de
## texturas tiene una textura de borde (sin él, se dan todas por buenas): las que falten no se ponen.
static func geometria(celdas_capa: Dictionary, base: Callable, con_bordes: bool = true, hay: Callable = Callable()) -> Dictionary:
	var g := {}
	var claves: Array = celdas_capa.keys()
	claves.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	for c: Vector2i in claves:
		var dato: Array = celdas_capa[c]
		var forma := int(dato[1])
		var mat := material(forma)
		var m: Array = MATERIALES[mat]
		var e := esquinas(celdas_capa, c)
		var x0 := c.x * TILE
		var z0 := c.y * TILE
		var x1 := x0 + TILE
		var z1 := z0 + TILE
		var p := [Vector3(x0, e[0], z0), Vector3(x1, e[1], z0), Vector3(x1, e[2], z1), Vector3(x0, e[3], z1)]
		var inclinada := rampa(forma) > 0 and subida(celdas_capa, c) > 0.0
		if inclinada and escalera(forma):
			# Los escalones de kaidan01a cruzan la subida: en las de este u oeste, uv girado.
			_quad_tapa(g, ESCALON, p, Vector3.ZERO, rampa(forma) % 2 == 0)
		else:
			_quad_tapa(g, m[1], p, Vector3.ZERO)
		if not inclinada:
			for capa: Array in m[2]:
				_quad_tapa(g, capa[0], p, Vector3(0, float(capa[1]), 0))
			if con_bordes:
				for f: Array in FRANJAS:
					if int(f[0]) == mat and _hay(hay, f[2]):
						_franjas(g, celdas_capa, base, c, f)
		var tira: String = m[3] if _hay(hay, m[3]) else ""
		var pie := con_bordes and _hay(hay, PIE)
		for lado: Array in LADOS:
			_pared(g, celdas_capa, base, c, lado, p, tira, pie)
	for tex: String in g:
		g[tex] = [PackedVector3Array(g[tex][0]), PackedVector2Array(g[tex][1])]
	return g


static func _hay(hay: Callable, tex: String) -> bool:
	return not tex.is_empty() and (not hay.is_valid() or bool(hay.call(tex)))


static func _quad_tapa(g: Dictionary, tex: String, p: Array, alto: Vector3, girada := false) -> void:
	for i in [0, 1, 2, 0, 2, 3]:
		var v: Vector3 = p[i] + alto
		_vertice(g, tex, v, Vector2(v.z, v.x) if girada else Vector2(v.x, v.z))


## Esquina (0 NO, 1 NE, 2 SE, 3 SO) de la casilla `c` que cae en el punto `k` (x, z) del mundo.
static func _esquina_de_punto(c: Vector2i, k: Vector2) -> int:
	var este := k.x - c.x * TILE > TILE * 0.5
	var sur := k.y - c.y * TILE > TILE * 0.5
	return (2 if este else 3) if sur else (1 if este else 0)


## Altura en el punto `k` (una esquina de la casilla) de la casilla `c`: la de la capa o la de los trozos
## (null en una celda vacía).
static func _altura_punto(celdas_capa: Dictionary, base: Callable, c: Vector2i, k: Vector2) -> Variant:
	return esquina_de(celdas_capa, base, c, _esquina_de_punto(c, k))


## Las cuatro esquinas de la casilla en el mundo (x, z): NO, NE, SE, SO.
static func _puntos(c: Vector2i) -> Array:
	var x0 := c.x * TILE
	var z0 := c.y * TILE
	return [Vector2(x0, z0), Vector2(x0 + TILE, z0), Vector2(x0 + TILE, z0 + TILE), Vector2(x0, z0 + TILE)]


## ¿La vecina `v` de la casilla `c` le pone la franja `f`? Por material (la orilla: cualquier suelo que
## no sea agua, también el de los trozos) y por altura en los puntos `ks` que comparten: iguales (la
## orilla: la vecina no más baja; si lo está, la casilla de agua ya tiene su pared).
static func _pone_franja(celdas_capa: Dictionary, base: Callable, c: Vector2i, f: Array, v: Vector2i, ks: Array) -> bool:
	var vecinos: Array = f[1]
	var orilla := vecinos.is_empty()
	if celdas_capa.has(v):
		var mv := material(int(celdas_capa[v][1]))
		if (orilla and mv == MAT_AGUA) or (not orilla and not vecinos.has(mv)):
			return false
	elif not orilla:
		return false
	for k: Vector2 in ks:
		var h: Variant = _altura_punto(celdas_capa, base, v, k)
		if h == null:
			return false
		var d := float(h) - float(_altura_punto(celdas_capa, base, c, k))
		if (orilla and d < -0.01) or (not orilla and absf(d) > 0.01):
			return false
	return true


## Las franjas de borde de la regla `f` sobre la tapa (llana) de la casilla `c`, como las tiras de B2W2
## (la hierba que asoma sobre el camino en michi01a, la orilla shore01 y kawa_fuchi): a lo largo de cada
## lado cuya vecina la pone, `ancho` hacia dentro, con u a lo largo del borde y v del borde hacia dentro.
## Las esquinas, sin huecos ni solapes: de fuera (dos lados), a inglete por la diagonal; de dentro (la
## vecina en diagonal la pone, las dos de los lados son del mismo material), la diagonal con las
## franjas de las vecinas siguiendo hasta la esquina.
static func _franjas(g: Dictionary, celdas_capa: Dictionary, base: Callable, c: Vector2i, f: Array) -> void:
	var mat := material(int(celdas_capa[c][1]))
	var h := float(celdas_capa[c][0]) + ALZA * float(f[7])
	var k := _puntos(c)
	var con: Array[bool] = []
	for l in LADOS.size():
		var lado: Array = LADOS[l]
		con.append(_pone_franja(celdas_capa, base, c, f, c + lado[0], [k[lado[1]], k[lado[2]]]))
	var w := float(f[3])
	# El canto de fuera de cada lado con franja, de la altura de la capa de abajo a la suya.
	for l in LADOS.size():
		if con[l]:
			var a: Vector2 = k[LADOS[l][1]]
			var b: Vector2 = k[LADOS[l][2]]
			var abajo := h - ALZA
			for q: Array in [[a, h], [b, h], [b, abajo], [a, h], [b, abajo], [a, abajo]]:
				var pq: Vector2 = q[0]
				_vertice(g, f[2], Vector3(pq.x, q[1], pq.y), Vector2((pq.x if l % 2 == 0 else pq.y) * float(f[4]), float(f[5])))
	# El tramo de en medio de cada lado (entre los cuadrados de las esquinas).
	if TILE - 2.0 * w > 0.01:
		for l in LADOS.size():
			if not con[l]:
				continue
			var a: Vector2 = k[LADOS[l][1]]
			var b: Vector2 = k[LADOS[l][2]]
			var ab := (b - a) / TILE
			var dentro := -Vector2(LADOS[l][0])
			_poligono_franja(g, f, c, l, h, [a + ab * w, b - ab * w, b - ab * w + dentro * w, a + ab * w + dentro * w])
	# Los cuadrados de las esquinas: j toca el lado horizontal (norte o sur) y el vertical (este u oeste).
	for j in 4:
		var lh := j if j % 2 == 0 else (j + 3) % 4
		var lv := (j + 3) % 4 if j % 2 == 0 else j
		var ix := 1.0 if j == 0 or j == 3 else -1.0
		var iz := 1.0 if j == 0 or j == 1 else -1.0
		var p0: Vector2 = k[j]
		var px := p0 + Vector2(ix * w, 0)
		var pd := p0 + Vector2(ix * w, iz * w)
		var pz := p0 + Vector2(0, iz * w)
		if con[lh] and con[lv]:
			_poligono_franja(g, f, c, lh, h, [p0, px, pd])
			_poligono_franja(g, f, c, lv, h, [p0, pd, pz])
		elif con[lh]:
			_poligono_franja(g, f, c, lh, h, [p0, px, pd, pz])
		elif con[lv]:
			_poligono_franja(g, f, c, lv, h, [p0, px, pd, pz])
		else:
			var vh: Vector2i = c + LADOS[lh][0]
			var vv: Vector2i = c + LADOS[lv][0]
			var igual := true
			for v: Vector2i in [vh, vv]:
				igual = igual and celdas_capa.has(v) and material(int(celdas_capa[v][1])) == mat \
						and rampa(int(celdas_capa[v][1])) == 0
				if igual:
					igual = absf(float(_altura_punto(celdas_capa, base, v, p0)) - float(_altura_punto(celdas_capa, base, c, p0))) < 0.01
			if igual and _pone_franja(celdas_capa, base, c, f, c + LADOS[lh][0] + LADOS[lv][0], [p0]):
				_poligono_franja(g, f, c, lv, h, [p0, px, pd])
				_poligono_franja(g, f, c, lh, h, [p0, pd, pz])


## Un polígono (3 o 4 puntos x, z) de la franja `f` medida desde el lado `l` de la casilla `c`, a altura `h`.
static func _poligono_franja(g: Dictionary, f: Array, c: Vector2i, l: int, h: float, pts: Array) -> void:
	var tex: String = f[2]
	var w := float(f[3])
	var x0 := c.x * TILE
	var z0 := c.y * TILE
	var orden := [0, 1, 2] if pts.size() == 3 else [0, 1, 2, 0, 2, 3]
	for i: int in orden:
		var q: Vector2 = pts[i]
		var a_lo_largo := q.x if l % 2 == 0 else q.y
		var dist: float = [q.y - z0, x0 + TILE - q.x, z0 + TILE - q.y, q.x - x0][l]
		var uv := Vector2(a_lo_largo * float(f[4]), float(f[5]) + (float(f[6]) - float(f[5])) * dist / w)
		_vertice(g, tex, Vector3(q.x, h, q.y), uv)


static func _pared(g: Dictionary, celdas_capa: Dictionary, base: Callable, c: Vector2i, lado: Array, p: Array, tira: String, con_pie: bool = false) -> void:
	var dir: Vector2i = lado[0]
	var ia: int = lado[1]
	var ib: int = lado[2]
	var ta: Vector3 = p[ia]
	var tb: Vector3 = p[ib]
	var vecina := c + dir
	var o: Array = LADOS[(LADOS.find(lado) + 2) % 4]
	var na: Variant = esquina_de(celdas_capa, base, vecina, o[2])
	var nb: Variant = esquina_de(celdas_capa, base, vecina, o[1])
	var ba := minf(ta.y, float(na) if na != null else ta.y - FALDON)
	var bb := minf(tb.y, float(nb) if nb != null else tb.y - FALDON)
	if ta.y - ba < 0.01 and tb.y - bb < 0.01:
		return
	# A lo largo del borde: x en los lados norte y sur, z en los otros.
	var eje_x := dir.y != 0
	if not tira.is_empty() and is_equal_approx(ta.y, tb.y) and ta.y - maxf(ba, bb) >= TIRA:
		var corte := ta.y - TIRA
		_quad_pared(g, tira, ta, tb, corte, corte, eje_x, ta.y)
		ta.y = corte
		tb.y = corte
	# El pie de roca (gake01a) sobre el suelo de abajo, como B2W2 bajo yamagake01: no en el vacío ni
	# sobre el agua (allí va la orilla), con el suelo llano a lo largo y pared de sobra.
	var agua := celdas_capa.has(vecina) and material(int(celdas_capa[vecina][1])) == MAT_AGUA
	if con_pie and na != null and nb != null and not agua and absf(ba - bb) < 0.01 \
			and ta.y - ba >= PIE_MINIMO and tb.y - bb >= PIE_MINIMO:
		var ka := Vector2(ta.x, ta.z)
		var kb := Vector2(tb.x, tb.z)
		var t: Vector2i = Vector2i((ka - kb).normalized().round())
		var ea := _remate(celdas_capa, base, c, dir, t, ka, ba)
		var eb := _remate(celdas_capa, base, c, dir, -t, kb, bb)
		_quad_pared(g, PARED, ta, tb, ba + PIE_ALTO, bb + PIE_ALTO, eje_x, NAN)
		_pie(g, ta, tb, ba, bb, dir, ea, eb, eje_x)
		return
	_quad_pared(g, PARED, ta, tb, ba, bb, eje_x, NAN)


## Cómo acaba el pie de la pared de `c` (vecina más baja hacia `dir`) en su extremo `k`, mirando hacia
## `t` a lo largo del borde: esquina de fuera (la pared dobla: el pie se alarga PIE_SALIENTE para unirse a
## inglete con el del otro lado), esquina de dentro (la pared sigue por la vecina en diagonal: se acorta
## para no solaparse con el suyo) o recto (0).
static func _remate(celdas_capa: Dictionary, base: Callable, c: Vector2i, dir: Vector2i, t: Vector2i, k: Vector2, abajo: float) -> float:
	var lado: Variant = _altura_punto(celdas_capa, base, c + t, k)
	var diagonal: Variant = _altura_punto(celdas_capa, base, c + dir + t, k)
	if lado == null or diagonal == null:
		return 0.0
	if absf(float(lado) - abajo) < 0.01 and absf(float(diagonal) - abajo) < 0.01:
		return PIE_SALIENTE
	if float(lado) - abajo >= PIE_MINIMO and float(diagonal) - abajo >= PIE_MINIMO:
		return -PIE_SALIENTE
	return 0.0


## El pie: de la pared (PIE_ALTO sobre el suelo) baja hacia fuera PIE_SALIENTE hasta el suelo, con la
## mitad de abajo de gake01a (la roca que se deshace en el suelo); `ea` y `eb` alargan o acortan el
## borde de abajo en cada extremo (_remate).
static func _pie(g: Dictionary, ta: Vector3, tb: Vector3, ba: float, bb: float, dir: Vector2i, ea: float, eb: float, eje_x: bool) -> void:
	var fuera := Vector3(dir.x, 0, dir.y) * PIE_SALIENTE
	var ab := Vector3(tb.x - ta.x, 0, tb.z - ta.z).normalized()
	var a_arriba := Vector3(ta.x, ba + PIE_ALTO, ta.z)
	var b_arriba := Vector3(tb.x, bb + PIE_ALTO, tb.z)
	var a_abajo := Vector3(ta.x, ba, ta.z) + fuera - ab * ea
	var b_abajo := Vector3(tb.x, bb, tb.z) + fuera + ab * eb
	for v: Vector3 in [a_arriba, b_arriba, b_abajo, a_arriba, b_abajo, a_abajo]:
		var arriba := v == a_arriba or v == b_arriba
		_vertice(g, PIE, v, Vector2(v.x if eje_x else v.z, PIE_V[0] if arriba else PIE_V[1]))


## Pared de ta-tb (arriba) hasta las alturas ba y bb (abajo). uv: a lo largo del borde y hacia abajo,
## en texels; `arriba` = la tira (v desde su borde de arriba) o NAN (v por la altura del mundo).
static func _quad_pared(g: Dictionary, tex: String, ta: Vector3, tb: Vector3, ba: float, bb: float, eje_x: bool, arriba: float) -> void:
	var a_ba := Vector3(ta.x, ba, ta.z)
	var b_bb := Vector3(tb.x, bb, tb.z)
	var tris: Array = []
	if tb.y - bb > 0.01:
		tris.append([ta, tb, b_bb])
	if ta.y - ba > 0.01:
		tris.append([ta, b_bb, a_ba])
	for t: Array in tris:
		for v: Vector3 in t:
			var u := v.x if eje_x else v.z
			var w := (arriba - v.y) if not is_nan(arriba) else -v.y
			_vertice(g, tex, v, Vector2(u, w))


## Mientras se genera, listas normales (un Packed*Array dentro de un Array se copiaría al añadir).
static func _vertice(g: Dictionary, tex: String, v: Vector3, uv: Vector2) -> void:
	if not g.has(tex):
		g[tex] = [[], []]
	(g[tex][0] as Array).append(v)
	(g[tex][1] as Array).append(uv)


## Triángulos de la geometría (para comparar el editor y el juego).
static func triangulos(g: Dictionary) -> int:
	var n := 0
	for tex: String in g:
		n += (g[tex][0] as PackedVector3Array).size() / 3
	return n


## ArrayMesh con una superficie por textura (en orden de nombre) y el material de la DS.
static func malla_de(g: Dictionary, carpeta: String) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var nombres: Array = g.keys()
	nombres.sort()
	for tex: String in nombres:
		var ruta := carpeta.path_join(tex + ".png")
		var textura: Texture2D = load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null
		var tam := Vector2(textura.get_size()) if textura != null else TAMANO_DEFECTO
		var uv := PackedVector2Array()
		for t: Vector2 in g[tex][1]:
			uv.append(t / tam)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = g[tex][0]
		arrays[Mesh.ARRAY_TEX_UV] = uv
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var base := StandardMaterial3D.new()
		base.resource_name = tex
		base.albedo_texture = textura
		base.cull_mode = BaseMaterial3D.CULL_DISABLED
		base.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mesh.surface_set_material(mesh.get_surface_count() - 1,
				Mapa3DBW2.material_ds(base, Mapa3DBW2.REPETIR, Mapa3DBW2.REPETIR))
	return mesh
