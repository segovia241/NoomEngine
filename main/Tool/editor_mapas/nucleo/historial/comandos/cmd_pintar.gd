## Pintar celdas en una o varias capas (CONTRATOS.md, 5.3). Permissions es una capa más.
##
## Guarda, por capa y casilla, el «antes» y el «después» (`Vector4i`, ver CapaDoc.VACIA). Se
## fusiona con otro CmdPintar (los toques de un mismo trazo) conservando el «antes» más viejo de
## cada casilla. Lo crea 0C; desde la fase 1 lo mantiene 1C.
class_name CmdPintar
extends Comando

## {ruta_capa: {Vector2i: [antes: Vector4i, despues: Vector4i]}}
var cambios: Dictionary = {}
## «Pintar», «Rellenar», «Relleno mágico», «Borrar», «Rectángulo»…
var etiqueta: String = "Pintar"


func _init() -> void:
	id = Id.PINTAR


## Lee el «antes» del mapa. Las casillas que no cambian no se guardan.
## celdas = {Vector2i: Vector4i} con el «después».
static func desde_mapa(mapa: MapaDoc, ruta_capa: String, celdas: Dictionary, etiqueta_cmd: String = "Pintar") -> CmdPintar:
	var cmd := CmdPintar.new()
	cmd.etiqueta = etiqueta_cmd
	for c in celdas:
		cmd.anadir(ruta_capa, c, mapa.celda(ruta_capa, c), celdas[c])
	return cmd


## Igual que desde_mapa, pero con bloques ({Vector2i: Bloque}): el metatile va a Bottom/Middle/Top
## según su layer_type (como MapaDoc.poner_bloques) y, con_permisos, la colisión y la elevación a
## Permissions. Público nuevo de 1C (no en el contrato).
static func de_bloques(mapa: MapaDoc, bloques: Dictionary, con_permisos: bool, etiqueta_cmd: String = "Pintar") -> CmdPintar:
	var cmd := CmdPintar.new()
	cmd.etiqueta = etiqueta_cmd
	cmd.anadir_bloques(mapa, bloques, con_permisos)
	return cmd


## {Vector2i: Vector4i} de una capa; el «antes» se lee del mapa. Público nuevo de 1C.
func anadir_celdas(mapa: MapaDoc, ruta_capa: String, celdas: Dictionary) -> void:
	for c in celdas:
		anadir(ruta_capa, c, mapa.celda(ruta_capa, c), celdas[c])


## {Vector2i: Bloque}; el «antes» se lee del mapa. Las capas instanciadas no se tocan. Público nuevo de 1C.
func anadir_bloques(mapa: MapaDoc, bloques: Dictionary, con_permisos: bool) -> void:
	var cat: CatalogoMetatiles = mapa.tileset_metatiles.catalogo() if mapa.es_de_metatiles() else null
	if cat == null:
		push_error("CmdPintar.anadir_bloques: %s no usa un tileset de metatiles" % mapa.ruta_res)
		return
	var capas_bloque: Array[CapaDoc] = []
	for nombre_capa in CatalogoMetatiles.CAPAS:
		var k := mapa.capa(nombre_capa)
		if k != null and not k.instanciada:
			capas_bloque.append(k)
	var perm := mapa.permisos if con_permisos and mapa.permisos != null and not mapa.permisos.instanciada else null
	for c: Vector2i in bloques:
		var b: Bloque = bloques[c]
		var por_capa: Dictionary = cat.celdas(b.metatile) if b.metatile >= 0 else {}
		for k in capas_bloque:
			anadir(k.ruta, c, k.celda(c), por_capa.get(k.nombre, CapaDoc.VACIA))
		if perm != null:
			anadir(perm.ruta, c, perm.celda(c), Vector4i(0, b.colision, b.elevacion, 0))


## Añade (o actualiza) un cambio. Si la casilla ya estaba, conserva su «antes» y toma el nuevo
## «después»; si queda igual que al principio, se quita.
func anadir(ruta_capa: String, c: Vector2i, antes: Vector4i, despues: Vector4i) -> void:
	var capa: Dictionary = cambios.get(ruta_capa, {})
	if capa.has(c):
		antes = capa[c][0]
	if antes == despues:
		capa.erase(c)
	else:
		capa[c] = [antes, despues]
	if capa.is_empty():
		cambios.erase(ruta_capa)
	else:
		cambios[ruta_capa] = capa


## Casillas cambiadas, sumando todas las capas.
func casillas() -> int:
	var n := 0
	for ruta in cambios:
		n += (cambios[ruta] as Dictionary).size()
	return n


func hacer(mapa: MapaDoc) -> void:
	_aplicar(mapa, 1)


func deshacer(mapa: MapaDoc) -> void:
	_aplicar(mapa, 0)


## Cuenta casillas distintas del mapa (un bloque toca Bottom, Middle, Top y Permissions, pero es
## una casilla para el usuario).
func nombre() -> String:
	var distintas := {}
	for ruta in cambios:
		for c in cambios[ruta]:
			distintas[c] = true
	var n := distintas.size()
	return "%s %d %s" % [etiqueta, n, "casilla" if n == 1 else "casillas"]


## Junta los cambios de otro CmdPintar (ya hecho) conservando el «antes» más viejo de cada casilla.
func fusionar(otro: Comando) -> bool:
	if not (otro is CmdPintar):
		return false
	var o := otro as CmdPintar
	for ruta in o.cambios:
		var capa: Dictionary = o.cambios[ruta]
		for c in capa:
			anadir(ruta, c, capa[c][0], capa[c][1])
	return true


func vacio() -> bool:
	return cambios.is_empty()


## Una llamada a poner_celdas por capa (una señal por capa). cual: 0 = antes, 1 = después.
func _aplicar(mapa: MapaDoc, cual: int) -> void:
	for ruta in cambios:
		var capa: Dictionary = cambios[ruta]
		var celdas := {}
		for c in capa:
			celdas[c] = capa[c][cual]
		mapa.poner_celdas(ruta, celdas)
