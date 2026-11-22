class_name Terreno3D
extends RefCounted
## Terreno de un mapa 3D de B2W2 (data/mapas3d/<zona>.json, tools/rpg/build_bw2_mapa3d.py), para el
## editor: altura y colisión de cada punto como FieldChunkAccessor_GetTerrainCore y
## MapTile_BlocksCollision. Es el mismo cálculo que Mapa3DBW2 en el juego (scripts/maps3d/ de la
## plantilla); si cambia uno, cambia el otro.

const TILE := 16.0
const TROZO := 512.0
const SIN_TIPO := 0xffffffff
const CLASE_NINGUNA := 0xff
const FLAG_COLISION := 0x1

var planos: Array = []
## Vector2i(columna, fila) de la matriz -> datos del trozo.
var trozos: Dictionary = {}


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


## {"altura", "tipo"} del plano bajo la posición; vacío fuera de los trozos.
func terreno_en(pos: Vector3) -> Dictionary:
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
	return trozos.has(Vector2i(floori(pos.x / TROZO), floori(pos.z / TROZO)))


func bloquea(c: Vector2i) -> bool:
	var t := terreno_en(centro_casilla(c))
	if t.is_empty():
		return true
	var tipo := int(t["tipo"])
	return tipo == SIN_TIPO or (tipo & 0xffff) == CLASE_NINGUNA or ((tipo >> 16) & FLAG_COLISION) != 0


## Casillas del mundo de todos los trozos (para la capa de colisiones).
func casillas() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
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
	return null
