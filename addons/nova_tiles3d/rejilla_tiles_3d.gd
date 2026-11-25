class_name RejillaTiles3D
extends RefCounted
## Las casillas de un mapa 3D por tiles (el nodo «Tiles3D» de la escena, CapaTiles3D) sin nodos: sus
## datos, los cambios de los pinceles del editor y el cálculo de altura, tipo y paso. Es el MISMO código
## en el juego (CapaTiles3D) y en el editor de Nova (addon compartido): no hay copia que mantener.
##
## Por casilla (`celdas`: Vector2i -> [altura, suelo, objeto]):
##   altura  altura de la tapa en unidades de la DS (múltiplo de 8; una casilla mide 16);
##   suelo   bits 0-15 id del tile de suelo; bits 16-18 rampa hacia (0 ninguna, 1 norte -z, 2 este +x,
##           3 sur +z, 4 oeste -x); bit 19 escalera;
##   objeto  bits 0-15 id del tile objeto (0 ninguno); bits 16-17 giro en cuartos de vuelta.
## En la escena: `celdas` = PackedInt32Array(x, z, altura, suelo, objeto, …) por fila y columna, y
## `colisiones` = (x, z, 1 bloquea / 0 libre, …).

const TILE := 16.0
const CAMPOS := 5
## Desnivel máximo que se cruza andando (en cada esquina del borde común).
const DESNIVEL_MAX := 8.0
## Lo que baja la pared junto a una celda vacía.
const FALDON := 16.0
## Lo que queda el agua por debajo de la altura de su casilla (como B2W2: el río de Floccesy está a 24 con
## el suelo a 32). Entre el agua y el suelo sale la cornisa de 8 (talud de tierra con la hierba dentada).
## Un tile de agua lo cambia con `hundido` (0: a ras del suelo).
const HUNDIDO_AGUA := 8.0
const SIN_TIPO := 0xffffffff
## Lados: dirección de la vecina y las dos esquinas de la casilla en ese lado (0 NO, 1 NE, 2 SE, 3 SO).
const LADOS := [[Vector2i(0, -1), 0, 1], [Vector2i(1, 0), 1, 2], [Vector2i(0, 1), 2, 3], [Vector2i(-1, 0), 3, 0]]

var celdas: Dictionary = {}
var colisiones: Dictionary = {}
var tileset: Tileset3D
## Altura del terreno de debajo (trozos de B2W2 o la capa de terreno) bajo un punto, o null; opcional.
var altura_base: Callable


# --- Datos -------------------------------------------------------------------------------------------

static func desde_datos(datos: PackedInt32Array, col: PackedInt32Array = PackedInt32Array()) -> RejillaTiles3D:
	var r := RejillaTiles3D.new()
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


func duplicar() -> RejillaTiles3D:
	var r := RejillaTiles3D.new()
	for c: Vector2i in celdas:
		r.celdas[c] = (celdas[c] as Array).duplicate()
	r.colisiones = colisiones.duplicate()
	r.tileset = tileset
	r.altura_base = altura_base
	return r


## Para comparar dos estados (¿cambió algo en el trazo?).
func firma() -> Array:
	return [datos(), datos_colisiones()]


func vacia() -> bool:
	return celdas.is_empty() and colisiones.is_empty()


func tiene(c: Vector2i) -> bool:
	return celdas.has(c)


static func id_de(suelo: int) -> int:
	return suelo & 0xffff


static func rampa(suelo: int) -> int:
	return (suelo >> 16) & 0x7


static func escalera(suelo: int) -> bool:
	return (suelo >> 19) & 1 == 1


static func suelo_de(id: int, dir_rampa: int = 0, con_escalones: bool = false) -> int:
	return (id & 0xffff) | ((dir_rampa & 0x7) << 16) | ((1 if con_escalones else 0) << 19)


static func objeto_de(id: int, giro: int = 0) -> int:
	return (id & 0xffff) | ((giro & 0x3) << 16) if id > 0 else 0


func suelo_en(c: Vector2i) -> int:
	return id_de(int(celdas[c][1])) if celdas.has(c) else 0


