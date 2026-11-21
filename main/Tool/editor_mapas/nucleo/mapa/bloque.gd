class_name Bloque
extends RefCounted
## Un bloque de Porymap: metatile + colisión + elevación de una casilla (modo metatile).
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 3.3.

var metatile: int = -1        # id de pokeemerald, -1 = ninguno
var colision: int = 0         # 0 pasable, 1 bloqueado
var elevacion: int = 3        # 0..15 (fila de Permissions)


static func crear(metatile: int, colision: int = 0, elevacion: int = 3) -> Bloque:
	var b := Bloque.new()
	b.metatile = metatile
	b.colision = colision
	b.elevacion = elevacion
	return b


func igual(otro: Bloque) -> bool:
	return otro != null and metatile == otro.metatile and colision == otro.colision and elevacion == otro.elevacion


func copia() -> Bloque:
	return Bloque.crear(metatile, colision, elevacion)
