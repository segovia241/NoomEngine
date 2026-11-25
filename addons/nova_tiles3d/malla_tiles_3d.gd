class_name MallaTiles3D
extends RefCounted
## La malla de un mapa 3D por tiles (docs/EDITOR_MAPAS_3D_TILES.md, «Generación de la malla»): por
## casilla, la tapa del suelo (en coordenadas del mundo: 1 texel = 1 unidad con `texels` 1, como B2W2),
## la pieza de borde del autotile encima (Autotile3D), las capas (hierba alta), las paredes de acantilado
## donde la vecina queda más baja (pared + cornisa), rampas y escaleras, y el objeto (cruz, plano o
## bloque). Se trocea en bloques de BLOQUE × BLOQUE casillas (una ArrayMesh por bloque) para rehacer
## solo lo que cambia. Lo usan el juego (CapaTiles3D) y el editor de Nova: la misma malla.

const TILE := 16.0
const BLOQUE := 16
## Lo que se levanta la pieza de borde sobre la tapa (sin pelea de profundidad).
const ALZA := 0.125
## Alto de la cornisa (la tira de arriba de la pared: la hierba que asoma por el borde).
const CORNISA := 8.0
## Luz de las caras (color de vértice). En B2W2 todos los vértices son blancos: la sombra va pintada en las
## texturas (y en las calcas de sombra), así que las caras no se oscurecen.
const LUZ_TAPA := 1.0
const LUZ_LADOS := [1.0, 1.0, 1.0, 1.0]
## Cómo se resuelve cada lado de una casilla que queda más alta que su vecina (el «pie»), como B2W2:
##   VERTICAL  la pared de siempre, con la cornisa de pie arriba (obra, rampas, tiles sin cornisa);
##   FUERA     el canto de un acantilado cuya casilla del pie no se pisa: el LABIO (la cornisa tumbada)
##             avanza LABIO y baja LABIO_CAIDA; debajo, con 32 o más de desnivel, la pared VERTICAL a
##             LABIO del canto y el PIE (cuesta de roca que avanza hasta PIE_AVANCE en los últimos
##             PIE_ALTO); con menos, una sola cuesta (pared baja) hasta PIE_AVANCE;
##   DENTRO    lo mismo cuando el pie se pisa o es de obra (no se puede invadir): el labio va metido
##             LABIO dentro de la casilla y la pared, vertical, en el límite de la casilla;
##   AGUA      la orilla: el labio avanza LABIO y baja hasta el agua.
const SIN_BORDE := 0
const VERTICAL := 1
const FUERA := 2
const DENTRO := 3
const AGUA := 4
const LABIO := 8.0
const LABIO_CAIDA := 4.0
const PIE_AVANCE := 16.0
const PIE_ALTO := 16.0
## Desnivel desde el que hay pared vertical y pie (por debajo, una sola cuesta).
const PARED_ALTA := 32.0
## Alto de cada paño de la pared: la textura entera se estira a un paño (en B2W2, 32 filas en 53,5).
const PANO := 53.5
## Por debajo de este alto, el muro bajo el labio usa la textura de pared baja entera.
const MURO_BAJO := 28.0
## Cuántas casillas sigue el labio metido de una meseta a lo largo de la obra que tiene al lado a su misma
## altura (en B2W2 el labio de la meseta de Ciudad Hiún sigue tres casillas y media junto a la plaza; aquí, casillas enteras).
const LABIO_SIGUE := 4
## El escalón BAJO (menos de PARED_ALTA) cuyo pie se pisa: en talud dentro de la casilla, no en caja. La tapa
## acaba BAJO_TAPA antes del borde, el labio baja LABIO_CAIDA hasta BAJO_LABIO del borde, y de ahí una cuesta
## (la pared baja) llega al pie en el borde. Las esquinas que sobresalen se cortan BAJO_CHAFLAN en diagonal y
## los rincones se cierran con su pieza en diagonal (_rincon_bajo).
const BAJO_TAPA := 10.0
const BAJO_LABIO := 5.0
const BAJO_CHAFLAN := 6.0
## Desfase de los peldaños (en anchos de textura) desde lo alto de la escalera, como en B2W2.
const ESCALON_FASE := 0.9


## Las mallas por bloque: Vector2i(bloque) -> ArrayMesh. Con `solo` (Vector2i -> true), solo esos bloques.
static func mallas(r: RejillaTiles3D, ts: Tileset3D, solo: Dictionary = {}) -> Dictionary:
	var por_bloque := {}
	for c: Vector2i in r.celdas:
		var b := bloque_de(c)
		if not solo.is_empty() and not solo.has(b):
			continue
		if not por_bloque.has(b):
			por_bloque[b] = []
		(por_bloque[b] as Array).append(c)
	var out := {}
	for b: Vector2i in por_bloque:
		out[b] = malla_de(geometria(r, ts, por_bloque[b]), ts)
	return out


static func bloque_de(c: Vector2i) -> Vector2i:
	return Vector2i(floori(float(c.x) / BLOQUE), floori(float(c.y) / BLOQUE))


## Los bloques que hay que rehacer al cambiar las casillas `cambiadas` (sus vecinas pueden cambiar de
## borde o de pared).
static func bloques_afectados(cambiadas: Array) -> Dictionary:
	var out := {}
	for c: Vector2i in cambiadas:
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				out[bloque_de(c + Vector2i(dx, dz))] = true
	return out


## La geometría de unas casillas (todas si `casillas` está vacío): {clave: {png, repetir, fotogramas,
## fps, v, uv (en texels), col}}.
static func geometria(r: RejillaTiles3D, ts: Tileset3D, casillas: Array = []) -> Dictionary:
	var g := {}
	var lista: Array = casillas if not casillas.is_empty() else r.celdas.keys()
	lista = lista.duplicate()
	lista.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	for c: Vector2i in lista:
		_casilla(g, r, ts, c)
	return g


