@tool
class_name BattleStageView
extends Node2D
## Dibuja un BattleStage: fondo, suelo del jugador, suelo del rival y los Pokémon encima, con
## la música del escenario y la cámara dinámica (BattleCamera). Funciona sin combate: la
## escena res://scenes/battle/battle_stage_preview.tscn lo enseña para ir ajustándolo, y en el
## editor se ve al momento al cambiar el escenario en el inspector.
##
## Coordenadas: las de la escena de combate de Pokémon Essentials (fondo de 512×288, pantalla
## de 512×384). El nodo `world` las lleva a la pantalla del juego (640×360) con el encuadre de
## la cámara; los menús van en otros nodos y no se mueven.
##
## Nodos editables (se mueven con el editor de Godot): si la escena tiene un hijo `World`
## (Node2D) se usa ese, con estos hijos (los que falten se crean):
##   World/Background            Sprite2D, el fondo
##   World/PlayerSpot            Marker2D, centro de abajo del suelo del jugador: el suelo
##   World/PlayerSpot/PlayerBase   (Sprite2D) y su Pokémon se colocan aquí
##   World/FoeSpot               Marker2D, centro del suelo del rival
##   World/FoeSpot/EnemyBase       Sprite2D
## Mueve los marcadores para mover a la vez suelo y Pokémon. En el editor se ven siluetas de
## ejemplo en cada puesto (`editor_preview`). Sin `World` en la escena, se crea todo por código
## en las posiciones de Essentials.
##
## Puestos (como Battle::Scene.pbBattlerPosition): índice par = jugador, impar = rival.
##   individual: 0 jugador, 1 rival
##   dobles:     0 y 2 jugador, 1 y 3 rival
##   triples:    0, 2, 4 jugador; 1, 3, 5 rival

## Centro del suelo del jugador (su borde de abajo) y del rival (su centro).
const PLAYER_BASE := Vector2(128, 304)
const FOE_BASE := Vector2(384, 176)
const OFFSET_2: Array[Vector2] = [Vector2(-48, 0), Vector2(48, 0), Vector2(32, 16), Vector2(-32, -16)]
const OFFSET_3: Array[Vector2] = [Vector2(-80, 0), Vector2(80, 0), Vector2(0, 8), Vector2(0, -8),
	Vector2(80, 16), Vector2(-80, -16)]
## Profundidad base de los Pokémon. Con los puestos de triples, el más bajo (rival 5: 20 - 15 = 5)
## sigue por encima de las plataformas (3) y de las animaciones de detrás (4).
const BATTLER_Z := 20
const METRICS_PATH := "res://data/battle/pokemon_metrics.json"
const SPRITES_DIR := "res://graphics/pokemon"
const CRIES_DIR := "res://audio/cries"
## Color del parpadeo al recibir un golpe (B2W2: oscuro si es físico, claro si es especial).
const HIT_TINT_PHYSICAL := Color(0.25, 0.25, 0.25)
const HIT_TINT_SPECIAL := Color(2.2, 2.2, 2.2)
const CAMERA_SETTING := "nova_battle/camera/enabled"

## Escenario a dibujar.
@export var stage: BattleStage:
	set(v):
		if stage != null and stage.changed.is_connected(_rebuild):
			stage.changed.disconnect(_rebuild)
		stage = v
		if stage != null and not stage.changed.is_connected(_rebuild):
			stage.changed.connect(_rebuild)
		_rebuild()
## Dobles: cuánto se separan en horizontal los dos Pokémon de cada lado respecto a los puestos de
## Essentials (OFFSET_2: ±48 y ±32 px).
@export var doubles_player_spread := 2.2:
	set(v):
		doubles_player_spread = v
		_layout_battlers()
@export var doubles_foe_spread := 1.5:
	set(v):
		doubles_foe_spread = v
		_layout_battlers()
## Escala de los Pokémon del jugador (de espaldas), en individuales y en dobles.
@export var player_scale := 1.5:
	set(v):
		player_scale = v
		_layout_battlers()
## Dobles: desplazamiento de los dos del jugador (≈ 15 % de su posición hacia la izquierda) y de los
## dos rivales (algo a la derecha). En dobles cada lado va a la misma altura.
@export var doubles_player_shift := Vector2(-19, 0):
	set(v):
		doubles_player_shift = v
		_layout_battlers()
@export var doubles_foe_shift := Vector2(20, 0):
	set(v):
		doubles_foe_shift = v
		_layout_battlers()
## Ver los suelos (plataformas) del escenario. De momento, ocultos (siguen en la escena).
@export var show_bases := false:
	set(v):
		show_bases = v
		if _player_base != null:
			_player_base.visible = v
			_foe_base.visible = v
## Cuánto se bajan (y se mueven) los del jugador respecto a su puesto, en individuales y en dobles
## (al crecer con `player_scale` suben).
@export var player_offset := Vector2(0, 34):
	set(v):
		player_offset = v
		_layout_battlers()
## Pokémon por lado (1 = individual, 2 = dobles, 3 = triples).
@export_range(1, 3) var player_side_size := 1:
	set(v):
		player_side_size = clampi(v, 1, 3)
		_update_editor_preview()
		_layout_battlers()
@export_range(1, 3) var foe_side_size := 1:
	set(v):
		foe_side_size = clampi(v, 1, 3)
		_update_editor_preview()
		_layout_battlers()
## Tamaño de la pantalla del juego.
@export var view_size := Vector2(640, 360)
## Altura de la parte visible del escenario (lo de abajo lo tapa la caja de mensajes).
@export var visible_height := 262.0:
	set(v):
		visible_height = v
		if camera != null:
			camera.snap_to_base()
## Empezar la música del escenario al entrar en escena.
@export var autoplay_music := true
## Cámara dinámica (se suma a la del escenario y a la del proyecto: basta con que una esté
## apagada para que la cámara no se mueva).
@export var camera_enabled := true:
	set(v):
		camera_enabled = v
		_update_camera_enabled()
## Tamaño y tinte de un Pokémon dinamizado.
@export_group("Sombras")
## Sombra de cada Pokémon: una copia de su sprite en negro, aplastada e inclinada (SpeciesShadow), como
## la de B2W2: el sprite tumbado hacia el fondo (mcss.c, giro en X de 0xc400) visto con la cámara de
## combate (btlv_camera.c: de 6,7 / 6,7 / 17,3 a 0 / 2,6 / 0) sale de los pies hacia arriba y a la
## derecha; el alto y la inclinación salen de proyectarlo en las posiciones de los dos lados
## (DEFAULT_POS_SINGLE). Se cambia en marcha; `refresh_shadows()` la aplica a los que ya están.
@export var shadows := true:
	set(v):
		shadows = v
		refresh_shadows()
## Negra (la paleta 355) a la mitad de la opacidad del sprite (MCSS_SHADOW_ALPHA_HALF: 15 de 31).
@export var shadow_color := Color(0, 0, 0, 0.48):
	set(v):
		shadow_color = v
		refresh_shadows()
