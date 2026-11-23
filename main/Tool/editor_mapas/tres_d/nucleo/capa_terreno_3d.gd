class_name CapaTerreno3D
extends RefCounted
## La capa de terreno editable de un mapa 3D en el editor: el nodo «TerrenoEditable» de la escena
## (script TerrenoEditableBW2 de la plantilla, scripts/maps3d/terreno_editable_bw2.gd), leído y escrito
## con TscnDocumento. Formato de `casillas` (5 enteros por casilla, por fila y columna): x, z, altura,
## forma (material | rampa << 8 | escalera << 11) y tipo de B2W2 (docs/EDITOR_MAPAS_3D.md, «Terreno»).
##
## La altura, el paso y la malla son una COPIA del cálculo del juego (TerrenoEditableBW2): si cambia
## uno, cambia el otro; tests/test_terreno_editable_3d.gd comprueba que dan lo mismo.

const NODO := "TerrenoEditable"
const SCRIPT := "res://scripts/maps3d/terreno_editable_bw2.gd"
const TEXTURAS_DEFECTO := "res://graphics/bw2_campo/mapas/texturas/aspertia_city"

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
	["Camino", "michi01b", [], "", 0x800000],
	["Arena", "out65_zimen1", [], "", 0x80000b],
	["Baldosa", "C12_tile", [], "", 0x800000],
	["Agua", "ike01", [], "", 0x56003d],
	["Roca", "gake01a", [], "", 0x810001],
]
const PARED := "yamagake01"
const ESCALON := "kaidan01a"
## Alto de la tira de arriba de la pared (gake1_1: la hierba que asoma por el borde).
const TIRA := 8.0
## Lados: dirección de la vecina y las dos esquinas de la casilla en ese lado (0 NO, 1 NE, 2 SE, 3 SO).
const LADOS := [[Vector2i(0, -1), 0, 1], [Vector2i(1, 0), 1, 2], [Vector2i(0, 1), 2, 3], [Vector2i(-1, 0), 3, 0]]
## Tamaño de las texturas si no se pueden leer (en texels; 1 texel = 1 unidad de la DS).
const TAMANO_DEFECTO := Vector2(16, 16)

## Vector2i -> [altura, forma, tipo].
var celdas: Dictionary = {}
## Colisión forzada sin tapar el suelo: Vector2i -> 1 bloquea / 0 libre (`colisiones` de la escena).
var colisiones: Dictionary = {}
## Casillas donde se quita lo que sobresale del suelo de los trozos: Vector2i -> true (`recortes`).
var recortes: Dictionary = {}
## Altura del terreno de los trozos bajo un punto (null fuera); la pone Terreno3D.
var altura_base: Callable
## Juego de texturas del área (res://).
var texturas: String = TEXTURAS_DEFECTO

static var _texturas: Dictionary = {}   # {ruta_abs: [fecha, ImageTexture]}


# --- Escena ---------------------------------------------------------------------------------------

## La capa de la escena del documento (vacía si no tiene nodo «TerrenoEditable»).
static func leer(doc: Mapa3DDoc) -> CapaTerreno3D:
	var c := CapaTerreno3D.new()
	c.texturas = juego_de_texturas(doc)
	var s := doc.tscn.nodo(NODO)
	if s == null:
		return c
	var t: Variant = s.valor("texturas")
	if t is String and not (t as String).is_empty():
		c.texturas = t
	var datos: Variant = s.valor("casillas")
	if datos is PackedInt32Array:
		c.celdas = celdas_de(datos)
	var col: Variant = s.valor("colisiones")
	if col is PackedInt32Array:
		for i in range(0, col.size() - 2, 3):
			c.colisiones[Vector2i(col[i], col[i + 1])] = 1 if col[i + 2] != 0 else 0
	var rec: Variant = s.valor("recortes")
	if rec is PackedInt32Array:
		for i in range(0, rec.size() - 1, 2):
			c.recortes[Vector2i(rec[i], rec[i + 1])] = true
	return c


