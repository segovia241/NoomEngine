@tool
class_name RpgMap
extends Node2D
## Mapa del RPG base. Reúne lo que en pokeemerald hacen fieldmap.c (la rejilla de colisión,
## elevación y comportamiento por casilla) y el bucle de cada fotograma del overworld
## (overworld.c: CB1_Overworld -> DoCB1_Overworld y CB2_Overworld -> OverworldBasic).
##
## Estructura de la escena:
##   RpgMap
##   ├─ capas gráficas TileMapLayer (orden = de abajo arriba; ver `layer_priorities`)
##   ├─ Permissions (TileMapLayer con el tileset de permisos: columna 0 pasable, 1 bloqueado;
##   │               fila = elevación 0..15, como la capa de colisión de Porymap)
##   └─ objetos ObjectEvent / PlayerAvatar (hijos directos o dentro de cualquier nodo)
##
## Todo corre a 60 ticks por segundo en _physics_process (como el GBA a ~60 fps).

signal object_interacted(object: ObjectEvent)
signal message_finished
## Opción elegida en el menú de Start.
signal start_menu_selected(index: int, label: String)

const TILE := 16
const PERMISSIONS_LAYER := "Permissions"
## Prioridad de BG del GBA para las capas gráficas por orden (BG3 abajo, BG2 en medio,
## BG1 arriba). Los objetos con prioridad 2 se dibujan sobre BG2 y bajo BG1, como en el juego.
const DEFAULT_LAYER_PRIORITIES: PackedInt32Array = [3, 2, 1]

## Tamaño del mapa en casillas. (0, 0) = el rectángulo usado por la capa de permisos.
@export var map_size: Vector2i = Vector2i.ZERO
## Prioridad (3 abajo .. 0 arriba) de cada capa gráfica por orden.
@export var layer_priorities: PackedInt32Array = DEFAULT_LAYER_PRIORITIES
## Semilla de Random() para los NPC (0 = aleatoria al cargar).
@export var rng_seed: int = 0
## Mostrar la capa de permisos al jugar (depuración).
@export var show_permissions: bool = false
## La lógica avanza sola cada tick de física. En pruebas se puede desactivar y llamar a step().
@export var auto_step: bool = true
## Opciones del menú de Start (vacío = Start no hace nada).
@export var start_menu_items: PackedStringArray = []
## Los Pokémon del equipo y el NPC acompañante siguen al jugador en este mapa.
@export var party_followers: bool = true
## Entorno del mapa para la transición de entrada al combate (EncounterEffects.zone_for) cuando
## el jugador no pisa agua, hierba ni arena: exterior, cueva o interior.
@export_enum("ground", "cave", "indoor") var environment: String = "ground"
## Vista como la cámara de Black 2 / White 2: zoom en el jugador y perspectiva (RpgFieldCamera).
## Se puede apagar en marcha con el flag `camera_b2w2` (menú DEBUG > Flags).
@export var b2w2_camera: bool = true
## Ajustes de esa cámara (vacío = los de las rutas de B2W2).
@export var camera_settings: RpgCameraSettings
## Shaders de pantalla del mapa (RpgPostFX; flags «shader_*» del menú DEBUG > Shaders).
@export var post_fx: bool = true
## Clima del mapa (RpgWeather; se puede forzar en el menú DEBUG > Clima).
@export var weather: RpgWeather.Kind = RpgWeather.Kind.CLEAR
## Material propio para el acabado del mapa (vacío = overworld_modern.gdshader con sus valores).
@export var post_fx_material: ShaderMaterial
## Efectos de sonido por nombre (wall_hit, ledge, bike_hop...): StringName -> AudioStream.
@export var sound_effects: Dictionary = {}

var objects: Array[ObjectEvent] = []
var player: PlayerAvatar
var permissions: TileMapLayer
var graphic_layers: Array[TileMapLayer] = []
var tasks: Array[RpgTask] = []
var field_effects: RpgFieldEffects
var camera: Camera2D
## Seguidores del jugador: NPC acompañante y Pokémon del equipo (RpgFollowers).
var followers: RpgFollowers
## Vista de la cámara de B2W2 (o null).
var field_camera: RpgFieldCamera
## Shaders de pantalla del mapa (o null).
var post_fx_layer: RpgPostFX
## Partículas de luz del mapa (o null).
var ambient_particles: RpgAmbientParticles
## El clima (RpgWeather) del mapa.
var weather_node: RpgWeather

