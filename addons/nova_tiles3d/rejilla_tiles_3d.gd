class_name RejillaTiles3D
extends RefCounted
## Las casillas de un mapa 3D por tiles (el nodo «Tiles3D» de la escena, CapaTiles3D) sin nodos: sus
## datos, los cambios de los pinceles del editor y el cálculo de altura, tipo y paso. Es el MISMO código
## en el juego (CapaTiles3D) y en el editor de Nova (addon compartido): no hay copia que mantener.
##
## Por casilla (`celdas`: Vector2i -> [altura, suelo, objeto]):
##   altura  altura de la tapa en unidades de la DS (múltiplo de 8; una casilla mide 16);
##   suelo   bits 0-15 id del tile de suelo; bits 16-18 rampa hacia (0 ninguna, 1 norte -z, 2 este +x,
##           3 sur +z, 4 oeste -x); bit 19 escalera; bits 20-22 salto (saliente) hacia (las mismas
##           direcciones): desde esta casilla se salta a la vecina de ese lado, más baja, y no se sube;
##   objeto  bits 0-15 id del tile objeto (0 ninguno); bits 16-17 giro en cuartos de vuelta. Un objeto con
##           `huella` [ancho, alto] en el tileset ocupa (y bloquea) ese rectángulo de casillas desde la
##           suya hacia el este y el sur (casas, árboles grandes).
## `puentes`: Vector2i -> [altura, tile, eje] (eje 0: este-oeste, 1: norte-sur): un segundo nivel en la
##   casilla, el tablero del puente a esa altura. Se anda por encima entrando por sus extremos desde una
##   casilla a su altura y siguiendo el eje; por debajo, la casilla de siempre (el agua del río, un camino).
## En la escena: `celdas` = PackedInt32Array(x, z, altura, suelo, objeto, …) por fila y columna,
## `colisiones` = (x, z, 1 bloquea / 0 libre, …) y `puentes` = (x, z, altura, tile, eje, …).

const TILE := 16.0
const CAMPOS := 5
## Desnivel máximo que se cruza andando (en cada esquina del borde común).
const DESNIVEL_MAX := 8.0
## Lo que baja la pared junto a una celda vacía.
const FALDON := 16.0
const SIN_TIPO := 0xffffffff
## Lados: dirección de la vecina y las dos esquinas de la casilla en ese lado (0 NO, 1 NE, 2 SE, 3 SO).
const LADOS := [[Vector2i(0, -1), 0, 1], [Vector2i(1, 0), 1, 2], [Vector2i(0, 1), 2, 3], [Vector2i(-1, 0), 3, 0]]

var celdas: Dictionary = {}
var colisiones: Dictionary = {}
var puentes: Dictionary = {}
const CAMPOS_PUENTE := 5
## Lo más que se baja de un salto.
const SALTO_MAX := 32.0
## Lo más grande que es la huella de un objeto (para buscar qué objeto cubre una casilla).
const HUELLA_MAX := 6
var tileset: Tileset3D
## Altura del terreno de debajo (trozos de B2W2 o la capa de terreno) bajo un punto, o null; opcional.
var altura_base: Callable


# --- Datos -------------------------------------------------------------------------------------------

static func desde_datos(datos: PackedInt32Array, col: PackedInt32Array = PackedInt32Array(),
		pts: PackedInt32Array = PackedInt32Array()) -> RejillaTiles3D:
	var r := RejillaTiles3D.new()
	for i in range(0, pts.size() - CAMPOS_PUENTE + 1, CAMPOS_PUENTE):
		r.puentes[Vector2i(pts[i], pts[i + 1])] = [pts[i + 2], pts[i + 3], pts[i + 4]]
	for i in range(0, datos.size() - CAMPOS + 1, CAMPOS):
		r.celdas[Vector2i(datos[i], datos[i + 1])] = [datos[i + 2], datos[i + 3], datos[i + 4]]
	for i in range(0, col.size() - 2, 3):
		r.colisiones[Vector2i(col[i], col[i + 1])] = 1 if col[i + 2] != 0 else 0
	return r


static func ordenadas(d: Dictionary) -> Array:
	var claves: Array = d.keys()
	claves.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return claves


func datos() -> PackedInt32Array:
	var out := PackedInt32Array()
	for c: Vector2i in ordenadas(celdas):
		var d: Array = celdas[c]
		out.append_array([c.x, c.y, int(d[0]), int(d[1]), int(d[2])])
	return out