## Escribe la capa en la escena del documento (sin la capa, quita el nodo).
func escribir(doc: Mapa3DDoc) -> void:
	var s := doc.tscn.nodo(NODO)
	if vacia():
		if s != null:
			doc.tscn.quitar_nodo(NODO)
			doc.tscn.limpiar_huerfanos()
		return
	if s == null:
		var id := doc.tscn.anadir_ext("Script", SCRIPT)
		s = doc.tscn.anadir_nodo(NODO, "Node3D", ".", [])
		s.poner_crudo("script", 'ExtResource("%s")' % id)
	s.poner_crudo("casillas", TscnValor.escribir(datos()))
	for campo in ["colisiones", "recortes"]:
		var d := datos_colisiones() if campo == "colisiones" else datos_recortes()
		if d.is_empty():
			s.quitar(campo)
		else:
			s.poner_crudo(campo, TscnValor.escribir(d))
	s.poner("texturas", texturas)


func vacia() -> bool:
	return celdas.is_empty() and colisiones.is_empty() and recortes.is_empty()


func datos_colisiones() -> PackedInt32Array:
	var out := PackedInt32Array()
	for c: Vector2i in ordenadas(colisiones):
		out.append_array([c.x, c.y, int(colisiones[c])])
	return out


func datos_recortes() -> PackedInt32Array:
	var out := PackedInt32Array()
	for c: Vector2i in ordenadas(recortes):
		out.append_array([c.x, c.y])
	return out


## Todo lo de la capa (para saber si un trazo cambió algo).
func firma() -> Array:
	return [datos(), datos_colisiones(), datos_recortes()]


## Las casillas en el formato de la escena, ordenadas por fila y columna.
func datos() -> PackedInt32Array:
	var out := PackedInt32Array()
	for c: Vector2i in ordenadas(celdas):
		var d: Array = celdas[c]
		out.append_array([c.x, c.y, int(d[0]), int(d[1]), _con_signo(int(d[2]))])
	return out


## El tipo de B2W2 en 32 bits con signo (lo que guarda un PackedInt32Array).
static func _con_signo(v: int) -> int:
	v &= 0xffffffff
	return v - 0x100000000 if v >= 0x80000000 else v


static func ordenadas(d: Dictionary) -> Array:
	var claves: Array = d.keys()
	claves.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return claves


## El juego de texturas del área: la carpeta de las texturas del primer trozo (las rutas de su GLB).
static func juego_de_texturas(doc: Mapa3DDoc) -> String:
	for t in doc.trozos():
		var modelo: String = t["modelo"]
		var gltf := ModeloGlb.leer_json(doc.a_abs(modelo))
		for img: Dictionary in gltf.get("images", []):
			var uri := str(img.get("uri", ""))
			if not uri.is_empty():
				return modelo.get_base_dir().path_join(uri).simplify_path().get_base_dir()
	return TEXTURAS_DEFECTO


func duplicar() -> CapaTerreno3D:
	var c := CapaTerreno3D.new()
	c.celdas = celdas.duplicate(true)
	c.colisiones = colisiones.duplicate()
	c.recortes = recortes.duplicate()
	c.altura_base = altura_base
	c.texturas = texturas
	return c


static func celdas_de(datos_escena: PackedInt32Array) -> Dictionary:
	var out := {}
	for i in range(0, datos_escena.size() - CAMPOS + 1, CAMPOS):
		out[Vector2i(datos_escena[i], datos_escena[i + 1])] = [datos_escena[i + 2], datos_escena[i + 3], datos_escena[i + 4] & 0xffffffff]
	return out


func tiene(c: Vector2i) -> bool:
	return celdas.has(c)


# --- Edición (pinceles del editor) ----------------------------------------------------------------

## Casillas de un pincel cuadrado de `tam` (1, 3, 5…) centrado en `c`, por fila y columna.
static func pincel(c: Vector2i, tam: int) -> Array[Vector2i]:
	var r := maxi(0, tam) / 2
	var out: Array[Vector2i] = []
	for z in range(c.y - r, c.y + r + 1):
		for x in range(c.x - r, c.x + r + 1):
			out.append(Vector2i(x, z))
	return out


## Altura de la casilla para el pincel: la de la capa, o la de los trozos en su centro redondeada a
## NIVEL (0 en una celda vacía).
func altura_de(c: Vector2i) -> int:
	if celdas.has(c):
		return int(celdas[c][0])
	var h: Variant = altura_base.call(Vector3((c.x + 0.5) * TILE, 0.0, (c.y + 0.5) * TILE)) if altura_base.is_valid() else null
	return 0 if h == null else int(roundf(float(h) / NIVEL)) * NIVEL