## Alto de la sombra respecto al Pokémon, hacia arriba (0..1), del jugador (espalda) y del rival.
@export_range(0.0, 1.0, 0.01) var shadow_squash_player := 0.65:
	set(v):
		shadow_squash_player = v
		refresh_shadows()
@export_range(0.0, 1.0, 0.01) var shadow_squash_foe := 0.36:
	set(v):
		shadow_squash_foe = v
		refresh_shadows()
## Inclinación de la sombra (grados): positivo, hacia la derecha según sube.
@export_range(-80.0, 80.0, 1.0) var shadow_lean_player_degrees := 42.0:
	set(v):
		shadow_lean_player_degrees = v
		refresh_shadows()
@export_range(-80.0, 80.0, 1.0) var shadow_lean_foe_degrees := 38.0:
	set(v):
		shadow_lean_foe_degrees = v
		refresh_shadows()
## Desplazamiento desde los pies del Pokémon, para el jugador (espalda) y el rival (frente).
@export var shadow_offset_player := Vector2(0, 0):
	set(v):
		shadow_offset_player = v
		refresh_shadows()
@export var shadow_offset_foe := Vector2(0, 0):
	set(v):
		shadow_offset_foe = v
		refresh_shadows()
@export_group("")

@export var dynamax_scale := 1.6
@export var dynamax_tint := Color(1.0, 0.82, 0.86)
## En el editor, siluetas en los puestos para ver dónde caen los Pokémon.
@export var editor_preview := true:
	set(v):
		editor_preview = v
		_update_editor_preview()

var world: Node2D
var camera: BattleCamera
var music_player: AudioStreamPlayer

var _bg: Sprite2D
var _bg_mirrors: Array[Sprite2D] = []
## Copias del fondo volteadas en vertical por debajo (izquierda, centro, derecha): con la caja de
## mensajes transparente se ve lo que hay bajo el borde de abajo del fondo.
var _bg_below: Array[Sprite2D] = []
var _player_spot: Node2D
var _foe_spot: Node2D
var _player_base: Sprite2D
var _foe_base: Sprite2D
var _spots_cache := [Vector2.INF, Vector2.INF]
## Puestos cuyo Pokémon es variocolor (usa la hoja _shiny si la hay).
var shiny_slots := {}
var _battlers := {}   # índice -> Node2D
static var _metrics: Dictionary = {}
static var _metrics_loaded := false


func _init() -> void:
	camera = BattleCamera.new(self)
	add_child(camera, false, Node.INTERNAL_MODE_FRONT)
	music_player = AudioStreamPlayer.new()
	music_player.name = "Music"
	music_player.bus = &"Music"
	add_child(music_player, false, Node.INTERNAL_MODE_FRONT)


func _enter_tree() -> void:
	_ensure_nodes()


func _ready() -> void:
	_ensure_nodes()
	_rebuild()
	_update_editor_preview()
	set_process(Engine.is_editor_hint())
	if autoplay_music and not Engine.is_editor_hint():
		play_music()


## En el editor: al mover un marcador, recoloca los Pokémon de ejemplo.
func _process(_d: float) -> void:
	if not Engine.is_editor_hint() or world == null:
		return
	if _spots_cache[0] != _player_spot.position or _spots_cache[1] != _foe_spot.position:
		_spots_cache = [_player_spot.position, _foe_spot.position]
		_layout_battlers()


## Busca los nodos de la escena (World, Background, PlayerSpot...) y crea los que falten.
## Los hijos de la escena ya existen al entrar en el árbol (no en los setters de exports).
func _ensure_nodes() -> void:
	if world != null:
		return
	world = get_node_or_null("World") as Node2D
	var own := world != null   # nodos de la escena: los creados se añaden como internos
	if world == null:
		world = Node2D.new()
		world.name = "World"
		add_child(world, false, Node.INTERNAL_MODE_FRONT)
	_bg = _child_or_new(world, "Background", Sprite2D, Vector2.ZERO, own) as Sprite2D
	_bg.centered = false
	for i in 2:
		var m := Sprite2D.new()
		m.name = "BackgroundMirror%d" % i
		m.centered = false
		m.flip_h = true
		world.add_child(m, false, Node.INTERNAL_MODE_FRONT)
		_bg_mirrors.append(m)
	for i in 3:
		var m := Sprite2D.new()
		m.name = "BackgroundBelow%d" % i
		m.centered = false
		m.flip_v = true
		m.flip_h = i != 1
		world.add_child(m, false, Node.INTERNAL_MODE_FRONT)
		_bg_below.append(m)
	_player_spot = _child_or_new(world, "PlayerSpot", Marker2D, PLAYER_BASE, own)
	_foe_spot = _child_or_new(world, "FoeSpot", Marker2D, FOE_BASE, own)
	_player_base = _child_or_new(_player_spot, "PlayerBase", Sprite2D, Vector2.ZERO, own) as Sprite2D
	_foe_base = _child_or_new(_foe_spot, "EnemyBase", Sprite2D, Vector2.ZERO, own) as Sprite2D
	for b in [_player_base, _foe_base]:
		b.centered = false
		b.z_index = 3
		b.z_as_relative = false


func _child_or_new(parent: Node, n: String, type: Variant, pos: Vector2, scene_owned: bool) -> Node2D:
	var c := parent.get_node_or_null(n) as Node2D
	if c != null:
		return c
	c = type.new()
	c.name = n
	c.position = pos
	parent.add_child(c, false, Node.INTERNAL_MODE_FRONT if not scene_owned else Node.INTERNAL_MODE_DISABLED)
	return c


# ---------------------------------------------------------------------------
# Escenario
# ---------------------------------------------------------------------------

func get_backdrop_size() -> Vector2:
	return stage.backdrop.get_size() if stage != null and stage.backdrop != null else Vector2(512, 288)


func get_camera_settings() -> BattleCameraSettings:
	if stage != null and stage.camera != null:
		return stage.camera
	return BattleCameraSettings.new()


func _rebuild() -> void:
	if world == null or _bg == null:
		return
	var bd: BattleBackdrop = stage.backdrop if stage != null else null
	var size := get_backdrop_size()
	_bg.texture = bd.background if bd else null
	for i in 2:
		_bg_mirrors[i].texture = _bg.texture
		_bg_mirrors[i].visible = bd != null and bd.mirror_edges
		_bg_mirrors[i].position = Vector2(-size.x if i == 0 else size.x, 0)
	for i in 3:
		_bg_below[i].texture = _bg.texture
		_bg_below[i].visible = bd != null and (i == 1 or bd.mirror_edges)
		_bg_below[i].position = Vector2((i - 1) * size.x, size.y)
	_player_base.texture = bd.player_base if bd else null
	_foe_base.texture = bd.enemy_base if bd else null
	_player_base.visible = show_bases
	_foe_base.visible = show_bases
	# Como pbCreateBackdropSprites: el del jugador por su borde de abajo, el del rival por el
	# centro (relativos a su marcador).
	if _player_base.texture:
		var t := _player_base.texture.get_size()
		_player_base.position = -Vector2(t.x / 2.0, t.y) + bd.player_base_offset
	if _foe_base.texture:
		var t := _foe_base.texture.get_size()
		_foe_base.position = -t / 2.0 + bd.enemy_base_offset
	camera.settings = get_camera_settings()
	_update_camera_enabled()
	_layout_battlers()
	camera.snap_to_base()
	if music_player != null and music_player.playing and stage != null and music_player.stream != stage.music:
		play_music()


