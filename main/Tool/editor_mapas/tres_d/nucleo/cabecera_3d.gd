class_name Cabecera3D
extends RefCounted
## La cabecera de un mapa 3D en el editor (botón «Mapa…»; docs/EDITOR_MAPAS_3D_TILES.md, «Cabecera»): lo
## que en los mapas 2D son las propiedades del RpgMap, en el JSON del mapa (data/mapas3d/<zona>.json), que
## lee Mapa3DBW2: nombre del lugar y su cartel, música, clima, tipo (exterior, transición de zona, entorno
## de los combates), tabla de encuentros, cámara y color de fondo. Se cambia con un comando (deshacer: el
## historial guarda el JSON).

## place_display de B2W2.
const CARTELES := [[0, "Nunca"], [1, "Siempre"], [2, "Solo al continuar"], [3, "Nunca al continuar"]]
## Tipo de la zona para las transiciones de los warps (GetMapTransitionEffectType de B2W2).
const ZONAS := [[0, "Ciudad o ruta"], [1, "Cueva"], [2, "Acceso o edificio"], [3, "Agua"], [4, "Interior"], [5, "Otro"]]
const ENTORNOS := [["ground", "Exterior"], ["cave", "Cueva"], ["indoor", "Interior"]]
const MUSICA := "data/music"
const ENCUENTROS := "data/encounters"
## La cámara de B2W2 (la de Ciudad Hiún) si el mapa no trae.
const CAMARA := {"distancia": 237, "pitch": 9688, "yaw": 0, "fov": 3640, "cerca": 1.0, "lejos": 1024.0, "objetivo": [0.0, 4.0, 0.0]}


## Los .tres de una carpeta del proyecto (res://), ordenados.
static func recursos(raiz_abs: String, carpeta: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(raiz_abs.path_join(carpeta)):
		if f.ends_with(".tres"):
			out.append("res://" + carpeta.path_join(f))
	out.sort()
	return out


static func climas() -> PackedStringArray:
	return PackedStringArray(RpgWeather.Kind.keys())


static func nombre_clima(clave: String) -> String:
	var k: int = RpgWeather.Kind.get(clave, 0)
	return String(RpgWeather.NAMES.get(k, clave))


## Ángulos de la DS (65536 = vuelta) a grados y al revés.
static func a_grados(idx: float) -> float:
	return idx / 65536.0 * 360.0


static func a_idx(grados: float) -> int:
	return int(round(grados / 360.0 * 65536.0))


## La cámara del mapa (la de B2W2 si no trae).
static func camara(info: Dictionary) -> Dictionary:
	var c: Dictionary = CAMARA.duplicate(true)
	c.merge(info.get("camara", {}), true)
	return c


## Cambia campos del JSON del mapa (valor null = quitar la clave): un paso de deshacer.
class Cambiar extends Comando3D:
	var cambio: Dictionary

	func _init(c: Dictionary) -> void:
		cambio = c

	func aplicar(doc: Mapa3DDoc) -> void:
		for k in cambio:
			if cambio[k] == null:
				doc.info.erase(k)
			else:
				doc.info[k] = cambio[k]
		doc.cambiado.emit()

	func nombre() -> String:
		return "Cabecera del mapa"
