@tool
class_name ObjectEvent
extends Node2D
## Objeto del mapa (personaje, NPC, cartel...): port de `struct ObjectEvent` y de
## pokeemerald/src/event_object_movement.c.
##
## - Coordenadas por casilla: current/previous/initial (previous = casilla que acaba de dejar;
##   durante un paso el objeto ocupa las dos, por eso bloquea ambas).
## - Acciones de movimiento (MOVEMENT_ACTION_*): "held" (jugador y scripts) o "single" (las
##   que lanzan los tipos de movimiento de los NPC), avanzadas tick a tick como en el GBA.
## - Tipos de movimiento (MOVEMENT_TYPE_*): las máquinas de estados de los NPC.
## - Colisión: get_collision_at_coords() = GetCollisionAtCoords().
## - Elevación y comportamiento de la casilla, prioridad de dibujo por elevación.
## Los nombres de los métodos siguen a las funciones de C (en snake_case) para poder
## compararlos con el original.

const TILE := 16

## Tipos de movimiento ofrecidos en el inspector (los de RpgConst.MOVEMENT_TYPE_*).
const MOVEMENT_TYPE_HINT := "NONE,LOOK_AROUND,WANDER_AROUND,WANDER_UP_AND_DOWN,WANDER_DOWN_AND_UP,WANDER_LEFT_AND_RIGHT,WANDER_RIGHT_AND_LEFT,FACE_UP,FACE_DOWN,FACE_LEFT,FACE_RIGHT,PLAYER,BERRY_TREE_GROWTH,FACE_DOWN_AND_UP,FACE_LEFT_AND_RIGHT,FACE_UP_AND_LEFT,FACE_UP_AND_RIGHT,FACE_DOWN_AND_LEFT,FACE_DOWN_AND_RIGHT,FACE_DOWN_UP_AND_LEFT,FACE_DOWN_UP_AND_RIGHT,FACE_UP_LEFT_AND_RIGHT,FACE_DOWN_LEFT_AND_RIGHT,ROTATE_COUNTERCLOCKWISE,ROTATE_CLOCKWISE,WALK_UP_AND_DOWN,WALK_DOWN_AND_UP,WALK_LEFT_AND_RIGHT,WALK_RIGHT_AND_LEFT,WALK_SEQUENCE_UP_RIGHT_LEFT_DOWN,WALK_SEQUENCE_RIGHT_LEFT_DOWN_UP,WALK_SEQUENCE_DOWN_UP_RIGHT_LEFT,WALK_SEQUENCE_LEFT_DOWN_UP_RIGHT,WALK_SEQUENCE_UP_LEFT_RIGHT_DOWN,WALK_SEQUENCE_LEFT_RIGHT_DOWN_UP,WALK_SEQUENCE_DOWN_UP_LEFT_RIGHT,WALK_SEQUENCE_RIGHT_DOWN_UP_LEFT,WALK_SEQUENCE_LEFT_UP_DOWN_RIGHT,WALK_SEQUENCE_UP_DOWN_RIGHT_LEFT,WALK_SEQUENCE_RIGHT_LEFT_UP_DOWN,WALK_SEQUENCE_DOWN_RIGHT_LEFT_UP,WALK_SEQUENCE_RIGHT_UP_DOWN_LEFT,WALK_SEQUENCE_UP_DOWN_LEFT_RIGHT,WALK_SEQUENCE_LEFT_RIGHT_UP_DOWN,WALK_SEQUENCE_DOWN_LEFT_RIGHT_UP,WALK_SEQUENCE_UP_LEFT_DOWN_RIGHT,WALK_SEQUENCE_DOWN_RIGHT_UP_LEFT,WALK_SEQUENCE_LEFT_DOWN_RIGHT_UP,WALK_SEQUENCE_RIGHT_UP_LEFT_DOWN,WALK_SEQUENCE_UP_RIGHT_DOWN_LEFT,WALK_SEQUENCE_DOWN_LEFT_UP_RIGHT,WALK_SEQUENCE_LEFT_UP_RIGHT_DOWN,WALK_SEQUENCE_RIGHT_DOWN_LEFT_UP,COPY_PLAYER,COPY_PLAYER_OPPOSITE,COPY_PLAYER_COUNTERCLOCKWISE,COPY_PLAYER_CLOCKWISE,TREE_DISGUISE,MOUNTAIN_DISGUISE,COPY_PLAYER_IN_GRASS,COPY_PLAYER_OPPOSITE_IN_GRASS,COPY_PLAYER_COUNTERCLOCKWISE_IN_GRASS,COPY_PLAYER_CLOCKWISE_IN_GRASS,BURIED,WALK_IN_PLACE_DOWN,WALK_IN_PLACE_UP,WALK_IN_PLACE_LEFT,WALK_IN_PLACE_RIGHT,JOG_IN_PLACE_DOWN,JOG_IN_PLACE_UP,JOG_IN_PLACE_LEFT,JOG_IN_PLACE_RIGHT,RUN_IN_PLACE_DOWN,RUN_IN_PLACE_UP,RUN_IN_PLACE_LEFT,RUN_IN_PLACE_RIGHT,INVISIBLE,WALK_SLOWLY_IN_PLACE_DOWN,WALK_SLOWLY_IN_PLACE_UP,WALK_SLOWLY_IN_PLACE_LEFT,WALK_SLOWLY_IN_PLACE_RIGHT"

# --- Tablas de event_object_movement.c / movement_type_func_tables.h
const DIRECTION_TO_VECTORS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1)]
const OPPOSITE_DIRECTIONS: PackedByteArray = [2, 1, 4, 3, 8, 7, 6, 5]
const MOVEMENT_DELAYS_MEDIUM: PackedInt32Array = [32, 64, 96, 128]
const STANDARD_DIRECTIONS: PackedByteArray = [1, 2, 3, 4]
const UP_AND_DOWN_DIRECTIONS: PackedByteArray = [1, 2]
const LEFT_AND_RIGHT_DIRECTIONS: PackedByteArray = [3, 4]
const COUNTERCLOCKWISE_DIRECTIONS: PackedByteArray = [1, 4, 3, 1, 2]
const CLOCKWISE_DIRECTIONS: PackedByteArray = [1, 3, 4, 2, 1]
const FACE_ANIM_NUMS: PackedByteArray = [0, 0, 1, 2, 3, 0, 0, 1, 1]
## sPlayerDirectionsForCopy[initDir - 1][moveDir - 1]
const PLAYER_DIRECTIONS_FOR_COPY: Array = [[2, 1, 4, 3], [1, 2, 3, 4], [3, 4, 2, 1], [4, 3, 1, 2]]
## sPlayerDirectionToCopyDirection[copyInitDir - 1][playerMoveDir - 1]
const PLAYER_DIRECTION_TO_COPY_DIRECTION: Array = [[2, 1, 4, 3], [1, 2, 3, 4], [4, 3, 1, 2], [3, 4, 2, 1]]
const ELEVATION_TO_PRIORITY: PackedByteArray = [2, 2, 2, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 0, 0, 2]
const ELEVATION_TO_SUBPRIORITY: PackedByteArray = [115, 115, 83, 115, 83, 115, 83, 115, 83, 115, 83, 115, 83, 0, 0, 115]
## RUNFOLLOW_* -> gGetVectorDirectionFuncs
enum { RUNFOLLOW_ANY, RUNFOLLOW_NORTH_SOUTH, RUNFOLLOW_EAST_WEST, RUNFOLLOW_NORTH_WEST, RUNFOLLOW_NORTH_EAST,
	RUNFOLLOW_SOUTH_WEST, RUNFOLLOW_SOUTH_EAST, RUNFOLLOW_NORTH_SOUTH_WEST, RUNFOLLOW_NORTH_SOUTH_EAST,
	RUNFOLLOW_NORTH_EAST_WEST, RUNFOLLOW_SOUTH_EAST_WEST }
const TRAINER_TYPE_NONE := 0
const TRAINER_TYPE_NORMAL := 1
const TRAINER_TYPE_ALL_DIRECTIONS := 2
const TRAINER_TYPE_BURIED := 3