## La música del escenario (o `override`, p. ej. la de un entrenador concreto), en bucle.
func play_music(override: AudioStream = null) -> void:
	var stream: AudioStream = override if override != null else (stage.music if stage else null)
	if stream == null:
		music_player.stop()
		return
	if "loop" in stream:
		stream.set("loop", true)
	music_player.stream = stream
	music_player.volume_db = stage.music_volume_db if stage else 0.0
	music_player.play()


func stop_music() -> void:
	music_player.stop()


## ¿Se mueve la cámara? Lo deciden el proyecto, el escenario y esta vista.
func is_camera_enabled() -> bool:
	var project_on: bool = ProjectSettings.get_setting(CAMERA_SETTING, true)
	return project_on and camera_enabled and (stage == null or stage.camera_enabled) \
		and not Engine.is_editor_hint()


func _update_camera_enabled() -> void:
	if camera == null:
		return
	camera.enabled = is_camera_enabled()
	if not camera.enabled:
		camera.snap_to_base()


## La cámara llama aquí para mover el escenario.
func apply_camera(center: Vector2, zoom: float) -> void:
	if world == null:
		return
	world.scale = Vector2(zoom, zoom)
	world.position = (view_size * 0.5 - center * zoom).round()


## Ajusta un centro para que la parte visible no se salga del fondo (ni de sus espejos).
func clamp_center(c: Vector2, zoom: float) -> Vector2:
	var size := get_backdrop_size()
	var mirrors := stage != null and stage.backdrop != null and stage.backdrop.mirror_edges
	var min_x := -size.x if mirrors else 0.0
	var max_x := size.x * 2.0 if mirrors else size.x
	var hx := view_size.x * 0.5 / zoom
	c.x = clampf(c.x, min_x + hx, max_x - hx) if max_x - min_x > hx * 2.0 else (min_x + max_x) * 0.5
	var above := view_size.y * 0.5 / zoom                  # del centro al borde de arriba
	var below := (visible_height - view_size.y * 0.5) / zoom  # del centro a la caja de mensajes
	c.y = maxf(c.y, above)                 # no enseñar por encima del fondo
	c.y = minf(c.y, size.y - below)        # ni por debajo (manda: el suelo siempre se ve)
	return c


# ---------------------------------------------------------------------------
# Pokémon
# ---------------------------------------------------------------------------

## Centro de abajo de un Pokémon (Battle::Scene.pbBattlerPosition), con los puestos de
## Essentials. `player_spot`/`foe_spot`: otros centros (los marcadores de la escena).
static func battler_position(index: int, side_size: int = 1, player_spot: Vector2 = PLAYER_BASE,
		foe_spot: Vector2 = FOE_BASE) -> Vector2:
	var p := player_spot if index % 2 == 0 else foe_spot
	if side_size == 2 and index < 4:
		p += OFFSET_2[index]
	elif side_size == 3 and index < 6:
		p += OFFSET_3[index]
	return p


## Centro de abajo del Pokémon del puesto `index` en esta vista (según los marcadores).
func slot_position(index: int) -> Vector2:
	var ps := _player_spot.position if _player_spot != null else PLAYER_BASE
	var fs := _foe_spot.position if _foe_spot != null else FOE_BASE
	if side_size_of(index) == 2 and index < 4:
		# Solo la x de los puestos de Essentials: los dos de cada lado a la misma altura.
		var o := Vector2(OFFSET_2[index].x, 0)
		if index % 2 == 0:
			o.x *= doubles_player_spread
			o += player_offset + doubles_player_shift
			return ps + o
		o.x *= doubles_foe_spread
		return fs + o + doubles_foe_shift
	return battler_position(index, side_size_of(index), ps, fs) + (player_offset if index % 2 == 0 else Vector2.ZERO)


## Escala del Pokémon del puesto sin Dinamax (los del jugador, `player_scale`).
func base_scale(index: int) -> float:
	return player_scale if index % 2 == 0 else 1.0


func side_size_of(index: int) -> int:
	return player_side_size if index % 2 == 0 else foe_side_size


## Pone un Pokémon en el puesto `index`. Sin textura se ve una silueta con su nombre.
## `species` (id de Showdown, p. ej. "pikachu") busca su sprite y sus métricas si no se da
## textura.
func set_battler(index: int, species: String, display_name: String = "", texture: Texture2D = null) -> void:
	_ensure_nodes()
	_clear_editor_preview()
	clear_battler(index)
	_free_leftovers(index)
	var back := index % 2 == 0
	if texture == null and not species.is_empty():
		# Animado si hay hoja (SpeciesSprites), si no el estático de Essentials.
		texture = SpeciesSprites.texture(species, back, bool(shiny_slots.get(index, false)))
	var root := Node2D.new()
	root.name = "Battler%d" % index
	root.set_meta("species", species)
	root.set_meta("slot", index)
	world.add_child(root)
	var spr := AnimatedSpeciesSprite.new()
	spr.name = "Sprite"
	spr.centered = false
	# La sombra va antes que el sprite: se dibuja detrás.
	var shadow := SpeciesShadow.new()
	shadow.source = spr
	root.add_child(shadow)
	root.add_child(spr)
	if texture != null:
		# Estático: posición de Essentials (abajo en el centro + métricas); animado: los pies.
		spr.setup(texture, species_offset(species, back))
	else:
		_add_placeholder(root, display_name if not display_name.is_empty() else species, back)
	_battlers[index] = root
	_layout_battlers()
	refresh_shadows()


# ---------------------------------------------------------------------------
# Entrada de los Pokémon (presentación del combate)
# ---------------------------------------------------------------------------

## Fotogramas de Essentials por segundo (sus animaciones de combate van a 20).
const ANIM_FPS := 20.0


## Pone el sprite del puesto en negro con `amount` (0..1): la silueta de B2W2 al aparecer un
## Pokémon salvaje (McssPalFade 12 de 16 hacia negro).
func set_silhouette(index: int, amount: float, color: Color = Color.BLACK) -> void:
	var spr := _battler_sprite(index)
	if spr == null:
		return
	if amount <= 0.0:
		spr.material = null
		return
	var m := spr.material as ShaderMaterial
	if m == null:
		m = BattleAnimPlayer.material_for(0)
		spr.material = m
	m.set_shader_parameter("flash_color", Color(color.r, color.g, color.b, amount))


