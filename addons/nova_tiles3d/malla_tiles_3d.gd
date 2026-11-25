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
## Luz de las caras (color de vértice): tapas, y paredes que miran al norte, este, sur y oeste (la cámara
## de B2W2 mira hacia el norte: las del sur se ven de frente).
const LUZ_TAPA := 1.0
const LUZ_LADOS := [0.62, 0.78, 0.9, 0.78]
## Sombra horneada (color de vértice), como B2W2: el suelo junto al pie de una pared más alta y el pie de
## las paredes salen más oscuros.
const LUZ_RINCON := 0.78
const LUZ_PIE := 0.72
## La sombra bajo los árboles (objetos en cruz que bloquean): las esquinas de su casilla.
const LUZ_ARBOL := 0.8
## Corte a 45° de las esquinas de fuera de los acantilados y de las orillas (unidades): B2W2 no tiene
## esquinas en ángulo recto.
const CHAFLAN := 6.0
## Talud de los acantilados, como B2W2: sus paredes no son verticales. Desde el canto, la cornisa (el labio
## de hierba) avanza TALUD_LABIO y baja TALUD_CAIDA; luego la pared baja hasta el suelo avanzando hasta
## TALUD (una casilla). Ocupa la casilla del pie, así que solo sale si esa casilla bloquea (en B2W2 la del
## pie de un acantilado nunca se pisa) y el desnivel es de 16 o más.
const TALUD := 16.0
const TALUD_LABIO := 8.0
const TALUD_CAIDA := 4.0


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
	# Las esquinas de fuera de una meseta (o del suelo junto al agua) van achaflanadas: el contorno de la
	# tapa es un polígono con dos puntos donde había una esquina; cada punto lleva la esquina de la que
	# sale (para la luz) y su posición.
	var chaflanes: Array = []
	for k in 4:
		chaflanes.append(not inclinada and _chaflan(r, c, k))
	var poli := _contorno(p, chaflanes)
	var luces := _luces(r, c)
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
	var pared := str(t.get("pared", ts.pared if ts != null else ""))
	var cornisa := str(t.get("cornisa", ts.cornisa if ts != null else ""))
	_paredes(g, r, c, poli, pared, cornisa, tx)
	for k in 4:
		if chaflanes[k]:
			_pared_chaflan(g, r, ts, c, k, poli, pared, cornisa, tx)
		elif not inclinada:
			_rincon(g, r, ts, c, k, p, tx)
	var ob := int(dato[2])
	if ob & 0xffff > 0 and ts != null and ts.tiene(ob & 0xffff):
		_objeto(g, ts, ob & 0xffff, (ob >> 16) & 0x3, c, (e[0] + e[1] + e[2] + e[3]) / 4.0)


## ¿Va achaflanada la esquina `k` (0 NO, 1 NE, 2 SE, 3 SO) de `c`? Si la casilla y las tres vecinas de esa
## esquina (los dos lados y la diagonal) existen sin rampa y las tres quedan al menos 8 más bajas: es la
## esquina de fuera de una meseta o de una orilla.
static func _chaflan(r: RejillaTiles3D, c: Vector2i, k: int) -> bool:
	if RejillaTiles3D.rampa(int(r.celdas[c][1])) != 0 or _rectas(r, c):
		return false
	var d1: Vector2i = RejillaTiles3D.LADOS[(k + 3) % 4][0]
	var d2: Vector2i = RejillaTiles3D.LADOS[k][0]
	var h := r.altura_real(c)
	for v: Vector2i in [c + d1, c + d2, c + d1 + d2]:
		if not r.celdas.has(v) or RejillaTiles3D.rampa(int(r.celdas[v][1])) != 0:
			return false
		if h - r.altura_real(v) < RejillaTiles3D.DESNIVEL_MAX:
			return false
	return true