static func _casilla(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i) -> void:
	var dato: Array = r.celdas[c]
	var suelo := int(dato[1])
	var id := RejillaTiles3D.id_de(suelo)
	var t: Dictionary = ts.tile(id) if ts != null else {}
	var tx := ts.texels if ts != null else 1.0
	var e := r.esquinas(c)
	var x0 := c.x * TILE
	var z0 := c.y * TILE
	var p := [Vector3(x0, e[0], z0), Vector3(x0 + TILE, e[1], z0), Vector3(x0 + TILE, e[2], z0 + TILE), Vector3(x0, e[3], z0 + TILE)]
	var dir_rampa := RejillaTiles3D.rampa(suelo)
	var inclinada := dir_rampa > 0 and r.subida(c) > 0.0
	var fot := maxi(1, int(t.get("fotogramas", 1)))
	var fps := float(t.get("fps", 0.0))
	# Cómo va cada lado (SIN_BORDE, VERTICAL, FUERA, DENTRO, AGUA) y el contorno de la tapa: cada esquina
	# se mete LABIO hacia dentro por los lados con el labio DENTRO.
	var lados: Array = []
	for l in 4:
		lados.append(_lado(r, ts, c, l))
	var poli: Array = []
	for k in 4:
		var v: Vector3 = p[k]
		for l: int in [(k + 3) % 4, k]:
			if int(lados[l]["modo"]) == DENTRO:
				v -= (lados[l]["n"] as Vector3) * float(lados[l].get("meter", LABIO))
		poli.append({"v": v, "k": k})
	# El contorno de la tapa: el de arriba, con los rincones de los escalones bajos cortados en diagonal.
	var contorno: Array = []
	var rincones := {}
	for k in 4:
		var pie := _rincon_bajo(r, ts, c, k, lados) if not inclinada and ts != null else NAN
		if is_nan(pie):
			contorno.append(poli[k])
			continue
		rincones[k] = pie
		var n1: Vector3 = lados[(k + 3) % 4]["n"]
		var n2: Vector3 = lados[k]["n"]
		contorno.append({"v": (p[k] as Vector3) - n2 * BAJO_TAPA, "k": k})
		contorno.append({"v": (p[k] as Vector3) - n1 * BAJO_TAPA, "k": k})
	var luces := [LUZ_TAPA, LUZ_TAPA, LUZ_TAPA, LUZ_TAPA]
	if inclinada and RejillaTiles3D.escalera(suelo):
		_escalera(g, r, ts, c, t, p, dir_rampa, tx)
	elif inclinada:
		_quad_tapa(g, _sup(g, str(t.get("tapa", "")), true, fot, fps), p, 0.0, tx)
	elif not _rellano(g, r, ts, c, t, p, tx):
		_poligono_tapa(_sup(g, str(t.get("tapa", "")), true, fot, fps), contorno, luces, 0.0, tx)
	if not inclinada:
		for capa: Variant in t.get("capas", []):
			if capa is Array and (capa as Array).size() >= 2:
				# [png, altura] o [png, altura, fotogramas, fps]: una capa animada (las flores).
				var fc := int(capa[2]) if (capa as Array).size() > 2 else 1
				var vc := float(capa[3]) if (capa as Array).size() > 3 else 0.0
				_poligono_tapa(_sup(g, str(capa[0]), true, fc, vc), contorno, luces, float(capa[1]), tx)
		# El agua nativa (AguaTiles3D) pone su propia orilla: la tapa del tile queda de fondo, sin borde.
		var borde := str(t.get("borde", "")) if not bool(t.get("agua_nativa", false)) else ""
		if not borde.is_empty():
			_borde(g, r, ts, c, contorno, luces, borde, int(t.get("piezas", 47)))
	var tex_borde := _texturas_borde(ts, t)
	_bordes(g, r, ts, c, p, poli, lados, tex_borde, tx)
	# Las piezas de los rincones de los escalones bajos: labio y cuesta en diagonal, hasta el pie.
	for k: int in rincones:
		var n1: Vector3 = lados[(k + 3) % 4]["n"]
		var n2: Vector3 = lados[k]["n"]
		var esq: Vector3 = p[k]
		var baja := Vector3(0, LABIO_CAIDA, 0)
		var m1 := esq - n2 * BAJO_LABIO - baja
		var m2 := esq - n1 * BAJO_LABIO - baja
		_tira(g, ts, tex_borde["cornisa"], esq - n2 * BAJO_TAPA, esq - n1 * BAJO_TAPA, m1, m2, true, tx)
		var fondo := Vector3(esq.x, float(rincones[k]), esq.z)
		_tira(g, ts, tex_borde["baja"], m1, m2, fondo, fondo, true, tx)
	var ob := int(dato[2])
	if ob & 0xffff > 0 and ts != null and ts.tiene(ob & 0xffff):
		_objeto(g, ts, ob & 0xffff, (ob >> 16) & 0x3, c, (e[0] + e[1] + e[2] + e[3]) / 4.0)


## ¿Es `v` un peldaño de una escalera que sube hacia `dir`?
static func _peldano(r: RejillaTiles3D, v: Vector2i, dir: int) -> bool:
	if not r.celdas.has(v):
		return false
	var s := int(r.celdas[v][1])
	return RejillaTiles3D.rampa(s) == dir and RejillaTiles3D.escalera(s) and r.subida(v) > 0.0


## La tapa de un peldaño de escalera. Sin más datos, la textura de escalones en coordenadas del mundo. Como
## B2W2 (escaleras de obra de Ciudad Hiún), con los campos del tile:
##   `escalon_paso`    lo que avanza en planta un ancho de la textura de peldaños (su U va cuesta abajo desde
##                     lo alto de la escalera); a lo ancho (V) va en espejo desde los dos costados, un alto
##                     de textura cada `escalon_ancho`;
##   `bordillo` y `bordillo_ancho`: la losa de los costados (bajo las barandillas), en las casillas del
##                     borde de la escalera; los peldaños ocupan lo que queda entre los dos bordillos.
static func _escalera(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, t: Dictionary, p: Array, dir: int, tx: float) -> void:
	var esc: String = str(t.get("escalon", ts.escalon if ts != null else ""))
	var paso := float(t.get("escalon_paso", 0.0))
	var bordillo := str(t.get("bordillo", ""))
	var kb := float(t.get("bordillo_ancho", 0.0)) if not bordillo.is_empty() else 0.0
	if paso <= 0.0 and kb <= 0.0:
		_quad_tapa(g, _sup(g, esc, true, 1, 0.0), p, 0.0, tx, dir % 2 == 0)
		return
	var sube: Vector2i = RejillaTiles3D.LADOS[dir - 1][0]
	var en_x := sube.x == 0   # la escalera sube por z: lo ancho es x
	var lat := Vector2i(1, 0) if en_x else Vector2i(0, 1)
	var antes := 0
	while antes < 64 and _peldano(r, c - lat * (antes + 1), dir):
		antes += 1
	var despues := 0
	while despues < 64 and _peldano(r, c + lat * (despues + 1), dir):
		despues += 1
	var arriba := 0
	while arriba < 64 and _peldano(r, c + sube * (arriba + 1), dir):
		arriba += 1
	var cima: Vector2i = c + sube * arriba
	var ancho := (antes + despues + 1) * TILE
	var l0 := antes * TILE
	var cortes: Array = [l0, l0 + TILE]
	for x: float in [kb, ancho - kb, ancho / 2.0]:
		if x > l0 + 0.01 and x < l0 + TILE - 0.01:
			cortes.append(x)
	cortes.sort()
	var tex_e: Texture2D = ts.textura(esc) if ts != null and not esc.is_empty() else null
	var tam_e := Vector2(tex_e.get_size()) if tex_e != null else Vector2(16, 16)
	var tex_b: Texture2D = ts.textura(bordillo) if ts != null and not bordillo.is_empty() else null
	var tam_b := Vector2(tex_b.get_size()) if tex_b != null else Vector2(16, 16)
	for i in cortes.size() - 1:
		var u0: float = cortes[i]
		var u1: float = cortes[i + 1]
		var s0 := (u0 - l0) / TILE
		var s1 := (u1 - l0) / TILE
		# Las cuatro esquinas del tramo, en el orden de la casilla (NO, NE, SE, SO), con su posición a lo ancho.
		var q: Array = []
		if en_x:
			q = [[(p[0] as Vector3).lerp(p[1], s0), u0], [(p[0] as Vector3).lerp(p[1], s1), u1],
					[(p[3] as Vector3).lerp(p[2], s1), u1], [(p[3] as Vector3).lerp(p[2], s0), u0]]
		else:
			q = [[(p[0] as Vector3).lerp(p[3], s0), u0], [(p[1] as Vector3).lerp(p[2], s0), u0],
					[(p[1] as Vector3).lerp(p[2], s1), u1], [(p[0] as Vector3).lerp(p[3], s1), u1]]
		var es_bordillo := kb > 0.0 and (u1 <= kb + 0.01 or u0 >= ancho - kb - 0.01)
		var s := _sup(g, bordillo if es_bordillo else esc, true, 1, 0.0)
		for k in [0, 1, 2, 0, 2, 3]:
			var v: Vector3 = q[k][0]
			var u: float = q[k][1]
			# Lo que se ha bajado en planta desde lo alto de la escalera.
			var d := 0.0
			match dir:
				1: d = v.z - cima.y * TILE
				2: d = (cima.x + 1) * TILE - v.x
				3: d = (cima.y + 1) * TILE - v.z
				4: d = v.x - cima.x * TILE
			if es_bordillo:
				var dentro := u if u1 <= kb + 0.01 else u - (ancho - kb)
				_vertice(s, v, Vector2(d / TILE * tam_b.x, dentro / kb * tam_b.y), LUZ_TAPA)
			elif paso > 0.0:
				var lejos := minf(u - kb, ancho - kb - u)
				var ancho_e := float(t.get("escalon_ancho", tam_e.y))
				_vertice(s, v, Vector2((ESCALON_FASE + d / paso) * tam_e.x, minf(lejos / ancho_e * tam_e.y, tam_e.y - 0.5)), LUZ_TAPA)
			else:
				_vertice(s, v, (Vector2(v.z, v.x) if dir % 2 == 0 else Vector2(v.x, v.z)) * tx, LUZ_TAPA)