## Jump: sJumpInitDisplacements / sJumpDisplacements / sJumpY_* (por tipo)
const JUMP_INIT_DISPLACEMENTS: PackedInt32Array = [0, 1, 1]
const JUMP_DISPLACEMENTS: PackedInt32Array = [0, 0, 1]
const JUMP_Y: Array = [
	[-4, -6, -8, -10, -11, -12, -12, -12, -11, -10, -9, -8, -6, -4, 0, 0],
	[0, -2, -3, -4, -5, -6, -6, -6, -5, -5, -4, -3, -2, 0, 0, 0],
	[-2, -4, -6, -8, -9, -10, -10, -10, -9, -8, -6, -5, -3, -2, 0, 0],
]
const JUMP_HALFWAY := 1
const JUMP_FINISHED := 255
## sStepTimes por velocidad (MOVE_SPEED_*) y píxeles por tick de cada paso.
const STEP_TIMES: PackedInt32Array = [16, 8, 6, 4, 2]
const STEP_PIXELS: Array = [
	[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	[2, 2, 2, 2, 2, 2, 2, 2],
	[2, 3, 3, 2, 3, 3],
	[4, 4, 4, 4],
	[8, 8],
]

# --- Plantilla (lo que en pokeemerald va en el JSON del mapa)
@export var graphics: RpgObjectGraphics:
	set(v):
		graphics = v
		if Engine.is_editor_hint() and is_inside_tree():
			_editor_preview()
@export_custom(PROPERTY_HINT_ENUM, MOVEMENT_TYPE_HINT) var movement_type: int = RpgConst.MOVEMENT_TYPE_FACE_DOWN:
	set(v):
		movement_type = v
		if Engine.is_editor_hint() and is_inside_tree():
			_editor_preview()
@export_range(0, 15) var range_x: int = 0
@export_range(0, 15) var range_y: int = 0
@export_range(0, 15) var elevation: int = 3
## Entrenador que te ve (TRAINER_TYPE_* de pokeemerald; EvType_GetSightType de B2W2): NORMAL mira
## solo hacia donde está mirando (TRAINER_SIGHT_FACING), TODAS_DIRECCIONES a los cuatro lados
## (TRAINER_SIGHT_ALL_DIRS) y ESCONDIDO es el de pokeemerald (mira al frente). Con visión, al verte se
## acerca con el «!» y corre su script (RpgTrainerSight, docs/ENTRENADORES.md).
@export_enum("NINGUNO:0", "NORMAL:1", "TODAS_DIRECCIONES:2", "ESCONDIDO:3") var trainer_type: int = TRAINER_TYPE_NONE
## Casillas que ve (GetActorUserParam(actor, 0) en B2W2).
@export_range(0, 15) var trainer_range: int = 0
## Entrenador (TRAINER_X = data/trainers/x.tres) cuando no tiene script: se le habla o te ve y lucha
## con las frases de su TrainerData (intro_text, lose_text, after_text). Con script_label, el
## entrenador es el del primer trainerbattle de su script y esto no hace falta.
@export var trainer := ""
## Texto que dice al hablarle con A (msgbox). Vacío = solo emite RpgMap.object_interacted.
@export_multiline var message: String = ""
## Número del objeto en el mapa (local id de pokeemerald): applymovement(2, ...), removeobject(2).
## 0 = sin número (en los scripts se le puede nombrar por el nombre de su nodo).
@export var local_id: int = 0
## Script .pks al hablarle con A: una etiqueta del script_file del mapa, o "res://x.pks:Etiqueta".
## Si tiene, manda sobre `message` (docs/SCRIPTING.md).
@export var script_label: String = ""
## Si este flag está puesto, el objeto no sale en el mapa (FLAG_HIDE_* de pokeemerald). removeobject
## lo pone.
@export var event_flag: String = ""

# --- Estado (struct ObjectEvent)
var map: RpgMap
var sprite := RpgSprite.new()
var active: bool = false
var single_movement_active: bool = false
var trigger_ground_effects_on_move: bool = false
var trigger_ground_effects_on_stop: bool = false
var disable_covering_ground_effects: bool = false
var landing_jump: bool = false
var held_movement_active: bool = false
var held_movement_finished: bool = false
var frozen: bool = false
var facing_direction_locked: bool = false
var disable_anim: bool = false
var enable_anim: bool = false
var inanimate: bool = false
var invisible: bool = false
var tracked_by_camera: bool = false
var is_player: bool = false
var has_shadow: bool = false
var sprite_anim_paused_backup: bool = false
var disable_jump_landing_ground_effect: bool = false
var fixed_priority: bool = false
var current_elevation: int = 0
var previous_elevation: int = 0
var initial_coords := Vector2i.ZERO
var current_coords := Vector2i.ZERO
var previous_coords := Vector2i.ZERO
var facing_direction: int = RpgConst.DIR_SOUTH
var movement_direction: int = RpgConst.DIR_SOUTH
var previous_movement_direction: int = RpgConst.DIR_SOUTH
var movement_action_id: int = RpgConst.MOVEMENT_ACTION_NONE
var current_metatile_behavior: int = 0
var previous_metatile_behavior: int = 0
var direction_sequence_index: int = 0
var player_copyable_movement: int = 0

## Seguir a otro objeto (MOVE_CODE_FOLLOW_PLAYER / FOLLOW_PAIRED_TRAINER de B2W2, ver
## start_following). El líder puede ser el jugador u otro seguidor (cadena de seguidores).
var follow_leader: ObjectEvent = null
## ActorPairSetMoveEnable: con false el seguidor se queda quieto (escenas de script).
var follow_enabled := true
## Animación en el sitio cuando está parado (Pokémon seguidores, como en HGSS).
var idle_anim := false
var _follow_last := Vector2i.ZERO
var _follow_queue: Array = []

var _visual: Sprite2D
## Sombra suave en el suelo (flag shader_character_shadows; RpgMap.refresh_post_fx la enciende).
static var soft_shadows := false
## Opacidad y ancho de la sombra (respecto al ancho del sprite).
static var soft_shadow_alpha := 0.42
static var soft_shadow_width := 0.62
static var _soft_shadow_texture: Texture2D
var _soft_shadow: Sprite2D
var _shadow_effect: Node
## El globo de emoción de la acción emote_* en curso (RpgFieldEffects.start_emotion_bubble).
var _emote: RpgFieldEffects.Effect

## Acciones de movimiento de Nova, después de las de pokeemerald (rpg_const.gd se genera): los globos
## de B2W2 que pokeemerald no tiene (ACMD_MARK_WAIT_ELLIPSIS / ACMD_MARK_WAIT_NOTE).
const MOVEMENT_ACTION_EMOTE_ELLIPSIS := 158
const MOVEMENT_ACTION_EMOTE_NOTE := 159
## Acción emote_* -> tipo de globo (RpgFieldEffects.EMOTION_*).
const EMOTE_ACTIONS := {
	RpgConst.MOVEMENT_ACTION_EMOTE_EXCLAMATION_MARK: 0,
	RpgConst.MOVEMENT_ACTION_EMOTE_QUESTION_MARK: 1,
	MOVEMENT_ACTION_EMOTE_NOTE: 2,
	MOVEMENT_ACTION_EMOTE_ELLIPSIS: 3,
	RpgConst.MOVEMENT_ACTION_EMOTE_HEART: 4,
}


# ---------------------------------------------------------------------------
# Creación (InitObjectEventStateFromTemplate + TrySetupObjectEventSprite)
# ---------------------------------------------------------------------------

func _ready() -> void:
	_ensure_visual()
	if Engine.is_editor_hint():
		_editor_preview()


func _ensure_visual() -> void:
	if _visual != null:
		return
	_visual = Sprite2D.new()
	_visual.name = "Sprite"
	_visual.centered = false
	_visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_visual, false, Node.INTERNAL_MODE_FRONT)


func _editor_preview() -> void:
	_ensure_visual()
	if graphics == null:
		_visual.texture = null
		return
	var dir: int = initial_facing_direction(movement_type)
	var image: int = RpgAnims.STANDARD[FACE_ANIM_NUMS[dir]][0][0] if not graphics.inanimate else 0
	var flip: bool = RpgAnims.STANDARD[FACE_ANIM_NUMS[dir]][0][2] if not graphics.inanimate else false
	_apply_frame(image, flip)
	_visual.position = Vector2(8 - graphics.frame_size.x / 2, 16 - graphics.frame_size.y)


static func initial_facing_direction(type: int) -> int:
	return RpgMovementTables.INITIAL_FACING[type] if type < RpgMovementTables.INITIAL_FACING.size() else RpgConst.DIR_SOUTH


## Coloca el objeto en el mapa: la posición del nodo (esquina de la casilla) da las coordenadas.
func spawn(m: RpgMap) -> void:
	map = m
	var tile := Vector2i((position / TILE).floor())
	position = Vector2.ZERO
	active = true
	trigger_ground_effects_on_move = true
	initial_coords = tile
	current_coords = tile
	previous_coords = tile
	current_elevation = elevation
	previous_elevation = elevation
	previous_movement_direction = initial_facing_direction(movement_type)
	set_object_event_direction(previous_movement_direction)
	if movement_type_has_range(movement_type):
		if range_x == 0:
			range_x += 1
		if range_y == 0:
			range_y += 1
	if movement_type == RpgConst.MOVEMENT_TYPE_INVISIBLE:
		invisible = true
	sprite.x = tile.x * TILE
	sprite.y = tile.y * TILE
	_set_graphics(graphics)
	if not inanimate:
		sprite.start_anim(FACE_ANIM_NUMS[facing_direction])
	set_object_subpriority_by_elevation(previous_elevation, 1)
	_spawned()


## Para subclases (PlayerAvatar).
func _spawned() -> void:
	pass


func _set_graphics(g: RpgObjectGraphics) -> void:
	graphics = g
	inanimate = g != null and g.inanimate
	sprite.anims = g.get_anims() if g != null else RpgAnims.STANDARD


## ObjectEventSetGraphicsId: cambia el gráfico conservando la animación (bici, surf...).
func set_graphics(g: RpgObjectGraphics) -> void:
	_set_graphics(g)
	sprite.anim_beginning = true


static func movement_type_has_range(type: int) -> bool:
	return (type >= RpgConst.MOVEMENT_TYPE_WANDER_AROUND and type <= RpgConst.MOVEMENT_TYPE_WANDER_RIGHT_AND_LEFT) \
		or (type >= RpgConst.MOVEMENT_TYPE_WALK_UP_AND_DOWN and type <= RpgConst.MOVEMENT_TYPE_COPY_PLAYER_CLOCKWISE) \
		or (type >= RpgConst.MOVEMENT_TYPE_COPY_PLAYER_IN_GRASS and type <= RpgConst.MOVEMENT_TYPE_COPY_PLAYER_CLOCKWISE_IN_GRASS)


# ---------------------------------------------------------------------------
# Dibujo
# ---------------------------------------------------------------------------

## Copia el estado del sprite del GBA al nodo: posición, fotograma, volteo y prioridad.
func sync_visual() -> void:
	_ensure_visual()
	if graphics == null:
		_visual.visible = false
		return
	_apply_frame(sprite.image_value, sprite.h_flip)
	# El nodo sigue la posición del sprite en el mapa (la cámara del jugador cuelga de él);
	# el dibujo añade x2/y2 (altura del salto, balanceo del surf).
	position = Vector2(sprite.x, sprite.y)
	_visual.position = Vector2(sprite.x2 + 8 - graphics.frame_size.x / 2, sprite.y2 + 16 - graphics.frame_size.y)
	_visual.visible = not invisible and not sprite.invisible
	_visual.z_index = RpgMap.sprite_z(sprite.priority, sprite.subpriority)
	_visual.z_as_relative = false
	_update_soft_shadow()
	# Parado: alterna con el fotograma de paso (los Pokémon se mueven en el sitio, como en HGSS).
	if idle_anim and not held_movement_active and map != null and sprite.image_value <= 2 \
			and (map.frame_count / 16) % 2 == 1:
		_apply_frame([3, 5, 7][sprite.image_value], sprite.h_flip)


## Elipse difuminada bajo los pies, en el suelo (no sube con los saltos), detrás del sprite. No la
## llevan los objetos inanimados (carteles...) ni durante la sombra de salto de Esmeralda.
func _update_soft_shadow() -> void:
	var want := soft_shadows and not inanimate and graphics != null and _visual.visible and not has_shadow
	if not want:
		if _soft_shadow != null:
			_soft_shadow.visible = false
		return
	if _soft_shadow == null:
		_soft_shadow = Sprite2D.new()
		_soft_shadow.name = "SoftShadow"
		_soft_shadow.texture = soft_shadow_texture()
		_soft_shadow.z_as_relative = false
		add_child(_soft_shadow, false, Node.INTERNAL_MODE_FRONT)
	_soft_shadow.visible = true
	var w := float(graphics.frame_size.x) * soft_shadow_width
	_soft_shadow.scale = Vector2(w / 32.0, w / 32.0 * 0.36)
	_soft_shadow.position = Vector2(8, 14)
	_soft_shadow.modulate.a = soft_shadow_alpha
	_soft_shadow.z_index = _visual.z_index - 1


## Textura de la sombra suave (degradado radial negro, 32 × 32).
static func soft_shadow_texture() -> Texture2D:
	if _soft_shadow_texture == null:
		var g := Gradient.new()
		g.set_color(0, Color(0, 0, 0, 1))
		g.set_color(1, Color(0, 0, 0, 0))
		g.add_point(0.55, Color(0, 0, 0, 0.75))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 32
		t.height = 32
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		_soft_shadow_texture = t
	return _soft_shadow_texture


## Poses de B2W2 (usar una MO, encontrar un objeto): res://data/characters/bw2/poses.json (lo escribe
## tools/rpg/build_bw2_overworld.py; cada una, una tira de fotogramas en orden y su ritmo). Solo con
## gráficos de B2W2 (la hoja de la pose está junto a la de andar: graphics/characters/bw2/<quien>/).
const POSES_BW2 := "res://data/characters/bw2/poses.json"
## Mientras dura una pose, la animación normal no cambia el cuadro.
var pose_activa := false


