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
	# Texels por unidad: los del tile (un autotile importado de 32 o 48 px por casilla) o los del tileset.
	var tx := float(t.get("texels", ts.texels if ts != null else 1.0))
	var e := r.esquinas(c)
	var x0 := c.x * TILE
	var z0 := c.y * TILE
	var p := [Vector3(x0, e[0], z0), Vector3(x0 + TILE, e[1], z0), Vector3(x0 + TILE, e[2], z0 + TILE), Vector3(x0, e[3], z0 + TILE)]
	var dir_rampa := RejillaTiles3D.rampa(suelo)
	var inclinada := dir_rampa > 0 and r.subida(c) > 0.0
	var fot := maxi(1, int(t.get("fotogramas", 1)))
	var fps := float(t.get("fps", 0.0))
	if inclinada and RejillaTiles3D.escalera(suelo):
		var esc: String = str(t.get("escalon", ts.escalon if ts != null else ""))
		_quad_tapa(g, _sup(g, esc, true, 1, 0.0), p, 0.0, tx, dir_rampa % 2 == 0)
	else:
		_quad_tapa(g, _sup(g, str(t.get("tapa", "")), true, fot, fps), p, 0.0, tx)
	if not inclinada:
		for capa: Variant in t.get("capas", []):
			if capa is Array and (capa as Array).size() >= 2:
				# [png, altura] o [png, altura, fotogramas, fps]: una capa animada (las flores).
				var fc := int(capa[2]) if (capa as Array).size() > 2 else 1
				var vc := float(capa[3]) if (capa as Array).size() > 3 else 0.0
				_quad_tapa(g, _sup(g, str(capa[0]), true, fc, vc), p, float(capa[1]), tx)
		var borde := str(t.get("borde", ""))
		if not borde.is_empty():
			_borde(g, r, ts, c, p, borde, int(t.get("piezas", 47)), tx)
	var pared := str(t.get("pared", ts.pared if ts != null else ""))
	var cornisa := str(t.get("cornisa", ts.cornisa if ts != null else ""))
	# El lado del salto (saliente): su cara propia, sin cornisa.
	var salto := RejillaTiles3D.salto(suelo)
	var cara_salto := str(t.get("salto", ts.salto if ts != null else ""))
	for l in RejillaTiles3D.LADOS.size():
		if salto == l + 1 and not cara_salto.is_empty():
			_pared(g, r, c, l, p, cara_salto, "", tx)
		else:
			_pared(g, r, c, l, p, pared, cornisa, tx)
	var ob := int(dato[2])
	if ob & 0xffff > 0 and ts != null and ts.tiene(ob & 0xffff):
		_objeto(g, ts, ob & 0xffff, (ob >> 16) & 0x3, c, (e[0] + e[1] + e[2] + e[3]) / 4.0, r.huella(ob & 0xffff))
	if r.puentes.has(c):
		_puente(g, r, ts, c)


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


## La pieza de borde del autotile (si alguna vecina es distinta), un poco por encima de la tapa.
static func _borde(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i, p: Array, png: String, piezas: int, tx := 1.0) -> void:
	var m := Autotile3D.mascara_de(c, func(v: Vector2i) -> bool: return r.igual_para_borde(c, v))
	if Autotile3D.reducir(m) == 0xff or (piezas == 16 and m & 0x55 == 0x55):
		return
	var i := Autotile3D.pieza(m, piezas)
	if i < 0:
		return
	var lado := TILE * tx
	var o := Vector2(Autotile3D.celda(i, piezas)) * lado
	var d := 0.001
	var uvs := [o + Vector2(d, d), o + Vector2(lado - d, d), o + Vector2(lado - d, lado - d), o + Vector2(d, lado - d)]
	var s := _sup(g, png, false, 1, 0.0)
	for k in [0, 1, 2, 0, 2, 3]:
		_vertice(s, (p[k] as Vector3) + Vector3(0, ALZA, 0), uvs[k], LUZ_TAPA)