## El rellano de una escalera de obra: la casilla llana que sigue (arriba o abajo) a un peldaño del borde de
## la escalera lleva por ese costado el mismo bordillo (`bordillo_ancho`), y el resto con el suelo de la
## casilla de dentro, como en B2W2 (la losa no ocupa la casilla entera). Devuelve si la ha dibujado.
static func _rellano(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, t: Dictionary, p: Array, tx: float) -> bool:
	var bordillo := str(t.get("bordillo", ""))
	var kb := float(t.get("bordillo_ancho", 0.0))
	if ts == null or bordillo.is_empty() or kb <= 0.0 or kb >= TILE:
		return false
	var fuera := Vector2i.ZERO
	for l in 4:
		var hacia: Vector2i = RejillaTiles3D.LADOS[l][0]
		var v: Vector2i = c + hacia
		if not r.celdas.has(v):
			continue
		var sv := int(r.celdas[v][1])
		var dv := RejillaTiles3D.rampa(sv)
		if dv == 0 or not RejillaTiles3D.escalera(sv) or str(ts.tile(RejillaTiles3D.id_de(sv)).get("bordillo", "")).is_empty():
			continue
		var sube: Vector2i = RejillaTiles3D.LADOS[dv - 1][0]
		if sube != hacia and sube != -hacia:
			continue
		var lat := Vector2i(hacia.y, hacia.x)
		var a_mas := _peldano(r, v + lat, dv)
		var a_menos := _peldano(r, v - lat, dv)
		if a_mas == a_menos:
			continue   # en medio de la escalera (o una escalera de una casilla de ancho)
		fuera = -lat if a_mas else lat
		break
	if fuera == Vector2i.ZERO:
		return false
	var dentro: Vector2i = c - fuera
	var tapa := str(t.get("tapa", ""))
	if r.celdas.has(dentro) and RejillaTiles3D.rampa(int(r.celdas[dentro][1])) == 0:
		tapa = str(ts.tile(r.suelo_en(dentro)).get("tapa", tapa))
	var y: float = (p[0] as Vector3).y
	var x0: float = (p[0] as Vector3).x
	var z0: float = (p[0] as Vector3).z
	# El bordillo [b0, b1] y el resto [r0, r1] a lo ancho (x si la escalera va por z).
	var en_x := fuera.x != 0
	var o := x0 if en_x else z0
	var b0 := o + TILE - kb if fuera.x + fuera.y > 0 else o
	var r0 := o if fuera.x + fuera.y > 0 else o + kb
	var tex_b := ts.textura(bordillo)
	var tam := Vector2(tex_b.get_size()) if tex_b != null else Vector2(16, 16)
	for tramo: Array in [[b0, b0 + kb, true], [r0, r0 + TILE - kb, false]]:
		var s := _sup(g, bordillo if bool(tramo[2]) else tapa, true, 1, 0.0)
		var q: Array = []
		if en_x:
			q = [Vector3(tramo[0], y, z0), Vector3(tramo[1], y, z0), Vector3(tramo[1], y, z0 + TILE), Vector3(tramo[0], y, z0 + TILE)]
		else:
			q = [Vector3(x0, y, tramo[0]), Vector3(x0 + TILE, y, tramo[0]), Vector3(x0 + TILE, y, tramo[1]), Vector3(x0, y, tramo[1])]
		for k in [0, 1, 2, 0, 2, 3]:
			var v: Vector3 = q[k]
			if bool(tramo[2]):
				var ancho := (v.x if en_x else v.z) - b0
				_vertice(s, v, Vector2((v.z if en_x else v.x) / (2.0 * TILE) * tam.x, ancho / kb * tam.y), LUZ_TAPA)
			else:
				_vertice(s, v, Vector2(v.x, v.z) * tx, LUZ_TAPA)
	return true


## ¿Es el lado `l` de `c` el costado de una escalera? El de un peldaño (los lados que no son ni la subida ni
## la bajada) o el de un rellano llano que sigue a un peldaño por ese mismo costado.
static func _costado_escalera(r: RejillaTiles3D, c: Vector2i, l: int) -> bool:
	var suelo := int(r.celdas[c][1])
	var hacia: Vector2i = RejillaTiles3D.LADOS[l][0]
	var dir := RejillaTiles3D.rampa(suelo)
	if dir > 0:
		var sube: Vector2i = RejillaTiles3D.LADOS[dir - 1][0]
		return RejillaTiles3D.escalera(suelo) and sube.x * hacia.x + sube.y * hacia.y == 0
	var largo := Vector2i(hacia.y, hacia.x)
	for v: Vector2i in [c + largo, c - largo]:
		if not r.celdas.has(v):
			continue
		var sv := int(r.celdas[v][1])
		var dv := RejillaTiles3D.rampa(sv)
		if dv > 0 and RejillaTiles3D.escalera(sv):
			var sube: Vector2i = RejillaTiles3D.LADOS[dv - 1][0]
			if sube.x * hacia.x + sube.y * hacia.y == 0:
				return true
	return false


## ¿Es el lado `l` de la casilla llana `c` el costado de un rellano entre dos tramos de escalera? Siguiendo
## ese costado en los dos sentidos por casillas llanas a su altura se llega a un peldaño por cada lado.
static func _entre_tramos(r: RejillaTiles3D, c: Vector2i, l: int) -> bool:
	var hacia: Vector2i = RejillaTiles3D.LADOS[l][0]
	var largo := Vector2i(hacia.y, hacia.x)
	var h := r.altura_real(c)
	for sentido: int in [1, -1]:
		var llega := false
		for i in range(1, 9):
			var v: Vector2i = c + largo * sentido * i
			if not r.celdas.has(v):
				break
			var sv := int(r.celdas[v][1])
			var dv := RejillaTiles3D.rampa(sv)
			if dv > 0:
				var sube: Vector2i = RejillaTiles3D.LADOS[dv - 1][0]
				llega = RejillaTiles3D.escalera(sv) and sube.x * hacia.x + sube.y * hacia.y == 0
				break
			if not is_equal_approx(r.altura_real(v), h):
				break
		if not llega:
			return false
	return true


## El muro del costado de una escalera de obra (bajo la barandilla): la losa del bordillo, entera de arriba
## abajo y una vez por casilla a lo largo, como en B2W2 (no la roca de la pared).
static func _muro_escalera(g: Dictionary, ts: Tileset3D, png: String, a: Vector3, b: Vector3, ba: float, bb: float, eje_x: bool) -> void:
	var tex: Texture2D = ts.textura(png) if ts != null else null
	var tam := Vector2(tex.get_size()) if tex != null else Vector2(16, 16)
	var s := _sup(g, png, true, 1, 0.0)
	var a0 := Vector3(a.x, ba, a.z)
	var b0 := Vector3(b.x, bb, b.z)
	var tris: Array = []
	if b.y - bb > 0.01:
		tris.append([[a, 0.0], [b, 0.0], [b0, tam.y]])
	if a.y - ba > 0.01:
		tris.append([[a, 0.0], [b0, tam.y], [a0, tam.y]])
	for tri: Array in tris:
		for par: Array in tri:
			var v: Vector3 = par[0]
			_vertice(s, v, Vector2((v.x if eje_x else v.z) / TILE * tam.x, float(par[1])), 1.0)


## Las texturas del borde de un tile (las suyas o las del tileset): pared, cornisa (el labio), pie (la
## cuesta de roca al pie de las paredes altas) y pared baja (la cuesta de los escalones de 16).
static func _texturas_borde(ts: Tileset3D, t: Dictionary) -> Dictionary:
	var pared := str(t.get("pared", ts.pared if ts != null else ""))
	var pie := str(t.get("pie", ts.pie if ts != null else ""))
	var baja := str(t.get("pared_baja", ts.pared_baja if ts != null else ""))
	return {"pared": pared, "cornisa": str(t.get("cornisa", ts.cornisa if ts != null else "")),
			"pie": pie if not pie.is_empty() else pared, "baja": baja if not baja.is_empty() else pared,
			"bordillo": str(t.get("bordillo", ""))}