## Hace la pose `nombre` («objeto», «mo»): pasa sus fotogramas a su ritmo y se queda en el último hasta
## terminar_pose(). No hace nada si los gráficos no son de B2W2 o no hay pose. Corrutina.
func reproducir_pose(nombre: String) -> void:
	if graphics == null or graphics.texture == null or not graphics.texture.resource_path.contains("/characters/bw2/"):
		return
	if not FileAccess.file_exists(POSES_BW2):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(POSES_BW2))
	var p: Dictionary = (d.get("poses", {}) as Dictionary).get(nombre, {}) if d is Dictionary else {}
	var ruta := graphics.texture.resource_path.get_base_dir().path_join(String(p.get("hoja", "")))
	if p.is_empty() or not ResourceLoader.exists(ruta):
		return
	_ensure_visual()
	var tex: Texture2D = load(ruta)
	var marco: Array = p.get("marco", [32, 32])
	var fps := float(p.get("fps", 30))
	pose_activa = true
	_visual.texture = tex
	_visual.region_enabled = true
	_visual.flip_h = false
	for paso: Array in p.get("fotogramas", []):
		if not pose_activa:
			return
		_visual.region_rect = Rect2(int(paso[0]) * int(marco[0]), 0, int(marco[0]), int(marco[1]))
		await get_tree().create_timer(float(paso[1]) / fps).timeout


## Vuelve al cuadro normal tras una pose.
func terminar_pose() -> void:
	if not pose_activa:
		return
	pose_activa = false
	_apply_frame(sprite.image_value, sprite.h_flip)


## Enseña `tex` (p. ej. el icono del objeto encontrado) encima de la cabeza, subiendo un poco.
## Devuelve el nodo (se borra con queue_free).
func mostrar_icono_encima(tex: Texture2D) -> Sprite2D:
	if tex == null:
		return null
	_ensure_visual()
	var ancho := _visual.region_rect.size.x if _visual.region_enabled else 16.0
	var s := Sprite2D.new()
	s.name = "IconoEncima"
	s.texture = tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = Vector2(ancho / 2.0, -2.0)
	s.z_index = 5
	add_child(s, false, Node.INTERNAL_MODE_FRONT)
	var tw := s.create_tween()
	tw.tween_property(s, "position:y", -12.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	return s


func _apply_frame(image: int, h_flip: bool) -> void:
	if graphics == null or graphics.texture == null or pose_activa:
		return
	var r: Array = graphics.frame_region(image, h_flip)
	_visual.texture = graphics.texture
	_visual.region_enabled = true
	_visual.region_rect = r[0]
	_visual.flip_h = r[1]


## Posición del centro del sprite en píxeles del mundo (para cámara y efectos).
func get_pixel_position() -> Vector2i:
	return Vector2i(sprite.x + sprite.x2, sprite.y + sprite.y2)


# ---------------------------------------------------------------------------
# Utilidades de dirección
# ---------------------------------------------------------------------------

static func dir_vector(direction: int) -> Vector2i:
	return DIRECTION_TO_VECTORS[direction] if direction >= 0 and direction < 9 else Vector2i.ZERO


## GetOppositeDirection
static func get_opposite_direction(direction: int) -> int:
	if direction == RpgConst.DIR_NONE or direction > OPPOSITE_DIRECTIONS.size():
		return direction
	return OPPOSITE_DIRECTIONS[direction - 1]


## dirn_to_anim: acción de movimiento para una dirección (S, N, O, E -> base + 0..3).
static func dir_action(base: int, direction: int) -> int:
	if direction > RpgConst.DIR_EAST or direction == RpgConst.DIR_NONE:
		return base
	return base + direction - 1


static func get_face_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_FACE_DOWN, d)
static func get_walk_slow_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_WALK_SLOW_DOWN, d)
static func get_walk_normal_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_WALK_NORMAL_DOWN, d)
static func get_walk_fast_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_WALK_FAST_DOWN, d)
static func get_ride_water_current_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_RIDE_WATER_CURRENT_DOWN, d)
static func get_walk_faster_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_WALK_FASTER_DOWN, d)
static func get_slide_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_SLIDE_DOWN, d)
static func get_player_run_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_PLAYER_RUN_DOWN, d)
static func get_jump2_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_JUMP_2_DOWN, d)
static func get_jump_in_place_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_DOWN, d)
static func get_jump_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_JUMP_DOWN, d)
static func get_jump_special_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_JUMP_SPECIAL_DOWN, d)
static func get_walk_in_place_slow_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_SLOW_DOWN, d)
static func get_walk_in_place_normal_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_NORMAL_DOWN, d)
static func get_walk_in_place_fast_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_FAST_DOWN, d)
static func get_walk_in_place_faster_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_FASTER_DOWN, d)
static func get_acro_wheelie_face_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_FACE_DOWN, d)
static func get_acro_pop_wheelie_face_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_POP_WHEELIE_DOWN, d)
static func get_acro_end_wheelie_face_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_END_WHEELIE_FACE_DOWN, d)
static func get_acro_wheelie_hop_face_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_HOP_FACE_DOWN, d)
static func get_acro_wheelie_hop_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_HOP_DOWN, d)
static func get_acro_wheelie_jump_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_JUMP_DOWN, d)
static func get_acro_wheelie_in_place_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_IN_PLACE_DOWN, d)
static func get_acro_pop_wheelie_move_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_POP_WHEELIE_MOVE_DOWN, d)
static func get_acro_wheelie_move_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_MOVE_DOWN, d)
static func get_acro_end_wheelie_move_direction_movement_action(d: int) -> int: return dir_action(RpgConst.MOVEMENT_ACTION_ACRO_END_WHEELIE_MOVE_DOWN, d)


## GetDirectionToFace
static func get_direction_to_face(x: int, y: int, tx: int, ty: int) -> int:
	if x > tx:
		return RpgConst.DIR_WEST
	if x < tx:
		return RpgConst.DIR_EAST
	if y > ty:
		return RpgConst.DIR_NORTH
	return RpgConst.DIR_SOUTH


# ---------------------------------------------------------------------------
# Estado básico
# ---------------------------------------------------------------------------

## SetObjectEventDirection
func set_object_event_direction(direction: int) -> void:
	previous_movement_direction = facing_direction
	if not facing_direction_locked:
		facing_direction = direction
	movement_direction = direction


## ShiftObjectEventCoords
func shift_coords(x: int, y: int) -> void:
	previous_coords = current_coords
	current_coords = Vector2i(x, y)


## ShiftStillObjectEventCoords
func shift_still_coords() -> void:
	shift_coords(current_coords.x, current_coords.y)


## MoveObjectEventToMapCoords: teletransporta el objeto (sin animación).
func move_to_map_coords(x: int, y: int) -> void:
	previous_coords = Vector2i(x, y)
	current_coords = Vector2i(x, y)
	sprite.x = x * TILE
	sprite.y = y * TILE
	sprite.x2 = 0
	sprite.y2 = 0


## FreezeObjectEvent
func freeze() -> bool:
	if held_movement_active or frozen:
		return true
	frozen = true
	sprite_anim_paused_backup = sprite.anim_paused
	sprite.anim_paused = true
	return false


## UnfreezeObjectEvent
func unfreeze() -> void:
	if active and frozen:
		frozen = false
		sprite.anim_paused = sprite_anim_paused_backup


## ObjectEventDoesElevationMatch
func does_elevation_match(elev: int) -> bool:
	if current_elevation != 0 and elev != 0 and current_elevation != elev:
		return false
	return true


# ---------------------------------------------------------------------------
# Movimiento "held" y "single"
# ---------------------------------------------------------------------------

## ObjectEventIsMovementOverridden
func is_movement_overridden() -> bool:
	return single_movement_active or held_movement_active


## ObjectEventIsHeldMovementActive
func is_held_movement_active() -> bool:
	return held_movement_active and movement_action_id != RpgConst.MOVEMENT_ACTION_NONE


## ObjectEventSetHeldMovement. Devuelve true si NO se pudo (ya hay un movimiento).
func set_held_movement(action_id: int) -> bool:
	if is_movement_overridden():
		return true
	unfreeze()
	movement_action_id = action_id
	held_movement_active = true
	held_movement_finished = false
	sprite.data[2] = 0
	return false


## ObjectEventForceSetHeldMovement
func force_set_held_movement(action_id: int) -> void:
	clear_held_movement_if_active()
	set_held_movement(action_id)


## ObjectEventClearHeldMovementIfActive
func clear_held_movement_if_active() -> void:
	if held_movement_active:
		clear_held_movement()


## ObjectEventClearHeldMovement
func clear_held_movement() -> void:
	movement_action_id = RpgConst.MOVEMENT_ACTION_NONE
	held_movement_active = false
	held_movement_finished = false
	sprite.data[1] = 0
	sprite.data[2] = 0


## ObjectEventCheckHeldMovementStatus: 0 en curso, 1 terminado, 16 sin movimiento.
func check_held_movement_status() -> int:
	if held_movement_active:
		return 1 if held_movement_finished else 0
	return 16


## ObjectEventClearHeldMovementIfFinished
func clear_held_movement_if_finished() -> int:
	var status := check_held_movement_status()
	if status != 0 and status != 16:
		clear_held_movement_if_active()
	return status


## ObjectEventGetHeldMovementActionId
func get_held_movement_action_id() -> int:
	return movement_action_id if held_movement_active else RpgConst.MOVEMENT_ACTION_NONE


## ObjectEventSetSingleMovement
func set_single_movement(action_id: int) -> void:
	movement_action_id = action_id
	sprite.data[2] = 0


## ObjectEventExecSingleMovementAction
func exec_single_movement_action() -> bool:
	if _exec_action():
		movement_action_id = RpgConst.MOVEMENT_ACTION_NONE
		sprite.data[2] = 0
		return true
	return false


## ClearObjectEventMovement
func clear_object_event_movement() -> void:
	single_movement_active = false
	held_movement_active = false
	held_movement_finished = false
	movement_action_id = RpgConst.MOVEMENT_ACTION_NONE
	sprite.data[1] = 0


## Callback del sprite: el tipo de movimiento (MovementType_*), una vez por fotograma.
func sprite_callback() -> void:
	update_current_movement()


## UpdateObjectEventCurrentMovement
func update_current_movement() -> void:
	do_ground_effects_on_spawn()
	try_enable_anim()
	if follow_leader != null:
		_follow_step()
	if is_held_movement_active():
		if _exec_action():
			held_movement_finished = true
	elif not frozen and follow_leader == null:
		while _movement_type_step():
			pass
	do_ground_effects_on_begin_step()
	do_ground_effects_on_finish_step()
	if disable_anim:
		sprite.anim_paused = true
	sprite.invisible = invisible
	update_subpriority()


## TryEnableObjectEventAnim
func try_enable_anim() -> void:
	if enable_anim:
		sprite.anim_paused = false
		disable_anim = false
		enable_anim = false


# ---------------------------------------------------------------------------
# Acciones de movimiento (gMovementActionFuncs)
# ---------------------------------------------------------------------------