## Le quita la silueta (o el blanco) en `duration` segundos.
func reveal(index: int, duration: float) -> Tween:
	var spr := _battler_sprite(index)
	if spr == null or not (spr.material is ShaderMaterial):
		return null
	var m := spr.material as ShaderMaterial
	var c: Color = m.get_shader_parameter("flash_color")
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void:
		m.set_shader_parameter("flash_color", Color(c.r, c.g, c.b, a)), c.a, 0.0, maxf(0.01, duration))
	tw.tween_callback(func() -> void:
		if is_instance_valid(spr) and spr.material == m:
			spr.material = null)
	return tw


func _battler_sprite(index: int) -> Sprite2D:
	var b: Node2D = _battlers.get(index)
	return b.get_node_or_null("Sprite") as Sprite2D if b != null else null


## Saca al Pokémon del puesto con su Poké Ball, como Essentials (PokeballPlayerSendOut y
## PokeballTrainerSendOut con BallAnimationMixin, a 20 fotogramas por segundo):
##   `thrown` (el jugador): la Ball vuela desde abajo a la izquierda en 12 fotogramas (x lineal, y en
##   parábola que pasa por la cima, 144 px sobre el puesto), girando 3 vueltas y con su hoja de giro;
##   si no (un entrenador rival), aparece en su sitio. 4 fotogramas después (`delay`) se aplasta y se
##   desvanece, suena `open_sound` al abrirse y sale el destello de esa Ball (BallBurst); a la vez el
##   Pokémon crece de 0 a su tamaño (5 fotogramas) del color de la Ball y lo pierde (10). La sombra
##   aparece con él.
## `ball`: id de la Poké Ball (GameItem: &"greatball"...); `start_delay` (segundos) escalona a varios.
## `play_sound`: func(AudioStream) para los sonidos. Esperar con `await`.
func send_out(index: int, thrown: bool, play_sound: Callable = Callable(), throw_sound: AudioStream = null,
		open_sound: AudioStream = null, start_delay: float = 0.0, ball: StringName = BallBurst.DEFAULT_BALL) -> void:
	var b: Node2D = _battlers.get(index)
	if b == null or world == null or not is_inside_tree():
		return
	b.visible = false
	if start_delay > 0.0:
		await get_tree().create_timer(start_delay).timeout
		if not is_instance_valid(b):
			return
	var f := 1.0 / ANIM_FPS
	var spot := b.position
	b.visible = false
	var end := spot + Vector2(0, -18)
	var ball_id := BallBurst.resolve(ball)
	var spr := Sprite2D.new()
	spr.name = "SendOutBall"
	spr.texture = BallBurst.texture(ball_id)
	spr.hframes = BallBurst.frame_count(spr.texture)
	spr.z_index = 50
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.add_child(spr, true)
	var delay := 6   # PokeballTrainerSendOut: totalDuration + 6
	if thrown:
		# createBallTrajectory: x lineal; y = a·t² + b·t + c, que pasa por la cima en t = 0,5.
		var start := Vector2(-6, 202)
		var mid_y := spot.y - 144.0
		var qa := 2.0 * start.y - 4.0 * mid_y + 2.0 * end.y
		var qb := 4.0 * mid_y - 3.0 * start.y - end.y
		var frames := spr.hframes
		spr.position = start
		if play_sound.is_valid() and throw_sound != null:
			play_sound.call(throw_sound)
		var tw := create_tween()
		tw.tween_method(func(t: float) -> void:
			spr.position = Vector2(lerpf(start.x, end.x, t), qa * t * t + qb * t + start.y)
			spr.frame = int(frames * t) % frames   # createBallTumbling: una vuelta de la hoja
			spr.rotation = -TAU * 3.0 * t, 0.0, 1.0, 12 * f)   # moveAngle 1080 (RGSS gira al revés)
		await tw.finished
		if not is_instance_valid(spr) or not is_instance_valid(b):
			return
		spr.frame = 0
		spr.rotation = 0.0
		delay = 4   # PokeballPlayerSendOut: la trayectoria + 4
	else:
		spr.position = end + Vector2(0, -4)
	# Desde aquí, `delay` es el fotograma del destello (Essentials cuenta desde que acaba el vuelo).
	var d := float(delay)
	# ballOpenUp(delay - 2): se aplasta (1), se desaplasta 5 después y se abre con el sonido; la Ball
	# se desvanece en delay + 2 (2 fotogramas).
	var sq := create_tween().set_parallel()
	sq.tween_property(spr, "scale", Vector2(1.2, 0.8), f).set_delay((d - 2) * f)
	sq.tween_property(spr, "scale", Vector2.ONE, f).set_delay((d + 3) * f)
	sq.tween_property(spr, "modulate:a", 0.0, 2 * f).set_delay((d + 2) * f)
	sq.tween_callback(func() -> void:
		spr.texture = BallBurst.texture(ball_id, true)
		spr.hframes = BallBurst.frame_count(spr.texture)
		spr.frame = 0
		if play_sound.is_valid() and open_sound != null:
			play_sound.call(open_sound)).set_delay((d + 4) * f)
	sq.chain().tween_callback(spr.queue_free)
	BallBurst.play(world, end, ball_id, 51, delay)
	await get_tree().create_timer(d * f).timeout
	if not is_instance_valid(b):
		return
	# battlerAppear: de 0 a su tamaño en 5 fotogramas, del color de la Ball, que pierde en 10.
	var full := b.scale
	b.scale = Vector2.ZERO
	b.visible = true
	set_silhouette(index, 1.0, BallBurst.battler_color(ball_id))
	var shadow := b.get_node_or_null("Shadow") as Node2D
	if shadow != null:
		shadow.modulate.a = 0.0
	var grow := create_tween()
	grow.tween_property(b, "scale", full, 5 * f)
	await grow.finished
	if shadow != null and is_instance_valid(shadow):
		create_tween().tween_property(shadow, "modulate:a", 1.0, 10 * f)
	await _wait_or_null(reveal(index, 10 * f))


## La Ball que se queda en el suelo tras una captura (se quita con clear_capture_ball).
var capture_ball: Sprite2D