## El lado `l` de la casilla `c`: {"n" normal hacia fuera, "eje_x", "ya"/"yb" alturas de sus dos esquinas,
## "ba"/"bb" alturas de abajo, "modo"}. El modo solo depende de la rejilla: el juego y el editor deciden igual.
## `seguir`: mirar también si el labio de las casillas de al lado sigue por aquí (LABIO_SIGUE).
static func _lado(r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, l: int, seguir := true) -> Dictionary:
	var lado: Array = RejillaTiles3D.LADOS[l]
	var dir: Vector2i = lado[0]
	var pie: Vector2i = c + dir
	var e := r.esquinas(c)
	var ya: float = e[lado[1]]
	var yb: float = e[lado[2]]
	var o: Array = RejillaTiles3D.LADOS[(l + 2) % 4]
	var na: Variant = r.esquina(pie, o[2])
	var nb: Variant = r.esquina(pie, o[1])
	# Contra el agua nativa no hay canto: su orilla (redonda) la pone AguaTiles3D hasta la altura del suelo.
	# Solo queda pared si esta casilla está más alta que ese suelo.
	if ts != null and AguaTiles3D.es_nativa(r, ts, pie):
		na = float(na) + r.hundido(pie)
		nb = float(nb) + r.hundido(pie)
	var ba := minf(ya, float(na) if na != null else ya - RejillaTiles3D.FALDON)
	var bb := minf(yb, float(nb) if nb != null else yb - RejillaTiles3D.FALDON)
	var d := {"n": Vector3(dir.x, 0, dir.y), "eje_x": dir.y != 0, "ya": ya, "yb": yb, "ba": ba, "bb": bb, "modo": SIN_BORDE}
	var suelo := int(r.celdas[c][1])
	var t := ts.tile(RejillaTiles3D.id_de(suelo)) if ts != null else {}
	var obra := bool(t.get("esquinas_rectas", false))
	var cornisa := str(t.get("cornisa", ts.cornisa)) if ts != null else ""
	var con_labio := not cornisa.is_empty() and RejillaTiles3D.rampa(suelo) == 0 and not obra \
			and ts.clase(RejillaTiles3D.id_de(suelo)) != Tileset3D.CLASE_AGUA
	if ya - ba < 0.01 and yb - bb < 0.01:
		# A ras de una obra (la plaza): el labio metido de la meseta sigue unas casillas a lo largo de ella.
		if seguir and con_labio and is_equal_approx(ya, yb) and _rectas(r, pie) \
				and RejillaTiles3D.rampa(int(r.celdas[pie][1])) == 0 and _labio_al_lado(r, ts, c, l, ya):
			d["modo"] = DENTRO
			d["ras"] = true
		return d
	d["modo"] = VERTICAL
	if ts == null:
		return d
	if cornisa.is_empty() or RejillaTiles3D.rampa(suelo) != 0 \
			or ts.clase(RejillaTiles3D.id_de(suelo)) == Tileset3D.CLASE_AGUA or not is_equal_approx(ya, yb):
		return d
	var caida := ya - maxf(ba, bb)
	var llano := is_equal_approx(ba, bb)
	var hay_pie := r.celdas.has(pie)
	var pie_agua := hay_pie and ts.clase(r.suelo_en(pie)) == Tileset3D.CLASE_AGUA
	var talud := hay_pie and llano and caida >= PIE_ALTO and not pie_agua and r.bloquea(pie) \
			and RejillaTiles3D.rampa(int(r.celdas[pie][1])) == 0 and not _rectas(r, pie)
	if obra:
		# La obra que se asoma a un acantilado (la plaza de Ciudad Hiún): debajo va el canto natural del
		# tileset (labio de hierba, pared de roca y pie), como en B2W2; si no, su pared de obra.
		# Solo si el canto sigue en alguna casilla de al lado: un saliente de una sola casilla (el rellano
		# de una escalera) lleva su pared de obra.
		# El costado de un rellano entre dos tramos de escalera tampoco: lleva su muro de obra (_muro_escalera).
		if talud and not ts.cornisa.is_empty() and not _entre_tramos(r, c, l):
			var largo := Vector2i(dir.y, dir.x)
			for v: Vector2i in [c + largo, c - largo]:
				if r.celdas.has(v) and r.celdas.has(v + dir) and RejillaTiles3D.rampa(int(r.celdas[v][1])) == 0 \
						and is_equal_approx(r.altura_real(v), ya) and ya - r.altura_real(v + dir) >= PIE_ALTO:
					d["modo"] = FUERA
					d["natural"] = true
					break
		return d
	if pie_agua and llano and caida >= LABIO_CAIDA and caida <= LABIO + 0.01:
		d["modo"] = AGUA
	elif talud:
		d["modo"] = FUERA
	elif ya - minf(ba, bb) >= LABIO:
		# También junto a una cuesta o una escalera que llega arriba: el labio sigue hasta el final.
		d["modo"] = DENTRO
		if llano and caida >= LABIO and caida < PARED_ALTA:
			d["bajo"] = true
			d["meter"] = BAJO_TAPA
	return d


## ¿Es el lado `d` un escalón bajo en talud (DENTRO con `bajo`)?
static func _bajo(d: Dictionary) -> bool:
	return int(d["modo"]) == DENTRO and bool(d.get("bajo", false))


## El rincón de un escalón bajo en la esquina `k` de `c`: la casilla no tiene desnivel por los dos lados de
## esa esquina, pero la de su diagonal está más baja y las dos vecinas llevan ahí su talud. Devuelve la altura
## del pie, o NAN si no hay rincón. La casilla corta entonces esa esquina en diagonal y pone la pieza que une
## los dos taludes.
static func _rincon_bajo(r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, k: int, lados: Array = []) -> float:
	var s1 := (k + 3) % 4
	var s2 := k
	var n1: Vector2i = RejillaTiles3D.LADOS[s1][0]
	var n2: Vector2i = RejillaTiles3D.LADOS[s2][0]
	if not r.celdas.has(c) or not r.celdas.has(c + n1) or not r.celdas.has(c + n2):
		return NAN
	var mio1: Dictionary = lados[s1] if lados.size() == 4 else _lado(r, ts, c, s1)
	var mio2: Dictionary = lados[s2] if lados.size() == 4 else _lado(r, ts, c, s2)
	if int(mio1["modo"]) != SIN_BORDE or int(mio2["modo"]) != SIN_BORDE or RejillaTiles3D.rampa(int(r.celdas[c][1])) != 0:
		return NAN
	var da := _lado(r, ts, c + n1, s2)
	var db := _lado(r, ts, c + n2, s1)
	var alto := r.altura_real(c)
	if not _bajo(da) or not _bajo(db) or not is_equal_approx(float(da["ya"]), alto) or not is_equal_approx(float(db["ya"]), alto) \
			or not is_equal_approx(float(da["ba"]), float(db["ba"])):
		return NAN
	return float(da["ba"])


## ¿Hay un rincón de escalón bajo (_rincon_bajo) en la casilla `c` cuya esquina cae en el punto `punto`?
static func _rincon_en(r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, punto: Vector3) -> bool:
	if not r.celdas.has(c):
		return false
	for k in 4:
		var esq := Vector2(c.x + (1 if k in [1, 2] else 0), c.y + (1 if k in [2, 3] else 0)) * TILE
		if is_equal_approx(esq.x, punto.x) and is_equal_approx(esq.y, punto.z):
			return not is_nan(_rincon_bajo(r, ts, c, k))
	return false


## ¿Tiene labio metido (DENTRO, con desnivel de verdad) por el lado `l` alguna de las LABIO_SIGUE casillas que
## siguen a `c` a lo largo de ese lado, a la misma altura y todas a ras de una obra hasta llegar a ella?
static func _labio_al_lado(r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, l: int, altura: float) -> bool:
	var hacia: Vector2i = RejillaTiles3D.LADOS[l][0]
	var largo := Vector2i(hacia.y, hacia.x)
	for sentido: int in [1, -1]:
		for i in range(1, LABIO_SIGUE + 1):
			var v: Vector2i = c + largo * sentido * i
			if not r.celdas.has(v) or not is_equal_approx(r.altura_real(v), altura):
				break
			var d := _lado(r, ts, v, l, false)
			if int(d["modo"]) == DENTRO:
				return true
			if int(d["modo"]) != SIN_BORDE or not _rectas(r, v + hacia):
				break
	return false


