class_name RecorteTrozosBW2
extends RefCounted
## Quitar lo que viene dentro de los trozos de B2W2 (árboles, setos, flores, farolas que no son props):
## en B2W2 la vegetación y muchos adornos van horneados en el modelo de cada trozo, así que para
## borrarlos se recorta su malla. El editor de mapas 3D de Nova apunta las casillas recortadas
## (`recortes` de TerrenoEditableBW2, pincel «Recortar»); al cargar, Mapa3DBW2 quita de las mallas de
## los trozos lo que sobresale del suelo en esas casillas.
##
## Cada triángulo que toca una casilla recortada se corta por la rejilla de casillas (Sutherland-Hodgman,
## interpolando posición, normal, color y UV: lo que queda se ve igual) y se quitan los trozos que caen
## en una casilla recortada con su centro más de UMBRAL por encima del suelo del trozo (la altura de su
## terreno de B2W2). El suelo se queda; los planos verticales de un árbol y sus capas, no.
##
## El editor de Nova tiene una copia exacta de este archivo (main/Tool/editor_mapas/tres_d/nucleo/
## recorte_trozos_3d.gd, solo cambia class_name): si cambia uno, cambia el otro
## (tests/test_terreno_editable_3d.gd los compara).

const TILE := 16.0
## Lo que tiene que sobresalir del suelo el centro de un trozo de triángulo para quitarlo.
const UMBRAL := 1.0
const EPS := 0.01
## Atributos que se conservan (en este orden dentro de cada vértice, tras la posición del mundo).
const ATRIBUTOS := [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]