## Intento de captura del Pokémon del puesto `index`, como Essentials (PokeballThrowCapture con
## BallAnimationMixin, a 20 fotogramas por segundo):
##   la Ball vuela desde abajo a la izquierda en 16 fotogramas (parábola, girando) y choca (`hit`);
##   6 después se aplasta, se abre y el Pokémon se mete en ella encogiendo (5) entre el destello de
##   captura (BallBurst.play_capture, `jump`); se cierra con un brillo, cae botando 4 veces (`drop`),
##   y tras 12 fotogramas se sacude `shakes` veces (0-3; `shake`). En la captura crítica suena
##   `critical_throw` y antes de caer se sacude una vez en el aire.
##   Si `caught`: suena `click`, la Ball se oscurece y salen tres estrellas; la Ball se queda.
##   Si no: se abre (`open`) con el destello de salida y el Pokémon vuelve a aparecer.
## `sounds`: {"throw", "critical_throw", "hit", "jump", "drop", "shake", "click", "open"} -> AudioStream.
## `play_sound`: func(AudioStream). Esperar con `await`.
func capture(index: int, ball: StringName, shakes: int, caught: bool, critical: bool = false,
		play_sound: Callable = Callable(), sounds: Dictionary = {}) -> void:
	var b: Node2D = _battlers.get(index)
	if b == null or world == null or not is_inside_tree():
		return
	clear_capture_ball()
	var f := 1.0 / ANIM_FPS
	var snd := func(key: String) -> void:
		var st: AudioStream = sounds.get(key)
		if play_sound.is_valid() and st != null:
			play_sound.call(st)
	var spot := b.position
	var end := spot + Vector2(0, -64)
	var ground := spot + Vector2(0, -4)
	var ball_id := BallBurst.resolve(ball)
	var spr := Sprite2D.new()
	spr.name = "CaptureBall"
	spr.texture = BallBurst.texture(ball_id)
	spr.hframes = BallBurst.frame_count(spr.texture)
	spr.z_index = 50
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.material = BattleAnimPlayer.material_for(0)
	world.add_child(spr, true)
	# createBallTrajectory: x lineal; y en parábola que pasa por la cima (34 px sobre el final) a mitad.
	var start := Vector2(-6, 230)
	var mid_y := end.y - 34.0
	var qa := 2.0 * start.y - 4.0 * mid_y + 2.0 * end.y
	var qb := 4.0 * mid_y - 3.0 * start.y - end.y
	var frames := spr.hframes
	spr.position = start
	snd.call("critical_throw" if critical and sounds.has("critical_throw") else "throw")
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		spr.position = Vector2(lerpf(start.x, end.x, t), qa * t * t + qb * t + start.y)
		spr.frame = int(frames * t) % frames
		spr.rotation = -TAU * 3.0 * t, 0.0, 1.0, 16 * f)
	await tw.finished
	if not is_instance_valid(spr) or not is_instance_valid(b):
		return
	spr.frame = 0
	spr.rotation = 0.0
	snd.call("hit")
	# ballOpenUp sin sonido, 6 fotogramas después: se aplasta (1), se desaplasta 5 después y se abre.
	await _frames(6)
	var sq := create_tween()
	sq.tween_property(spr, "scale", Vector2(1.2, 0.8), f)
	sq.tween_interval(4 * f)
	sq.tween_property(spr, "scale", Vector2.ONE, f)
	await sq.finished
	if not is_instance_valid(spr):
		return
	spr.texture = BallBurst.texture(ball_id, true)
	spr.hframes = BallBurst.frame_count(spr.texture)
	spr.frame = 0
	# El Pokémon se mete en la Ball: encoge hacia ella en 5 fotogramas con el destello de captura.
	var burst := BallBurst.play_capture(world, end, ball_id, 51)
	snd.call("jump")
	var full := b.scale
	var shadow := b.get_node_or_null("Shadow") as Node2D
	var absorb := create_tween().set_parallel()
	absorb.tween_property(b, "position", end, 5 * f)
	absorb.tween_property(b, "scale", Vector2.ZERO, 5 * f)
	if shadow != null:
		absorb.tween_property(shadow, "modulate:a", 0.0, 5 * f)
	await absorb.finished
	if not is_instance_valid(b):
		return
	b.visible = false
	await get_tree().create_timer(maxf(0.0, burst - 5 * f)).timeout
	if not is_instance_valid(spr):
		return
	# ballSetClosed con un brillo naranja que se va (moveTone 96, 64, -160).
	spr.texture = BallBurst.texture(ball_id)
	spr.hframes = BallBurst.frame_count(spr.texture)
	spr.frame = 0
	var m := spr.material as ShaderMaterial
	var glow := Vector4(96 / 255.0, 64 / 255.0, -160 / 255.0, 0.0)
	var tone_tw := create_tween()
	tone_tw.tween_method(func(v: Vector4) -> void: m.set_shader_parameter("tone", v), Vector4.ZERO, glow, 3 * f)
	tone_tw.tween_interval(2 * f)
	tone_tw.tween_method(func(v: Vector4) -> void: m.set_shader_parameter("tone", v), glow, Vector4.ZERO, 3 * f)
	await tone_tw.finished
	await _frames(3)
	# Captura crítica: una sacudida en el aire antes de caer.
	if critical:
		snd.call("shake")
		var c := create_tween()
		c.tween_property(spr, "position:x", end.x + 4, f)
		c.tween_property(spr, "position:x", end.x - 4, 2 * f)
		c.tween_property(spr, "position:x", end.x + 4, 2 * f)
		c.tween_callback(func() -> void: snd.call("shake"))
		c.tween_property(spr, "position:x", end.x - 4, 2 * f)
		c.tween_property(spr, "position:x", end.x, f)
		await c.finished
		await _frames(3)
	# Cae al suelo botando: sube a 1/1, 1/2, 1/4 y 1/8 de la altura.
	var times := [4, 4, 3, 2]
	var parts := [1, 2, 4, 8]
	for i in 4:
		if not is_instance_valid(spr):
			return
		var t: int = times[i]
		var bt := create_tween()
		if i > 0:
			var k := 0.05 * (5 - i)
			spr.scale = Vector2(1.0 + k, 1.0 - k)
			bt.set_parallel()
			bt.tween_property(spr, "scale", Vector2.ONE, 2 * f)
			bt.tween_property(spr, "position:y", ground.y - (ground.y - end.y) / parts[i], t * f)
			bt.chain()
		bt.tween_property(spr, "position:y", ground.y, t * f)
		await bt.finished
		snd.call("drop")
	if not is_instance_valid(spr):
		return
	b.position = ground
	await _frames(12)
	# Sacudidas: a la izquierda (2), a la derecha (4) y al centro (2), cada vez menos.
	for i in mini(shakes, 3):
		if not is_instance_valid(spr):
			return
		snd.call("shake")
		var w := 4 - i
		var st := create_tween()
		st.set_parallel()
		st.tween_property(spr, "position:x", ground.x - 2 * w, 2 * f)
		st.tween_property(spr, "rotation", -deg_to_rad(5.0 * w), 2 * f)
		st.chain().tween_property(spr, "position:x", ground.x + 2 * w, 4 * f)
		st.tween_property(spr, "rotation", deg_to_rad(5.0 * w), 4 * f)
		st.chain().tween_property(spr, "position:x", ground.x, 2 * f)
		st.tween_property(spr, "rotation", 0.0, 2 * f)
		await st.finished
		await _frames(8)
	if not is_instance_valid(spr) or not is_instance_valid(b):
		return
	if caught:
		# ballCaptureSuccess: «clic», la Ball se oscurece en 4 fotogramas y salen las estrellas.
		snd.call("click")
		var dark := create_tween()
		dark.tween_method(func(v: Vector4) -> void: m.set_shader_parameter("tone", v), Vector4.ZERO,
			Vector4(-0.5, -0.5, -0.5, 0.0), 4 * f)
		await dark.finished
		var stars := BallBurst.play_capture_stars(world, ground, 60)
		capture_ball = spr
		b.scale = full
		b.position = spot
		await get_tree().create_timer(stars).timeout
		return
	# Se escapa: la Ball se abre con su destello y el Pokémon aparece del color de la Ball.
	spr.texture = BallBurst.texture(ball_id, true)
	spr.hframes = BallBurst.frame_count(spr.texture)
	spr.frame = 0
	snd.call("open")
	BallBurst.play(world, ground, ball_id, 51)
	var fade := create_tween()
	fade.tween_interval(2 * f)
	fade.tween_property(spr, "modulate:a", 0.0, 2 * f)
	fade.tween_callback(spr.queue_free)
	b.position = ground
	b.visible = true
	set_silhouette(index, 1.0, BallBurst.battler_color(ball_id))
	var grow := create_tween().set_parallel()
	grow.tween_property(b, "position", spot, 5 * f)
	grow.tween_property(b, "scale", full, 5 * f)
	await grow.finished
	if shadow != null and is_instance_valid(shadow):
		create_tween().tween_property(shadow, "modulate:a", 1.0, 10 * f)
	await _wait_or_null(reveal(index, 10 * f))