## La superficie de un PNG (se crea al usarla).
## `solo_h`: se repite a lo largo y se recorta en vertical (las tiras de borde de B2W2: labio, pie, paños).
static func _sup(g: Dictionary, png: String, repetir: bool, fotogramas: int, fps: float, solo_h := false) -> Dictionary:
	var clave := "%s|%s|%d|%s" % [png, "h" if solo_h else ("r" if repetir else "c"), fotogramas, fps]
	if not g.has(clave):
		g[clave] = {"png": png, "repetir": repetir, "solo_h": solo_h, "fotogramas": fotogramas, "fps": fps, "v": [], "uv": [], "col": []}
	return g[clave]


static func _vertice(s: Dictionary, v: Vector3, uv: Vector2, luz: float) -> void:
	(s["v"] as Array).append(v)
	(s["uv"] as Array).append(uv)
	(s["col"] as Array).append(Color(luz, luz, luz))


## Tapa (o capa a `alto` por encima): uv del mundo (en texels; `girada` cambia los ejes: escalones de
## las rampas este-oeste).
static func _quad_tapa(g: Dictionary, s: Dictionary, p: Array, alto: float, tx: float, girada := false) -> void:
	for i in [0, 1, 2, 0, 2, 3]:
		var v: Vector3 = p[i] + Vector3(0, alto, 0)
		var uv := Vector2(v.z, v.x) if girada else Vector2(v.x, v.z)
		_vertice(s, v, uv * tx, LUZ_TAPA)


## ¿Pide el tile de `c` esquinas en ángulo recto? (`esquinas_rectas` en el JSON: puentes, baldosas…).
static func _rectas(r: RejillaTiles3D, c: Vector2i) -> bool:
	return r.tileset != null and r.celdas.has(c) and bool(r.tileset.tile(r.suelo_en(c)).get("esquinas_rectas", false))


## ¿Hay un árbol en `c`? (un objeto en cruz que bloquea: árboles, pinos, arbustos).
static func _arbol(r: RejillaTiles3D, c: Vector2i) -> bool:
	var ob := r.objeto_en(c)
	if ob <= 0 or r.tileset == null or not r.tileset.tiene(ob):
		return false
	var t := r.tileset.tile(ob)
	return str(t.get("forma", "cruz")) == "cruz" and bool(t.get("bloquea", false))


## Tapa plana con el contorno `poli` (en abanico; es convexo), uv del mundo y la luz de cada esquina.
static func _poligono_tapa(s: Dictionary, poli: Array, luces: Array, alto: float, tx: float) -> void:
	for i in range(1, poli.size() - 1):
		for q: Dictionary in [poli[0], poli[i], poli[i + 1]]:
			var v: Vector3 = (q["v"] as Vector3) + Vector3(0, alto, 0)
			_vertice(s, v, Vector2(v.x, v.z) * tx, float(luces[int(q["k"])]))


## La pieza de borde del autotile (si alguna vecina es distinta), un poco por encima de la tapa.
static func _borde(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, poli: Array, luces: Array, png: String, piezas: int) -> void:
	var m := Autotile3D.mascara_de(c, func(v: Vector2i) -> bool: return r.igual_para_borde(c, v))
	if Autotile3D.reducir(m) == 0xff or (piezas == 16 and m & 0x55 == 0x55):
		return
	var i := Autotile3D.pieza(m, piezas)
	if i < 0:
		return
	var tx := ts.texels if ts != null else 1.0
	var lado := TILE * tx
	var o := Vector2(Autotile3D.celda(i, piezas)) * lado
	var d := 0.001
	var s := _sup(g, png, false, 1, 0.0)
	var esquina := Vector2(c.x * TILE, c.y * TILE)
	for j in range(1, poli.size() - 1):
		for q: Dictionary in [poli[0], poli[j], poli[j + 1]]:
			var v: Vector3 = q["v"]
			var local := ((Vector2(v.x, v.z) - esquina) / TILE).clamp(Vector2(d, d), Vector2(1.0 - d, 1.0 - d))
			_vertice(s, v + Vector3(0, ALZA, 0), o + local * lado, float(luces[int(q["k"])]))


## Los bordes de la casilla: por cada lado, su pared según el modo (_lado), y las esquinas de fuera donde
## se juntan dos lados en talud (en diagonal, como B2W2) o dos orillas.
static func _bordes(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, p: Array, poli: Array, lados: Array, tex: Dictionary, tx: float) -> void:
	for l in 4:
		var d: Dictionary = lados[l]
		var a: Vector3 = p[l]
		var b: Vector3 = p[(l + 1) % 4]
		var n: Vector3 = d["n"]
		var eje_x: bool = d["eje_x"]
		# El canto natural de una obra sobre un acantilado: con las texturas del tileset.
		var tl: Dictionary = _texturas_borde(ts, {}) if bool(d.get("natural", false)) else tex
		match int(d["modo"]):
			VERTICAL:
				if not str(tex["bordillo"]).is_empty() and _costado_escalera(r, c, l):
					_muro_escalera(g, ts, tex["bordillo"], a, b, d["ba"], d["bb"], eje_x)
				else:
					_cara(g, a, b, d["ba"], d["bb"], eje_x, 1.0, tex["pared"], tex["cornisa"], tx)
			AGUA:
				var caida: float = a.y - float(d["ba"])
				_tira(g, ts, tex["cornisa"], a, b, a + n * LABIO - Vector3(0, caida, 0), b + n * LABIO - Vector3(0, caida, 0), eje_x, tx)
			DENTRO:
				var ta: Vector3 = poli[l]["v"]
				var tb: Vector3 = poli[(l + 1) % 4]["v"]
				if _bajo(d):
					_talud_bajo(g, r, ts, c, l, a, b, ta, tb, d, lados, tex, tx)
					continue
				var ras := bool(d.get("ras", false))
				var ea := a - Vector3(0, LABIO_CAIDA if ras else minf(LABIO_CAIDA, a.y - float(d["ba"])), 0)
				var eb := b - Vector3(0, LABIO_CAIDA if ras else minf(LABIO_CAIDA, b.y - float(d["bb"])), 0)
				_tira(g, ts, tex["cornisa"], ta, tb, ea, eb, eje_x, tx)
				if ras:
					# A ras de la obra: el labio baja por debajo de ella; el escalón que queda se cierra.
					var sr := _sup(g, tex["pared"], true, 1, 0.0)
					for q: Vector3 in [a, ea, eb, a, eb, b, a, eb, ea, a, b, eb]:
						_vertice(sr, q, Vector2(q.x if eje_x else q.z, -q.y) * tx, 1.0)
				else:
					_muro(g, ts, tex, ea, eb, d["ba"], d["bb"], eje_x, tx)
				# Donde el labio acaba sin doblar la esquina, su costado (un triángulo) se cierra.
				for punta: Array in [[a, ta, ea, (l + 3) % 4], [b, tb, eb, (l + 1) % 4]]:
					var la := int(punta[3])
					# Con otro labio metido o un talud (que pone la esquina en diagonal), no hay costado.
					if int(lados[la]["modo"]) in [DENTRO, FUERA] or _sigue(r, ts, c, l, la, DENTRO, a.y, d["ba"]):
						continue
					var s := _sup(g, tex["pared"], true, 1, 0.0)
					for q: Vector3 in [punta[0], punta[1], punta[2]]:
						_vertice(s, q, Vector2(q.z if eje_x else q.x, -q.y) * tx, 1.0)
			FUERA:
				# Donde el lado de al lado lleva el labio metido, el talud empieza LABIO más adentro: la
				# esquina va en diagonal (_talud), como en B2W2.
				var fa := a
				var fb := b
				if int(lados[(l + 3) % 4]["modo"]) == DENTRO:
					fa -= (lados[(l + 3) % 4]["n"] as Vector3) * LABIO
				if int(lados[(l + 1) % 4]["modo"]) == DENTRO:
					fb -= (lados[(l + 1) % 4]["n"] as Vector3) * LABIO
				_talud(g, r, ts, c, l, fa, fb, d, lados, tl, tx)
	for k in 4:
		var d1: Dictionary = lados[(k + 3) % 4]
		var d2: Dictionary = lados[k]
		var esq: Vector3 = p[k]
		if _bajo(d1) and _bajo(d2) and is_equal_approx(float(d1["bb"]), float(d2["ba"])):
			# Dos escalones bajos: la esquina, cortada en diagonal (un triángulo de cuesta hasta el pie).
			var n1: Vector3 = d1["n"]
			var n2: Vector3 = d2["n"]
			var arriba := esq - (n1 + n2) * BAJO_LABIO - Vector3(0, LABIO_CAIDA, 0)
			var pie1 := Vector3(esq.x, float(d2["ba"]), esq.z) - n2 * BAJO_CHAFLAN
			var pie2 := Vector3(esq.x, float(d2["ba"]), esq.z) - n1 * BAJO_CHAFLAN
			_tira(g, ts, tex["baja"], arriba, arriba, pie1, pie2, true, tx)
		elif int(d1["modo"]) == FUERA and int(d2["modo"]) == FUERA and is_equal_approx(float(d1["bb"]), float(d2["ba"])):
			_esquina_talud(g, ts, esq, d1["n"], d2["n"], d2["ba"], _texturas_borde(ts, {}) if bool(d2.get("natural", false)) else tex, tx)
		elif int(d1["modo"]) == AGUA and int(d2["modo"]) == AGUA:
			var caida: float = esq.y - float(d2["ba"])
			var filas := _filas(ts, tex["cornisa"])
			var s := _sup(g, tex["cornisa"], true, 1, 0.0, true)
			_vertice(s, esq, Vector2(8.0 * tx, 0.0), 1.0)
			_vertice(s, esq + (d1["n"] as Vector3) * LABIO - Vector3(0, caida, 0), Vector2(0.0, filas), 1.0)
			_vertice(s, esq + (d2["n"] as Vector3) * LABIO - Vector3(0, caida, 0), Vector2(16.0 * tx, filas), 1.0)