## La malla `mesh` (con `xf` = su transformación hasta la raíz del mapa) sin lo que sobresale del suelo en
## las casillas de `recortes` ({Vector2i: true}); `altura` da la altura del suelo bajo un punto del mundo
## (null fuera de los trozos). Devuelve null si ningún triángulo toca una casilla recortada.
static func recortar(mesh: Mesh, xf: Transform3D, recortes: Dictionary, altura: Callable) -> ArrayMesh:
	if mesh == null or recortes.is_empty():
		return null
	var out := ArrayMesh.new()
	var tocada := false
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var mat := mesh.surface_get_material(s)
		if mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			out.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arrays)
			out.surface_set_material(out.get_surface_count() - 1, mat)
			continue
		var r := _recortar_superficie(arrays, xf, recortes, altura)
		if r.is_empty():
			# Sin tocar: la superficie tal cual.
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			out.surface_set_material(out.get_surface_count() - 1, mat)
			continue
		tocada = true
		if (r[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
			continue
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r)
		out.surface_set_material(out.get_surface_count() - 1, mat)
	return out if tocada else null


## Las arrays de la superficie recortada (sin índices), o [] si ningún triángulo toca una casilla recortada.
static func _recortar_superficie(arrays: Array, xf: Transform3D, recortes: Dictionary, altura: Callable) -> Array:
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var n := indices.size() if not indices.is_empty() else verts.size()
	var mundo := PackedVector3Array()
	mundo.resize(verts.size())
	for i in verts.size():
		mundo[i] = xf * verts[i]
	# ¿Algún triángulo toca una casilla recortada?
	var toca := PackedByteArray()
	toca.resize(n / 3)
	var alguno := false
	for t in n / 3:
		var a := _idx(indices, t * 3)
		var b := _idx(indices, t * 3 + 1)
		var c := _idx(indices, t * 3 + 2)
		var rango := _rango(mundo[a], mundo[b], mundo[c])
		for z in range(rango.position.y, rango.end.y + 1):
			for x in range(rango.position.x, rango.end.x + 1):
				if recortes.has(Vector2i(x, z)):
					toca[t] = 1
					alguno = true
	if not alguno:
		return []
	var salida := {}
	for k: int in ATRIBUTOS:
		if arrays[k] != null:
			salida[k] = []
	for t in n / 3:
		var ids := [_idx(indices, t * 3), _idx(indices, t * 3 + 1), _idx(indices, t * 3 + 2)]
		var tri: Array = []
		for i: int in ids:
			tri.append(_vertice(arrays, salida, mundo, i))
		if toca[t] == 0:
			_emitir(salida, tri)
			continue
		var rango := _rango(tri[0][0], tri[1][0], tri[2][0])
		for z in range(rango.position.y, rango.end.y + 1):
			for x in range(rango.position.x, rango.end.x + 1):
				var poli := _cortar(tri, x * TILE, z * TILE)
				if poli.size() < 3:
					continue
				var celda := Vector2i(x, z)
				if recortes.has(celda) and _sobresale(poli, altura):
					continue
				for i in range(1, poli.size() - 1):
					_emitir(salida, [poli[0], poli[i], poli[i + 1]])
	var r := []
	r.resize(Mesh.ARRAY_MAX)
	for k: int in salida:
		r[k] = _empaquetar(k, salida[k])
	if r[Mesh.ARRAY_VERTEX] == null:
		r[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	return r


static func _idx(indices: PackedInt32Array, i: int) -> int:
	return indices[i] if not indices.is_empty() else i


## Casillas (columnas x, filas z) que ocupa el triángulo en planta; un borde justo en la rejilla cuenta
## para una sola casilla (así un plano vertical sobre la línea no sale dos veces).
static func _rango(a: Vector3, b: Vector3, c: Vector3) -> Rect2i:
	var x0 := floori((minf(a.x, minf(b.x, c.x)) + EPS) / TILE)
	var x1 := floori((maxf(a.x, maxf(b.x, c.x)) - EPS) / TILE)
	var z0 := floori((minf(a.z, minf(b.z, c.z)) + EPS) / TILE)
	var z1 := floori((maxf(a.z, maxf(b.z, c.z)) - EPS) / TILE)
	return Rect2i(x0, z0, maxi(0, x1 - x0), maxi(0, z1 - z0))


## Un vértice: [posición del mundo, atributo por atributo de ATRIBUTOS presentes].
static func _vertice(arrays: Array, salida: Dictionary, mundo: PackedVector3Array, i: int) -> Array:
	var v: Array = [mundo[i]]
	for k: int in ATRIBUTOS:
		if salida.has(k):
			v.append(arrays[k][i])
	return v


static func _emitir(salida: Dictionary, tri: Array) -> void:
	for v: Array in tri:
		var j := 1
		for k: int in ATRIBUTOS:
			if salida.has(k):
				(salida[k] as Array).append(v[j])
				j += 1


static func _empaquetar(k: int, lista: Array) -> Variant:
	match k:
		Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL:
			return PackedVector3Array(lista)
		Mesh.ARRAY_COLOR:
			return PackedColorArray(lista)
		_:
			return PackedVector2Array(lista)


## El polígono `poli` cortado por el cuadrado de la casilla [x0, x0 + TILE] × [z0, z0 + TILE] (en planta).
static func _cortar(poli: Array, x0: float, z0: float) -> Array:
	var p := poli
	p = _semiplano(p, 0, x0, 1.0)
	p = _semiplano(p, 0, x0 + TILE, -1.0)
	p = _semiplano(p, 2, z0, 1.0)
	p = _semiplano(p, 2, z0 + TILE, -1.0)
	return p


## Sutherland-Hodgman contra el semiplano signo · (eje − valor) ≥ 0.
static func _semiplano(poli: Array, eje: int, valor: float, signo: float) -> Array:
	var out: Array = []
	var n := poli.size()
	for i in n:
		var a: Array = poli[i]
		var b: Array = poli[(i + 1) % n]
		var da := signo * ((a[0] as Vector3)[eje] - valor)
		var db := signo * ((b[0] as Vector3)[eje] - valor)
		if da >= -EPS:
			out.append(a)
		if (da >= -EPS) != (db >= -EPS) and absf(da - db) > 0.000001:
			out.append(_mezclar(a, b, da / (da - db)))
	return out


static func _mezclar(a: Array, b: Array, t: float) -> Array:
	var v: Array = []
	for i in a.size():
		v.append(lerp(a[i], b[i], t))
	return v


## ¿El centro del trozo queda más de UMBRAL por encima del suelo bajo él?
static func _sobresale(poli: Array, altura: Callable) -> bool:
	var c := Vector3.ZERO
	for v: Array in poli:
		c += v[0]
	c /= poli.size()
	var h: Variant = altura.call(c) if altura.is_valid() else null
	return h == null or c.y > float(h) + UMBRAL
