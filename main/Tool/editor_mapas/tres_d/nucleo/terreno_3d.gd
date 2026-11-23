class_name Terreno3D
extends RefCounted
## Terreno de un mapa 3D de B2W2 (data/mapas3d/<zona>.json, tools/rpg/build_bw2_mapa3d.py), para el
## editor: altura y colisión de cada punto como FieldChunkAccessor_GetTerrainCore y
## MapTile_BlocksCollision. Es el mismo cálculo que Mapa3DBW2 en el juego (scripts/maps3d/ de la
## plantilla); si cambia uno, cambia el otro. La capa de terreno editable (CapaTerreno3D, el nodo
## «TerrenoEditable» de la escena) manda en sus casillas, como en el juego.

const TILE := 16.0
const TROZO := 512.0
const SIN_TIPO := 0xffffffff
const CLASE_NINGUNA := 0xff
const FLAG_COLISION := 0x1
## Casillas alrededor de la capa editable en las que el ratón apunta al vacío (para ampliar el mapa).
const AMPLIAR := 32

var planos: Array = []
## Vector2i(columna, fila) de la matriz -> datos del trozo.
var trozos: Dictionary = {}
## Capa de terreno editable (siempre hay una, puede estar vacía).
var capa: CapaTerreno3D = CapaTerreno3D.new()
## Tiles 3D (el nodo «Tiles3D»; RejillaTiles3D del addon nova_tiles3d, el mismo código que el juego):
## mandan en sus casillas antes que la capa y los trozos. Siempre hay una, puede estar vacía.
var tiles: RejillaTiles3D = RejillaTiles3D.new()
## Casillas que pisan los props con `tipo_casilla_modelos` (la hierba alta): Vector2i -> tipo
## (como Mapa3DBW2.tipos_de_props; lo pone Mapa3DDoc).
var tipos_de_props: Dictionary = {}


static func desde(info: Dictionary) -> Terreno3D:
	var t := Terreno3D.new()
	t.planos = info.get("planos", [])
	for tr: Dictionary in info.get("trozos", []):
		var m: Array = tr["matriz"]
		t.trozos[Vector2i(int(m[0]), int(m[1]))] = tr
	return t


static func casilla_de(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x / TILE), floori(pos.z / TILE))


static func centro_casilla(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * TILE, 0.0, (c.y + 0.5) * TILE)


## Pone la capa de terreno editable (con la altura de los trozos debajo).
func poner_capa(c: CapaTerreno3D) -> void:
	capa = c
	capa.altura_base = _altura_base


## Pone los tiles 3D (con la altura de lo de debajo para sus paredes, como el juego).
func poner_tiles(r: RejillaTiles3D) -> void:
	tiles = r
	tiles.altura_base = _altura_bajo_tiles


func _altura_bajo_tiles(pos: Vector3) -> Variant:
	var t := capa.terreno_en(pos)
	if not t.is_empty():
		return t["altura"]
	return _altura_base(pos)


## {"altura", "tipo"} bajo la posición: el de los tiles si la casilla es suya, si no el de la capa
## editable, si no el de los trozos; vacío fuera de todo.
func terreno_en(pos: Vector3) -> Dictionary:
	var t := tiles.terreno_en(pos)
	if t.is_empty():
		t = capa.terreno_en(pos)
	if t.is_empty():
		t = terreno_base_en(pos)
	# Los props que ponen su tipo de casilla, donde el suelo no bloquea (como el juego).
	if not t.is_empty() and not tipos_de_props.is_empty():
		var c := casilla_de(pos)
		if tipos_de_props.has(c) and ((int(t["tipo"]) >> 16) & FLAG_COLISION) == 0:
			t = t.duplicate()
			t["tipo"] = tipos_de_props[c]
	return t


func _altura_base(pos: Vector3) -> Variant:
	var t := terreno_base_en(pos)
	return null if t.is_empty() else t["altura"]


## {"altura", "tipo"} del plano de los trozos bajo la posición; vacío fuera de los trozos.
func terreno_base_en(pos: Vector3) -> Dictionary:
	var clave := Vector2i(floori(pos.x / TROZO), floori(pos.z / TROZO))
	if not trozos.has(clave):
		return {}
	var t: Dictionary = trozos[clave]
	var ter: Dictionary = t["terreno"]
	var centro: Array = t["centro"]
	var lx := pos.x - float(centro[0])
	var lz := pos.z - float(centro[2])
	var x := lx + TROZO / 2.0
	var z := lz + TROZO / 2.0
	var ancho := int(ter["ancho"])
	var i := clampi(int(x / TILE), 0, ancho - 1) + ancho * clampi(int(z / TILE), 0, int(ter["alto"]) - 1)
	var p0 := int(ter["plano0"][i])
	var p1 := int(ter["plano1"][i])
	var plano := p0
	if p1 >= 0:
		var tx := fposmod(x, TILE)
		var tz := fposmod(z, TILE)
		if int(ter["diagonal"][i]) == 0:
			plano = p0 if tx + tz < TILE else p1
		else:
			plano = p0 if tx > tz else p1
	var altura := float(centro[1])
	if plano >= 0:
		var p: Array = planos[plano]
		altura += -(float(p[3]) + float(p[0]) * lx + float(p[2]) * lz) / float(p[1])
	return {"altura": altura, "tipo": int(ter["tipo"][i])}