## El lado `l` en escalón bajo (DENTRO con `bajo`): el labio de la tapa (ta-tb) hasta BAJO_LABIO del borde y la
## cuesta hasta el pie, en el borde. En las esquinas que sobresalen (el lado de al lado también es escalón
## bajo) se cortan en diagonal: la esquina la pone _bordes. Donde acaba sin doblar, se cierra su costado (salvo
## que la casilla de al lado ponga ahí su rincón).
static func _talud_bajo(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, l: int, a: Vector3, b: Vector3, ta: Vector3, tb: Vector3, d: Dictionary, lados: Array, tex: Dictionary, tx: float) -> void:
	var n: Vector3 = d["n"]
	var eje_x: bool = d["eje_x"]
	var pie: float = d["ba"]
	var baja := Vector3(0, LABIO_CAIDA, 0)
	var la := a - n * BAJO_LABIO - baja
	var lb := b - n * BAJO_LABIO - baja
	var pa := Vector3(a.x, pie, a.z)
	var pb := Vector3(b.x, pie, b.z)
	var otro_a: Dictionary = lados[(l + 3) % 4]
	var otro_b: Dictionary = lados[(l + 1) % 4]
	if _bajo(otro_a):
		la -= (otro_a["n"] as Vector3) * BAJO_LABIO
		pa -= (otro_a["n"] as Vector3) * BAJO_CHAFLAN
	if _bajo(otro_b):
		lb -= (otro_b["n"] as Vector3) * BAJO_LABIO
		pb -= (otro_b["n"] as Vector3) * BAJO_CHAFLAN
	_tira(g, ts, tex["cornisa"], ta, tb, la, lb, eje_x, tx)
	_tira(g, ts, tex["baja"], la, lb, pa, pb, eje_x, tx)
	for punta: Array in [[a, ta, la, pa, otro_a, (l + 3) % 4], [b, tb, lb, pb, otro_b, (l + 1) % 4]]:
		var otro: Dictionary = punta[4]
		var lado_otro := int(punta[5])
		if int(otro["modo"]) in [DENTRO, FUERA] or _sigue(r, ts, c, l, lado_otro, DENTRO, a.y, pie):
			continue
		var vecina: Vector2i = c + (RejillaTiles3D.LADOS[lado_otro][0] as Vector2i)
		if _rincon_en(r, ts, vecina, punta[0]):
			continue
		var s := _sup(g, tex["pared"], true, 1, 0.0)
		for q: Vector3 in [punta[0], punta[1], punta[2], punta[0], punta[2], punta[3]]:
			_vertice(s, q, Vector2(q.z if eje_x else q.x, -q.y) * tx, 1.0)


## ¿Sigue el borde del lado `l` de `c` en la casilla de al lado (la del lado `la`), con el mismo modo y las
## mismas alturas? Entonces no hace falta cerrar el costado.
static func _sigue(r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, l: int, la: int, modo: int, arriba: float, abajo: float) -> bool:
	var vecina: Vector2i = c + (RejillaTiles3D.LADOS[la][0] as Vector2i)
	if not r.celdas.has(vecina):
		return false
	var d := _lado(r, ts, vecina, l)
	# El labio metido sigue igual sea cual sea el desnivel de debajo (también a ras de una obra).
	return int(d["modo"]) == modo and is_equal_approx(float(d["ya"]), arriba) and is_equal_approx(float(d["yb"]), arriba) \
			and (modo == DENTRO or is_equal_approx(float(d["ba"]), abajo))


## Filas (texels de alto) de una textura; 8 si no se puede cargar.
static func _filas(ts: Tileset3D, png: String) -> float:
	var tex: Texture2D = ts.textura(png) if ts != null and not png.is_empty() else null
	return float(tex.get_height()) if tex != null else 8.0


## Una tira entre el borde de arriba (ta-tb) y el de abajo (ba-bb) con la textura ENTERA de arriba abajo
## (v = 0 arriba, sus filas abajo; recortada en vertical) y repetida a lo largo a 1 texel por unidad, con la
## repetición en las líneas de casilla: como van el labio, el pie y los paños de pared en B2W2.
static func _tira(g: Dictionary, ts: Tileset3D, png: String, ta: Vector3, tb: Vector3, ba: Vector3, bb: Vector3, eje_x: bool, tx: float) -> void:
	if png.is_empty():
		return
	var filas := _filas(ts, png)
	var s := _sup(g, png, true, 1, 0.0, true)
	for par: Array in [[ta, 0.0], [tb, 0.0], [bb, filas], [ta, 0.0], [bb, filas], [ba, filas]]:
		var v: Vector3 = par[0]
		_vertice(s, v, Vector2((v.x if eje_x else v.z) * tx, float(par[1])), 1.0)


## La pared vertical de a-b (arriba) hasta `abajo`, en paños iguales de unos PANO de alto, cada uno con la
## textura entera estirada.
static func _panos(g: Dictionary, ts: Tileset3D, png: String, a: Vector3, b: Vector3, abajo: float, eje_x: bool, tx: float) -> void:
	var alto := a.y - abajo
	if alto < 0.01:
		return
	var n := maxi(1, roundi(alto / PANO))
	for i in n:
		var y0 := a.y - alto * i / n
		var y1 := a.y - alto * (i + 1) / n
		_tira(g, ts, png, Vector3(a.x, y0, a.z), Vector3(b.x, y0, b.z), Vector3(a.x, y1, a.z), Vector3(b.x, y1, b.z), eje_x, tx)


