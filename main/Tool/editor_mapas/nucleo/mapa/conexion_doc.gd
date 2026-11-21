class_name ConexionDoc
extends RefCounted
## Un elemento de RpgMap.connections: un sub_resource RpgMapConnection de la escena.
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 3.6 (base de 0E; 3B lo amplía).

const SUR := 1
const NORTE := 2
const OESTE := 3
const ESTE := 4                      # = RpgMapConnection.Direction

var sub_id: String = ""              # id del sub_resource
var direccion: int = NORTE           # propiedad «direction»
var mapa: String = ""                # «map» (ruta_res .tscn)
var offset: int = 0                  # «offset»


## Lee un sub_resource RpgMapConnection (los que no están valen lo del script).
static func desde_sub(sec: TscnSeccion) -> ConexionDoc:
	var c := ConexionDoc.new()
	c.sub_id = sec.atributo("id")
	c.direccion = int(sec.valor("direction", NORTE))
	c.mapa = str(sec.valor("map", ""))
	c.offset = int(sec.valor("offset", 0))
	return c


static func opuesta(dir: int) -> int:
	match dir:
		SUR: return NORTE
		NORTE: return SUR
		OESTE: return ESTE
		ESTE: return OESTE
	return 0


func espejo() -> Dictionary:
	return {"direccion": opuesta(direccion), "offset": -offset}