func datos_colisiones() -> PackedInt32Array:
	var out := PackedInt32Array()
	for c: Vector2i in ordenadas(colisiones):
		out.append_array([c.x, c.y, int(colisiones[c])])
	return out


func datos_puentes() -> PackedInt32Array:
	var out := PackedInt32Array()
	for c: Vector2i in ordenadas(puentes):
		var p: Array = puentes[c]
		out.append_array([c.x, c.y, int(p[0]), int(p[1]), int(p[2])])
	return out


func duplicar() -> RejillaTiles3D:
	var r := RejillaTiles3D.new()
	for c: Vector2i in celdas:
		r.celdas[c] = (celdas[c] as Array).duplicate()
	r.colisiones = colisiones.duplicate()
	for c: Vector2i in puentes:
		r.puentes[c] = (puentes[c] as Array).duplicate()
	r.tileset = tileset
	r.altura_base = altura_base
	return r


## Para comparar dos estados (¿cambió algo en el trazo?).
func firma() -> Array:
	return [datos(), datos_colisiones(), datos_puentes()]


func vacia() -> bool:
	return celdas.is_empty() and colisiones.is_empty() and puentes.is_empty()


func tiene(c: Vector2i) -> bool:
	return celdas.has(c)


static func id_de(suelo: int) -> int:
	return suelo & 0xffff


static func rampa(suelo: int) -> int:
	return (suelo >> 16) & 0x7


static func escalera(suelo: int) -> bool:
	return (suelo >> 19) & 1 == 1


static func salto(suelo: int) -> int:
	return (suelo >> 20) & 0x7


static func suelo_de(id: int, dir_rampa: int = 0, con_escalones: bool = false, dir_salto: int = 0) -> int:
	return (id & 0xffff) | ((dir_rampa & 0x7) << 16) | ((1 if con_escalones else 0) << 19) | ((dir_salto & 0x7) << 20)


static func objeto_de(id: int, giro: int = 0) -> int:
	return (id & 0xffff) | ((giro & 0x3) << 16) if id > 0 else 0


func suelo_en(c: Vector2i) -> int:
	return id_de(int(celdas[c][1])) if celdas.has(c) else 0


func objeto_en(c: Vector2i) -> int:
	return int(celdas[c][2]) & 0xffff if celdas.has(c) else 0


func altura_de(c: Vector2i) -> int:
	return int(celdas[c][0]) if celdas.has(c) else 0


# --- Cambios (pinceles del editor) ------------------------------------------------------------------

## Pone el suelo `id` en la casilla (la crea a `altura` si no estaba; conserva rampa y objeto).
func pintar_suelo(c: Vector2i, id: int, altura: int = 0) -> void:
	if not celdas.has(c):
		celdas[c] = [altura, suelo_de(id), 0]
		return
	var s := int(celdas[c][1])
	celdas[c][1] = suelo_de(id, rampa(s), escalera(s), salto(s))


## Pone el objeto `id` (0 lo quita) en una casilla que ya tiene suelo.
func pintar_objeto(c: Vector2i, id: int, giro: int = 0) -> void:
	if celdas.has(c):
		celdas[c][2] = objeto_de(id, giro)


## Pone un tile, sea de suelo o de objeto (necesita el tileset).
func pintar(c: Vector2i, id: int, altura: int = 0) -> void:
	if tileset != null and tileset.es_objeto(id):
		if not celdas.has(c):
			return
		pintar_objeto(c, id)
	else:
		pintar_suelo(c, id, altura)


## Goma: quita el objeto si lo hay; si no, el puente; si no, la casilla.
func borrar(c: Vector2i) -> void:
	if not celdas.has(c):
		return
	if objeto_en(c) > 0:
		celdas[c][2] = 0
	elif puentes.has(c):
		puentes.erase(c)
	else:
		celdas.erase(c)


func quitar(c: Vector2i) -> void:
	celdas.erase(c)


func poner_altura(c: Vector2i, h: int) -> void:
	if celdas.has(c):
		celdas[c][0] = h


func poner_rampa(c: Vector2i, dir: int, con_escalones: bool) -> void:
	if celdas.has(c):
		celdas[c][1] = suelo_de(id_de(int(celdas[c][1])), dir, con_escalones)


