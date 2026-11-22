extends RefCounted
## Sprites de overworld para el editor de mapas (paquete 2B): lee los .tres de RpgObjectGraphics
## del PROYECTO como texto (con TscnDocumento; nunca load(), porque sus res:// son del proyecto y no
## de Nova), carga su hoja con ProyectoMapas.textura y da el fotograma de cada dirección igual que
## ObjectEvent._editor_preview: imagen RpgAnims.STANDARD[FACE_ANIM_NUMS[dir]] (inanimados: la 0) y
## RpgObjectGraphics.frame_region (frame_map, east_frame_map y volteo).
##
## Lo usan la capa de eventos del lienzo (ui/lienzo/capa_eventos.gd), el selector de sprite y la
## lista del inspector. Caché por ruta absoluta y fecha del .tres (estática: se comparte).

## Direcciones (CONTRATOS.md 1.2): 1 sur, 2 norte, 3 oeste, 4 este.
const SUR := 1
const NORTE := 2
const OESTE := 3
const ESTE := 4
const NOMBRES_DIRECCION: PackedStringArray = ["—", "Sur", "Norte", "Oeste", "Este"]
## movement_type que mira a cada dirección (RpgConst.MOVEMENT_TYPE_FACE_*), por dirección.
const MOVIMIENTO_MIRAR: PackedInt32Array = [8, 8, 7, 9, 10]
const MOVIMIENTO_INVISIBLE := 76      # RpgConst.MOVEMENT_TYPE_INVISIBLE
const MOVIMIENTO_JUGADOR := 11        # RpgConst.MOVEMENT_TYPE_PLAYER

## {ruta_abs: {"fecha": int, "grafico": RpgObjectGraphics (o null), "textura_ruta": String}}
static var _cache: Dictionary = {}


## El RpgObjectGraphics de un .tres del proyecto (con su textura cargada), o null si no se puede leer.
static func leer(proyecto: ProyectoMapas, ruta_res: String) -> RpgObjectGraphics:
	if proyecto == null or ruta_res.is_empty():
		return null
	var abs := proyecto.a_abs(ruta_res)
	if not FileAccess.file_exists(abs):
		return null
	var fecha := FileAccess.get_modified_time(abs)
	var c: Dictionary = _cache.get(abs, {})
	if not c.is_empty() and c["fecha"] == fecha:
		return c["grafico"]
	var g := _desde_tres(proyecto, abs)
	_cache[abs] = {"fecha": fecha, "grafico": g}
	return g


static func vaciar_cache() -> void:
	_cache.clear()


## Dirección inicial de un movement_type (= ObjectEvent.initial_facing_direction).
static func direccion_de_movimiento(movimiento: int) -> int:
	var t := RpgMovementTables.INITIAL_FACING
	return t[movimiento] if movimiento >= 0 and movimiento < t.size() else SUR


## [región: Rect2, voltear: bool] del fotograma quieto mirando a `direccion`.
static func fotograma(g: RpgObjectGraphics, direccion: int) -> Array:
	if g == null:
		return [Rect2(), false]
	var d := clampi(direccion, 0, ObjectEvent.FACE_ANIM_NUMS.size() - 1)
	var imagen := 0
	var voltear := false
	if not g.inanimate:
		var paso: Array = RpgAnims.STANDARD[ObjectEvent.FACE_ANIM_NUMS[d]][0]
		imagen = paso[0]
		voltear = paso[2]
	return g.frame_region(imagen, voltear)


## Desplazamiento del sprite respecto a la esquina de su casilla (como ObjectEvent: pies en la casilla).
static func desplazamiento(g: RpgObjectGraphics) -> Vector2:
	if g == null:
		return Vector2.ZERO
	return Vector2(8 - g.frame_size.x / 2, 16 - g.frame_size.y)


## Textura del fotograma (para iconos de listas y vistas previas). Sin volteo: el este se voltea
## en la propia vista previa (TextureRect.flip_h) con fotograma()[1].
static func icono(g: RpgObjectGraphics, direccion: int = SUR) -> Texture2D:
	if g == null or g.texture == null:
		return null
	var a := AtlasTexture.new()
	a.atlas = g.texture
	a.region = fotograma(g, direccion)[0]
	return a


## Nombre corto para listas: la ruta bajo data/characters/ sin «.tres» («bw2/nate»).
static func nombre_corto(ruta_res: String) -> String:
	var r := ruta_res.trim_prefix("res://data/characters/")
	return r.trim_suffix(".tres")


static func _desde_tres(proyecto: ProyectoMapas, abs: String) -> RpgObjectGraphics:
	var doc := TscnDocumento.leer(abs)
	if not doc.error.is_empty():
		return null
	var res: TscnSeccion = null
	for s: TscnSeccion in doc.secciones:
		if s.cabecera == "resource":
			res = s
			break
	if res == null:
		return null
	var g := RpgObjectGraphics.new()
	var tex: Variant = res.valor("texture") if res.tiene("texture") else null
	if tex is TscnRef and (tex as TscnRef).clase == &"ExtResource":
		var ext := doc.ext((tex as TscnRef).id)
		if ext != null:
			g.texture = proyecto.textura(ext.atributo("path"))
	var fs: Variant = res.valor("frame_size", Vector2i(16, 32))
	if fs is Vector2i:
		g.frame_size = fs
	var fm: Variant = res.valor("frame_map", PackedInt32Array())
	if fm is PackedInt32Array or fm is Array:
		g.frame_map = PackedInt32Array(fm)
	var em: Variant = res.valor("east_frame_map", {})
	if em is Dictionary:
		g.east_frame_map = em
	var inan: Variant = res.valor("inanimate", false)
	g.inanimate = inan is bool and inan
	var at: Variant = res.valor("anim_table", 1)
	if at is int:
		g.anim_table = at
	return g