## Entrada (gMain.newKeys / heldKeys) como máscaras de botones; ver RpgInput.
var new_keys: int = 0
var held_keys: int = 0
## Entrada forzada (pruebas): si no es -1 se usa en lugar del teclado.
var forced_held_keys: int = -1
## ScriptContext: mientras haya un mensaje o script, los controles del jugador están bloqueados.
var player_controls_locked: bool = false
var message_box: RpgMessageBox
var start_menu: RpgStartMenu
var frame_count: int = 0

var _rect: Rect2i
var _prev_held: int = 0


func _ready() -> void:
	_collect_layers()
	if Engine.is_editor_hint():
		return
	RpgInput.ensure_actions()
	NovaLanguage.ensure()
	RpgRandom.seed(rng_seed if rng_seed != 0 else int(Time.get_ticks_usec() & 0xFFFF))
	field_effects = RpgFieldEffects.new(self)
	add_child(field_effects)
	message_box = RpgMessageBox.new()
	add_child(message_box)
	message_box.closed.connect(_on_message_closed)
	start_menu = RpgStartMenu.new()
	add_child(start_menu)
	start_menu.closed.connect(release_controls)
	start_menu.selected.connect(func(i: int, label: String) -> void: start_menu_selected.emit(i, label))
	if permissions != null:
		permissions.visible = show_permissions
	_collect_objects(self)
	for o in objects:
		o.spawn(self)
	if player != null:
		camera = Camera2D.new()
		camera.name = "Camera"
		player.add_child(camera)
		camera.position = Vector2(8, 8)
		camera.make_current()
	for o in objects:
		o.sync_visual()
	refresh_field_camera()
	refresh_weather()
	refresh_post_fx()
	if player != null and party_followers:
		followers = RpgFollowers.new(self)
		add_child(followers)
		# Después de colocar al jugador (GameState.restore_player en el _ready de la escena).
		followers.refresh.call_deferred()


## Clima que toca: el forzado en DEBUG (flag weather_override) o el del mapa.
func current_weather() -> RpgWeather.Kind:
	var forced := GameFlags.value("weather_override")
	return forced as RpgWeather.Kind if forced >= 0 else weather


## Pone el clima que toca (y su intensidad, flag weather_intensity).
func refresh_weather() -> void:
	if Engine.is_editor_hint() or player == null:
		return
	if weather_node == null:
		weather_node = RpgWeather.new(self)
		add_child(weather_node)
	weather_node.set_weather(current_weather(), GameFlags.value("weather_intensity") / 100.0)
	refresh_post_fx()


## Pone o quita el acabado moderno según `post_fx` y los flags «shader_*»: los shaders de pantalla
## (RpgPostFX), las sombras suaves de los personajes y las partículas de luz.
func refresh_post_fx() -> void:
	if Engine.is_editor_hint():
		return
	var on := post_fx and GameFlags.is_on("shader_overworld")
	ObjectEvent.soft_shadows = on and GameFlags.is_on("shader_character_shadows")
	# Las partículas de luz no salen con lluvia, nieve, arena o niebla.
	var clear_sky := weather_node == null or not weather_node.blocks_sun()
	var want_particles := on and GameFlags.is_on("shader_particles") and clear_sky
	if want_particles and ambient_particles == null:
		ambient_particles = RpgAmbientParticles.new(self)
		add_child(ambient_particles)
	elif not want_particles and ambient_particles != null:
		ambient_particles.queue_free()
		ambient_particles = null
	if ambient_particles != null:
		var h := RpgPostFX.current_hour()
		ambient_particles.set_night(GameFlags.is_on("shader_daynight") and (h < 6.0 or h >= 20.0))
	if on and post_fx_layer == null:
		post_fx_layer = RpgPostFX.new(self, post_fx_material)
		add_child(post_fx_layer)
	elif not on and post_fx_layer != null:
		post_fx_layer.queue_free()
		post_fx_layer = null
	elif post_fx_layer != null:
		post_fx_layer.refresh()


## Pone o quita la vista de B2W2 según `b2w2_camera` y el flag `camera_b2w2`.
func refresh_field_camera() -> void:
	if Engine.is_editor_hint() or player == null:
		return
	var on := b2w2_camera and GameFlags.is_on("camera_b2w2")
	if on and field_camera == null:
		field_camera = RpgFieldCamera.new(camera_settings, self)
		add_child(field_camera)
	elif not on and field_camera != null:
		field_camera.queue_free()
		field_camera = null
	elif field_camera != null:
		field_camera.refresh()