## El rincón de la esquina `k` de una casilla baja rodeada por las tres vecinas de esa esquina más altas
## (a la misma altura, sin rampas): el rincón de un lago o el pie de un acantilado en «L». Como B2W2, no
## queda en ángulo recto: un triángulo de la tapa de la vecina en diagonal, a su altura, tapa la esquina, con
## su cara inclinada (y su cornisa) bajando hasta la casilla. Es el chaflán visto desde abajo.
static func _rincon(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, k: int, p: Array, tx: float) -> void:
	var d1: Vector2i = RejillaTiles3D.LADOS[(k + 3) % 4][0]
	var d2: Vector2i = RejillaTiles3D.LADOS[k][0]
	var vs: Array = [c + d1, c + d2, c + d1 + d2]
	var h := r.altura_real(c)
	var arriba := NAN
	for v: Vector2i in vs:
		if not r.celdas.has(v) or RejillaTiles3D.rampa(int(r.celdas[v][1])) != 0 or _rectas(r, v):
			return
		# Las tres de la misma familia (`une`): no se mezclan la orilla y un puente en un rincón.
		if r.tileset != null and not r.tileset.une(r.suelo_en(v), r.suelo_en(vs[2])):
			return
		var hv := r.altura_real(v)
		if hv - h < RejillaTiles3D.DESNIVEL_MAX or (not is_nan(arriba) and not is_equal_approx(hv, arriba)):
			return
		arriba = hv
	var esq: Vector3 = p[k]
	var ant: Vector3 = p[(k + 3) % 4]
	var sig: Vector3 = p[(k + 1) % 4]
	var a := esq + (ant - esq).normalized() * CHAFLAN
	var b := esq + (sig - esq).normalized() * CHAFLAN
	var diag: Vector2i = vs[2]
	var tv := ts.tile(RejillaTiles3D.id_de(int(r.celdas[diag][1]))) if ts != null else {}
	var png := str(tv.get("tapa", ""))
	if not png.is_empty():
		var st := _sup(g, png, true, maxi(1, int(tv.get("fotogramas", 1))), float(tv.get("fps", 0.0)))
		for v: Vector3 in [Vector3(a.x, arriba, a.z), Vector3(esq.x, arriba, esq.z), Vector3(b.x, arriba, b.z)]:
			_vertice(st, v, Vector2(v.x, v.z) * tx, LUZ_TAPA)
	# La cara inclinada, de b a a (mira hacia dentro de la casilla), con la pared y la cornisa de la vecina.
	var pared := str(tv.get("pared", ts.pared if ts != null else ""))
	var cornisa := str(tv.get("cornisa", ts.cornisa if ts != null else ""))
	var luz := (float(LUZ_LADOS[(k + 1) % 4]) + float(LUZ_LADOS[(k + 2) % 4])) / 2.0
	_cara(g, Vector3(b.x, arriba, b.z), Vector3(a.x, arriba, a.z), h, h, true, luz, pared, cornisa, tx)


## El contorno de la tapa: [{"v": Vector3, "k": esquina, "de": -1 corte hacia la anterior / 0 la esquina /
## 1 corte hacia la siguiente}], en el orden NO, NE, SE, SO.
static func _contorno(p: Array, chaflanes: Array) -> Array:
	var out := []
	for k in 4:
		var v: Vector3 = p[k]
		if not chaflanes[k]:
			out.append({"v": v, "k": k, "de": 0})
			continue
		var ant: Vector3 = p[(k + 3) % 4]
		var sig: Vector3 = p[(k + 1) % 4]
		out.append({"v": v + (ant - v).normalized() * CHAFLAN, "k": k, "de": -1})
		out.append({"v": v + (sig - v).normalized() * CHAFLAN, "k": k, "de": 1})
	return out


## El punto del contorno en la esquina `k` para la pared que empieza (`inicio`) o acaba ahí.
static func _punto(poli: Array, k: int, inicio: bool) -> Vector3:
	for q: Dictionary in poli:
		if int(q["k"]) != k:
			continue
		if int(q["de"]) == 0 or (inicio and int(q["de"]) == 1) or (not inicio and int(q["de"]) == -1):
			return q["v"]
	return Vector3.ZERO


