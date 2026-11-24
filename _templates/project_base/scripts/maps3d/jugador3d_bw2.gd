class_name Jugador3DBW2
extends Node3D
## El jugador en un mapa 3D de B2W2 (Mapa3DBW2): anda por casillas sobre el terreno del mapa y se
## dibuja como los actores de B2W2, un billboard que mira a la cámara (BillboardActorScene_Draw,
## src/gfl/billboard.c), en el hijo `sprite`.
##
## `position` es el pie del jugador (centro de la casilla, a la altura del suelo). El sprite:
## - Tamaño: el de B2W2, que dibuja el cuadro de un actor de 32×32 de ±1 con escala 2
##   (BILLBOARD_SCALES[0], field_actor_drawdata.c) en una escena de escala 7: 28 unidades, 0,875 por
##   píxel. Para que se vea como en su hoja (cada píxel de la hoja, un cuadrado de píxeles de pantalla
##   del mismo tamaño) va a un número entero de píxeles de pantalla por píxel de la hoja, con el texel
##   exacto (sin filtrar) y alineado a la rejilla de la pantalla. Mapa3DBW2 ajusta el campo de visión
##   para que ese entero sea justo el tamaño de B2W2 (`_ajustar_campo_de_vision`).
## - Profundidad: B2W2 dibuja los actores con la proyección movida un poco hacia la cámara
##   (objectProjectionMatrixOffset, FieldRenderPhase2_Fieldmap en src/ov036/fieldmap.c) para que el
##   billboard, que se inclina hacia atrás, no se meta en el edificio que tiene detrás. Aquí el sprite
##   se queda donde está y su profundidad es la de un plano vertical por el pie, `PROFUNDIDAD`
##   unidades hacia la cámara (Billboard3DBW2.VERTEX_PLANO): no se mete en lo de detrás y lo que tiene
##   delante (una roca, un cartel) lo tapa. Antes se adelantaba 28 unidades enteras por la línea de
##   visión y se dibujaba encima de lo que tenía hasta casi dos casillas por delante.
## La hoja es la de B2W2 en el orden de Nova: 3 columnas (quieto, paso 1, paso 2) y 8 filas (andar
## arriba, abajo, izquierda, derecha; luego correr en el mismo orden).
## Andar: 16 fotogramas por casilla a 60 por segundo (8 a 30, como B2W2); correr (B): la mitad.
## Lleva su sombra (Sombra3DBW2, fldeff_shadow.c). Lo que hace el juego encima del mapa (hablar,
## Surf, el menú) está en Campo3DBW2, que lo para con `bloqueado`.

const PIXEL_BW2 := 0.875
const MARCO := 32
## Adelanto del sprite hacia la cámara por la línea de visión (0: en su sitio; la profundidad la da el
## plano, PROFUNDIDAD).
const ADELANTO := 0.0
## Cuánto se adelanta hacia la cámara el plano de profundidad de los actores (jugador, NPC,
## seguidores). Los efectos van a la mitad (la montura del Surf: queda detrás del jugador).
const PROFUNDIDAD := 4.0
const FOTOGRAMAS_ANDAR := 16
const FOTOGRAMAS_CORRER := 8
## Fotogramas que tarda en girarse sin moverse cuando se pulsa otra dirección (toque corto = girar).
const FOTOGRAMAS_GIRO := 6

## Empieza un paso de `desde` a `hacia` en la dirección `dir` (los efectos de suelo, Suelo3DBW2).
signal paso_empezado(desde: Vector2i, hacia: Vector2i, dir: int)
## Termina un paso en `casilla` (los efectos de suelo y los encuentros).
signal paso_terminado(casilla: Vector2i, dir: int)
## Se pone en una casilla sin andar (al cargar el mapa, al volver de un combate…).
signal colocado(casilla: Vector2i)
## Ha intentado andar hacia `dir` y la casilla no deja pasar (lo mira Warps3DBW2: los warps de pared,
## como CheckWallWarpEvent de B2W2, se cogen empujando contra ellos).
signal choque(dir: int)

