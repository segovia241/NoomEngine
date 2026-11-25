class_name Autotile3D
extends RefCounted
## Autotile de los tiles 3D (docs/EDITOR_MAPAS_3D_TILES.md, «Autotile»): cada casilla elige su pieza de
## borde por sus 8 vecinas, como el «blob» de 47 piezas de los editores de tiles 2D (16 sin diagonales).
##
## Máscara: un bit por vecina que es «igual» (mismo tile o de `une_con`, a la misma altura):
##   N 1, NE 2, E 4, SE 8, S 16, SO 32, O 64, NO 128.
## Una diagonal solo cuenta si las dos vecinas de sus lados son iguales (si no, ya hay borde por el lado).
##
## El atlas de piezas lo genera `generar_atlas` desde una o varias imágenes de borde: la tira del borde
## norte, con la fila 0 en el borde (tocando a la vecina distinta) y las de abajo hacia dentro. Cada píxel
## de la pieza toma la fila de su distancia al borde más cercano (los lados distintos y, en las esquinas
## de dentro, la esquina). Las esquinas salen redondeadas, como en B2W2: las de fuera con un arco del
## ancho del borde y las de dentro con un cuarto de círculo, sin escalones ni huecos entre casillas. Lo que no es borde queda transparente: la pieza va
## encima de la tapa (que se pinta en coordenadas del mundo).

const N := 1
const NE := 2
const E := 4
const SE := 8
const S := 16
const SO := 32
const O := 64
const NO := 128
## Vecinas en el orden de los bits (dirección en casillas: x este, y sur).
const VECINAS := [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1),
		Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
## Columnas del atlas (47 piezas: 8 × 6; 16 piezas: 4 × 4).
const COLUMNAS_47 := 8
const COLUMNAS_16 := 4

static var _lista_47: PackedInt32Array = PackedInt32Array()


## Quita las diagonales que no cuentan (la vecina de algún lado es distinta).
static func reducir(mascara: int) -> int:
	var m := mascara & 0xff
	if m & N == 0 or m & E == 0:
		m &= ~NE
	if m & S == 0 or m & E == 0:
		m &= ~SE
	if m & S == 0 or m & O == 0:
		m &= ~SO
	if m & N == 0 or m & O == 0:
		m &= ~NO
	return m


## Las 47 máscaras reducidas distintas, de menor a mayor (la posición es el índice de la pieza).
static func lista_47() -> PackedInt32Array:
	if _lista_47.is_empty():
		var vistas := {}
		for m in 256:
			vistas[reducir(m)] = true
		var l: Array = vistas.keys()
		l.sort()
		_lista_47 = PackedInt32Array(l)
	return _lista_47


## Índice de la pieza para una máscara (sin reducir) en un atlas de `piezas` (47 o 16).
static func pieza(mascara: int, piezas: int = 47) -> int:
	if piezas == 16:
		var m := mascara
		return (1 if m & N else 0) | (2 if m & E else 0) | (4 if m & S else 0) | (8 if m & O else 0)
	return lista_47().find(reducir(mascara))


## La máscara (reducida) de la pieza `i` de un atlas de `piezas`.
static func mascara_de_pieza(i: int, piezas: int = 47) -> int:
	if piezas == 16:
		return (N if i & 1 else 0) | (E if i & 2 else 0) | (S if i & 4 else 0) | (O if i & 8 else 0)
	return lista_47()[i]


static func columnas(piezas: int) -> int:
	return COLUMNAS_16 if piezas == 16 else COLUMNAS_47


## Celda del atlas (columna, fila) de la pieza `i`.
static func celda(i: int, piezas: int = 47) -> Vector2i:
	var cols := columnas(piezas)
	return Vector2i(i % cols, i / cols)


## Tamaño del atlas en celdas.
static func tamano_atlas(piezas: int = 47) -> Vector2i:
	var cols := columnas(piezas)
	return Vector2i(cols, ceili(float(piezas) / cols))