## Ejecuta el paso actual (sprite.data[2] = sActionFuncId) de la acción movement_action_id.
func _exec_action() -> bool:
	var id := movement_action_id
	var step: int = sprite.data[2]
	if EMOTE_ACTIONS.has(id):
		return _emote_action(EMOTE_ACTIONS[id], step)
	if id <= RpgConst.MOVEMENT_ACTION_FACE_RIGHT:
		if step == 0:
			face_direction(id - RpgConst.MOVEMENT_ACTION_FACE_DOWN + 1)
			return true
		return _pause_sprite_anim()
	if id <= RpgConst.MOVEMENT_ACTION_WALK_SLOW_RIGHT:
		if step == 0:
			init_walk_slow(id - RpgConst.MOVEMENT_ACTION_WALK_SLOW_DOWN + 1)
			step = 1
		if step == 1:
			return _finish_step(update_walk_slow())
		return _pause_sprite_anim()
	if id <= RpgConst.MOVEMENT_ACTION_WALK_NORMAL_RIGHT:
		return _walk_action(id - RpgConst.MOVEMENT_ACTION_WALK_NORMAL_DOWN + 1, RpgConst.MOVE_SPEED_NORMAL, step)
	if id <= RpgConst.MOVEMENT_ACTION_JUMP_2_RIGHT:
		return _jump_action(id - RpgConst.MOVEMENT_ACTION_JUMP_2_DOWN + 1, RpgConst.JUMP_DISTANCE_FAR, RpgConst.JUMP_TYPE_HIGH, step, 0)
	if id <= RpgConst.MOVEMENT_ACTION_DELAY_16:
		if step == 0:
			sprite.data[2] = 1
			sprite.data[3] = [1, 2, 4, 8, 16][id - RpgConst.MOVEMENT_ACTION_DELAY_1]
			step = 1
		if step == 1:
			sprite.data[3] -= 1
			if sprite.data[3] == 0:
				sprite.data[2] = 2
				return true
			return false
		return true
	if id <= RpgConst.MOVEMENT_ACTION_WALK_FAST_RIGHT:
		return _walk_action(id - RpgConst.MOVEMENT_ACTION_WALK_FAST_DOWN + 1, RpgConst.MOVE_SPEED_FAST_1, step)
	if id <= RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_FASTER_RIGHT:
		var group: int = (id - RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_SLOW_DOWN) / 4
		var d: int = (id - RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_SLOW_DOWN) % 4 + 1
		if step == 0:
			var anims: PackedByteArray = [RpgAnims.MOVE_DIRECTION_ANIM_NUMS, RpgAnims.MOVE_DIRECTION_ANIM_NUMS,
				RpgAnims.MOVE_DIRECTION_FAST_ANIM_NUMS, RpgAnims.MOVE_DIRECTION_FASTER_ANIM_NUMS][group]
			init_move_in_place(d, anims[d], [32, 16, 8, 4][group])
			step = 1
		if step == 1:
			if group == 0 and (sprite.data[3] & 1):
				sprite.anim_delay_counter += 1
			return _walk_in_place_step1()
		return _pause_sprite_anim()
	if id <= RpgConst.MOVEMENT_ACTION_RIDE_WATER_CURRENT_RIGHT:
		return _walk_action(id - RpgConst.MOVEMENT_ACTION_RIDE_WATER_CURRENT_DOWN + 1, RpgConst.MOVE_SPEED_FAST_2, step)
	if id <= RpgConst.MOVEMENT_ACTION_WALK_FASTER_RIGHT:
		return _walk_action(id - RpgConst.MOVEMENT_ACTION_WALK_FASTER_DOWN + 1, RpgConst.MOVE_SPEED_FASTER, step)
	if id <= RpgConst.MOVEMENT_ACTION_SLIDE_RIGHT:
		return _walk_action(id - RpgConst.MOVEMENT_ACTION_SLIDE_DOWN + 1, RpgConst.MOVE_SPEED_FASTEST, step)
	if id <= RpgConst.MOVEMENT_ACTION_PLAYER_RUN_RIGHT:
		if step == 0:
			start_running_anim(id - RpgConst.MOVEMENT_ACTION_PLAYER_RUN_DOWN + 1)
			step = 1
		if step == 1:
			return _finish_step(update_movement_normal())
		return _pause_sprite_anim()
	if id == RpgConst.MOVEMENT_ACTION_START_ANIM_IN_DIRECTION:
		if step == 0:
			start_sprite_anim_in_direction(movement_direction, sprite.anim_num)
			return false
		if step == 1:
			return _wait_sprite_anim()
		return _pause_sprite_anim()
	if id <= RpgConst.MOVEMENT_ACTION_JUMP_SPECIAL_RIGHT:
		if step == 0:
			init_jump_special(id - RpgConst.MOVEMENT_ACTION_JUMP_SPECIAL_DOWN + 1)
			step = 1
		if step == 1:
			if do_jump_special_anim():
				sprite.data[2] = 2
				landing_jump = false
				return true
			return false
		return _pause_sprite_anim()
	if id == RpgConst.MOVEMENT_ACTION_FACE_PLAYER or id == RpgConst.MOVEMENT_ACTION_FACE_AWAY_PLAYER:
		if step == 0:
			if map != null and map.player != null:
				var d := get_direction_to_face(current_coords.x, current_coords.y,
					map.player.current_coords.x, map.player.current_coords.y)
				face_direction(d if id == RpgConst.MOVEMENT_ACTION_FACE_PLAYER else get_opposite_direction(d))
			sprite.data[2] = 1
			return true
		return _pause_sprite_anim()
	if id == RpgConst.MOVEMENT_ACTION_LOCK_FACING_DIRECTION or id == RpgConst.MOVEMENT_ACTION_UNLOCK_FACING_DIRECTION:
		if step == 0:
			facing_direction_locked = id == RpgConst.MOVEMENT_ACTION_LOCK_FACING_DIRECTION
			sprite.data[2] = 1
			return true
		return _pause_sprite_anim()
	if id <= RpgConst.MOVEMENT_ACTION_JUMP_RIGHT:
		return _jump_action(id - RpgConst.MOVEMENT_ACTION_JUMP_DOWN + 1, RpgConst.JUMP_DISTANCE_NORMAL, RpgConst.JUMP_TYPE_NORMAL, step, 0)
	if id <= RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_RIGHT:
		return _jump_action(id - RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_DOWN + 1, RpgConst.JUMP_DISTANCE_IN_PLACE, RpgConst.JUMP_TYPE_HIGH, step, 0)
	if id <= RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_RIGHT_LEFT:
		return _jump_action(id - RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_DOWN_UP + 1, RpgConst.JUMP_DISTANCE_IN_PLACE, RpgConst.JUMP_TYPE_NORMAL, step, 1)
	if id == RpgConst.MOVEMENT_ACTION_FACE_ORIGINAL_DIRECTION:
		if step == 0:
			face_direction(initial_facing_direction(movement_type))
			return true
		return _pause_sprite_anim()
	if id >= RpgConst.MOVEMENT_ACTION_ENABLE_JUMP_LANDING_GROUND_EFFECT and id <= RpgConst.MOVEMENT_ACTION_SET_VISIBLE:
		if step == 0:
			match id:
				RpgConst.MOVEMENT_ACTION_ENABLE_JUMP_LANDING_GROUND_EFFECT: disable_jump_landing_ground_effect = false
				RpgConst.MOVEMENT_ACTION_DISABLE_JUMP_LANDING_GROUND_EFFECT: disable_jump_landing_ground_effect = true
				RpgConst.MOVEMENT_ACTION_DISABLE_ANIMATION: inanimate = true
				RpgConst.MOVEMENT_ACTION_RESTORE_ANIMATION: inanimate = graphics != null and graphics.inanimate
				RpgConst.MOVEMENT_ACTION_SET_INVISIBLE: invisible = true
				RpgConst.MOVEMENT_ACTION_SET_VISIBLE: invisible = false
			sprite.data[2] = 1
		return true
	if id >= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_FACE_DOWN and id <= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_FACE_RIGHT:
		if step == 0:
			acro_wheelie_face_direction(id - RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_FACE_DOWN + 1)
			return true
		return _pause_sprite_anim()
	if id >= RpgConst.MOVEMENT_ACTION_ACRO_POP_WHEELIE_DOWN and id <= RpgConst.MOVEMENT_ACTION_ACRO_END_WHEELIE_FACE_RIGHT:
		if step == 0:
			var pop := id <= RpgConst.MOVEMENT_ACTION_ACRO_POP_WHEELIE_RIGHT
			var d: int = (id - (RpgConst.MOVEMENT_ACTION_ACRO_POP_WHEELIE_DOWN if pop else RpgConst.MOVEMENT_ACTION_ACRO_END_WHEELIE_FACE_DOWN)) + 1
			start_sprite_anim_in_direction(d, (RpgAnims.ACRO_WHEELIE_DIRECTION_ANIM_NUMS if pop else RpgAnims.ACRO_END_WHEELIE_DIRECTION_ANIM_NUMS)[d])
			return false
		if step == 1:
			return _wait_sprite_anim()
		return _pause_sprite_anim()
	if id >= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_HOP_FACE_DOWN and id <= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_JUMP_RIGHT:
		var kind: int = (id - RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_HOP_FACE_DOWN) / 4
		var d: int = (id - RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_HOP_FACE_DOWN) % 4 + 1
		if step == 0:
			var dist: int = [RpgConst.JUMP_DISTANCE_IN_PLACE, RpgConst.JUMP_DISTANCE_NORMAL, RpgConst.JUMP_DISTANCE_FAR][kind]
			var type: int = [RpgConst.JUMP_TYPE_LOW, RpgConst.JUMP_TYPE_LOW, RpgConst.JUMP_TYPE_HIGH][kind]
			init_acro_wheelie_jump(d, dist, type)
			step = 1
		if step == 1:
			if do_jump_anim():
				has_shadow = false
				sprite.data[2] = 2
				return true
			return false
		return _pause_sprite_anim()
	if id >= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_IN_PLACE_DOWN and id <= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_IN_PLACE_RIGHT:
		var d := id - RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_IN_PLACE_DOWN + 1
		if step == 0:
			init_move_in_place(d, RpgAnims.ACRO_WHEELIE_PEDAL_DIRECTION_ANIM_NUMS[d], 8)
			step = 1
		if step == 1:
			return _walk_in_place_step1()
		return _pause_sprite_anim()
	if id >= RpgConst.MOVEMENT_ACTION_ACRO_POP_WHEELIE_MOVE_DOWN and id <= RpgConst.MOVEMENT_ACTION_ACRO_END_WHEELIE_MOVE_RIGHT:
		var kind: int = (id - RpgConst.MOVEMENT_ACTION_ACRO_POP_WHEELIE_MOVE_DOWN) / 4
		var d: int = (id - RpgConst.MOVEMENT_ACTION_ACRO_POP_WHEELIE_MOVE_DOWN) % 4 + 1
		if step == 0:
			init_npc_for_movement(d, RpgConst.MOVE_SPEED_FAST_1)
			match kind:
				0:
					sprite.start_anim(RpgAnims.ACRO_WHEELIE_DIRECTION_ANIM_NUMS[facing_direction])
					sprite.seek_anim(0)
				1:
					set_step_anim_handle_alternation(RpgAnims.ACRO_WHEELIE_PEDAL_DIRECTION_ANIM_NUMS[facing_direction])
				2:
					sprite.start_anim(RpgAnims.ACRO_END_WHEELIE_DIRECTION_ANIM_NUMS[facing_direction])
					sprite.seek_anim(0)
			step = 1
		if step == 1:
			return _finish_step(update_movement_normal())
		return _pause_sprite_anim()
	# Acción no portada: termina en el acto.
	return true