var mapa: Mapa3DBW2
var hoja: Texture2D
var sprite: MeshInstance3D
var casilla := Vector2i.ZERO
var direccion := RpgConst.DIR_SOUTH
var moviendo := false
var corriendo := false
## Píxeles de pantalla por píxel de la hoja (lo calcula ajustar_a_pantalla).
var escala_pantalla := 1
## Píxeles del cuadro de la hoja (32 los personajes; un Pokémon seguidor grande, 64).
var marco := MARCO
## Lado del cuadro del sprite en unidades (32 × 0,875, encogido por el adelanto).
var lado := MARCO * PIXEL_BW2
var _material: ShaderMaterial
## Parado por el juego (mensaje, menú, Surf): no lee la cruceta (acaba el paso que lleve).
var bloqueado := false
## Surfeando (Surf3DBW2): Mapa3DBW2.puede_pasar le deja ir solo por el agua.
var surfeando := false
## Altura del sprite sobre los pies, en unidades (saltos y el vaivén de Surf); la sombra no sube.
var elevacion := 0.0
## Va por encima de un puente (RejillaTiles3D.puentes): su altura es la del tablero y por debajo no choca.
var en_puente := false
## Saltando un saliente (el paso de ahora es un salto: arco, sin seguir el suelo).
var saltando_saliente := false
## Fotogramas del salto de un saliente y lo que sube (en píxeles del sprite), como el JUMP de B2W2.
const FOTOGRAMAS_SALIENTE := 16
const ALTURA_SALIENTE := 10.0
var sombra: Sombra3DBW2
## La casilla no lleva sombra (ActorTerrainEffect_UpdateShadowVisible de B2W2: solo las casillas con el
## flag 0x80 la tienen; la hierba alta y el agua, no). Se mira al colocarse y al acabar cada paso.
var sin_sombra := false
## Flag de casilla «con sombra» (16 bits de arriba del tipo de casilla de B2W2).
const FLAG_SOMBRA := 0x80

var _desde := Vector3.ZERO
var _hasta := Vector3.ZERO
var _paso := 0
var _duracion := FOTOGRAMAS_ANDAR
var _pie := 0
var _giro := 0


func _ready() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	# El pie (centro del borde de abajo) en el origen.
	quad.center_offset = Vector3(0.0, 0.5, 0.0)
	_material = ShaderMaterial.new()
	_material.shader = _shader_sprite()
	_material.set_shader_parameter("hoja", hoja)
	if hoja != null:
		_material.set_shader_parameter("tam", Vector2(hoja.get_size()))
	sprite = MeshInstance3D.new()
	sprite.name = "Sprite"
	sprite.mesh = quad
	sprite.material_override = _material
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.top_level = true
	add_child(sprite)
	sprite.global_position = global_position
	sombra = Sombra3DBW2.new()
	add_child(sombra)
	_cuadro(0)


static var _shader: Shader


## Cambia la hoja del sprite (la de andar o la de Surf).
func cambiar_hoja(t: Texture2D) -> void:
	hoja = t
	if _material != null:
		_material.set_shader_parameter("hoja", hoja)
		if hoja != null:
			_material.set_shader_parameter("tam", Vector2(hoja.get_size()))
	_cuadro(0)