func altura_en(pos: Vector3) -> float:
	return float(terreno_en(pos).get("altura", 0.0))


func dentro(pos: Vector3) -> bool:
	var c := casilla_de(pos)
	return trozos.has(Vector2i(floori(pos.x / TROZO), floori(pos.z / TROZO))) or capa.tiene(c) or tiles.tiene(c)


## ¿Se puede andar de `desde` a `hacia`? (lo de Mapa3DBW2.puede_pasar que depende del terreno).
func puede_pasar(desde: Vector2i, hacia: Vector2i) -> bool:
	return capa.permite_paso(desde, hacia) and tiles.permite_paso(desde, hacia) and not bloquea(hacia)


## ¿Bloquea la casilla según los trozos y la capa, sin la colisión pintada?
func bloquea_sin_forzar(c: Vector2i) -> bool:
	var t := terreno_en(centro_casilla(c))
	if t.is_empty():
		return true
	var tipo := int(t["tipo"])
	return tipo == SIN_TIPO or (tipo & 0xffff) == CLASE_NINGUNA or ((tipo >> 16) & FLAG_COLISION) != 0


func bloquea(c: Vector2i) -> bool:
	var t := terreno_en(centro_casilla(c))
	if t.is_empty():
		return true
	# Colisión pintada (como Mapa3DBW2.bloquea con TerrenoEditableBW2.colision_en).
	if tiles.tiene(c):
		if tiles.colisiones.has(c):
			return int(tiles.colisiones[c]) == 1
	elif capa.colisiones.has(c):
		return int(capa.colisiones[c]) == 1
	var tipo := int(t["tipo"])
	return tipo == SIN_TIPO or (tipo & 0xffff) == CLASE_NINGUNA or ((tipo >> 16) & FLAG_COLISION) != 0


## Casillas del mundo de todos los trozos y de la capa editable (para la capa de colisiones).
func casillas() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Vector2i in capa.celdas:
		if not trozos.has(Vector2i(floori(c.x / 32.0), floori(c.y / 32.0))):
			out.append(c)
	for c: Vector2i in tiles.celdas:
		if not capa.celdas.has(c) and not trozos.has(Vector2i(floori(c.x / 32.0), floori(c.y / 32.0))):
			out.append(c)
	for clave: Vector2i in trozos:
		var ter: Dictionary = trozos[clave]["terreno"]
		var x0 := clave.x * 32
		var z0 := clave.y * 32
		for z in int(ter["alto"]):
			for x in int(ter["ancho"]):
				out.append(Vector2i(x0 + x, z0 + z))
	return out


## Primer punto del rayo que cae sobre el terreno (marcha de `paso` unidades y refina); null si no.
func rayo(origen: Vector3, dir: Vector3, largo := 4000.0, paso := 4.0) -> Variant:
	var d := dir.normalized()
	var t := 0.0
	var antes := origen
	var fuera_antes := true
	while t < largo:
		var p := origen + d * t
		if dentro(p):
			if p.y <= altura_en(p):
				if fuera_antes and t == 0.0:
					return p
				# Bisección entre el punto anterior (encima) y este (debajo).
				var a := antes
				var b := p
				for i in 12:
					var m := (a + b) * 0.5
					if m.y <= altura_en(m):
						b = m
					else:
						a = m
				return b
			fuera_antes = false
		antes = p
		t += paso
	return _en_vacio(origen, d)


## Sin terreno debajo: el punto del rayo a altura 0 si cae en una celda vacía de la matriz junto a
## los trozos (para ampliar el mapa con la capa editable); null si no.
func _en_vacio(origen: Vector3, d: Vector3) -> Variant:
	if d.y >= -0.0001 or origen.y <= 0.0:
		return null
	var p := origen + d * (-origen.y / d.y)
	var m := Vector2i(floori(p.x / TROZO), floori(p.z / TROZO))
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			if trozos.has(m + Vector2i(dx, dz)):
				return p
	# Junto a la capa (los mapas nuevos no tienen trozos): hasta AMPLIAR casillas de sus bordes.
	var caja := caja_capa()
	if caja.size.x > 0 and caja.grow(AMPLIAR).has_point(casilla_de(p)):
		return p
	return null


## Rectángulo (en casillas) que ocupa la capa editable; vacío sin casillas.
func caja_capa() -> Rect2i:
	var caja := Rect2i()
	var primera := true
	for c: Vector2i in capa.celdas.keys() + tiles.celdas.keys():
		if primera:
			caja = Rect2i(c, Vector2i.ONE)
			primera = false
		else:
			caja = caja.expand(c).expand(c + Vector2i.ONE)
	return caja