## El muro vertical bajo un labio metido (de ea-eb hasta ba/bb): bajo, la pared baja entera; alto, por
## paños; si no es un rectángulo (el pie es una rampa), la pared en coordenadas del mundo.
static func _muro(g: Dictionary, ts: Tileset3D, tex: Dictionary, ea: Vector3, eb: Vector3, ba: float, bb: float, eje_x: bool, tx: float) -> void:
	if not is_equal_approx(ea.y, eb.y) or not is_equal_approx(ba, bb):
		_quad_pared(_sup(g, tex["pared"], true, 1, 0.0), ea, eb, ba, bb, eje_x, NAN, tx, 1.0)
		return
	var alto := ea.y - ba
	if alto < 0.01:
		return
	if alto < MURO_BAJO:
		_tira(g, ts, tex["baja"], ea, eb, Vector3(ea.x, ba, ea.z), Vector3(eb.x, ba, eb.z), eje_x, tx)
	else:
		_panos(g, ts, tex["pared"], ea, eb, ba, eje_x, tx)


## El lado `l` en talud (FUERA): labio, y pared vertical + pie (o la cuesta baja); y sus costados donde acaba.
static func _talud(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, l: int, a: Vector3, b: Vector3, d: Dictionary, lados: Array, tex: Dictionary, tx: float) -> void:
	var n: Vector3 = d["n"]
	var eje_x: bool = d["eje_x"]
	var abajo: float = d["ba"]
	var alta := a.y - abajo >= PARED_ALTA
	var a1 := a + n * LABIO - Vector3(0, LABIO_CAIDA, 0)
	var b1 := b + n * LABIO - Vector3(0, LABIO_CAIDA, 0)
	var a3 := Vector3(a.x, abajo, a.z) + n * PIE_AVANCE
	var b3 := Vector3(b.x, abajo, b.z) + n * PIE_AVANCE
	_tira(g, ts, tex["cornisa"], a, b, a1, b1, eje_x, tx)
	if alta:
		var y_pie := abajo + PIE_ALTO
		_panos(g, ts, tex["pared"], a1, b1, y_pie, eje_x, tx)
		_tira(g, ts, tex["pie"], Vector3(a1.x, y_pie, a1.z), Vector3(b1.x, y_pie, b1.z), a3, b3, eje_x, tx)
	else:
		_tira(g, ts, tex["baja"], a1, b1, a3, b3, eje_x, tx)
	for punta: Array in [[a, (l + 3) % 4, true], [b, (l + 1) % 4, false]]:
		var la := int(punta[1])
		var otro: Dictionary = lados[la]
		# La esquina de fuera con otro talud la pone _esquina_talud; si el talud sigue en la vecina, nada.
		var abajo_otro: float = otro["bb"] if bool(punta[2]) else otro["ba"]
		if int(otro["modo"]) == FUERA and is_equal_approx(abajo_otro, abajo):
			continue
		if int(otro["modo"]) == SIN_BORDE and _sigue(r, ts, c, l, la, FUERA, a.y, abajo):
			continue
		var v: Vector3 = punta[0]
		if int(otro["modo"]) == DENTRO:
			# Esquina con un labio metido: un triángulo de labio y la pared en diagonal entre el canto del
			# lado metido y la pared de este talud; el pie se cierra recto.
			var e: Vector3 = v + (otro["n"] as Vector3) * LABIO - Vector3(0, LABIO_CAIDA, 0)
			var v1 := v + n * LABIO - Vector3(0, LABIO_CAIDA, 0)
			var fl := _filas(ts, tex["cornisa"])
			var sl := _sup(g, tex["cornisa"], true, 1, 0.0, true)
			for par: Array in [[v, 8.0 * tx, 0.0], [e, 0.0, fl], [v1, 16.0 * tx, fl], [v, 8.0 * tx, 0.0], [v1, 16.0 * tx, fl], [e, 0.0, fl]]:
				_vertice(sl, par[0], Vector2(float(par[1]), float(par[2])), 1.0)
			# La pared en diagonal, por paños con la textura entera (como las demás paredes).
			var sd := _sup(g, tex["pared"], true, 1, 0.0, true)
			var fp := _filas(ts, tex["pared"])
			var e0 := Vector3(e.x, abajo, e.z)
			var v0 := Vector3(v1.x, abajo, v1.z)
			var alto_d := e.y - abajo
			var np := maxi(1, roundi(alto_d / PANO))
			for i in np:
				var y0 := e.y - alto_d * i / np
				var y1 := e.y - alto_d * (i + 1) / np
				for par: Array in [[e, y0, 0.0, 0.0], [v1, y0, 16.0 * tx, 0.0], [v1, y1, 16.0 * tx, fp], [e, y0, 0.0, 0.0], [v1, y1, 16.0 * tx, fp], [e, y1, 0.0, fp],
						[e, y0, 0.0, 0.0], [v1, y1, 16.0 * tx, fp], [v1, y0, 16.0 * tx, 0.0], [e, y0, 0.0, 0.0], [e, y1, 0.0, fp], [v1, y1, 16.0 * tx, fp]]:
					var q: Vector3 = par[0]
					_vertice(sd, Vector3(q.x, float(par[1]), q.z), Vector2(float(par[2]), float(par[3])), 1.0)
			var sp := _sup(g, tex["pared"], true, 1, 0.0)
			var pie_alto := PIE_ALTO if alta else v1.y - abajo
			for q: Vector3 in [Vector3(v1.x, abajo + pie_alto, v1.z), Vector3(v.x, abajo, v.z) + n * PIE_AVANCE, v0,
					Vector3(v1.x, abajo + pie_alto, v1.z), v0, Vector3(v.x, abajo, v.z) + n * PIE_AVANCE]:
				_vertice(sp, q, Vector2(q.z if eje_x else q.x, -q.y) * tx, 1.0)
			continue
		var perfil: Array = [v, v + n * LABIO - Vector3(0, LABIO_CAIDA, 0)]
		if alta:
			perfil.append(Vector3(v.x, abajo + PIE_ALTO, v.z) + n * LABIO)
		perfil.append(Vector3(v.x, abajo, v.z) + n * PIE_AVANCE)
		perfil.append(Vector3(v.x, abajo, v.z))
		var s := _sup(g, tex["pared"], true, 1, 0.0)
		for i in range(1, perfil.size() - 1):
			for q: Vector3 in [perfil[0], perfil[i], perfil[i + 1]]:
				_vertice(s, q, Vector2(q.z if eje_x else q.x, -q.y) * tx, 1.0)


## La esquina de fuera donde se juntan dos taludes (normales n1 y n2), en diagonal como B2W2: un triángulo
## de labio, la pared sobre la diagonal y el pie (o la cuesta baja) en abanico.
static func _esquina_talud(g: Dictionary, ts: Tileset3D, esq: Vector3, n1: Vector3, n2: Vector3, abajo: float, tex: Dictionary, tx: float) -> void:
	var p1 := esq + n1 * LABIO - Vector3(0, LABIO_CAIDA, 0)
	var p2 := esq + n2 * LABIO - Vector3(0, LABIO_CAIDA, 0)
	var ancho := 16.0 * tx
	var sl := _sup(g, tex["cornisa"], true, 1, 0.0, true)
	var fl := _filas(ts, tex["cornisa"])
	_vertice(sl, esq, Vector2(ancho / 2.0, 0.0), 1.0)
	_vertice(sl, p1, Vector2(0.0, fl), 1.0)
	_vertice(sl, p2, Vector2(ancho, fl), 1.0)
	var alta := esq.y - abajo >= PARED_ALTA
	var q1 := p1
	var q2 := p2
	if alta:
		var y_pie := abajo + PIE_ALTO
		var alto := p1.y - y_pie
		var n := maxi(1, roundi(alto / PANO))
		var sp := _sup(g, tex["pared"], true, 1, 0.0, true)
		var fp := _filas(ts, tex["pared"])
		for i in n:
			var y0 := p1.y - alto * i / n
			var y1 := p1.y - alto * (i + 1) / n
			for par: Array in [[p1, y0, 0.0, 0.0], [p2, y0, ancho, 0.0], [p2, y1, ancho, fp], [p1, y0, 0.0, 0.0], [p2, y1, ancho, fp], [p1, y1, 0.0, fp]]:
				var v: Vector3 = par[0]
				_vertice(sp, Vector3(v.x, float(par[1]), v.z), Vector2(float(par[2]), float(par[3])), 1.0)
		q1 = Vector3(p1.x, y_pie, p1.z)
		q2 = Vector3(p2.x, y_pie, p2.z)
	var png: String = tex["pie"] if alta else tex["baja"]
	var sb := _sup(g, png, true, 1, 0.0, true)
	var fb := _filas(ts, png)
	var base := Vector3(esq.x, abajo, esq.z)
	var b1 := base + n1 * PIE_AVANCE
	var bm := base + (n1 + n2) * 11.0
	var b2 := base + n2 * PIE_AVANCE
	for par: Array in [[q1, 0.0, 0.0], [b1, 0.0, fb], [bm, ancho / 2.0, fb], [q1, 0.0, 0.0], [bm, ancho / 2.0, fb], [q2, ancho, 0.0],
			[q2, ancho, 0.0], [bm, ancho / 2.0, fb], [b2, ancho, fb]]:
		_vertice(sb, par[0], Vector2(float(par[1]), float(par[2])), 1.0)