## Pone o quita (dir 0) el salto de la casilla hacia `dir` (1 norte, 2 este, 3 sur, 4 oeste).
func poner_salto(c: Vector2i, dir: int) -> void:
	if celdas.has(c):
		var s := int(celdas[c][1])
		celdas[c][1] = suelo_de(id_de(s), 0, false, dir)


func salto_en(c: Vector2i) -> int:
	return salto(int(celdas[c][1])) if celdas.has(c) else 0


## Hacia qué vecina se salta desde `c`: la más baja de las cuatro, si lo está (0 si ninguna).
func direccion_salto(c: Vector2i) -> int:
	var h := altura_de(c)
	var mejor := 0
	var bajo := h
	for l in LADOS.size():
		var v: Vector2i = c + LADOS[l][0]
		if celdas.has(v) and altura_de(v) < bajo:
			bajo = altura_de(v)
			mejor = l + 1
	return mejor


## ¿Desde `desde` hacia `hacia` es un salto? (el salto de `desde` mira hacia ahí y `hacia` está más baja,
## como mucho SALTO_MAX).
func es_salto(desde: Vector2i, hacia: Vector2i) -> bool:
	var d := salto_en(desde)
	if d == 0 or LADOS[d - 1][0] != hacia - desde or not celdas.has(hacia):
		return false
	var caida := altura_de(desde) - altura_de(hacia)
	return caida > 0 and caida <= SALTO_MAX


# --- Puentes ---------------------------------------------------------------------------------------

func poner_puente(c: Vector2i, altura: int, tile: int, eje: int) -> void:
	puentes[c] = [altura, tile, eje]


func quitar_puente(c: Vector2i) -> void:
	puentes.erase(c)


func puente_en(c: Vector2i) -> Array:
	return puentes.get(c, [])


static func _en_eje(eje: int, d: Vector2i) -> bool:
	return (eje == 0 and d.y == 0) or (eje == 1 and d.x == 0)


## El paso con puentes, para un actor que está `en_puente` o no: -1 los puentes no deciden (lo de
## siempre, también pasar por debajo), 0 no se pasa, 1 se pasa por encima del puente (o se sale de él a
## tierra por un extremo: lo de debajo no cuenta).
func paso_puente(desde: Vector2i, hacia: Vector2i, en_puente: bool) -> int:
	var pd: Array = puentes.get(desde, [])
	var ph: Array = puentes.get(hacia, [])
	var d := hacia - desde
	if en_puente and not pd.is_empty():
		if not _en_eje(int(pd[2]), d):
			return 0
		if not ph.is_empty():
			return 1 if absf(float(ph[0]) - float(pd[0])) <= DESNIVEL_MAX else 0
		# Al acabar el puente, a tierra a la altura del tablero.
		if celdas.has(hacia) and absf(float(altura_de(hacia)) - float(pd[0])) <= DESNIVEL_MAX and not bloquea(hacia):
			return 1
		return 0
	if not ph.is_empty() and _en_eje(int(ph[2]), d) and celdas.has(desde) \
			and absf(float(altura_de(desde)) - float(ph[0])) <= DESNIVEL_MAX:
		return 1
	return -1


## ¿Tras el paso se está sobre el puente?
func sobre_puente_tras(desde: Vector2i, hacia: Vector2i, en_puente: bool) -> bool:
	return puentes.has(hacia) and paso_puente(desde, hacia, en_puente) == 1


## Altura de un actor en `pos`: la del tablero si va por el puente y lo hay ahí; si no, la del suelo.
func altura_actor(pos: Vector3, en_puente: bool) -> Variant:
	if en_puente:
		var c := Vector2i(floori(pos.x / TILE), floori(pos.z / TILE))
		if puentes.has(c):
			return float(puentes[c][0])
	var t := terreno_en(pos)
	return null if t.is_empty() else t["altura"]


# --- Objetos de varias casillas --------------------------------------------------------------------

## La huella [ancho, alto] del objeto `id` (1 × 1 si no dice).
func huella(id: int) -> Vector2i:
	if tileset == null or not tileset.tiene(id):
		return Vector2i.ONE
	var h: Variant = tileset.tile(id).get("huella", [1, 1])
	return Vector2i(maxi(1, int(h[0])), maxi(1, int(h[1]))) if h is Array and (h as Array).size() >= 2 else Vector2i.ONE