## Pared del lado `l` de `c` si la vecina queda más baja (o es vacío: baja FALDON), con la cornisa arriba.
static func _pared(g: Dictionary, r: RejillaTiles3D, c: Vector2i, l: int, p: Array, pared: String, cornisa: String, tx: float) -> void:
	var lado: Array = RejillaTiles3D.LADOS[l]
	var vecina: Vector2i = c + lado[0]
	var o: Array = RejillaTiles3D.LADOS[(l + 2) % 4]
	var ta: Vector3 = p[lado[1]]
	var tb: Vector3 = p[lado[2]]
	var na: Variant = r.esquina(vecina, o[2])
	var nb: Variant = r.esquina(vecina, o[1])
	var ba := minf(ta.y, float(na) if na != null else ta.y - RejillaTiles3D.FALDON)
	var bb := minf(tb.y, float(nb) if nb != null else tb.y - RejillaTiles3D.FALDON)
	if ta.y - ba < 0.01 and tb.y - bb < 0.01:
		return
	var eje_x: bool = (lado[0] as Vector2i).y != 0
	var luz: float = LUZ_LADOS[l]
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
## Con `huella` (ancho, alto en casillas) el objeto ocupa ese rectángulo desde `c` hacia el este y el sur:
## centrado en él (la cruz o el plano) o una caja de ese tamaño (el bloque: una casa).
static func _objeto(g: Dictionary, ts: Tileset3D, id: int, giro: int, c: Vector2i, h: float, huella := Vector2i.ONE) -> void:
	var t := ts.tile(id)
	var forma := str(t.get("forma", "cruz"))
	var cx := (c.x + huella.x * 0.5) * TILE
	var cz := (c.y + huella.y * 0.5) * TILE
	if forma == "bloque":
		var alto := float(t.get("alto", TILE))
		var x0 := c.x * TILE
		var z0 := c.y * TILE
		var x1 := x0 + TILE * huella.x
		var z1 := z0 + TILE * huella.y
		var top := [Vector3(x0, h + alto, z0), Vector3(x1, h + alto, z0), Vector3(x1, h + alto, z1), Vector3(x0, h + alto, z1)]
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


## El tablero de un puente (RejillaTiles3D.puentes): la tapa del tile a su altura y sus dos cantos a lo
## largo (4 de alto, con la pared del tile), los de los lados que no siguen el eje; por debajo se ve lo de
## la casilla (el río).
static func _puente(g: Dictionary, r: RejillaTiles3D, ts: Tileset3D, c: Vector2i) -> void:
	var pt: Array = r.puentes[c]
	var h := float(pt[0])
	var id := int(pt[1])
	var eje := int(pt[2])
	var t: Dictionary = ts.tile(id) if ts != null else {}
	var tx := float(t.get("texels", ts.texels if ts != null else 1.0))
	var x0 := c.x * TILE
	var z0 := c.y * TILE
	var q := [Vector3(x0, h, z0), Vector3(x0 + TILE, h, z0), Vector3(x0 + TILE, h, z0 + TILE), Vector3(x0, h, z0 + TILE)]
	_quad_tapa(g, _sup(g, str(t.get("tapa", "")), true, 1, 0.0), q, 0.0, tx, eje == 1)
	var canto := str(t.get("pared", ts.pared if ts != null else ""))
	for l in RejillaTiles3D.LADOS.size():
		var lado: Array = RejillaTiles3D.LADOS[l]
		var d: Vector2i = lado[0]
		var a_lo_largo := (eje == 0 and d.y == 0) or (eje == 1 and d.x == 0)
		# Los extremos (siguiendo el eje) no llevan canto si sigue el puente o hay tierra.
		if a_lo_largo:
			continue
		var ta: Vector3 = q[lado[1]]
		var tb: Vector3 = q[lado[2]]
		_quad_pared(_sup(g, canto, true, 1, 0.0), ta, tb, h - 4.0, h - 4.0, d.y != 0, NAN, tx, LUZ_LADOS[l])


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