## Billboard (lo orienta ajustar_a_pantalla) con el texel exacto del cuadro `region` de la hoja.
static func _shader_sprite() -> Shader:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
// El texel exacto de la hoja (nearest, sin filtrar) dentro del cuadro `region`.
uniform sampler2D hoja : source_color, filter_nearest, repeat_disable;
uniform vec2 tam = vec2(96.0, 256.0);
uniform vec4 region = vec4(0.0, 32.0, 32.0, 32.0);
%s
void fragment() {
	ivec2 t = ivec2(floor(region.xy + clamp(UV, 0.0, 0.9999) * region.zw));
	vec4 c = texelFetch(hoja, t, 0);
	if (c.a < 0.5) discard;
	ALBEDO = c.rgb;
}
""" % Billboard3DBW2.VERTEX_PLANO
	return _shader


## Pone al jugador en una casilla del mundo, mirando a `dir`.
func colocar(c: Vector2i, dir: int, sobre_puente := false) -> void:
	casilla = c
	direccion = dir
	moviendo = false
	en_puente = sobre_puente
	saltando_saliente = false
	elevacion = 0.0 if not surfeando else elevacion
	position = _suelo(Mapa3DBW2.centro_casilla(c))
	_cuadro(0)
	_sombra_de_casilla()
	colocado.emit(c)


## ¿Lleva sombra la casilla en la que está? (ActorTerrainEffect_IsShadowTile: el flag 0x80).
func _sombra_de_casilla() -> void:
	if mapa == null:
		return
	var t := mapa.terreno_en(Mapa3DBW2.centro_casilla(casilla))
	sin_sombra = not t.is_empty() and ((int(t["tipo"]) >> 16) & FLAG_SOMBRA) == 0


func _suelo(p: Vector3) -> Vector3:
	return Vector3(p.x, mapa.altura_actor(p, en_puente) if mapa != null else 0.0, p.z)


func _physics_process(_delta: float) -> void:
	if mapa == null:
		return
	if moviendo:
		_avanzar()
		return
	if bloqueado:
		return
	var held := RpgInput.read_held()
	var dir := RpgInput.dpad_to_direction(held)
	corriendo = (held & RpgInput.B) != 0
	if dir == RpgConst.DIR_NONE:
		_giro = 0
		_cuadro(0)
		return
	if dir != direccion:
		direccion = dir
		_giro = FOTOGRAMAS_GIRO
		_cuadro(0)
		return
	if _giro > 0:
		_giro -= 1
		return
	intentar_paso(dir)


## Da un paso hacia `dir` si la casilla de destino no bloquea. Devuelve si ha empezado a moverse.
## `forzar`: sin mirar si se puede pasar (entrar por un warp de pared, salir de él al llegar).
func intentar_paso(dir: int, forzar := false) -> bool:
	direccion = dir
	var destino := casilla + _vector(dir)
	if not forzar and not mapa.puede_pasar(casilla, destino, en_puente):
		_cuadro(0)
		choque.emit(dir)
		return false
	saltando_saliente = mapa.es_salto(casilla, destino) and not en_puente
	en_puente = mapa.sobre_puente_tras(casilla, destino, en_puente)
	_desde = position
	_hasta = Mapa3DBW2.centro_casilla(destino)
	casilla = destino
	_paso = 0
	_duracion = FOTOGRAMAS_CORRER if corriendo else FOTOGRAMAS_ANDAR
	if saltando_saliente:
		_duracion = FOTOGRAMAS_SALIENTE
		_hasta = _suelo(_hasta)
	_pie = 1 - _pie
	moviendo = true
	paso_empezado.emit(casilla - _vector(dir), casilla, dir)
	return true


func _avanzar() -> void:
	_paso += 1
	var t := float(_paso) / _duracion
	if saltando_saliente:
		# El salto de un saliente: un arco del borde de arriba al suelo de abajo (no sigue el acantilado).
		position = _desde.lerp(_hasta, t)
		elevacion = 4.0 * t * (1.0 - t) * ALTURA_SALIENTE * PIXEL_BW2
	else:
		position = _suelo(_desde.lerp(_hasta, t))
	# Primera mitad del paso: el pie (alternando 1 y 2); segunda mitad: quieto.
	_cuadro(1 + _pie if _paso <= _duracion / 2 else 0)
	if _paso >= _duracion:
		moviendo = false
		if saltando_saliente:
			saltando_saliente = false
			elevacion = 0.0
		position = _suelo(_hasta)
		_sombra_de_casilla()
		paso_terminado.emit(casilla, direccion)


## Coloca el sprite para la cámara: mirando a ella (billboard), adelantado `ADELANTO` por la línea de
## visión, a `escala_pantalla` píxeles de pantalla por píxel de la hoja y con el pie en un borde de
## píxel (así cada píxel de la hoja ocupa exactamente escala × escala píxeles). `alto` es el alto real
## en píxeles de la imagen 3D. `escala_fija` > 0 usa esa escala (los NPC, la del jugador). La sombra
## se queda en el suelo; el sprite sube `elevacion`.
func ajustar_a_pantalla(cam: Camera3D, alto: float, escala_fija := 0) -> void:
	if sprite == null or cam == null:
		return
	var pie := global_position + Vector3.UP * elevacion
	var hacia_cam := cam.global_position - pie
	var dist := hacia_cam.length()
	if dist < 1.0:
		return
	var adelante := -cam.global_basis.z
	var tan_mitad := tan(deg_to_rad(cam.fov) / 2.0)
	var prof_pie := (pie - cam.global_position).dot(adelante)
	var pos := pie + hacia_cam / dist * minf(ADELANTO, dist * 0.5)
	var prof := (pos - cam.global_position).dot(adelante)
	# Píxeles de pantalla por unidad a la profundidad del pie y del sprite.
	var ppu_pie := alto / (2.0 * prof_pie * tan_mitad)
	var ppu := alto / (2.0 * prof * tan_mitad)
	# Con el campo de visión que ajusta Mapa3DBW2 sale entero (salvo redondeo de coma flotante).
	escala_pantalla = escala_fija if escala_fija > 0 else maxi(1, roundi(PIXEL_BW2 * ppu_pie))
	lado = marco * escala_pantalla / ppu
	var b := cam.global_basis.orthonormalized()
	# Alinear el pie (centro del borde de abajo; el ancho, 32 × escala, es par) a un borde de píxel.
	var vista := cam.get_viewport().get_visible_rect().size
	var factor := alto / vista.y if vista.y > 0 else 1.0
	var px := cam.unproject_position(pos) * factor
	pos += b.x * ((roundf(px.x) - px.x) / ppu) - b.y * ((roundf(px.y) - px.y) / ppu)
	sprite.global_transform = Transform3D(b.scaled_local(Vector3(lado, lado, lado)), pos)
	Billboard3DBW2.poner_plano(_material, pie, PROFUNDIDAD)
	if sombra != null:
		sombra.visible = sprite.visible and not surfeando and not sin_sombra
		sombra.seguir(cam, alto, global_position, escala_pantalla)


## Poses del jugador de B2W2 (usar una MO, encontrar un objeto): res://data/characters/bw2/poses.json
## (lo escribe tools/rpg/build_bw2_overworld.py). Cada pose: una tira de fotogramas en orden
## (graphics/characters/bw2/<nate|rosa>/<hoja>) y su ritmo [fotograma, ticks a fps]. Se puede cambiar
## la hoja por otra con el mismo orden de fotogramas.
const POSES := "res://data/characters/bw2/poses.json"

## Mientras hace una pose, el andar no cambia el cuadro.
var en_pose := false
var _hoja_antes_pose: Texture2D


## La pose `nombre` («mo», «objeto») de poses.json o {}.
static func datos_pose(nombre: String) -> Dictionary:
	if not FileAccess.file_exists(POSES):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(POSES))
	return (d.get("poses", {}) as Dictionary).get(nombre, {}) if d is Dictionary else {}


## La hoja de la pose para el aspecto del jugador (Nate o Rosa).
static func hoja_pose(nombre: String) -> Texture2D:
	var p := datos_pose(nombre)
	if p.is_empty():
		return null
	var chica := PlayerData.current != null and PlayerData.current.appearance == 1
	var ruta := "res://graphics/characters/bw2/%s/%s" % ["rosa" if chica else "nate", String(p.get("hoja", ""))]
	return load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null


## Hace la pose `nombre` (como PlayerSetSpecialSequence de B2W2): cambia a su hoja y pasa sus
## fotogramas a su ritmo; se queda en el último hasta terminar_pose(). Corrutina.
func reproducir_pose(nombre: String) -> void:
	var p := datos_pose(nombre)
	var tex := hoja_pose(nombre)
	if p.is_empty() or tex == null or _material == null:
		return
	if not en_pose:
		_hoja_antes_pose = hoja
	en_pose = true
	_material.set_shader_parameter("hoja", tex)
	_material.set_shader_parameter("tam", Vector2(tex.get_size()))
	var marco: Array = p.get("marco", [MARCO, MARCO])
	var fps := float(p.get("fps", 30))
	for paso: Array in p.get("fotogramas", []):
		var f := int(paso[0])
		_material.set_shader_parameter("region", Vector4(f * int(marco[0]), 0, int(marco[0]), int(marco[1])))
		await get_tree().create_timer(float(paso[1]) / fps).timeout


## Vuelve a la hoja de antes de la pose (PlayerSetSpecialSequence 8 de B2W2).
func terminar_pose() -> void:
	if not en_pose:
		return
	en_pose = false
	cambiar_hoja(_hoja_antes_pose if _hoja_antes_pose != null else hoja)


func _cuadro(columna: int) -> void:
	if hoja == null or _material == null or en_pose:
		return
	var fila := 0
	match direccion:
		RpgConst.DIR_NORTH: fila = 0
		RpgConst.DIR_SOUTH: fila = 1
		RpgConst.DIR_WEST: fila = 2
		RpgConst.DIR_EAST: fila = 3
	var filas := int(hoja.get_height()) / MARCO
	# Hojas de una columna (la de Surf de B2W2): siempre la misma imagen por dirección.
	columna = mini(columna, maxi(1, int(hoja.get_width()) / MARCO) - 1)
	if corriendo and moviendo and filas >= 8:
		fila += 4
	_material.set_shader_parameter("region", Vector4(columna * MARCO, fila * MARCO, MARCO, MARCO))


static func _vector(dir: int) -> Vector2i:
	match dir:
		RpgConst.DIR_NORTH: return Vector2i(0, -1)
		RpgConst.DIR_SOUTH: return Vector2i(0, 1)
		RpgConst.DIR_WEST: return Vector2i(-1, 0)
		RpgConst.DIR_EAST: return Vector2i(1, 0)
	return Vector2i.ZERO


# --- Lo que usan los scripts .pks (ScriptMapa3DBW2): los nombres de ObjectEvent -------------------

## Su número en los scripts (applymovement, removeobject…; el jugador, 255).
var local_id := 0
var single_movement_active := false

var facing_direction: int:
	get:
		return direccion

var current_coords: Vector2i:
	get:
		return casilla


func is_standing_still() -> bool:
	return not moviendo


func freeze() -> void:
	bloqueado = true


func unfreeze() -> void:
	bloqueado = false


func player_freeze() -> void:
	bloqueado = true


func stop_avatar() -> void:
	pass


func clear_held_movement_if_active() -> void:
	pass


## Gira hacia `dir` sin moverse (turnobject).
func object_event_turn(dir: int) -> void:
	if dir in [RpgConst.DIR_SOUTH, RpgConst.DIR_NORTH, RpgConst.DIR_WEST, RpgConst.DIR_EAST]:
		direccion = dir
		_cuadro(0)