## La luz de cada esquina de la tapa: más oscura si alguna de las casillas que tocan esa esquina queda
## más alta (el rincón al pie de una pared).
static func _luces(r: RejillaTiles3D, c: Vector2i) -> Array:
	var out := []
	var h := r.altura_real(c)
	for k in 4:
		var d1: Vector2i = RejillaTiles3D.LADOS[(k + 3) % 4][0]
		var d2: Vector2i = RejillaTiles3D.LADOS[k][0]
		var luz := LUZ_TAPA
		for v: Vector2i in [c + d1, c + d2, c + d1 + d2]:
			if r.celdas.has(v) and r.altura_real(v) - h >= RejillaTiles3D.DESNIVEL_MAX and RejillaTiles3D.rampa(int(r.celdas[v][1])) == 0:
				luz = LUZ_RINCON
		for v: Vector2i in [c, c + d1, c + d2, c + d1 + d2]:
			if _arbol(r, v) and is_equal_approx(r.altura_real(v), h):
				luz = minf(luz, LUZ_ARBOL)
		out.append(luz)
	return out


## La superficie de un PNG (se crea al usarla).
static func _sup(g: Dictionary, png: String, repetir: bool, fotogramas: int, fps: float) -> Dictionary:
	var clave := "%s|%s|%d|%s" % [png, "r" if repetir else "c", fotogramas, fps]
	if not g.has(clave):
		g[clave] = {"png": png, "repetir": repetir, "fotogramas": fotogramas, "fps": fps, "v": [], "uv": [], "col": []}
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