## emote_*: el globo sale sobre la cabeza (con su sonido) y la acción acaba cuando se va, como
## ACMD_MARK_WAIT_* de B2W2 (field_actor_acmd.c: espera a FldeffEmotionBubble_IsFinished). En
## pokeemerald la acción acaba al momento y el globo se queda solo; aquí waitmovement espera al globo.
func _emote_action(kind: int, step: int) -> bool:
	if step == 0:
		_emote = null
		if map != null and map.field_effects != null:
			_emote = map.field_effects.start_emotion_bubble(self, kind)
		sprite.data[2] = 1
		return _emote == null
	if step == 1:
		if _emote != null and _emote.alive:
			return false
		_emote = null
		sprite.data[2] = 2
	return true


func _finish_step(done: bool) -> bool:
	if done:
		sprite.data[2] = 2
	return done


## MovementAction_PauseSpriteAnim
func _pause_sprite_anim() -> bool:
	sprite.anim_paused = true
	return true


## MovementAction_WaitSpriteAnim
func _wait_sprite_anim() -> bool:
	if sprite.anim_ended:
		sprite.data[2] = 2
		return true
	return false


## MovementAction_WalkInPlace_Step1
func _walk_in_place_step1() -> bool:
	sprite.data[3] -= 1
	if sprite.data[3] == 0:
		sprite.data[2] = 2
		sprite.anim_paused = true
		return true
	return false


func _walk_action(d: int, speed: int, step: int) -> bool:
	if step == 0:
		init_movement_normal(d, speed)
		step = 1
	if step == 1:
		return _finish_step(update_movement_normal())
	return _pause_sprite_anim()


## Jump / Jump2 / JumpInPlace (turn = 1: JumpInPlace*_* que se dan la vuelta a mitad)
func _jump_action(d: int, distance: int, type: int, step: int, turn: int) -> bool:
	if step == 0:
		init_jump_regular(d, distance, type)
		step = 1
	if step == 1:
		var done := do_jump_in_place_anim() if turn else do_jump_anim()
		if done:
			has_shadow = false
			sprite.data[2] = 2
			return true
		return false
	return _pause_sprite_anim()


## FaceDirection
func face_direction(direction: int) -> void:
	set_object_event_direction(direction)
	shift_still_coords()
	set_step_anim(RpgAnims.MOVE_DIRECTION_ANIM_NUMS[facing_direction])
	sprite.anim_paused = true
	sprite.data[2] = 1


## AcroWheelieFaceDirection
func acro_wheelie_face_direction(direction: int) -> void:
	set_object_event_direction(direction)
	shift_still_coords()
	set_step_anim(RpgAnims.ACRO_WHEELIE_PEDAL_DIRECTION_ANIM_NUMS[direction])
	sprite.anim_paused = true
	sprite.data[2] = 1


## StartSpriteAnimInDirection
func start_sprite_anim_in_direction(direction: int, anim: int) -> void:
	sprite.set_and_start_anim(anim, 0)
	set_object_event_direction(direction)
	sprite.data[2] = 1


## InitNpcForMovement
func init_npc_for_movement(direction: int, speed: int) -> void:
	var v := dir_vector(direction)
	set_object_event_direction(direction)
	shift_coords(current_coords.x + v.x, current_coords.y + v.y)
	# SetSpriteDataForNormalStep
	sprite.data[3] = direction
	sprite.data[4] = speed
	sprite.data[5] = 0
	sprite.anim_paused = false
	trigger_ground_effects_on_move = true
	sprite.data[2] = 1


## InitMovementNormal (sDirectionAnimFuncsBySpeed)
func init_movement_normal(direction: int, speed: int) -> void:
	init_npc_for_movement(direction, speed)
	var table: PackedByteArray = [RpgAnims.MOVE_DIRECTION_ANIM_NUMS, RpgAnims.MOVE_DIRECTION_FAST_ANIM_NUMS,
		RpgAnims.MOVE_DIRECTION_FAST_ANIM_NUMS, RpgAnims.MOVE_DIRECTION_FASTER_ANIM_NUMS,
		RpgAnims.MOVE_DIRECTION_FASTEST_ANIM_NUMS][speed]
	set_step_anim_handle_alternation(table[facing_direction])


## StartRunningAnim
func start_running_anim(direction: int) -> void:
	init_npc_for_movement(direction, RpgConst.MOVE_SPEED_FAST_1)
	set_step_anim_handle_alternation(RpgAnims.RUNNING_DIRECTION_ANIM_NUMS[facing_direction])


## UpdateMovementNormal
func update_movement_normal() -> bool:
	if npc_take_step():
		shift_still_coords()
		trigger_ground_effects_on_stop = true
		sprite.anim_paused = true
		return true
	return false


## NpcTakeStep: avanza los píxeles de este tick según la tabla de la velocidad.
func npc_take_step() -> bool:
	var speed: int = sprite.data[4]
	if sprite.data[5] >= STEP_TIMES[speed]:
		return false
	var px: int = STEP_PIXELS[speed][sprite.data[5]]
	var v := dir_vector(sprite.data[3])
	sprite.x += v.x * px
	sprite.y += v.y * px
	sprite.data[5] += 1
	return sprite.data[5] >= STEP_TIMES[speed]


## InitWalkSlow (InitNpcForWalkSlow + SetWalkSlowSpriteData)
func init_walk_slow(direction: int) -> void:
	var v := dir_vector(direction)
	set_object_event_direction(direction)
	shift_coords(current_coords.x + v.x, current_coords.y + v.y)
	sprite.data[3] = direction
	sprite.data[4] = 0
	sprite.data[5] = 0
	sprite.anim_paused = false
	trigger_ground_effects_on_move = true
	sprite.data[2] = 1
	set_step_anim_handle_alternation(RpgAnims.MOVE_DIRECTION_ANIM_NUMS[facing_direction])


## UpdateWalkSlow / UpdateWalkSlowAnim: 1 píxel cada 2 ticks.
func update_walk_slow() -> bool:
	if not (sprite.data[4] & 1):
		var v := dir_vector(sprite.data[3])
		sprite.x += v.x
		sprite.y += v.y
		sprite.data[5] += 1
	sprite.data[4] += 1
	if sprite.data[5] > 15:
		shift_still_coords()
		trigger_ground_effects_on_stop = true
		sprite.anim_paused = true
		return true
	return false


## InitMoveInPlace
func init_move_in_place(direction: int, anim_num: int, duration: int) -> void:
	set_object_event_direction(direction)
	set_step_anim_handle_alternation(anim_num)
	sprite.anim_paused = false
	sprite.data[2] = 1
	sprite.data[3] = duration


## InitJump
func init_jump(direction: int, distance: int, type: int) -> void:
	set_object_event_direction(direction)
	var v := dir_vector(direction) * JUMP_INIT_DISPLACEMENTS[distance]
	shift_coords(current_coords.x + v.x, current_coords.y + v.y)
	# SetJumpSpriteData
	sprite.data[3] = direction
	sprite.data[4] = distance
	sprite.data[5] = type
	sprite.data[6] = 0
	sprite.data[2] = 1
	sprite.anim_paused = false
	trigger_ground_effects_on_move = true
	disable_covering_ground_effects = true


## InitJumpRegular
func init_jump_regular(direction: int, distance: int, type: int) -> void:
	init_jump(direction, distance, type)
	set_step_anim_handle_alternation(RpgAnims.MOVE_DIRECTION_ANIM_NUMS[facing_direction])
	do_shadow_field_effect()


## InitJumpSpecial (subir/bajar del Pokémon de surf)
func init_jump_special(direction: int) -> void:
	init_jump(direction, RpgConst.JUMP_DISTANCE_NORMAL, RpgConst.JUMP_TYPE_HIGH)
	sprite.start_anim(RpgAnims.JUMP_SPECIAL_DIRECTION_ANIM_NUMS[direction])


## InitAcroWheelieJump
func init_acro_wheelie_jump(direction: int, distance: int, type: int) -> void:
	init_jump(direction, distance, type)
	sprite.start_anim_if_different(RpgAnims.ACRO_WHEELIE_DIRECTION_ANIM_NUMS[direction])
	do_shadow_field_effect()


## DoJumpSpriteMovement (special = DoJumpSpecialSpriteMovement, la mitad de rápido)
func _do_jump_sprite_movement(special: bool) -> int:
	var distance: int = sprite.data[4]
	var time: int = [16, 16, 32][distance] * (2 if special else 1)
	var shift: int = [0, 0, 1][distance] + (1 if special else 0)
	var result := 0
	if distance != RpgConst.JUMP_DISTANCE_IN_PLACE and (not special or not (sprite.data[6] & 1)):
		var v := dir_vector(sprite.data[3])
		sprite.x += v.x
		sprite.y += v.y
	sprite.y2 = JUMP_Y[sprite.data[5]][sprite.data[6] >> shift]
	sprite.data[6] += 1
	if sprite.data[6] == time >> 1:
		result = JUMP_HALFWAY
	if sprite.data[6] >= time:
		sprite.y2 = 0
		result = JUMP_FINISHED
	return result


## UpdateJumpAnim
func _update_jump_anim(special: bool) -> int:
	var result := _do_jump_sprite_movement(special)
	if result == JUMP_HALFWAY and JUMP_DISPLACEMENTS[sprite.data[4]] != 0:
		var v := dir_vector(movement_direction) * JUMP_DISPLACEMENTS[sprite.data[4]]
		shift_coords(current_coords.x + v.x, current_coords.y + v.y)
		trigger_ground_effects_on_move = true
		disable_covering_ground_effects = true
	elif result == JUMP_FINISHED:
		shift_still_coords()
		trigger_ground_effects_on_stop = true
		landing_jump = true
		sprite.anim_paused = true
	return result


## DoJumpAnim
func do_jump_anim() -> bool:
	return _update_jump_anim(false) == JUMP_FINISHED


## DoJumpSpecialAnim
func do_jump_special_anim() -> bool:
	return _update_jump_anim(true) == JUMP_FINISHED


## DoJumpInPlaceAnim
func do_jump_in_place_anim() -> bool:
	match _update_jump_anim(false):
		JUMP_FINISHED:
			return true
		JUMP_HALFWAY:
			set_object_event_direction(get_opposite_direction(movement_direction))
			set_step_anim(RpgAnims.MOVE_DIRECTION_ANIM_NUMS[facing_direction])
	return false


## SetStepAnimHandleAlternation
func set_step_anim_handle_alternation(anim_num: int) -> void:
	if inanimate:
		return
	sprite.anim_num = anim_num
	if graphics != null and graphics.has_step_anim_table():
		var pos := RpgAnims.STEP_ANIM_POS
		if sprite.anim_cmd_index == pos[0]:
			sprite.anim_cmd_index = pos[3]
		elif sprite.anim_cmd_index == pos[1]:
			sprite.anim_cmd_index = pos[2]
	sprite.seek_anim(sprite.anim_cmd_index)


