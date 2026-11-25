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
				v -= (lados[l]["n"] as Vector3) * LABIO
		poli.append({"v": v, "k": k})
	var luces := [LUZ_TAPA, LUZ_TAPA, LUZ_TAPA, LUZ_TAPA]
	if inclinada and RejillaTiles3D.escalera(suelo):
		var esc: String = str(t.get("escalon", ts.escalon if ts != null else ""))
		_quad_tapa(g, _sup(g, esc, true, 1, 0.0), p, 0.0, tx, dir_rampa % 2 == 0)
	elif inclinada:
		_quad_tapa(g, _sup(g, str(t.get("tapa", "")), true, fot, fps), p, 0.0, tx)
	else:
		_poligono_tapa(_sup(g, str(t.get("tapa", "")), true, fot, fps), poli, luces, 0.0, tx)
	if not inclinada:
		for capa: Variant in t.get("capas", []):
			if capa is Array and (capa as Array).size() >= 2:
				# [png, altura] o [png, altura, fotogramas, fps]: una capa animada (las flores).
				var fc := int(capa[2]) if (capa as Array).size() > 2 else 1
				var vc := float(capa[3]) if (capa as Array).size() > 3 else 0.0
				_poligono_tapa(_sup(g, str(capa[0]), true, fc, vc), poli, luces, float(capa[1]), tx)
		var borde := str(t.get("borde", ""))
		if not borde.is_empty():
			_borde(g, r, ts, c, poli, luces, borde, int(t.get("piezas", 47)))
	_bordes(g, r, ts, c, p, poli, lados, _texturas_borde(ts, t), tx)
	var ob := int(dato[2])
	if ob & 0xffff > 0 and ts != null and ts.tiene(ob & 0xffff):
		_objeto(g, ts, ob & 0xffff, (ob >> 16) & 0x3, c, (e[0] + e[1] + e[2] + e[3]) / 4.0)


## Las texturas del borde de un tile (las suyas o las del tileset): pared, cornisa (el labio), pie (la
## cuesta de roca al pie de las paredes altas) y pared baja (la cuesta de los escalones de 16).
static func _texturas_borde(ts: Tileset3D, t: Dictionary) -> Dictionary:
	var pared := str(t.get("pared", ts.pared if ts != null else ""))
	var pie := str(t.get("pie", ts.pie if ts != null else ""))
	var baja := str(t.get("pared_baja", ts.pared_baja if ts != null else ""))
	return {"pared": pared, "cornisa": str(t.get("cornisa", ts.cornisa if ts != null else "")),
			"pie": pie if not pie.is_empty() else pared, "baja": baja if not baja.is_empty() else pared}