## El atlas de piezas de borde. `capas`: [[Image del borde, ancho en píxeles de la pieza], …] (la última
## va encima: p. ej. la sombra del agua y encima la orilla de piedra); `celda_px`: lado de una pieza en
## píxeles (16 × texels por unidad). La imagen del borde se estira a lo ancho de su capa y se repite a
## lo largo del borde.
static func generar_atlas(capas: Array, celda_px: int, piezas: int = 47) -> Image:
	var tam := tamano_atlas(piezas)
	var atlas := Image.create_empty(tam.x * celda_px, tam.y * celda_px, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))
	for i in piezas:
		var pz := generar_pieza(capas, celda_px, mascara_de_pieza(i, piezas))
		var c := celda(i, piezas)
		atlas.blit_rect(pz, Rect2i(0, 0, celda_px, celda_px), c * celda_px)
	return atlas


## Una pieza: los bordes de la máscara (reducida) `m` sobre fondo transparente.
static func generar_pieza(capas: Array, celda_px: int, m: int) -> Image:
	var img := Image.create_empty(celda_px, celda_px, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ult := celda_px - 1
	for capa: Array in capas:
		var borde: Image = capa[0]
		if borde == null or borde.is_empty():
			continue
		if borde.get_format() != Image.FORMAT_RGBA8:
			borde = borde.duplicate()
			borde.convert(Image.FORMAT_RGBA8)
		var ancho := clampi(int(capa[1]), 1, celda_px)
		var bw := borde.get_width()
		var bh := borde.get_height()
		for y in celda_px:
			for x in celda_px:
				var dn := y
				var ds := ult - y
				var dw := x
				var de := ult - x
				var mejor := float(1 << 30)
				var largo := 0
				# Lados distintos: la distancia a ese lado; a lo largo, la coordenada del lado.
				if m & N == 0 and dn < mejor:
					mejor = dn
					largo = x
				if m & S == 0 and ds < mejor:
					mejor = ds
					largo = x
				if m & O == 0 and dw < mejor:
					mejor = dw
					largo = y
				if m & E == 0 and de < mejor:
					mejor = de
					largo = y
				for esq: Array in [[NE, N, E, dn, de], [SE, S, E, ds, de], [SO, S, O, ds, dw], [NO, N, O, dn, dw]]:
					var a := int(esq[3])
					var b := int(esq[4])
					var lado_a := m & int(esq[1]) != 0
					var lado_b := m & int(esq[2]) != 0
					if not lado_a and not lado_b and a < ancho and b < ancho:
						# Esquina de fuera (los dos lados distintos): redondeada, un arco de radio `ancho`
						# (lo de fuera del arco toma la fila del borde, la 0: el color de la vecina).
						var arco := Vector2(ancho - b - 0.5, ancho - a - 0.5).length()
						mejor = maxf(0.0, ancho - arco)
						largo = x if a >= b else y
					elif lado_a and lado_b and m & int(esq[0]) == 0:
						# Esquina de dentro (los dos lados iguales, la diagonal distinta): un cuarto de
						# círculo alrededor de la esquina, no un cuadrado (sin escalón).
						var d := Vector2(a + 0.5, b + 0.5).length() - 0.5
						if d < mejor:
							mejor = d
							largo = x if a >= b else y
				if mejor >= ancho:
					continue
				var fila := clampi(int(mejor * bh / ancho), 0, bh - 1)
				var col := posmod(largo, bw)
				var c := borde.get_pixel(col, fila)
				if c.a <= 0.0:
					continue
				img.set_pixel(x, y, img.get_pixel(x, y).blend(c))
	return img


## La máscara de la casilla `c`: `igual` (Callable(Vector2i) -> bool) dice si la vecina es igual.
static func mascara_de(c: Vector2i, igual: Callable) -> int:
	var m := 0
	for i in VECINAS.size():
		if bool(igual.call(c + VECINAS[i])):
			m |= 1 << i
	return m