## SetStepAnim
func set_step_anim(anim_num: int) -> void:
	if inanimate:
		return
	sprite.anim_num = anim_num
	if graphics != null and graphics.has_step_anim_table():
		var pos := RpgAnims.STEP_ANIM_POS
		var anim_pos: int = pos[1]
		if sprite.anim_cmd_index <= pos[0]:
			anim_pos = pos[0]
		sprite.seek_anim(anim_pos)


# ---------------------------------------------------------------------------
# Colisiones (GetCollisionAtCoords y compañía)
# ---------------------------------------------------------------------------

## GetCollisionInDirection
func get_collision_in_direction(direction: int) -> int:
	var v := dir_vector(direction)
	return get_collision_at_coords(current_coords.x + v.x, current_coords.y + v.y, direction)


## GetCollisionAtCoords
func get_collision_at_coords(x: int, y: int, direction: int) -> int:
	if is_coord_outside_movement_range(x, y):
		return RpgConst.COLLISION_OUTSIDE_RANGE
	elif map.get_collision_at(x, y) != 0 or map.is_border_invalid(x, y) \
			or is_metatile_directionally_impassable(x, y, direction):
		return RpgConst.COLLISION_IMPASSABLE
	elif tracked_by_camera and not map.can_camera_move_in_direction(direction):
		return RpgConst.COLLISION_IMPASSABLE
	elif is_elevation_mismatch_at(current_elevation, x, y):
		return RpgConst.COLLISION_ELEVATION_MISMATCH
	elif does_object_collide_with_object_at(x, y):
		return RpgConst.COLLISION_OBJECT_EVENT
	return RpgConst.COLLISION_NONE


## IsCoordOutsideObjectEventMovementRange
func is_coord_outside_movement_range(x: int, y: int) -> bool:
	if range_x != 0:
		if initial_coords.x - range_x > x or initial_coords.x + range_x < x:
			return true
	if range_y != 0:
		if initial_coords.y - range_y > y or initial_coords.y + range_y < y:
			return true
	return false


## IsMetatileDirectionallyImpassable (gOppositeDirectionBlockedMetatileFuncs / gDirectionBlockedMetatileFuncs)
func is_metatile_directionally_impassable(x: int, y: int, direction: int) -> bool:
	if direction < RpgConst.DIR_SOUTH or direction > RpgConst.DIR_EAST:
		return false
	var MB := RpgMetatileBehavior
	var cur := current_metatile_behavior
	var dest := map.get_metatile_behavior_at(x, y)
	var opposite_blocked := false
	var blocked := false
	match direction:
		RpgConst.DIR_SOUTH:
			opposite_blocked = MB.MetatileBehavior_IsSouthBlocked(cur)
			blocked = MB.MetatileBehavior_IsNorthBlocked(dest)
		RpgConst.DIR_NORTH:
			opposite_blocked = MB.MetatileBehavior_IsNorthBlocked(cur)
			blocked = MB.MetatileBehavior_IsSouthBlocked(dest)
		RpgConst.DIR_WEST:
			opposite_blocked = MB.MetatileBehavior_IsWestBlocked(cur)
			blocked = MB.MetatileBehavior_IsEastBlocked(dest)
		RpgConst.DIR_EAST:
			opposite_blocked = MB.MetatileBehavior_IsEastBlocked(cur)
			blocked = MB.MetatileBehavior_IsWestBlocked(dest)
	return opposite_blocked or blocked


## DoesObjectCollideWithObjectAt: ocupa current Y previous coords.
## Los seguidores no bloquean al jugador ni a otros seguidores (se cambian de sitio con él).
func does_object_collide_with_object_at(x: int, y: int) -> bool:
	var p := Vector2i(x, y)
	for o in map.objects:
		if o.active and o != self:
			if o.follow_leader != null and (is_player or follow_leader != null):
				continue
			if o.current_coords == p or o.previous_coords == p:
				if are_elevations_compatible(current_elevation, o.current_elevation):
					return true
	return false


## IsElevationMismatchAt
func is_elevation_mismatch_at(elev: int, x: int, y: int) -> bool:
	if elev == RpgConst.ELEVATION_TRANSITION:
		return false
	var map_elevation := map.get_elevation_at(x, y)
	if map_elevation == RpgConst.ELEVATION_TRANSITION or map_elevation == RpgConst.ELEVATION_MULTI_LEVEL:
		return false
	return map_elevation != elev


## AreElevationsCompatible
static func are_elevations_compatible(a: int, b: int) -> bool:
	if a == RpgConst.ELEVATION_TRANSITION or b == RpgConst.ELEVATION_TRANSITION:
		return true
	return a == b


# ---------------------------------------------------------------------------
# Elevación, comportamiento de casilla, prioridad y efectos de suelo
# ---------------------------------------------------------------------------

## ObjectEventUpdateElevation
func update_elevation() -> void:
	var cur := map.get_elevation_at(current_coords.x, current_coords.y)
	var prev := map.get_elevation_at(previous_coords.x, previous_coords.y)
	if cur == RpgConst.ELEVATION_MULTI_LEVEL or prev == RpgConst.ELEVATION_MULTI_LEVEL:
		return
	current_elevation = cur
	if cur != RpgConst.ELEVATION_TRANSITION and cur != RpgConst.ELEVATION_MULTI_LEVEL:
		previous_elevation = cur


## UpdateObjectEventElevationAndPriority
func update_elevation_and_priority() -> void:
	if fixed_priority:
		return
	update_elevation()
	sprite.priority = ELEVATION_TO_PRIORITY[previous_elevation]


## ObjectEventUpdateMetatileBehaviors
func update_metatile_behaviors() -> void:
	previous_metatile_behavior = map.get_metatile_behavior_at(previous_coords.x, previous_coords.y)
	current_metatile_behavior = map.get_metatile_behavior_at(current_coords.x, current_coords.y)


## SetObjectSubpriorityByElevation (la y relativa a la cámara solo afecta al orden entre filas)
func set_object_subpriority_by_elevation(elev: int, subpriority: int) -> void:
	var cam_y := 0
	if map != null and map.player != null:
		cam_y = map.player.sprite.y - 64
	var y: int = (sprite.y - cam_y + 8) & 0xFF
	y = (16 - (y >> 4)) << 1
	sprite.subpriority = ELEVATION_TO_SUBPRIORITY[elev] + y + subpriority


## ObjectEventUpdateSubpriority
func update_subpriority() -> void:
	if fixed_priority:
		return
	set_object_subpriority_by_elevation(previous_elevation, 1)


## DoGroundEffects_OnSpawn
func do_ground_effects_on_spawn() -> void:
	if trigger_ground_effects_on_move:
		update_elevation_and_priority()
		update_metatile_behaviors()
		trigger_ground_effects_on_move = false
		disable_covering_ground_effects = false


## DoGroundEffects_OnBeginStep
func do_ground_effects_on_begin_step() -> void:
	if trigger_ground_effects_on_move:
		update_elevation_and_priority()
		update_metatile_behaviors()
		if map.field_effects != null:
			map.field_effects.on_begin_step(self)
		trigger_ground_effects_on_move = false
		disable_covering_ground_effects = false


## DoGroundEffects_OnFinishStep
func do_ground_effects_on_finish_step() -> void:
	if trigger_ground_effects_on_stop:
		update_elevation_and_priority()
		update_metatile_behaviors()
		if map.field_effects != null:
			map.field_effects.on_finish_step(self)
		trigger_ground_effects_on_stop = false
		landing_jump = false


## DoShadowFieldEffect
func do_shadow_field_effect() -> void:
	if not has_shadow:
		has_shadow = true
		if map != null and map.field_effects != null:
			map.field_effects.start_shadow(self)


## Hablar con el jugador: el NPC se gira hacia él (faceplayer).
# ---------------------------------------------------------------------------
# Seguir a otro objeto (pair_sys.c y field_actor_movecode_pair.c de B2W2)
# ---------------------------------------------------------------------------

## Empieza a seguir a `leader` (ChangeActorMoveCodeSeq(actor, MOVE_CODE_FOLLOW_PLAYER)): cada vez
## que el líder cambia de casilla, da un paso hacia la que dejó, a su misma velocidad (correr pasa
## a andar rápido, como FieldActorMove_GetPlayerCopyAcmd). Se actualiza justo después del líder.
func start_following(leader: ObjectEvent) -> void:
	follow_leader = leader
	_follow_last = leader.current_coords
	_follow_queue.clear()
	clear_held_movement()
	movement_type = RpgConst.MOVEMENT_TYPE_NONE


func stop_following() -> void:
	follow_leader = null
	_follow_queue.clear()


## Al pasar a un mapa conectado (RpgMapTravel.cross): las casillas recordadas del líder se mueven
## con el resto de coordenadas.
func shift_follow_state(d: Vector2i) -> void:
	_follow_last += d
	for e in _follow_queue:
		e[0] = (e[0] as Vector2i) + d


func is_follower() -> bool:
	return follow_leader != null


## Coloca al seguidor junto a su líder (TryRespawnFollowActor): detrás si se puede pisar; si no,
## a un lado o delante; si no hay sitio, en la misma casilla y oculto hasta que el líder se mueva.
func place_behind_leader() -> void:
	var l := follow_leader
	if l == null:
		return
	var back := get_opposite_direction(l.facing_direction)
	var side := [RpgConst.DIR_WEST, RpgConst.DIR_EAST] if back in [RpgConst.DIR_NORTH, RpgConst.DIR_SOUTH] \
		else [RpgConst.DIR_NORTH, RpgConst.DIR_SOUTH]
	var tile := l.current_coords
	var found := false
	for d in [back, side[0], side[1], l.facing_direction]:
		var t: Vector2i = l.current_coords + dir_vector(d)
		if _can_stand_beside_leader(t):
			tile = t
			found = true
			break
	clear_held_movement()
	move_to_map_coords(tile.x, tile.y)
	current_elevation = l.current_elevation
	previous_elevation = l.previous_elevation
	sprite.priority = l.sprite.priority
	invisible = not found
	# Mira hacia donde mira el líder (o hacia él si está a un lado).
	face_direction(l.facing_direction if tile - l.current_coords == dir_vector(back) or not found
		else _dir_from(l.current_coords - tile))
	clear_held_movement()
	_follow_last = l.current_coords
	_follow_queue.clear()


## Casilla libre junto al líder: dentro del mapa, sin colisión, a su altura, sin agua y sin nadie.
func _can_stand_beside_leader(t: Vector2i) -> bool:
	if map == null or not map.is_inside(t.x, t.y) or map.get_collision_at(t.x, t.y) != 0:
		return false
	var le := map.get_elevation_at(follow_leader.current_coords.x, follow_leader.current_coords.y)
	var e := map.get_elevation_at(t.x, t.y)
	if e != le and e != RpgConst.ELEVATION_TRANSITION and le != RpgConst.ELEVATION_TRANSITION \
			and e != RpgConst.ELEVATION_MULTI_LEVEL and le != RpgConst.ELEVATION_MULTI_LEVEL:
		return false
	if RpgMetatileBehavior.MetatileBehavior_IsSurfableWaterOrUnderwater(map.get_metatile_behavior_at(t.x, t.y)):
		return false
	for o in map.objects:
		if o != self and o.active and o.current_coords == t:
			return false
	return true


