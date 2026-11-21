class_name BordeDoc
extends RefCounted
## El borde del mapa (border.bin de Porymap). Lo que se edita va en metadata/nova_borde de la raíz;
## lo que se ve, en las TileMapLayer del nodo «Border». Si no hay metadata (escenas convertidas de
## Esmeralda), se deduce de las celdas de Border con el patrón de GetBorderBlockAt.
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 3.4 (base de 0E; 3C lo amplía).
##
## Metadata: {"tam": Vector2i(2, 2), "bloques": [int, ...]} (ids de metatile fila a fila) o
## {"tam": Vector2i, "celdas": {"Middle": [Vector4i, ...], ...}} (atlas por capas).

enum Origen { NINGUNO, METADATA, DEDUCIDO, SIN_PATRON }

const CLAVE := "metadata/nova_borde"

var origen: Origen = Origen.NINGUNO
var tam: Vector2i = Vector2i(2, 2)
var bloques: PackedInt32Array = []     # tam.x * tam.y ids, fila a fila (o vacío)
var celdas: Dictionary = {}            # {nombre_capa: Array[Vector4i]} (atlas por capas)
var margen: int = 8                    # casillas que se dibujan alrededor (como el convertidor)


## Lee la metadata o lo deduce de las celdas de Border con el patrón (x & 1) + 2 * (y & 1).
static func leer(mapa: MapaDoc) -> BordeDoc:
	var b := BordeDoc.new()
	var raiz := mapa.doc.raiz()
	var meta: Variant = raiz.valor(CLAVE) if raiz != null and raiz.tiene(CLAVE) else null
	if meta is Dictionary:
		b._desde_metadata(meta)
		b.margen = b._margen_de(mapa)
		return b
	if mapa.capas_borde.is_empty():
		return b
	b.margen = b._margen_de(mapa)
	b._deducir(mapa)
	return b


## El del patrón para una casilla de fuera (-1 si no hay bloques).
func bloque_en(c: Vector2i) -> int:
	var i := _indice(c)
	return bloques[i] if i >= 0 and i < bloques.size() else -1


## Celda de una capa del borde para una casilla de fuera (atlas por capas; VACIA si no hay).
func celda_en(nombre_capa: String, c: Vector2i) -> Vector4i:
	var lista: Array = celdas.get(nombre_capa, [])
	var i := _indice(c)
	return lista[i] if i >= 0 and i < lista.size() else CapaDoc.VACIA


## Rehace las celdas de las capas de Border (las que existen) sin los lados con conexión, como
## border_cells del convertidor. 3C añade crear las capas que falten.
func regenerar(mapa: MapaDoc) -> void:
	if origen == Origen.NINGUNO or origen == Origen.SIN_PATRON:
		return
	var lados := {}
	for cx: ConexionDoc in mapa.conexiones:
		lados[cx.direccion] = true
	var cat: CatalogoMetatiles = mapa.tileset_metatiles.catalogo() if mapa.tileset_metatiles != null else null
	var w := mapa.tamano.x
	var h := mapa.tamano.y
	for capa_b: CapaDoc in mapa.capas_borde:
		capa_b.capa.clear()
	for y in range(-margen, h + margen):
		for x in range(-margen, w + margen):
			if x >= 0 and x < w and y >= 0 and y < h:
				continue
			if (lados.has(ConexionDoc.NORTE) and y < 0) or (lados.has(ConexionDoc.SUR) and y >= h) \
					or (lados.has(ConexionDoc.OESTE) and x < 0) or (lados.has(ConexionDoc.ESTE) and x >= w):
				continue
			var c := Vector2i(x, y)
			var por_capa: Dictionary = {}
			if not bloques.is_empty() and cat != null:
				por_capa = cat.celdas(bloque_en(c))
			else:
				for n: String in celdas:
					por_capa[n] = celda_en(n, c)
			for capa_b: CapaDoc in mapa.capas_borde:
				var v: Vector4i = por_capa.get(capa_b.nombre, CapaDoc.VACIA)
				if v.x >= 0:
					capa_b.poner(c, v)
	for capa_b: CapaDoc in mapa.capas_borde:
		mapa.celdas_cambiadas.emit(capa_b.ruta, Rect2i(-margen, -margen, w + 2 * margen, h + 2 * margen))
	mapa.borde_cambiado.emit()