func objeto_en(c: Vector2i) -> int:
	return int(celdas[c][2]) & 0xffff if celdas.has(c) else 0


func altura_de(c: Vector2i) -> int:
	return int(celdas[c][0]) if celdas.has(c) else 0


## Lo que se hunde la superficie de la casilla bajo su altura: el agua (HUNDIDO_AGUA o el `hundido` del
## tile), 0 el resto.
func hundido(c: Vector2i) -> float:
	if tileset == null or not celdas.has(c):
		return 0.0
	var id := suelo_en(c)
	if tileset.clase(id) != Tileset3D.CLASE_AGUA:
		return 0.0
	return float(tileset.tile(id).get("hundido", HUNDIDO_AGUA))


## La altura a la que se ve y se pisa la casilla (la de la rejilla menos lo hundido).
func altura_real(c: Vector2i) -> float:
	return float(altura_de(c)) - hundido(c)


# --- Cambios (pinceles del editor) ------------------------------------------------------------------

## Pone el suelo `id` en la casilla (la crea a `altura` si no estaba; conserva rampa y objeto).
func pintar_suelo(c: Vector2i, id: int, altura: int = 0) -> void:
	if not celdas.has(c):
		celdas[c] = [altura, suelo_de(id), 0]
		return
	var s := int(celdas[c][1])
	celdas[c][1] = suelo_de(id, rampa(s), escalera(s))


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


## Goma: quita el objeto si lo hay; si no, la casilla.
func borrar(c: Vector2i) -> void:
	if not celdas.has(c):
		return
	if objeto_en(c) > 0:
		celdas[c][2] = 0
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
	var h := float(celdas[c][0]) - hundido(c)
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
	var ob := objeto_en(c)
	if ob > 0 and tileset != null and tileset.tiene(ob):
		var to := tileset.tipo(ob)
		if to != 0:
			t = to
		if bool(tileset.tile(ob).get("bloquea", false)):
			t |= Tileset3D.FLAG_COLISION << 16
	if tileset != null and _bajo_modelo(c):
		t |= Tileset3D.FLAG_COLISION << 16
	return t


## Huella máxima de un objeto «modelo» que se mira al buscar quién ocupa una casilla.
const HUELLA_MAX := 4


## ¿Cae `c` dentro de la huella de un objeto «modelo» que bloquea, pintado en otra casilla? (un árbol de
## 2 × 2 se pinta en su casilla del noroeste y ocupa las cuatro).
func _bajo_modelo(c: Vector2i) -> bool:
	for dz in HUELLA_MAX:
		for dx in HUELLA_MAX:
			if dx == 0 and dz == 0:
				continue
			var ob := objeto_en(c - Vector2i(dx, dz))
			if ob <= 0 or not tileset.tiene(ob):
				continue
			var t := tileset.tile(ob)
			if str(t.get("forma", "")) == "modelo" and bool(t.get("bloquea", false)) and int(t.get("huella", 1)) > maxi(dx, dz):
				return true
	return false


## {"altura", "tipo", "normal"} bajo el punto; vacío si la casilla no es de la rejilla.
func terreno_en(pos: Vector3) -> Dictionary:
	var c := Vector2i(floori(pos.x / TILE), floori(pos.z / TILE))
	if not celdas.has(c):
		return {}
	var dato: Array = celdas[c]
	var h := float(dato[0]) - hundido(c)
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
##   - una vecina más baja sí (también el agua, que está hundida): en el canto de una meseta ya está la
##     cornisa de la pared, sin pieza de borde encima (si no, el camino o el agua de arriba sacaban su
##     borde en el canto);
##   - si no (a la misma altura, más alta o una rampa), lo que diga el tile: el mismo o de `une_con`.
func igual_para_borde(c: Vector2i, v: Vector2i) -> bool:
	if not celdas.has(v):
		return true
	var rampas := rampa(int(celdas[v][1])) != 0 or rampa(int(celdas[c][1])) != 0
	if not rampas and altura_real(v) < altura_real(c):
		return true
	return tileset == null or tileset.une(suelo_en(c), suelo_en(v))