## Las paredes de la casilla, por las aristas de su contorno (los cuatro lados y los chaflanes): vertical
## con su cornisa, o en talud (TALUD) si la casilla del pie bloquea. En las esquinas, los taludes de dos
## aristas seguidas se juntan a inglete.
static func _paredes(g: Dictionary, r: RejillaTiles3D, c: Vector2i, poli: Array, pared: String, cornisa: String, tx: float) -> void:
	var n := poli.size()
	var aristas: Array = []
	for i in n:
		var qa: Dictionary = poli[i]
		var qb: Dictionary = poli[(i + 1) % n]
		var a: Vector3 = qa["v"]
		var b: Vector3 = qb["v"]
		var e := {"a": a, "b": b, "talud": 0.0, "lado": -1}
		var pie: Vector2i
		if int(qa["k"]) == int(qb["k"]):
			# El chaflán de la esquina k: baja hasta la más alta de las tres vecinas de esa esquina.
			var k := int(qa["k"])
			var d1: Vector2i = RejillaTiles3D.LADOS[(k + 3) % 4][0]
			var d2: Vector2i = RejillaTiles3D.LADOS[k][0]
			pie = c + d1 + d2
			var abajo := maxf(r.altura_real(c + d1), maxf(r.altura_real(c + d2), r.altura_real(pie)))
			e["ba"] = abajo
			e["bb"] = abajo
			e["n"] = (Vector3(d1.x, 0, d1.y) + Vector3(d2.x, 0, d2.y)).normalized()
			e["luz"] = (float(LUZ_LADOS[(k + 3) % 4]) + float(LUZ_LADOS[k])) / 2.0
			e["eje_x"] = true
		else:
			var l := int(qa["k"])
			var lado: Array = RejillaTiles3D.LADOS[l]
			e["lado"] = l
			pie = c + lado[0]
			var o: Array = RejillaTiles3D.LADOS[(l + 2) % 4]
			var na: Variant = r.esquina(pie, o[2])
			var nb: Variant = r.esquina(pie, o[1])
			e["ba"] = minf(a.y, float(na) if na != null else a.y - RejillaTiles3D.FALDON)
			e["bb"] = minf(b.y, float(nb) if nb != null else b.y - RejillaTiles3D.FALDON)
			e["n"] = Vector3((lado[0] as Vector2i).x, 0, (lado[0] as Vector2i).y)
			e["luz"] = LUZ_LADOS[l]
			e["eje_x"] = (lado[0] as Vector2i).y != 0
		e["hay"] = a.y - float(e["ba"]) > 0.01 or b.y - float(e["bb"]) > 0.01
		if e["hay"] and is_equal_approx(a.y, b.y) and is_equal_approx(float(e["ba"]), float(e["bb"])) \
				and a.y - float(e["ba"]) >= TALUD and r.celdas.has(pie) and r.bloquea(pie):
			e["talud"] = TALUD
		aristas.append(e)
	for i in n:
		var e: Dictionary = aristas[i]
		if not e["hay"]:
			continue
		if float(e["talud"]) <= 0.0:
			_cara(g, e["a"], e["b"], e["ba"], e["bb"], e["eje_x"], e["luz"], pared, cornisa, tx)
			continue
		var ant: Dictionary = aristas[(i - 1 + n) % n]
		var sig: Dictionary = aristas[(i + 1) % n]
		var oa := _inglete(e, ant)
		var ob := _inglete(e, sig)
		_cara_talud(g, e["a"], e["b"], oa, ob, e["ba"], e["eje_x"], e["luz"], pared, cornisa, tx)
		# Donde el talud acaba (la pared sigue vertical, o no sigue), su costado se cierra.
		var l := int(e["lado"])
		if l < 0:
			continue
		for punta: Array in [[ant, e["a"], oa, (l + 3) % 4], [sig, e["b"], ob, (l + 1) % 4]]:
			var otra: Dictionary = punta[0]
			if float(otra["talud"]) > 0.0:
				continue
			# Si la arista de al lado es otro lado de la casilla (esquina sin chaflán), el talud puede seguir
			# en la casilla vecina a lo largo de la pared.
			if int(otra["lado"]) >= 0 and _talud_lado(r, c + (RejillaTiles3D.LADOS[int(punta[3])][0] as Vector2i), l):
				continue
			_costado_talud(g, punta[1], punta[2], e["ba"], e["eje_x"], float(e["luz"]) * 0.9, pared, not cornisa.is_empty(), tx)


## ¿Va en talud la pared del lado `l` de la casilla `c`? (lo mismo que decide _paredes para ese lado).
static func _talud_lado(r: RejillaTiles3D, c: Vector2i, l: int) -> bool:
	if not r.celdas.has(c):
		return false
	var lado: Array = RejillaTiles3D.LADOS[l]
	var pie: Vector2i = c + lado[0]
	if not r.celdas.has(pie) or not r.bloquea(pie):
		return false
	var e := r.esquinas(c)
	var a: float = e[lado[1]]
	var b: float = e[lado[2]]
	var o: Array = RejillaTiles3D.LADOS[(l + 2) % 4]
	var na := minf(a, float(r.esquina(pie, o[2])))
	var nb := minf(b, float(r.esquina(pie, o[1])))
	return is_equal_approx(a, b) and is_equal_approx(na, nb) and a - na >= TALUD


## El costado de un talud en su punta `v` (arriba): el perfil del labio y de la pared hasta `abajo`.
static func _costado_talud(g: Dictionary, v: Vector3, o: Vector3, abajo: float, eje_x: bool, luz: float, pared: String, con_labio: bool, tx: float) -> void:
	var pie_dentro := Vector3(v.x, abajo, v.z)
	var pie_fuera := Vector3(v.x + o.x, abajo, v.z + o.z)
	var perfil: Array = [v]
	if con_labio:
		var f := TALUD_LABIO / TALUD
		perfil.append(Vector3(v.x + o.x * f, v.y - TALUD_CAIDA, v.z + o.z * f))
	perfil.append(pie_fuera)
	perfil.append(pie_dentro)
	var s := _sup(g, pared, true, 1, 0.0)
	for i in range(1, perfil.size() - 1):
		for q: Vector3 in [perfil[0], perfil[i], perfil[i + 1]]:
			# El costado mira a lo largo de la pared: su textura va por el otro eje.
			_vertice(s, q, Vector2(q.z if eje_x else q.x, -q.y) * tx, luz)