func a_metadata() -> Dictionary:
	if not bloques.is_empty():
		return {"tam": tam, "bloques": Array(bloques)}
	if not celdas.is_empty():
		var c := {}
		for n: String in celdas:
			c[n] = (celdas[n] as Array).duplicate()
		return {"tam": tam, "celdas": c}
	return {}


func _desde_metadata(meta: Dictionary) -> void:
	origen = Origen.METADATA
	var t: Variant = meta.get("tam", Vector2i(2, 2))
	tam = t if t is Vector2i else Vector2i(2, 2)
	if meta.has("bloques"):
		bloques = PackedInt32Array(meta["bloques"])
	var cm: Variant = meta.get("celdas", {})
	if cm is Dictionary:
		for n: Variant in cm:
			var lista: Array = []
			for v: Variant in cm[n]:
				lista.append(v if v is Vector4i else CapaDoc.VACIA)
			celdas[str(n)] = lista


## Índice del patrón: con 2×2 es (x & 1) + 2 * (y & 1), como GetBorderBlockAt.
func _indice(c: Vector2i) -> int:
	if tam.x <= 0 or tam.y <= 0:
		return -1
	return posmod(c.x, tam.x) + tam.x * posmod(c.y, tam.y)


## Hasta dónde llegan las celdas de Border fuera del mapa.
func _margen_de(mapa: MapaDoc) -> int:
	var m := 0
	for capa_b: CapaDoc in mapa.capas_borde:
		for c: Vector2i in capa_b.usadas():
			m = maxi(m, maxi(maxi(-c.x, c.x - mapa.tamano.x + 1), maxi(-c.y, c.y - mapa.tamano.y + 1)))
	return m if m > 0 else margen


func _deducir(mapa: MapaDoc) -> void:
	tam = Vector2i(2, 2)
	var n := tam.x * tam.y
	var posiciones: Dictionary = {}
	for capa_b: CapaDoc in mapa.capas_borde:
		for c: Vector2i in capa_b.usadas():
			if not mapa.dentro(c):
				posiciones[c] = true
	if posiciones.is_empty():
		origen = Origen.NINGUNO
		return
	var cat: CatalogoMetatiles = mapa.tileset_metatiles.catalogo() if mapa.tileset_metatiles != null else null
	var ok := true
	if cat != null:
		var ids: Array = []
		ids.resize(n)
		for c: Vector2i in posiciones:
			var por_capa := {}
			for nombre_capa in CatalogoMetatiles.CAPAS:
				var capa_b := mapa.capa(MapaDoc.BORDE + "/" + nombre_capa)
				por_capa[nombre_capa] = capa_b.celda(c) if capa_b != null else CapaDoc.VACIA
			var id := cat.id_de(por_capa)
			var i := _indice(c)
			if id < 0 or (ids[i] != null and ids[i] != id):
				ok = false
				break
			ids[i] = id
		if ok and not ids.has(null):
			bloques = PackedInt32Array(ids)
	else:
		var por_nombre := {}
		for capa_b: CapaDoc in mapa.capas_borde:
			var lista: Array = []
			lista.resize(n)
			for c: Vector2i in posiciones:
				var v := capa_b.celda(c)
				var i := _indice(c)
				if lista[i] != null and lista[i] != v:
					ok = false
					break
				lista[i] = v
			if not ok:
				break
			for i in n:
				if lista[i] == null:
					lista[i] = CapaDoc.VACIA
			por_nombre[capa_b.nombre] = lista
		if ok:
			celdas = por_nombre
	if ok and (not bloques.is_empty() or not celdas.is_empty()):
		origen = Origen.DEDUCIDO
	else:
		origen = Origen.SIN_PATRON
		bloques = PackedInt32Array()
		celdas = {}