## Fotogramas por segundo de los guiones de efectos de B2W2 (btlv_effvm) que se replican aquí.
const EFFVM_FPS := 30.0


## El entrenador desvía la Ball lanzada a su Pokémon del puesto `index` (SC_BALL_THROW_TRAINER de
## pokebw2: BtlvEffect_StartEffect23D, guion res/battle/animations/effects/012.s):
##   la Ball sale de abajo a la izquierda hacia el Pokémon (EmitterMoveFromOrtho, suena SEQ_SE_NAGERU:
##   `throw`) y a los 27 fotogramas choca (SEQ_SE_KON: `hit`); sale rebotada hacia arriba y atrás y
##   cae fuera de la vista en 16 fotogramas. El Pokémon no se mueve.
## `sounds`: {"throw", "hit"} -> AudioStream. `play_sound`: func(AudioStream). Esperar con `await`.
func deflect_ball(index: int, ball: StringName, play_sound: Callable = Callable(), sounds: Dictionary = {}) -> void:
	var b: Node2D = _battlers.get(index)
	if b == null or world == null or not is_inside_tree():
		return
	var f := 1.0 / EFFVM_FPS
	var snd := func(key: String) -> void:
		var st: AudioStream = sounds.get(key)
		if play_sound.is_valid() and st != null:
			play_sound.call(st)
	var ball_id := BallBurst.resolve(ball)
	var spr := Sprite2D.new()
	spr.name = "DeflectedBall"
	spr.texture = BallBurst.texture(ball_id)
	spr.hframes = BallBurst.frame_count(spr.texture)
	spr.z_index = 50
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.add_child(spr, true)
	var frames := spr.hframes
	# Ida: la misma parábola que el lanzamiento de la captura, hasta el centro del Pokémon.
	var start := Vector2(-6, 230)
	var hit := b.position + Vector2(0, -40)
	var mid_y := hit.y - 34.0
	var qa := 2.0 * start.y - 4.0 * mid_y + 2.0 * hit.y
	var qb := 4.0 * mid_y - 3.0 * start.y - hit.y
	spr.position = start
	snd.call("throw")
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		spr.position = Vector2(lerpf(start.x, hit.x, t), qa * t * t + qb * t + start.y)
		spr.frame = int(frames * t) % frames
		spr.rotation = -TAU * 3.0 * t, 0.0, 1.0, 27 * f)
	await tw.finished
	if not is_instance_valid(spr):
		return
	snd.call("hit")
	# Vuelta: rebota hacia arriba y hacia atrás (a la izquierda) y cae girando al revés, apagándose.
	var away := hit + Vector2(-56, 70)
	var top := hit.y - 40.0
	var ra := 2.0 * hit.y - 4.0 * top + 2.0 * away.y
	var rb := 4.0 * top - 3.0 * hit.y - away.y
	var back := create_tween()
	back.tween_method(func(t: float) -> void:
		spr.position = Vector2(lerpf(hit.x, away.x, t), ra * t * t + rb * t + hit.y)
		spr.frame = int(frames * (1.0 - t) * 2.0) % frames
		spr.rotation = TAU * 1.5 * t
		spr.modulate.a = 1.0 if t < 0.6 else 1.0 - (t - 0.6) / 0.4, 0.0, 1.0, 16 * f)
	await back.finished
	if is_instance_valid(spr):
		spr.queue_free()


## Quita la Ball que quedó en el suelo tras una captura.
func clear_capture_ball() -> void:
	if capture_ball != null and is_instance_valid(capture_ball):
		capture_ball.queue_free()
	capture_ball = null


func _frames(n: int) -> void:
	if n > 0 and is_inside_tree():
		await get_tree().create_timer(n / ANIM_FPS).timeout


func _wait_or_null(tw: Tween) -> void:
	if tw != null and tw.is_valid() and tw.is_running():
		await tw.finished


## Aplica los ajustes de sombra a los Pokémon que ya están en el escenario.
## Sombra para otro sprite del mundo (BattleTrainerSprite: MCSS se la dibuja a los entrenadores
## igual que a los Pokémon, de las mismas piezas), con los ajustes `shadow_*` de su lado. Va
## detrás del sprite y se quita con él. null si las sombras están apagadas.
func add_shadow(source: Sprite2D, player_side: bool) -> SpeciesShadow:
	if not shadows or source == null or world == null:
		return null
	var sh := SpeciesShadow.new()
	sh.name = "Shadow_" + source.name
	sh.source = source
	sh.color = shadow_color
	sh.squash = shadow_squash_player if player_side else shadow_squash_foe
	sh.lean = deg_to_rad(shadow_lean_player_degrees if player_side else shadow_lean_foe_degrees)
	sh.shift = shadow_offset_player if player_side else shadow_offset_foe
	sh.texture_filter = source.texture_filter
	sh.z_index = source.z_index - 1
	world.add_child(sh)
	world.move_child(sh, source.get_index())
	source.tree_exiting.connect(sh.queue_free)
	sh.sync()
	return sh


func refresh_shadows() -> void:
	for i in _battlers:
		var b: Node2D = _battlers[i]
		if b == null or not is_instance_valid(b):
			continue
		var sh := b.get_node_or_null("Shadow") as SpeciesShadow
		if sh == null:
			continue
		var jugador := int(i) % 2 == 0
		sh.color = shadow_color
		sh.squash = shadow_squash_player if jugador else shadow_squash_foe
		sh.lean = deg_to_rad(shadow_lean_player_degrees if jugador else shadow_lean_foe_degrees)
		sh.shift = shadow_offset_player if jugador else shadow_offset_foe
		sh.set_process(shadows)
		sh.sync()
		if not shadows:
			sh.visible = false


## Borra ya cualquier resto de un Pokémon anterior en el puesto (uno que se estaba debilitando o
## retirando), para que no vuelva a verse al salir el nuevo.
func _free_leftovers(index: int) -> void:
	if world == null:
		return
	for c in world.get_children():
		if c.has_meta("slot") and int(c.get_meta("slot")) == index and c != _battlers.get(index):
			c.visible = false
			c.queue_free()