## Lo que avanza el pie del talud de la arista `e` en el vértice que comparte con `otra`: a lo largo de su
## normal, o a inglete si la otra también va en talud (los dos planos se cortan ahí).
static func _inglete(e: Dictionary, otra: Dictionary) -> Vector3:
	var n1: Vector3 = e["n"]
	if float(otra["talud"]) <= 0.0:
		return n1 * float(e["talud"])
	var n2: Vector3 = otra["n"]
	return (n1 + n2) * (float(e["talud"]) / (1.0 + n1.dot(n2)))


## Una cara en talud desde a-b (arriba): el labio (cornisa) avanza la mitad y baja TALUD_CAIDA; la pared
## sigue hasta `abajo` en a + oa y b + ob.
static func _cara_talud(g: Dictionary, a: Vector3, b: Vector3, oa: Vector3, ob: Vector3, abajo: float, eje_x: bool, luz: float, pared: String, cornisa: String, tx: float) -> void:
	var a2 := Vector3(a.x + oa.x, abajo, a.z + oa.z)
	var b2 := Vector3(b.x + ob.x, abajo, b.z + ob.z)
	if not cornisa.is_empty():
		var f := TALUD_LABIO / TALUD
		var a1 := Vector3(a.x + oa.x * f, a.y - TALUD_CAIDA, a.z + oa.z * f)
		var b1 := Vector3(b.x + ob.x * f, b.y - TALUD_CAIDA, b.z + ob.z * f)
		var sc := _sup(g, cornisa, true, 1, 0.0)
		for par: Array in [[a, 0.0], [b, 0.0], [b1, CORNISA], [a, 0.0], [b1, CORNISA], [a1, CORNISA]]:
			var v: Vector3 = par[0]
			_vertice(sc, v, Vector2(v.x if eje_x else v.z, float(par[1])) * tx, LUZ_TAPA)
		a = a1
		b = b1
	var sp := _sup(g, pared, true, 1, 0.0)
	for par: Array in [[a, 1.0], [b, 1.0], [b2, LUZ_PIE], [a, 1.0], [b2, LUZ_PIE], [a2, LUZ_PIE]]:
		var v: Vector3 = par[0]
		_vertice(sp, v, Vector2(v.x if eje_x else v.z, -v.y) * tx, luz * float(par[1]))


## Pared del lado `l` de `c` (de `ta` a `tb`, arriba) si la vecina queda más baja (o es vacío: baja
## FALDON), con la cornisa arriba.
static func _pared(g: Dictionary, r: RejillaTiles3D, c: Vector2i, l: int, ta: Vector3, tb: Vector3, pared: String, cornisa: String, tx: float) -> void:
	var lado: Array = RejillaTiles3D.LADOS[l]
	var vecina: Vector2i = c + lado[0]
	var o: Array = RejillaTiles3D.LADOS[(l + 2) % 4]
	var na: Variant = r.esquina(vecina, o[2])
	var nb: Variant = r.esquina(vecina, o[1])
	var ba := minf(ta.y, float(na) if na != null else ta.y - RejillaTiles3D.FALDON)
	var bb := minf(tb.y, float(nb) if nb != null else tb.y - RejillaTiles3D.FALDON)
	_cara(g, ta, tb, ba, bb, (lado[0] as Vector2i).y != 0, LUZ_LADOS[l], pared, cornisa, tx)