func _collect_layers() -> void:
	graphic_layers.clear()
	permissions = null
	for c in get_children():
		if c is TileMapLayer:
			if c.name == PERMISSIONS_LAYER:
				permissions = c
			else:
				graphic_layers.append(c)
	for i in graphic_layers.size():
		var prio: int = layer_priorities[i] if i < layer_priorities.size() else 1
		graphic_layers[i].z_index = bg_z(prio)
	if permissions != null:
		permissions.z_index = 4000
	_rect = Rect2i(Vector2i.ZERO, map_size)
	if map_size == Vector2i.ZERO and permissions != null:
		var used := permissions.get_used_rect()
		_rect = Rect2i(Vector2i.ZERO, used.end)


func _collect_objects(node: Node) -> void:
	for c in node.get_children():
		if c is ObjectEvent:
			objects.append(c)
			if c is PlayerAvatar:
				player = c
		_collect_objects(c)


## z_index de una capa de fondo con prioridad del GBA `prio` (0 delante .. 3 detrás).
static func bg_z(prio: int) -> int:
	return (4 - prio) * 1000


## z_index de un sprite con prioridad `prio` y subprioridad `sub` (menor = delante).
static func sprite_z(prio: int, sub: int) -> int:
	return (4 - prio) * 1000 + 1 + (255 - clampi(sub, 0, 255)) * 3


# ---------------------------------------------------------------------------
# fieldmap.c
# ---------------------------------------------------------------------------

func is_inside(x: int, y: int) -> bool:
	return _rect.has_point(Vector2i(x, y))


## GetMapBorderIdAt(x, y) == CONNECTION_INVALID (sin conexiones: fuera del mapa)
func is_border_invalid(x: int, y: int) -> bool:
	return not is_inside(x, y)


## MapGridGetCollisionAt: 0 pasable, 1..3 bloqueado. Fuera del mapa, el borde es impasable.
func get_collision_at(x: int, y: int) -> int:
	if not is_inside(x, y) or permissions == null:
		return 1 if not is_inside(x, y) else 0
	var c := permissions.get_cell_atlas_coords(Vector2i(x, y))
	if c.x < 0:
		return 0
	return c.x


## MapGridGetElevationAt. Fuera del mapa el borde tiene elevación 0.
func get_elevation_at(x: int, y: int) -> int:
	if not is_inside(x, y) or permissions == null:
		return 0
	var c := permissions.get_cell_atlas_coords(Vector2i(x, y))
	return maxi(c.y, 0)


## MapGridGetMetatileBehaviorAt: custom data "behavior" del tile de la capa gráfica más alta
## que lo defina en esa casilla.
func get_metatile_behavior_at(x: int, y: int) -> int:
	if not is_inside(x, y):
		return RpgConst.MB_NORMAL
	var cell := Vector2i(x, y)
	for i in range(graphic_layers.size() - 1, -1, -1):
		var data := graphic_layers[i].get_cell_tile_data(cell)
		if data != null and data.has_custom_data("behavior"):
			var b: int = data.get_custom_data("behavior")
			if b != 0:
				return b
	return RpgConst.MB_NORMAL


## CanCameraMoveInDirection: la cámara sigue a la casilla del jugador.
func can_camera_move_in_direction(direction: int) -> bool:
	if player == null:
		return true
	var v := ObjectEvent.dir_vector(direction)
	return not is_border_invalid(player.current_coords.x + v.x, player.current_coords.y + v.y)


## GetObjectEventIdByXYZ / GetObjectEventIdByPosition
func get_object_at(x: int, y: int, elevation: int = -1) -> ObjectEvent:
	for o in objects:
		if o.active and o.current_coords == Vector2i(x, y):
			if elevation < 0 or o.does_elevation_match(elevation):
				return o
	return null


# ---------------------------------------------------------------------------
# Bucle del overworld
# ---------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or not auto_step:
		return
	read_keys()
	step()


## gMain.newKeys / heldKeys a partir de las acciones de entrada (o de forced_held_keys).
func read_keys() -> void:
	var held: int = forced_held_keys if forced_held_keys >= 0 else RpgInput.read_held()
	new_keys = held & ~_prev_held
	held_keys = held
	_prev_held = held