## ¿El nodo es el Pokémon que está ahora en el campo (no uno debilitado o retirado)?
func is_current_battler(node: Node) -> bool:
	return node != null and is_instance_valid(node) and not node.has_meta("fainted") \
		and _battlers.values().has(node)


func clear_battler(index: int) -> void:
	if _battlers.has(index):
		var n: Node = _battlers[index]
		_battlers.erase(index)
		n.queue_free()


func clear_battlers() -> void:
	for i in _battlers.keys():
		clear_battler(i)


func has_battler(index: int) -> bool:
	return _battlers.has(index)


func get_battler(index: int) -> Node2D:
	return _battlers.get(index)


## Animación de combate de Essentials (res://data/battle/animations/<id>.json, p. ej. "stat_up",
## "paralysis", "mega_evolution"): del puesto `user` al `target` (común: target = user).
## Devuelve el BattleAnimPlayer (await player.finished) o null si no existe.
func play_animation(id: String, user: int, target: int = -1, mute := false) -> BattleAnimPlayer:
	# Opciones > Animaciones de combate: NO (como BATTLE SCENE de B2W2).
	if not Engine.is_editor_hint() and not GameSettings.battle_animations():
		return null
	var data := BattleAnimPlayer.load_anim(id)
	if data.is_empty() or world == null or not is_inside_tree():
		return null
	var p := BattleAnimPlayer.new()
	p.name = "Anim_" + id
	p.mute = mute
	p.setup(self, data, user, target)
	world.add_child(p)
	return p


## Efecto de B2W2 (Bw2EffectPlayer: clima al empezar y subida/bajada de características, con las
## partículas, sonidos, fundidos y cámara de pokebw2) de `user`, o null (sin animaciones o sin
## ese efecto).
func play_bw2_effect(id: String, user: int, mute := false) -> Bw2EffectPlayer:
	if not Engine.is_editor_hint() and not GameSettings.battle_animations():
		return null
	if not Bw2EffectPlayer.has_effect(id) or world == null or not is_inside_tree():
		return null
	var p := Bw2EffectPlayer.new()
	p.name = "Bw2_" + id
	p.mute = mute
	p.setup(self, id, user)
	add_child(p)
	return p


## Funde el escenario (fondo y bases; BtlvStage y BtlvField de B2W2) hacia `color` (0..1).
func set_stage_fade(amount: float, color: Color = Color.BLACK) -> void:
	var sprites: Array = [_bg, _player_base, _foe_base]
	sprites.append_array(_bg_mirrors)
	sprites.append_array(_bg_below)
	for spr in sprites:
		if spr == null:
			continue
		if amount <= 0.0:
			if spr.material is ShaderMaterial and spr.has_meta("_stage_fade"):
				spr.material = null
				spr.remove_meta("_stage_fade")
			continue
		var m := spr.material as ShaderMaterial
		if m == null or not spr.has_meta("_stage_fade"):
			m = BattleAnimPlayer.material_for(0)
			spr.material = m
			spr.set_meta("_stage_fade", true)
		m.set_shader_parameter("flash_color", Color(color.r, color.g, color.b, amount))


## Fundido actual del escenario (alfa = cuánto), para pruebas.
func stage_fade() -> Color:
	var m := _bg.material as ShaderMaterial if _bg != null else null
	return m.get_shader_parameter("flash_color") if m != null else Color(0, 0, 0, 0)


## Puestos con Pokémon.
func battler_slots() -> Array:
	return _battlers.keys()


## Dinamax/Gigamax (Gen 8): el Pokémon crece desde su base con un destello rojo, o vuelve a su
## tamaño. Essentials no trae animación; los ajustes están en dynamax_scale/dynamax_tint.
## Devuelve el Tween (o null).
func set_dynamax(index: int, on: bool, animate := true) -> Tween:
	set_meta("dynamax_%d" % index, on)
	var b: Node2D = _battlers.get(index)
	if b == null:
		return null
	var target := Vector2.ONE * base_scale(index) * (dynamax_scale if on else 1.0)
	if not animate or not is_inside_tree():
		b.scale = target
		b.self_modulate = dynamax_tint if on else Color.WHITE
		return null
	var tw := create_tween()
	tw.tween_property(b, "modulate", Color(2.0, 0.6, 0.6), 0.15)
	tw.parallel().tween_property(b, "scale", target, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "modulate", Color.WHITE, 0.25)
	tw.parallel().tween_property(b, "self_modulate", dynamax_tint if on else Color.WHITE, 0.25)
	return tw