## Una cara de pared de ta-tb (arriba) hasta ba y bb (abajo), con la cornisa en lo alto si cabe.
static func _cara(g: Dictionary, ta: Vector3, tb: Vector3, ba: float, bb: float, eje_x: bool, luz: float, pared: String, cornisa: String, tx: float) -> void:
	if ta.y - ba < 0.01 and tb.y - bb < 0.01:
		return
	if not cornisa.is_empty() and is_equal_approx(ta.y, tb.y) and ta.y - maxf(ba, bb) >= CORNISA:
		var corte := ta.y - CORNISA
		_quad_pared(_sup(g, cornisa, true, 1, 0.0), ta, tb, corte, corte, eje_x, ta.y, tx, luz)
		ta.y = corte
		tb.y = corte
	_quad_pared(_sup(g, pared, true, 1, 0.0), ta, tb, ba, bb, eje_x, NAN, tx, luz)


## La cara a 45° del chaflán de la esquina `k` y el suelo que deja al descubierto abajo (con la tapa de la
## vecina en diagonal, a su altura).
static func _pared_chaflan(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, k: int, poli: Array, pared: String, cornisa: String, tx: float) -> void:
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	var esq := Vector3.ZERO
	for q: Dictionary in poli:
		if int(q["k"]) == k:
			if int(q["de"]) == -1:
				a = q["v"]
			else:
				b = q["v"]
	var d1: Vector2i = RejillaTiles3D.LADOS[(k + 3) % 4][0]
	var d2: Vector2i = RejillaTiles3D.LADOS[k][0]
	var diag := c + d1 + d2
	var abajo := maxf(r.altura_real(c + d1), maxf(r.altura_real(c + d2), r.altura_real(diag)))
	# Luz entre la de los dos lados que junta.
	var luz := (float(LUZ_LADOS[(k + 3) % 4]) + float(LUZ_LADOS[k])) / 2.0
	# uv a lo largo: la diagonal se mide en x (vale para las dos direcciones; la textura se repite).
	# (la cara del corte la pone _paredes)
	# El suelo del rincón cortado, con la tapa de la vecina en diagonal (o la de un lado).
	var vecina := diag
	var tv := ts.tile(RejillaTiles3D.id_de(r.suelo_en(vecina))) if ts != null else {}
	var png := str(tv.get("tapa", ""))
	if png.is_empty():
		return
	var x := float(c.x + (1 if k in [1, 2] else 0)) * TILE
	var z := float(c.y + (1 if k in [2, 3] else 0)) * TILE
	esq = Vector3(x, abajo, z)
	var s := _sup(g, png, true, maxi(1, int(tv.get("fotogramas", 1))), float(tv.get("fps", 0.0)))
	for v: Vector3 in [Vector3(a.x, abajo, a.z), esq, Vector3(b.x, abajo, b.z)]:
		_vertice(s, v, Vector2(v.x, v.z) * tx, LUZ_RINCON)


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
	var abajo := minf(ba, bb)
	var alto := maxf(ta.y, tb.y) - abajo
	for t: Array in tris:
		for v: Vector3 in t:
			var u := v.x if eje_x else v.z
			var w := (arriba - v.y) if not is_nan(arriba) else -v.y
			# El pie de la pared más oscuro (en las paredes altas; la cornisa sola no).
			var f := clampf((v.y - abajo) / maxf(alto, 0.01), 0.0, 1.0) if is_nan(arriba) and alto > CORNISA else 1.0
			_vertice(s, v, Vector2(u, w) * tx, luz * lerpf(LUZ_PIE, 1.0, f))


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
		var mat := MaterialTiles3D.material(tex, bool(s["repetir"]), fot, float(s["fps"]))
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
		mesh.surface_set_name(mesh.get_surface_count() - 1, str(s["png"]))
	return mesh


## Triángulos de una geometría (para las pruebas).
static func triangulos(g: Dictionary) -> int:
	var n := 0
	for k: String in g:
		n += (g[k]["v"] as Array).size() / 3
	return n