func _follow_step() -> void:
	var l := follow_leader
	if not is_instance_valid(l) or not l.active:
		return
	if l.current_coords != _follow_last:
		var action := l.movement_action_id if l.held_movement_active else RpgConst.MOVEMENT_ACTION_WALK_NORMAL_DOWN
		_follow_queue.append([_follow_last, action])
		_follow_last = l.current_coords
	if held_movement_active:
		if not held_movement_finished:
			return
		clear_held_movement()
	if not follow_enabled or frozen:
		return
	while not _follow_queue.is_empty():
		var e: Array = _follow_queue.pop_front()
		var target: Vector2i = e[0]
		var d := target - current_coords
		if d == Vector2i.ZERO:
			continue
		invisible = false
		var dist := absi(d.x) + absi(d.y)
		var straight := d.x == 0 or d.y == 0
		if dist == 1:
			set_held_movement(_follow_action(int(e[1]), _dir_from(d), _follow_queue.size()))
		elif dist == 2 and straight:
			# El líder saltó un bordillo: salta igual.
			set_held_movement(get_jump2_movement_action(_dir_from(d)))
		else:
			# Se quedó lejos (teletransporte, escaleras...): aparece en la casilla.
			move_to_map_coords(target.x, target.y)
			current_elevation = l.current_elevation
			continue
		return


static func _dir_from(d: Vector2i) -> int:
	if absi(d.x) > absi(d.y):
		return RpgConst.DIR_EAST if d.x > 0 else RpgConst.DIR_WEST
	return RpgConst.DIR_SOUTH if d.y > 0 else RpgConst.DIR_NORTH


## Acción del seguidor para la acción del líder (FieldActorMove_GetPlayerCopyAcmd). Si se ha
## quedado atrás (`behind` pasos pendientes), va un punto más rápido para alcanzarlo.
static func _follow_action(leader_action: int, d: int, behind: int) -> int:
	var speed := 1   # 0 lento, 1 normal, 2 rápido, 3 más rápido, 4 deslizarse, 5 corriente
	var a := leader_action
	if a >= RpgConst.MOVEMENT_ACTION_WALK_SLOW_DOWN and a <= RpgConst.MOVEMENT_ACTION_WALK_SLOW_RIGHT:
		speed = 0
	elif a >= RpgConst.MOVEMENT_ACTION_WALK_NORMAL_DOWN and a <= RpgConst.MOVEMENT_ACTION_WALK_NORMAL_RIGHT:
		speed = 1
	elif (a >= RpgConst.MOVEMENT_ACTION_WALK_FAST_DOWN and a <= RpgConst.MOVEMENT_ACTION_WALK_FAST_RIGHT) \
			or (a >= RpgConst.MOVEMENT_ACTION_PLAYER_RUN_DOWN and a <= RpgConst.MOVEMENT_ACTION_PLAYER_RUN_RIGHT):
		speed = 2
	elif a >= RpgConst.MOVEMENT_ACTION_WALK_FASTER_DOWN and a <= RpgConst.MOVEMENT_ACTION_WALK_FASTER_RIGHT:
		speed = 3
	elif a >= RpgConst.MOVEMENT_ACTION_SLIDE_DOWN and a <= RpgConst.MOVEMENT_ACTION_SLIDE_RIGHT:
		speed = 4
	elif a >= RpgConst.MOVEMENT_ACTION_RIDE_WATER_CURRENT_DOWN and a <= RpgConst.MOVEMENT_ACTION_RIDE_WATER_CURRENT_RIGHT:
		speed = 5
	elif a > RpgConst.MOVEMENT_ACTION_WALK_NORMAL_RIGHT:
		speed = 2   # bici acrobática y demás
	if behind >= 2 and speed < 3:
		speed += 1
	match speed:
		0: return get_walk_slow_movement_action(d)
		2: return get_walk_fast_movement_action(d)
		3: return get_walk_faster_movement_action(d)
		4: return get_slide_movement_action(d)
		5: return get_ride_water_current_movement_action(d)
	return get_walk_normal_movement_action(d)


func face_player() -> void:
	if map != null and map.player != null:
		set_held_movement(get_face_direction_movement_action(get_opposite_direction(map.player.facing_direction)))


# ---------------------------------------------------------------------------
# Tipos de movimiento (sMovementTypeCallbacks)
# ---------------------------------------------------------------------------

## Un paso de la máquina de estados del tipo de movimiento (devuelve true para repetir).
func _movement_type_step() -> bool:
	var t := movement_type
	var s: int = sprite.data[1]
	if t == RpgConst.MOVEMENT_TYPE_NONE or t == RpgConst.MOVEMENT_TYPE_PLAYER:
		return false
	if t == RpgConst.MOVEMENT_TYPE_WANDER_AROUND:
		return _mt_wander(s, STANDARD_DIRECTIONS, 3)
	if t == RpgConst.MOVEMENT_TYPE_WANDER_UP_AND_DOWN or t == RpgConst.MOVEMENT_TYPE_WANDER_DOWN_AND_UP:
		return _mt_wander(s, UP_AND_DOWN_DIRECTIONS, 1)
	if t == RpgConst.MOVEMENT_TYPE_WANDER_LEFT_AND_RIGHT or t == RpgConst.MOVEMENT_TYPE_WANDER_RIGHT_AND_LEFT:
		return _mt_wander(s, LEFT_AND_RIGHT_DIRECTIONS, 1)
	if t >= RpgConst.MOVEMENT_TYPE_FACE_UP and t <= RpgConst.MOVEMENT_TYPE_FACE_RIGHT:
		return _mt_face_direction(s)
	if RpgMovementTables.FACE_RANDOM_TYPES.has(t):
		var cfg: Array = RpgMovementTables.FACE_RANDOM_TYPES[t]
		return _mt_face_random(s, cfg[0], cfg[1], cfg[2])
	if t == RpgConst.MOVEMENT_TYPE_ROTATE_COUNTERCLOCKWISE:
		return _mt_rotate(s, COUNTERCLOCKWISE_DIRECTIONS)
	if t == RpgConst.MOVEMENT_TYPE_ROTATE_CLOCKWISE:
		return _mt_rotate(s, CLOCKWISE_DIRECTIONS)
	if t >= RpgConst.MOVEMENT_TYPE_WALK_UP_AND_DOWN and t <= RpgConst.MOVEMENT_TYPE_WALK_RIGHT_AND_LEFT:
		return _mt_walk_back_and_forth(s)
	if RpgMovementTables.WALK_SEQUENCES.has(t):
		return _mt_walk_sequence(s, RpgMovementTables.WALK_SEQUENCES[t])
	if (t >= RpgConst.MOVEMENT_TYPE_COPY_PLAYER and t <= RpgConst.MOVEMENT_TYPE_COPY_PLAYER_CLOCKWISE):
		return _mt_copy_player(s, false)
	if t >= RpgConst.MOVEMENT_TYPE_COPY_PLAYER_IN_GRASS and t <= RpgConst.MOVEMENT_TYPE_COPY_PLAYER_CLOCKWISE_IN_GRASS:
		return _mt_copy_player(s, true)
	if t >= RpgConst.MOVEMENT_TYPE_WALK_IN_PLACE_DOWN and t <= RpgConst.MOVEMENT_TYPE_RUN_IN_PLACE_RIGHT:
		var group: int = (t - RpgConst.MOVEMENT_TYPE_WALK_IN_PLACE_DOWN) / 4
		return _mt_move_in_place(s, [RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_NORMAL_DOWN, RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_FAST_DOWN,
			RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_FASTER_DOWN][group])
	if t >= RpgConst.MOVEMENT_TYPE_WALK_SLOWLY_IN_PLACE_DOWN and t <= RpgConst.MOVEMENT_TYPE_WALK_SLOWLY_IN_PLACE_RIGHT:
		return _mt_move_in_place(s, RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_SLOW_DOWN)
	if t == RpgConst.MOVEMENT_TYPE_INVISIBLE:
		match s:
			0:
				clear_object_event_movement()
				set_single_movement(get_face_direction_movement_action(facing_direction))
				invisible = true
				sprite.data[1] = 1
				return true
			1:
				if exec_single_movement_action():
					sprite.data[1] = 2
					return true
				return false
			_:
				single_movement_active = false
				return false
	# TREE/MOUNTAIN_DISGUISE, BURIED, BERRY_TREE_GROWTH: sin movimiento.
	clear_object_event_movement()
	return false


## SetMovementDelay / WaitForMovementDelay
func _set_movement_delay(t: int) -> void:
	sprite.data[3] = t


func _wait_for_movement_delay() -> bool:
	sprite.data[3] -= 1
	return sprite.data[3] == 0


## MovementType_WanderAround / WanderUpAndDown / WanderLeftAndRight
func _mt_wander(s: int, dirs: PackedByteArray, mask: int) -> bool:
	match s:
		0:
			clear_object_event_movement()
			sprite.data[1] = 1
			return true
		1:
			set_single_movement(get_face_direction_movement_action(facing_direction))
			sprite.data[1] = 2
			return true
		2:
			if not exec_single_movement_action():
				return false
			_set_movement_delay(MOVEMENT_DELAYS_MEDIUM[RpgRandom.next() % 4])
			sprite.data[1] = 3
			return true
		3:
			if _wait_for_movement_delay():
				sprite.data[1] = 4
				return true
			return false
		4:
			var d: int = dirs[RpgRandom.next() & mask]
			set_object_event_direction(d)
			sprite.data[1] = 5
			if get_collision_in_direction(d):
				sprite.data[1] = 1
			return true
		5:
			set_single_movement(get_walk_normal_movement_action(movement_direction))
			single_movement_active = true
			sprite.data[1] = 6
			return true
		_:
			if exec_single_movement_action():
				single_movement_active = false
				sprite.data[1] = 1
			return false


## MovementType_FaceDirection
func _mt_face_direction(s: int) -> bool:
	match s:
		0:
			clear_object_event_movement()
			set_single_movement(get_face_direction_movement_action(facing_direction))
			sprite.data[1] = 1
			return true
		1:
			if exec_single_movement_action():
				sprite.data[1] = 2
				return true
			return false
		_:
			single_movement_active = false
			return false


## MovementType_LookAround y MovementType_Face*And*
func _mt_face_random(s: int, dirs: Array, mask: int, runfollow: int) -> bool:
	match s:
		0:
			clear_object_event_movement()
			sprite.data[1] = 1
			return true
		1:
			set_single_movement(get_face_direction_movement_action(facing_direction))
			sprite.data[1] = 2
			return true
		2:
			if exec_single_movement_action():
				_set_movement_delay(MOVEMENT_DELAYS_MEDIUM[RpgRandom.next() % 4])
				single_movement_active = false
				sprite.data[1] = 3
			return false
		3:
			if _wait_for_movement_delay() or is_trainer_and_close_to_player():
				sprite.data[1] = 4
				return true
			return false
		_:
			var d := try_get_trainer_encounter_direction(runfollow)
			if d == RpgConst.DIR_NONE:
				d = dirs[RpgRandom.next() & mask]
			set_object_event_direction(d)
			sprite.data[1] = 1
			return true