## El lado `l` de la casilla `c`: {"n" normal hacia fuera, "eje_x", "ya"/"yb" alturas de sus dos esquinas,
## "ba"/"bb" alturas de abajo, "modo"}. El modo solo depende de la rejilla: el juego y el editor deciden igual.
static func _lado(r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, l: int) -> Dictionary:
	var lado: Array = RejillaTiles3D.LADOS[l]
	var dir: Vector2i = lado[0]
	var pie: Vector2i = c + dir
	var e := r.esquinas(c)
	var ya: float = e[lado[1]]
	var yb: float = e[lado[2]]
	var o: Array = RejillaTiles3D.LADOS[(l + 2) % 4]
	var na: Variant = r.esquina(pie, o[2])
	var nb: Variant = r.esquina(pie, o[1])
	var ba := minf(ya, float(na) if na != null else ya - RejillaTiles3D.FALDON)
	var bb := minf(yb, float(nb) if nb != null else yb - RejillaTiles3D.FALDON)
	var d := {"n": Vector3(dir.x, 0, dir.y), "eje_x": dir.y != 0, "ya": ya, "yb": yb, "ba": ba, "bb": bb, "modo": SIN_BORDE}
	if ya - ba < 0.01 and yb - bb < 0.01:
		return d
	d["modo"] = VERTICAL
	if ts == null:
		return d
	var suelo := int(r.celdas[c][1])
	var t := ts.tile(RejillaTiles3D.id_de(suelo))
	var cornisa := str(t.get("cornisa", ts.cornisa))
	if cornisa.is_empty() or RejillaTiles3D.rampa(suelo) != 0 or bool(t.get("esquinas_rectas", false)) \
			or ts.clase(RejillaTiles3D.id_de(suelo)) == Tileset3D.CLASE_AGUA or not is_equal_approx(ya, yb):
		return d
	var caida := ya - maxf(ba, bb)
	var llano := is_equal_approx(ba, bb)
	var hay_pie := r.celdas.has(pie)
	var pie_agua := hay_pie and ts.clase(r.suelo_en(pie)) == Tileset3D.CLASE_AGUA
	if pie_agua and llano and caida >= LABIO_CAIDA and caida <= LABIO + 0.01:
		d["modo"] = AGUA
	elif hay_pie and llano and caida >= PIE_ALTO and not pie_agua and r.bloquea(pie) \
			and RejillaTiles3D.rampa(int(r.celdas[pie][1])) == 0 and not _rectas(r, pie):
		d["modo"] = FUERA
	elif caida >= LABIO:
		d["modo"] = DENTRO
	return d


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
		match int(d["modo"]):
			VERTICAL:
				_cara(g, a, b, d["ba"], d["bb"], eje_x, 1.0, tex["pared"], tex["cornisa"], tx)
			AGUA:
				var caida: float = a.y - float(d["ba"])
				_tira(g, ts, tex["cornisa"], a, b, a + n * LABIO - Vector3(0, caida, 0), b + n * LABIO - Vector3(0, caida, 0), eje_x, tx)
			DENTRO:
				var ta: Vector3 = poli[l]["v"]
				var tb: Vector3 = poli[(l + 1) % 4]["v"]
				var ea := a - Vector3(0, minf(LABIO_CAIDA, a.y - float(d["ba"])), 0)
				var eb := b - Vector3(0, minf(LABIO_CAIDA, b.y - float(d["bb"])), 0)
				_tira(g, ts, tex["cornisa"], ta, tb, ea, eb, eje_x, tx)
				_muro(g, ts, tex, ea, eb, d["ba"], d["bb"], eje_x, tx)
				# Donde el labio acaba sin doblar la esquina, su costado (un triángulo) se cierra.
				for punta: Array in [[a, ta, ea, (l + 3) % 4], [b, tb, eb, (l + 1) % 4]]:
					var la := int(punta[3])
					if int(lados[la]["modo"]) == DENTRO or _sigue(r, ts, c, l, la, DENTRO, a.y, d["ba"]):
						continue
					var s := _sup(g, tex["pared"], true, 1, 0.0)
					for q: Vector3 in [punta[0], punta[1], punta[2]]:
						_vertice(s, q, Vector2(q.z if eje_x else q.x, -q.y) * tx, 1.0)
			FUERA:
				_talud(g, r, ts, c, l, a, b, d, lados, tex, tx)
	for k in 4:
		var d1: Dictionary = lados[(k + 3) % 4]
		var d2: Dictionary = lados[k]
		var esq: Vector3 = p[k]
		if int(d1["modo"]) == FUERA and int(d2["modo"]) == FUERA and is_equal_approx(float(d1["bb"]), float(d2["ba"])):
			_esquina_talud(g, ts, esq, d1["n"], d2["n"], d2["ba"], tex, tx)
		elif int(d1["modo"]) == AGUA and int(d2["modo"]) == AGUA:
			var caida: float = esq.y - float(d2["ba"])
			var filas := _filas(ts, tex["cornisa"])
			var s := _sup(g, tex["cornisa"], true, 1, 0.0, true)
			_vertice(s, esq, Vector2(8.0 * tx, 0.0), 1.0)
			_vertice(s, esq + (d1["n"] as Vector3) * LABIO - Vector3(0, caida, 0), Vector2(0.0, filas), 1.0)
			_vertice(s, esq + (d2["n"] as Vector3) * LABIO - Vector3(0, caida, 0), Vector2(16.0 * tx, filas), 1.0)


## ¿Sigue el borde del lado `l` de `c` en la casilla de al lado (la del lado `la`), con el mismo modo y las
## mismas alturas? Entonces no hace falta cerrar el costado.
static func _sigue(r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, l: int, la: int, modo: int, arriba: float, abajo: float) -> bool:
	var vecina: Vector2i = c + (RejillaTiles3D.LADOS[la][0] as Vector2i)
	if not r.celdas.has(vecina):
		return false
	var d := _lado(r, ts, vecina, l)
	return int(d["modo"]) == modo and is_equal_approx(float(d["ya"]), arriba) and is_equal_approx(float(d["ba"]), abajo) \
			and is_equal_approx(float(d["yb"]), arriba)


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
		out.append({"modelo": str(t["modelo"]), "giro": (ob >> 16) & 0x3,
				"posicion": Vector3((c.x + huella / 2.0) * TILE, h, (c.y + huella / 2.0) * TILE)})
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