## Una cara de pared vertical de ta-tb (arriba) hasta ba y bb (abajo), con la cornisa de pie en lo alto si cabe.
static func _cara(g: Dictionary, ta: Vector3, tb: Vector3, ba: float, bb: float, eje_x: bool, luz: float, pared: String, cornisa: String, tx: float) -> void:
	if ta.y - ba < 0.01 and tb.y - bb < 0.01:
		return
	if not cornisa.is_empty() and is_equal_approx(ta.y, tb.y) and ta.y - maxf(ba, bb) >= CORNISA:
		var corte := ta.y - CORNISA
		_quad_pared(_sup(g, cornisa, true, 1, 0.0), ta, tb, corte, corte, eje_x, ta.y, tx, luz)
		ta.y = corte
		tb.y = corte
	_quad_pared(_sup(g, pared, true, 1, 0.0), ta, tb, ba, bb, eje_x, NAN, tx, luz)


## Pared de ta-tb (arriba) a las alturas ba y bb (abajo). uv: a lo largo y hacia abajo, en texels;
## `arriba` = la cornisa (v desde su borde de arriba) o NAN (v por la altura del mundo).
static func _quad_pared(s: Dictionary, ta: Vector3, tb: Vector3, ba: float, bb: float, eje_x: bool, arriba: float, tx: float, luz: float) -> void:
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
			_vertice(s, v, Vector2(u, w) * tx, luz)


## El objeto de la casilla: cruz (dos planos cruzados), plano (uno, girado con `giro`) o bloque (una
## caja con `pared` a los lados y `tapa` arriba), centrado y apoyado a la altura `h`.
static func _objeto(g: Dictionary, ts: Tileset3D, id: int, giro: int, c: Vector2i, h: float) -> void:
	var t := ts.tile(id)
	var forma := str(t.get("forma", "cruz"))
	if forma == "modelo":
		return   # un modelo .glb: lo pone la capa (modelos()), no va en la malla
	var cx := (c.x + 0.5) * TILE
	var cz := (c.y + 0.5) * TILE
	if forma == "bloque":
		var alto := float(t.get("alto", TILE))
		var x0 := c.x * TILE
		var z0 := c.y * TILE
		var top := [Vector3(x0, h + alto, z0), Vector3(x0 + TILE, h + alto, z0), Vector3(x0 + TILE, h + alto, z0 + TILE), Vector3(x0, h + alto, z0 + TILE)]
		var tapa := str(t.get("tapa", t.get("sprite", "")))
		_quad_tapa(g, _sup(g, tapa, true, 1, 0.0), top, 0.0, ts.texels)
		var lados := str(t.get("pared", t.get("sprite", "")))
		for l in 4:
			var lado: Array = RejillaTiles3D.LADOS[l]
			var ta: Vector3 = top[lado[1]]
			var tb: Vector3 = top[lado[2]]
			_quad_pared(_sup(g, lados, true, 1, 0.0), ta, tb, h, h, (lado[0] as Vector2i).y != 0, h + alto, ts.texels, LUZ_LADOS[l])
		return
	var spr := str(t.get("sprite", ""))
	var tex := ts.textura(spr)
	var tam := Vector2(tex.get_size()) if tex != null else Vector2(16, 32)
	var ancho := tam.x / ts.texels
	var alto := tam.y / ts.texels
	if t.has("alto"):
		var esc := float(t["alto"]) / alto
		alto *= esc
		ancho *= esc
	var s := _sup(g, spr, false, 1, 0.0)
	var planos := [0] if forma == "plano" else [0, 1]
	for k: int in planos:
		var en_z := (k + giro) % 2 == 1
		var a := Vector3(cx, h, cz) + (Vector3(0, 0, -ancho / 2.0) if en_z else Vector3(-ancho / 2.0, 0, 0))
		var b := Vector3(cx, h, cz) + (Vector3(0, 0, ancho / 2.0) if en_z else Vector3(ancho / 2.0, 0, 0))
		var q := [a + Vector3(0, alto, 0), b + Vector3(0, alto, 0), b, a]
		var uv := [Vector2(0, 0), Vector2(tam.x, 0), tam, Vector2(0, tam.y)]
		for i in [0, 1, 2, 0, 2, 3]:
			_vertice(s, q[i], uv[i], LUZ_TAPA)


## Los objetos con forma «modelo» (un .glb, como los árboles de B2W2 recortados de sus trozos): por cada
## casilla que tenga uno, {"modelo": ruta res://, "posicion": Vector3, "giro": cuartos de vuelta}. El
## modelo se centra en su huella (`huella` casillas desde la casilla hacia el sureste: 2 = el árbol de
## 2 × 2 de B2W2) y se apoya a la altura de la casilla. Lo usan el juego (CapaTiles3D) y el editor.
static func modelos(r: RejillaTiles3D, ts: Tileset3D) -> Array:
	var out := []
	if ts == null:
		return out
	for c: Vector2i in r.celdas:
		var ob := int(r.celdas[c][2])
		var id := ob & 0xffff
		if id <= 0 or not ts.tiene(id):
			continue
		var t := ts.tile(id)
		if str(t.get("forma", "")) != "modelo" or str(t.get("modelo", "")).is_empty():
			continue
		var huella := maxi(1, int(t.get("huella", 1)))
		var e := r.esquinas(c)
		var h := (e[0] + e[1] + e[2] + e[3]) / 4.0
		# `desplazamiento` [x, y, z]: lo que se mueve el modelo desde el centro de su huella (una puerta en su
		# marco, un buzón pegado a la pared).
		var d: Array = t.get("desplazamiento", [0, 0, 0])
		out.append({"modelo": str(t["modelo"]), "giro": (ob >> 16) & 0x3,
				"posicion": Vector3((c.x + huella / 2.0) * TILE + float(d[0]), h + float(d[1]), (c.y + huella / 2.0) * TILE + float(d[2]))})
	return out


## ArrayMesh con una superficie por PNG (en orden de clave) y su material.
static func malla_de(g: Dictionary, ts: Tileset3D) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var claves: Array = g.keys()
	claves.sort()
	for k: String in claves:
		var s: Dictionary = g[k]
		if (s["v"] as Array).is_empty():
			continue
		var tex: Texture2D = ts.textura(s["png"]) if ts != null else null
		var fot := int(s["fotogramas"])
		var tam := Vector2(tex.get_size()) if tex != null else Vector2(16, 16)
		tam.x = maxf(1.0, tam.x / fot)
		var uv := PackedVector2Array()
		for t: Vector2 in s["uv"]:
			uv.append(t / tam)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(s["v"])
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_COLOR] = PackedColorArray(s["col"])
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var mat := MaterialTiles3D.material(tex, bool(s["repetir"]), fot, float(s["fps"]), bool(s.get("solo_h", false)))
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
		mesh.surface_set_name(mesh.get_surface_count() - 1, str(s["png"]))
	return mesh


## Triángulos de una geometría (para las pruebas).
static func triangulos(g: Dictionary) -> int:
	var n := 0
	for k: String in g:
		n += (g[k]["v"] as Array).size() / 3
	return n