## Embestida: el Pokémon de `index` avanza un poco hacia `toward` y vuelve (B2W2: McssMoveXY
## del atacante). Devuelve el Tween (o null) para poder esperarlo.
func lunge(index: int, toward: int = -1, distance := 14.0, duration := 0.16) -> Tween:
	var b: Node2D = _battlers.get(index)
	if b == null or not is_inside_tree():
		return null
	var base := slot_position(index)
	var dir := Vector2(1, -0.5) if index % 2 == 0 else Vector2(-1, 0.5)
	if toward >= 0 and toward != index:
		dir = (slot_position(toward) - base)
	dir = dir.normalized()
	var tw := create_tween()
	tw.tween_property(b, "position", base + dir * distance, duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "position", base, duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return tw


## Golpe recibido: parpadea (Essentials: 4 veces; B2W2: 3 con el color del golpe). `tint`:
## HIT_TINT_PHYSICAL, HIT_TINT_SPECIAL o blanco para solo parpadear. Devuelve el Tween.
func hit(index: int, tint: Color = Color.WHITE, blinks := 3, blink_time := 0.2) -> Tween:
	var b: Node2D = _battlers.get(index)
	if b == null or not is_inside_tree() or b.has_meta("fainted"):
		return null
	var tw := create_tween()
	for i in blinks:
		tw.tween_callback(func() -> void:
			if is_current_battler(b): b.modulate = Color(tint.r, tint.g, tint.b, 0.35))
		tw.tween_interval(blink_time * 0.5)
		tw.tween_callback(func() -> void:
			if is_current_battler(b): b.modulate = Color.WHITE)
		tw.tween_interval(blink_time * 0.5)
	return tw


## Se debilita (Essentials: Animation::BattlerFaint): se hunde por debajo de su suelo, recortado
## por abajo, y se desvanece. Devuelve el Tween; al acabar, el puesto queda vacío.
func faint(index: int) -> Tween:
	var b: Node2D = _battlers.get(index)
	if b == null:
		return null
	_battlers.erase(index)
	# Marcado: el parpadeo, las animaciones y la embestida ya no lo tocan.
	b.set_meta("fainted", true)
	if not is_inside_tree():
		b.queue_free()
		return null
	var spr := b.get_node_or_null("Sprite") as Sprite2D
	# La sombra se queda en el suelo: se borra en cuanto empieza a hundirse.
	var shadow := b.get_node_or_null("Shadow") as Node2D
	if shadow != null:
		create_tween().tween_property(shadow, "modulate:a", 0.0, 0.12)
	var drop := 48.0
	var duration := 0.5
	var full := Rect2()
	var sc := 1.0
	if spr != null and spr.texture != null:
		# Animado: se queda quieto en el fotograma actual (una sola imagen que se puede recortar).
		if spr is AnimatedSpeciesSprite:
			(spr as AnimatedSpeciesSprite).freeze()
		full = spr.region_rect if spr.region_enabled else Rect2(Vector2.ZERO, spr.texture.get_size())
		spr.region_enabled = true
		spr.region_rect = full
		sc = spr.scale.y
		# Hasta que la parte de arriba del sprite pase la línea de corte (8 px bajo el suelo).
		drop = maxf(8.0 - spr.offset.y * sc, 24.0)
		duration = maxf(0.5, drop / 160.0)   # (cropY - top) / 8 fotogramas a 20 fps
	var start_y := b.position.y
	var tw := create_tween().set_parallel()
	tw.tween_method(func(d: float) -> void:
		b.position.y = start_y + d
		if spr != null and spr.texture != null:
			# Recorte: lo que baja de la línea del suelo (+8) no se ve (en píxeles del sprite).
			var visible_h := clampf((8.0 - d) / sc - spr.offset.y, 0.0, full.size.y)
			spr.region_rect = Rect2(full.position, Vector2(full.size.x, visible_h))
	, 0.0, drop, duration)
	tw.tween_property(b, "modulate:a", 0.0, duration)
	tw.chain().tween_callback(b.queue_free)
	return tw


## Punto al que mira la cámara para un puesto: el centro del sprite (o del puesto si está vacío).
func slot_focus_point(index: int) -> Vector2:
	var p := slot_position(index)
	var b: Node2D = _battlers.get(index)
	if b != null:
		var spr := b.get_node_or_null("Sprite") as AnimatedSpeciesSprite
		if spr != null and spr.texture != null:
			return p + spr.visible_center()
	return p - Vector2(0, 40)


## Centro del lado del jugador (0) o del rival (1).
func side_center(side: int) -> Vector2:
	var n := player_side_size if side == 0 else foe_side_size
	var sum := Vector2.ZERO
	for i in n:
		sum += slot_focus_point(side + i * 2)
	return sum / n


func _layout_battlers() -> void:
	for index in _battlers:
		var b: Node2D = _battlers[index]
		b.position = slot_position(index)
		if not bool(get_meta("dynamax_%d" % index, false)):
			b.scale = Vector2.ONE * base_scale(index)
		# Como BattlerSprite.pbSetPosition: delante los del jugador con índice alto, detrás
		# los del rival con índice alto.
		b.z_index = BATTLER_Z + (5 * index / 2) if index % 2 == 0 else BATTLER_Z - (5 * (index + 1) / 2)


## Siluetas de ejemplo en el editor (no se guardan en la escena).
func _update_editor_preview() -> void:
	if not Engine.is_editor_hint() or world == null or not is_inside_tree():
		return
	_clear_editor_preview()
	if not editor_preview:
		return
	for side in 2:
		var n := player_side_size if side == 0 else foe_side_size
		for i in n:
			var index := side + i * 2
			var root := Node2D.new()
			root.name = "Preview%d" % index
			root.set_meta("editor_preview", true)
			world.add_child(root, false, Node.INTERNAL_MODE_BACK)
			_add_placeholder(root, ("Jugador %d" if side == 0 else "Rival %d") % (i + 1), side == 0)
			_battlers[index] = root
	_layout_battlers()


func _clear_editor_preview() -> void:
	for index in _battlers.keys():
		var b: Node2D = _battlers[index]
		if b.has_meta("editor_preview"):
			_battlers.erase(index)
			b.queue_free()


func _add_placeholder(root: Node2D, label: String, back: bool) -> void:
	var size := Vector2(72, 64) if back else Vector2(56, 52)
	var shape := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(Vector2(cos(a) * size.x * 0.5, -size.y * 0.5 + sin(a) * size.y * 0.5))
	shape.polygon = pts
	shape.color = Color(0.15, 0.18, 0.25, 0.75)
	root.add_child(shape)
	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(120, 18)
	l.position = Vector2(-60, -size.y * 0.5 - 9)
	root.add_child(l)


# ---------------------------------------------------------------------------
# Sprites y métricas de las especies (solo se carga lo que se usa)
# ---------------------------------------------------------------------------

## Id de sprite: "Pikachu" / "pikachu" / "Mr. Mime" -> "pikachu" / "mrmime".
static func sprite_id(species: String) -> String:
	var out := ""
	for ch in species.to_lower():
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			out += ch
	return out


## res://graphics/pokemon/front/<id>.png o back/<id>.png; sin forma, prueba la especie base.
## Variantes: <id>_female_shiny.png, <id>_female.png, <id>_shiny.png y <id>.png (la más cercana).
static func species_texture(species: String, back: bool, shiny := false, female := false) -> Texture2D:
	var dir := SPRITES_DIR.path_join("back" if back else "front")
	var ids := [sprite_id(species)]
	if species.contains("-"):
		ids.append(sprite_id(species.get_slice("-", 0)))
	var suffixes: Array = []
	if female:
		suffixes.append("_female_shiny" if shiny else "_female")
		if shiny:
			suffixes.append("_female")
	if shiny:
		suffixes.append("_shiny")
	suffixes.append("")
	for id in ids:
		for suf in suffixes:
			var path: String = dir.path_join(id + suf + ".png")
			if ResourceLoader.exists(path):
				return load(path) as Texture2D
	return null


## Grito de una especie: res://audio/cries/<id>.ogg, .wav o .mp3 (o <id>_faint al debilitarse, si existe).
## Sin forma, prueba la especie base. null si no hay.
static func species_cry(species: String, fainting: bool = false) -> AudioStream:
	var ids := [sprite_id(species)]
	if species.contains("-"):
		ids.append(sprite_id(species.get_slice("-", 0)))
	for id in ids:
		for suffix in (["_faint", ""] if fainting else [""]):
			for ext in [".ogg", ".wav", ".mp3"]:
				var path: String = CRIES_DIR.path_join(id + suffix + ext)
				if ResourceLoader.exists(path):
					return load(path) as AudioStream
	return null


## Desplazamiento del sprite según pokemon_metrics de Essentials (BackSprite, FrontSprite y
## altura, ×2 como apply_metrics_to_sprite).
static func species_offset(species: String, back: bool) -> Vector2:
	if not _metrics_loaded:
		_metrics_loaded = true
		if FileAccess.file_exists(METRICS_PATH):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(METRICS_PATH))
			if d is Dictionary:
				_metrics = d
	var m: Array = _metrics.get(sprite_id(species), [])
	if m.size() < 5:
		return Vector2.ZERO
	if back:
		return Vector2(m[0], m[1]) * 2.0
	return Vector2(m[2], m[3] - m[4]) * 2.0
