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
## de dentro, la esquina), así las esquinas de fuera salen a inglete y las de dentro redondeadas en
## cuadrado, sin huecos entre casillas vecinas. Lo que no es borde queda transparente: la pieza va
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
				var mejor := 1 << 30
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
				# Esquinas de dentro (los dos lados iguales, la diagonal distinta): distancia a la esquina.
				for esq: Array in [[NE, N, E, dn, de, y], [SE, S, E, ds, de, y], [SO, S, O, ds, dw, y], [NO, N, O, dn, dw, y]]:
					if m & int(esq[1]) and m & int(esq[2]) and m & int(esq[0]) == 0:
						var d := maxi(int(esq[3]), int(esq[4]))
						if d < mejor:
							mejor = d
							largo = x if int(esq[3]) >= int(esq[4]) else y
				if mejor >= ancho:
					continue
				var fila := clampi(int(float(mejor) * bh / ancho), 0, bh - 1)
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


# --- Importar atlas ya hechos ---------------------------------------------------------------------

## Formatos de atlas de autotile que se importan: [clave, nombre].
##   nova47        47 piezas en el orden de Nova (8 × 6: la posición de cada máscara en lista_47()).
##   nova16        16 piezas (4 × 4): pieza = N·1 + E·2 + S·4 + O·8 (bit puesto = la vecina es igual),
##                 el orden de los «wang» de bordes de Tiled.
##   rpgmaker_a2   un autotile de suelo de RPG Maker (VX / VX Ace / MV / MZ, hoja A2): 2 × 3 casillas;
##                 de sus cuartos de casilla salen las 47 piezas (como Tilemap de MV).
const FORMATOS := [["nova47", "Atlas de 47 piezas (Nova, 8 × 6)"], ["nova16", "Atlas de 16 piezas (4 × 4, Tiled)"],
	["rpgmaker_a2", "Autotile de RPG Maker (A2, 2 × 3)"]]


## Lado de una pieza en un atlas `formato` de la imagen `img`.
static func lado_pieza(img: Image, formato: String) -> int:
	match formato:
		"nova16":
			return img.get_width() / COLUMNAS_16
		"rpgmaker_a2":
			return img.get_width() / 2
	return img.get_width() / COLUMNAS_47


## Piezas del atlas que da un formato (47 o 16).
static func piezas_de(formato: String) -> int:
	return 16 if formato == "nova16" else 47


## El atlas de Nova (47 o 16 piezas, piezas de lado_pieza) desde una imagen de otro formato.
static func importar(img: Image, formato: String) -> Image:
	var src := img.duplicate() as Image
	src.convert(Image.FORMAT_RGBA8)
	if formato != "rpgmaker_a2":
		return src
	var t := lado_pieza(src, formato)
	var h := t / 2
	var tam := tamano_atlas(47)
	var atlas := Image.create_empty(tam.x * t, tam.y * t, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))
	for i in 47:
		var m := mascara_de_pieza(i)
		var o := celda(i) * t
		for qy in 2:
			for qx in 2:
				var hor := (E if qx == 1 else O)
				var ver := (S if qy == 1 else N)
				var dia: int = [[NO, NE], [SO, SE]][qy][qx]
				var hh := m & hor != 0
				var vv := m & ver != 0
				var dd := m & dia != 0
				# El cuarto de la hoja A2 (en medias casillas): como FLOOR_AUTOTILE_TABLE de MV.
				var q := Vector2i.ZERO
				if not hh and not vv:
					q = Vector2i(qx * 3, 2 + qy * 3)
				elif hh and not vv:
					q = Vector2i(2 - qx, 2 + qy * 3)
				elif not hh and vv:
					q = Vector2i(qx * 3, 4 - qy)
				elif dd:
					q = Vector2i(2 - qx, 4 - qy)
				else:
					q = Vector2i(2 + qx, qy)
				atlas.blit_rect(src, Rect2i(q * h, Vector2i(h, h)), o + Vector2i(qx, qy) * h)
	return atlas


## La pieza «rodeada» (todas las vecinas iguales) de un atlas de Nova: la tapa de un autotile importado.
static func pieza_rodeada(atlas: Image, piezas: int, lado: int) -> Image:
	var i := pieza(0xff, piezas)
	return atlas.get_region(Rect2i(celda(i, piezas) * lado, Vector2i(lado, lado)))