## La casilla en la capa (si no estaba, a la altura de los trozos con el material `mat`).
func asegurar(c: Vector2i, mat: int) -> void:
	if not celdas.has(c):
		celdas[c] = [altura_de(c), forma_de(mat), int(MATERIALES[mat][4])]


func poner_altura(c: Vector2i, h: int, mat: int) -> void:
	asegurar(c, mat)
	celdas[c][0] = h


## Material y su tipo de casilla de B2W2 (conserva la rampa).
func pintar(c: Vector2i, mat: int) -> void:
	asegurar(c, mat)
	var f := int(celdas[c][1])
	celdas[c][1] = forma_de(mat, rampa(f), escalera(f))
	celdas[c][2] = int(MATERIALES[mat][4])


## Rampa (o escalera) hacia `dir` (1 norte, 2 este, 3 sur, 4 oeste; 0 la quita).
func poner_rampa(c: Vector2i, dir: int, con_escalones: bool, mat: int) -> void:
	asegurar(c, mat)
	celdas[c][1] = forma_de(material(int(celdas[c][1])), dir, con_escalones and dir > 0)


func quitar(c: Vector2i) -> void:
	celdas.erase(c)


## Hacia dónde sube una rampa puesta en `c`: la vecina de la capa más alta (0 si ninguna lo está).
func direccion_rampa(c: Vector2i) -> int:
	var h := altura_de(c)
	var mejor := 0
	var alto := h
	for i in LADOS.size():
		var v: Vector2i = c + LADOS[i][0]
		if celdas.has(v) and int(celdas[v][0]) > alto:
			alto = int(celdas[v][0])
			mejor = i + 1
	return mejor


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
	return terreno_de(celdas, pos)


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
	return paso_de(celdas, altura_base, desde, hacia)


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
## alta) y paredes de acantilado (tira de arriba y roca) donde la vecina queda más baja.
static func geometria(celdas_capa: Dictionary, base: Callable) -> Dictionary:
	var g := {}
	var claves: Array = celdas_capa.keys()
	claves.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	for c: Vector2i in claves:
		var dato: Array = celdas_capa[c]
		var forma := int(dato[1])
		var m: Array = MATERIALES[material(forma)]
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
		for lado: Array in LADOS:
			_pared(g, celdas_capa, base, c, lado, p, m[3])
	for tex: String in g:
		g[tex] = [PackedVector3Array(g[tex][0]), PackedVector2Array(g[tex][1])]
	return g


static func _quad_tapa(g: Dictionary, tex: String, p: Array, alto: Vector3, girada := false) -> void:
	for i in [0, 1, 2, 0, 2, 3]:
		var v: Vector3 = p[i] + alto
		_vertice(g, tex, v, Vector2(v.z, v.x) if girada else Vector2(v.x, v.z))


static func _pared(g: Dictionary, celdas_capa: Dictionary, base: Callable, c: Vector2i, lado: Array, p: Array, tira: String) -> void:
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
	_quad_pared(g, PARED, ta, tb, ba, bb, eje_x, NAN)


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


## ArrayMesh como la del juego (TerrenoEditableBW2.malla_de), con las texturas leídas del disco del
## proyecto (Nova no las importa) y ModeloGlb.material_ds.
func malla(raiz_abs: String) -> ArrayMesh:
	var g := geometria(celdas, altura_base)
	var mesh := ArrayMesh.new()
	var nombres: Array = g.keys()
	nombres.sort()
	for tex: String in nombres:
		var textura := _textura(raiz_abs.path_join(texturas.trim_prefix("res://")).path_join(tex + ".png"))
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
				ModeloGlb.material_ds(base, ModeloGlb.REPETIR, ModeloGlb.REPETIR))
	return mesh


static func _textura(ruta_abs: String) -> Texture2D:
	if not FileAccess.file_exists(ruta_abs):
		return null
	var fecha := FileAccess.get_modified_time(ruta_abs)
	var c: Array = _texturas.get(ruta_abs, [])
	if not c.is_empty() and c[0] == fecha:
		return c[1]
	var img := Image.load_from_file(ruta_abs)
	if img == null:
		return null
	var t := ImageTexture.create_from_image(img)
	_texturas[ruta_abs] = [fecha, t]
	return t