## MovementType_RotateCounterclockwise / RotateClockwise
func _mt_rotate(s: int, dirs: PackedByteArray) -> bool:
	match s:
		0:
			clear_object_event_movement()
			set_single_movement(get_face_direction_movement_action(facing_direction))
			sprite.data[1] = 1
			return true
		1:
			if exec_single_movement_action():
				_set_movement_delay(48)
				sprite.data[1] = 2
			return false
		2:
			if _wait_for_movement_delay() or is_trainer_and_close_to_player():
				sprite.data[1] = 3
			return false
		_:
			var d := try_get_trainer_encounter_direction(RUNFOLLOW_ANY)
			if d == RpgConst.DIR_NONE:
				d = dirs[facing_direction]
			set_object_event_direction(d)
			sprite.data[1] = 0
			return true


## MovementType_WalkBackAndForth
func _mt_walk_back_and_forth(s: int) -> bool:
	match s:
		0:
			clear_object_event_movement()
			sprite.data[1] = 1
			return true
		1:
			var d := initial_facing_direction(movement_type)
			if direction_sequence_index != 0:
				d = get_opposite_direction(d)
			set_object_event_direction(d)
			sprite.data[1] = 2
			return true
		2:
			if direction_sequence_index != 0 and initial_coords == current_coords:
				direction_sequence_index = 0
				set_object_event_direction(get_opposite_direction(movement_direction))
			var collision := get_collision_in_direction(movement_direction)
			var action := get_walk_normal_movement_action(movement_direction)
			if collision == RpgConst.COLLISION_OUTSIDE_RANGE:
				direction_sequence_index += 1
				set_object_event_direction(get_opposite_direction(movement_direction))
				action = get_walk_normal_movement_action(movement_direction)
				collision = get_collision_in_direction(movement_direction)
			if collision != 0:
				action = get_walk_in_place_normal_movement_action(facing_direction)
			set_single_movement(action)
			single_movement_active = true
			sprite.data[1] = 3
			return true
		_:
			if exec_single_movement_action():
				single_movement_active = false
				sprite.data[1] = 1
			return false


## MovementType_WalkSequence* (Step1 específico + MoveNextDirectionInSequence)
func _mt_walk_sequence(s: int, cfg: Array) -> bool:
	match s:
		0:
			clear_object_event_movement()
			sprite.data[1] = 1
			return true
		1:
			var route: Array = cfg[0]
			var axis_same: bool = initial_coords.x == current_coords.x if cfg[2] == "x" else initial_coords.y == current_coords.y
			if direction_sequence_index == cfg[1] and axis_same:
				direction_sequence_index = cfg[1] + 1
			# MoveNextDirectionInSequence
			if direction_sequence_index == 3 and initial_coords == current_coords:
				direction_sequence_index = 0
			set_object_event_direction(route[direction_sequence_index])
			var action := get_walk_normal_movement_action(movement_direction)
			var collision := get_collision_in_direction(movement_direction)
			if collision == RpgConst.COLLISION_OUTSIDE_RANGE:
				direction_sequence_index += 1
				set_object_event_direction(route[direction_sequence_index])
				action = get_walk_normal_movement_action(movement_direction)
				collision = get_collision_in_direction(movement_direction)
			if collision != 0:
				action = get_walk_in_place_normal_movement_action(facing_direction)
			set_single_movement(action)
			single_movement_active = true
			sprite.data[1] = 2
			return true
		_:
			if exec_single_movement_action():
				single_movement_active = false
				sprite.data[1] = 1
			return false


## MovementType_CopyPlayer / CopyPlayerInGrass
func _mt_copy_player(s: int, in_grass: bool) -> bool:
	match s:
		0:
			clear_object_event_movement()
			if direction_sequence_index == 0:
				direction_sequence_index = map.player.facing_direction
			sprite.data[1] = 1
			return true
		1:
			var p := map.player
			if p.movement_action_id == RpgConst.MOVEMENT_ACTION_NONE or p.tile_transition_state == RpgConst.T_TILE_CENTER:
				return false
			return _copyable_player_movement(p.player_copyable_movement, p.movement_direction, in_grass)
		_:
			if exec_single_movement_action():
				single_movement_active = false
				sprite.data[1] = 1
			return false


## GetCopyDirection
func _get_copy_direction(copy_init_dir: int, player_init_dir: int, player_move_dir: int) -> int:
	if player_init_dir == RpgConst.DIR_NONE or player_move_dir == RpgConst.DIR_NONE \
			or player_init_dir > RpgConst.DIR_EAST or player_move_dir > RpgConst.DIR_EAST:
		return RpgConst.DIR_NONE
	player_move_dir = PLAYER_DIRECTIONS_FOR_COPY[player_init_dir - 1][player_move_dir - 1]
	return PLAYER_DIRECTION_TO_COPY_DIRECTION[copy_init_dir - 1][player_move_dir - 1]


## gCopyPlayerMovementFuncs
func _copyable_player_movement(kind: int, player_dir: int, in_grass: bool) -> bool:
	if kind == RpgConst.COPY_MOVE_NONE or kind >= RpgConst.COPY_MOVE_EMPTY_1:
		return false
	var d := _get_copy_direction(initial_facing_direction(movement_type), direction_sequence_index, player_dir)
	if kind == RpgConst.COPY_MOVE_FACE:
		set_single_movement(get_face_direction_movement_action(d))
	elif kind == RpgConst.COPY_MOVE_JUMP_IN_PLACE:
		set_single_movement(get_jump_in_place_movement_action(d))
	else:
		var dist := 2 if kind == RpgConst.COPY_MOVE_JUMP2 else 1
		var v := dir_vector(d) * dist
		var dest := current_coords + v
		var action: int
		match kind:
			RpgConst.COPY_MOVE_WALK: action = get_walk_normal_movement_action(d)
			RpgConst.COPY_MOVE_WALK_FAST: action = get_walk_fast_movement_action(d)
			RpgConst.COPY_MOVE_WALK_FASTER: action = get_walk_faster_movement_action(d)
			RpgConst.COPY_MOVE_SLIDE: action = get_slide_movement_action(d)
			RpgConst.COPY_MOVE_JUMP: action = get_jump_movement_action(d)
			_: action = get_jump2_movement_action(d)
		set_single_movement(action)
		if get_collision_at_coords(dest.x, dest.y, d) != 0 \
				or (in_grass and not RpgMetatileBehavior.MetatileBehavior_IsPokeGrass(map.get_metatile_behavior_at(dest.x, dest.y))):
			set_single_movement(get_face_direction_movement_action(d))
	single_movement_active = true
	sprite.data[1] = 2
	return true


## MovementType_WalkInPlace / JogInPlace / RunInPlace / WalkSlowlyInPlace
func _mt_move_in_place(s: int, base_action: int) -> bool:
	if s == 0:
		clear_object_event_movement()
		set_single_movement(dir_action(base_action, facing_direction))
		sprite.data[1] = 1
		return true
	# MovementType_MoveInPlace_Step1
	if exec_single_movement_action():
		sprite.data[1] = 0
	return false


## ObjectEventIsTrainerAndCloseToPlayer
func is_trainer_and_close_to_player() -> bool:
	if map == null or map.player == null or not map.player.test_flags(RpgConst.PLAYER_AVATAR_FLAG_DASH):
		return false
	if trainer_type != TRAINER_TYPE_NORMAL and trainer_type != TRAINER_TYPE_BURIED:
		return false
	var p := map.player.current_coords
	if current_coords.x - trainer_range > p.x or current_coords.x + trainer_range < p.x \
			or current_coords.y - trainer_range > p.y or current_coords.y + trainer_range < p.y:
		return false
	return true


## TryGetTrainerEncounterDirection (gGetVectorDirectionFuncs)
func try_get_trainer_encounter_direction(runfollow: int) -> int:
	if not is_trainer_and_close_to_player():
		return RpgConst.DIR_NONE
	var dx := map.player.current_coords.x - current_coords.x
	var dy := map.player.current_coords.y - current_coords.y
	return _vector_direction(runfollow, dx, dy, absi(dx), absi(dy))


static func _vd(dx: int, dy: int, ax: int, ay: int) -> int:
	if ax > ay:
		return RpgConst.DIR_WEST if dx < 0 else RpgConst.DIR_EAST
	return RpgConst.DIR_NORTH if dy < 0 else RpgConst.DIR_SOUTH


static func _vd_sn(dy: int) -> int:
	return RpgConst.DIR_NORTH if dy < 0 else RpgConst.DIR_SOUTH


static func _vd_we(dx: int) -> int:
	return RpgConst.DIR_WEST if dx < 0 else RpgConst.DIR_EAST


static func _vector_direction(kind: int, dx: int, dy: int, ax: int, ay: int) -> int:
	var d := _vd(dx, dy, ax, ay)
	match kind:
		RUNFOLLOW_NORTH_SOUTH: return _vd_sn(dy)
		RUNFOLLOW_EAST_WEST: return _vd_we(dx)
		RUNFOLLOW_NORTH_WEST:
			if d == RpgConst.DIR_SOUTH:
				d = _vd_we(dx)
				if d == RpgConst.DIR_EAST: d = RpgConst.DIR_NORTH
			elif d == RpgConst.DIR_EAST:
				d = _vd_sn(dy)
				if d == RpgConst.DIR_SOUTH: d = RpgConst.DIR_NORTH
		RUNFOLLOW_NORTH_EAST:
			if d == RpgConst.DIR_SOUTH:
				d = _vd_we(dx)
				if d == RpgConst.DIR_WEST: d = RpgConst.DIR_NORTH
			elif d == RpgConst.DIR_WEST:
				d = _vd_sn(dy)
				if d == RpgConst.DIR_SOUTH: d = RpgConst.DIR_NORTH
		RUNFOLLOW_SOUTH_WEST:
			if d == RpgConst.DIR_NORTH:
				d = _vd_we(dx)
				if d == RpgConst.DIR_EAST: d = RpgConst.DIR_SOUTH
			elif d == RpgConst.DIR_EAST:
				d = _vd_sn(dy)
				if d == RpgConst.DIR_NORTH: d = RpgConst.DIR_SOUTH
		RUNFOLLOW_SOUTH_EAST:
			if d == RpgConst.DIR_NORTH:
				d = _vd_we(dx)
				if d == RpgConst.DIR_WEST: d = RpgConst.DIR_SOUTH
			elif d == RpgConst.DIR_WEST:
				d = _vd_sn(dy)
				if d == RpgConst.DIR_NORTH: d = RpgConst.DIR_SOUTH
		RUNFOLLOW_NORTH_SOUTH_WEST:
			if d == RpgConst.DIR_EAST: d = _vd_sn(dy)
		RUNFOLLOW_NORTH_SOUTH_EAST:
			if d == RpgConst.DIR_WEST: d = _vd_sn(dy)
		RUNFOLLOW_NORTH_EAST_WEST:
			if d == RpgConst.DIR_SOUTH: d = _vd_we(dx)
		RUNFOLLOW_SOUTH_EAST_WEST:
			if d == RpgConst.DIR_NORTH: d = _vd_we(dx)
	return d