## La casilla del objeto que cubre `c` (la suya o la de un objeto grande al noroeste); (-99999, …) si no.
func ancla_de(c: Vector2i) -> Vector2i:
	for dz in HUELLA_MAX:
		for dx in HUELLA_MAX:
			var a := c - Vector2i(dx, dz)
			var ob := objeto_en(a)
			if ob <= 0:
				continue
			var h := huella(ob)
			if dx < h.x and dz < h.y:
				return a
	return Vector2i(-99999, -99999)


## Hacia qué vecina sube una rampa en `c`: la más alta de las cuatro (0 si ninguna lo está).
func direccion_rampa(c: Vector2i) -> int:
	var h := altura_de(c)
	var mejor := 0
	var alto := h
	for l in LADOS.size():
		var v: Vector2i = c + LADOS[l][0]
		if celdas.has(v) and altura_de(v) > alto:
			alto = altura_de(v)
			mejor = l + 1
	return mejor


## Casillas de un pincel cuadrado de lado `tam` centrado en `c`.
static func pincel(c: Vector2i, tam: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var r := tam / 2
	for dz in range(-r, tam - r):
		for dx in range(-r, tam - r):
			out.append(c + Vector2i(dx, dz))
	return out


## Casillas del rectángulo entre `a` y `b` (incluidas).
static func rectangulo(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in range(mini(a.y, b.y), maxi(a.y, b.y) + 1):
		for x in range(mini(a.x, b.x), maxi(a.x, b.x) + 1):
			out.append(Vector2i(x, z))
	return out


## Relleno (cubo de pintura): las casillas unidas a `c` con el mismo suelo y la misma altura (o, en una
## celda vacía, las vacías de alrededor dentro de `limite`).
func relleno(c: Vector2i, limite: Rect2i, maximo: int = 16384) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var vacia := not celdas.has(c)
	var id := suelo_en(c)
	var h := altura_de(c)
	var vistas := {c: true}
	var cola: Array[Vector2i] = [c]
	while not cola.is_empty() and out.size() < maximo:
		var k: Vector2i = cola.pop_back()
		out.append(k)
		for l: Array in LADOS:
			var v: Vector2i = k + l[0]
			if vistas.has(v):
				continue
			vistas[v] = true
			if vacia:
				if not celdas.has(v) and limite.has_point(v):
					cola.append(v)
			elif celdas.has(v) and suelo_en(v) == id and altura_de(v) == h:
				cola.append(v)
	return out


## Rectángulo (en casillas) que ocupan; vacío sin casillas.
func caja() -> Rect2i:
	var r := Rect2i()
	var primera := true
	for c: Vector2i in celdas:
		if primera:
			r = Rect2i(c, Vector2i.ONE)
			primera = false
		else:
			r = r.expand(c).expand(c + Vector2i.ONE)
	return r


# --- Altura, tipo y paso -----------------------------------------------------------------------------

## Lo que sube la rampa de la casilla: hasta la altura de la vecina hacia la que mira.
func subida(c: Vector2i) -> float:
	var d := rampa(int(celdas[c][1]))
	if d == 0:
		return 0.0
	var v: Variant = celdas.get(c + LADOS[d - 1][0])
	if v == null:
		return 0.0
	return maxf(0.0, float(v[0]) - float(celdas[c][0]))


## Altura de las cuatro esquinas de la tapa (NO, NE, SE, SO).
func esquinas(c: Vector2i) -> PackedFloat32Array:
	var h := float(celdas[c][0])
	var e := PackedFloat32Array([h, h, h, h])
	var d := rampa(int(celdas[c][1]))
	var s := subida(c)
	if d > 0 and s > 0.0:
		e[LADOS[d - 1][1]] = h + s
		e[LADOS[d - 1][2]] = h + s
	return e


## Altura de una esquina de `c`: la de la rejilla, la de debajo (altura_base) o null en el vacío.
func esquina(c: Vector2i, i: int) -> Variant:
	if celdas.has(c):
		return esquinas(c)[i]
	if not altura_base.is_valid():
		return null
	var dx: float = [0.5, 15.5, 15.5, 0.5][i]
	var dz: float = [0.5, 0.5, 15.5, 15.5][i]
	return altura_base.call(Vector3(c.x * TILE + dx, 0.0, c.y * TILE + dz))


## Tipo de casilla de B2W2: el del objeto si lo dice (o bloquea), si no el del suelo.
func tipo_en(c: Vector2i) -> int:
	if not celdas.has(c):
		return SIN_TIPO
	var suelo := suelo_en(c)
	var t := tileset.tipo(suelo) if tileset != null else Tileset3D.TIPO_SUELO
	# El objeto de la casilla o el de un objeto grande que la cubre.
	var ancla := ancla_de(c)
	var ob := objeto_en(ancla) if ancla.x != -99999 else 0
	if ob > 0 and tileset != null and tileset.tiene(ob):
		var to := tileset.tipo(ob)
		if to != 0:
			t = to
		if bool(tileset.tile(ob).get("bloquea", false)):
			t |= Tileset3D.FLAG_COLISION << 16
	return t


## {"altura", "tipo", "normal"} bajo el punto; vacío si la casilla no es de la rejilla.
func terreno_en(pos: Vector3) -> Dictionary:
	var c := Vector2i(floori(pos.x / TILE), floori(pos.z / TILE))
	if not celdas.has(c):
		return {}
	var dato: Array = celdas[c]
	var h := float(dato[0])
	var d := rampa(int(dato[1]))
	var s := subida(c)
	var normal := Vector3.UP
	if d > 0 and s > 0.0:
		var fx := clampf((pos.x - c.x * TILE) / TILE, 0.0, 1.0)
		var fz := clampf((pos.z - c.y * TILE) / TILE, 0.0, 1.0)
		var t: float = [1.0 - fz, fx, fz, 1.0 - fx][d - 1]
		h += s * t
		var dir: Vector2i = LADOS[d - 1][0]
		normal = Vector3(-dir.x * s / TILE, 1.0, -dir.y * s / TILE).normalized()
	return {"altura": h, "tipo": tipo_en(c), "normal": normal}


## Colisión forzada (1 bloquea, 0 libre, -1 la del tile).
func colision_en(c: Vector2i) -> int:
	return int(colisiones.get(c, -1))


## ¿Bloquea la casilla? (colisión pintada, o el tipo: flag de colisión o clase ninguna).
func bloquea(c: Vector2i) -> bool:
	var f := colision_en(c)
	if f >= 0:
		return f == 1
	var t := tipo_en(c)
	return t == SIN_TIPO or (t & 0xffff) == 0xff or ((t >> 16) & Tileset3D.FLAG_COLISION) != 0


## ¿Se anda de `desde` a `hacia` (vecinas) sin cruzar un desnivel de más de DESNIVEL_MAX? Solo decide si
## alguna es de la rejilla; una rampa o escalera se sube por sus extremos.
func permite_paso(desde: Vector2i, hacia: Vector2i) -> bool:
	if not celdas.has(desde) and not celdas.has(hacia):
		return true
	# Saltos de salientes: hacia abajo sí (con el salto), hacia arriba nunca.
	if es_salto(desde, hacia):
		return true
	if es_salto(hacia, desde):
		return false
	var d := hacia - desde
	for l in LADOS.size():
		if LADOS[l][0] != d:
			continue
		var o: Array = LADOS[(l + 2) % 4]
		for par in [[LADOS[l][1], o[2]], [LADOS[l][2], o[1]]]:
			var a: Variant = esquina(desde, par[0])
			var b: Variant = esquina(hacia, par[1])
			if a == null or b == null:
				return true
			if absf(float(a) - float(b)) > DESNIVEL_MAX:
				return false
		return true
	return true


## ¿La vecina `v` es «igual» a `c` para el autotile (no pone borde en ese lado)?
##   - una celda vacía (el borde del mapa: allí va la pared que baja) sí;
##   - una vecina más baja sí: en el canto de una meseta ya está la cornisa de la pared, sin pieza de
##     borde encima (si no, el camino o el agua de arriba sacaban su borde en el canto);
##   - si no (a la misma altura, más alta o una rampa), lo que diga el tile: el mismo o de `une_con`.
func igual_para_borde(c: Vector2i, v: Vector2i) -> bool:
	if not celdas.has(v):
		return true
	var rampas := rampa(int(celdas[v][1])) != 0 or rampa(int(celdas[c][1])) != 0
	if not rampas and altura_de(v) < altura_de(c):
		return true
	return tileset == null or tileset.une(suelo_en(c), suelo_en(v))