## Un fotograma del overworld: CB1 (entrada del jugador) y CB2 (scripts, tareas, sprites).
func step() -> void:
	frame_count += 1
	# --- CB1_Overworld / DoCB1_Overworld
	if player != null:
		player.update_transition_state()
		var input := player.get_field_input(new_keys, held_keys)
		if not player_controls_locked:
			if process_player_field_input(input):
				player_controls_locked = true
			else:
				player.player_step(input["dpad_direction"], new_keys, held_keys)
	# --- CB2_Overworld / OverworldBasic: ScriptContext_RunScript, RunTasks, AnimateSprites
	if message_box != null:
		message_box.update(new_keys)
	if start_menu != null and start_menu.is_open():
		start_menu.update(new_keys)
	for t in tasks.duplicate():
		t.run()
	tasks = tasks.filter(func(t: RpgTask) -> bool: return not t.done)
	for o in objects:
		if o.active:
			o.sprite_callback()
			o.sprite.animate()
	if field_effects != null:
		field_effects.update()
	for o in objects:
		o.sync_visual()


## ProcessPlayerFieldInput (solo lo que el RPG base usa: hablar con A, usar Surf/bici).
func process_player_field_input(input: Dictionary) -> bool:
	if input["pressed_a"]:
		var front := player.get_in_front_position()
		var obj := get_object_at(front.x, front.y, player.current_elevation)
		if obj == null and RpgMetatileBehavior.MetatileBehavior_IsCounter(get_metatile_behavior_at(front.x, front.y)):
			var v := ObjectEvent.dir_vector(player.facing_direction)
			obj = get_object_at(front.x + v.x, front.y + v.y, player.current_elevation)
		if obj != null and obj != player:
			_start_object_interaction(obj)
			return true
		if player.try_start_surf():
			return true
	if input["pressed_start"] and not start_menu_items.is_empty():
		open_start_menu()
		return true
	if input["pressed_select"] and player.try_toggle_bike():
		return true
	return false


## ShowStartMenu: congela los objetos y para al jugador mientras el menú está abierto.
func open_start_menu() -> void:
	for o in objects:
		if o != player:
			o.freeze()
	player.player_freeze()
	player.stop_avatar()
	player_controls_locked = true
	field_effects.play_se(&"win_open")
	start_menu.open(start_menu_items)


## Script estándar de un NPC al hablarle: lock, faceplayer, msgbox, release.
func _start_object_interaction(obj: ObjectEvent) -> void:
	add_task(InteractionScript.new(self, obj))


## ScrCmd_lock (FreezeObjects_WaitForPlayerAndSelected + Task_FreezeSelectedObjectAndPlayer),
## ScrCmd_faceplayer, msgbox y ScrCmd_release.
class InteractionScript:
	extends RpgTask
	var map: RpgMap
	var obj: ObjectEvent
	var state := 0
	var player_frozen := false
	var object_frozen := false

	func _init(m: RpgMap, o: ObjectEvent) -> void:
		map = m
		obj = o
		for other in map.objects:
			if other != obj and other != map.player:
				other.freeze()
		if not obj.single_movement_active:
			obj.freeze()
			object_frozen = true

	func run() -> void:
		match state:
			0:
				if not player_frozen and map.player.is_standing_still():
					map.player.player_freeze()
					player_frozen = true
				if not object_frozen and not obj.single_movement_active:
					obj.freeze()
					object_frozen = true
				if player_frozen and object_frozen:
					map.player.stop_avatar()
					obj.face_player()
					map.object_interacted.emit(obj)
					if obj.message.is_empty():
						_release()
					else:
						map.message_box.show_message(obj.message)
						state = 1
			1:
				if not map.message_box.is_open():
					_release()

	func _release() -> void:
		obj.clear_held_movement_if_finished()
		map.player.clear_held_movement_if_finished()
		for o in map.objects:
			o.unfreeze()
		map.player_controls_locked = false
		done = true


func show_message(text: String) -> void:
	player_controls_locked = true
	message_box.show_message(text)


func _on_message_closed() -> void:
	message_finished.emit()
	if not tasks.any(func(t: RpgTask) -> bool: return t is InteractionScript):
		release_controls()


## releaseall: desbloquea al jugador y descongela los objetos.
func release_controls() -> void:
	player_controls_locked = false
	for o in objects:
		o.unfreeze()


## FreezeObjectEventsExceptOne (lock): los NPC dejan de moverse al terminar su paso.
func freeze_objects_except_player() -> void:
	for o in objects:
		if o != player:
			o.freeze()


func add_task(t: RpgTask) -> RpgTask:
	tasks.append(t)
	return t
