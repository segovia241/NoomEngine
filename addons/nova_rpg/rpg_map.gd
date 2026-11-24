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
##   ├─ objetos ObjectEvent / PlayerAvatar (hijos directos o dentro de cualquier nodo)
##   └─ warps RpgWarp (puertas, felpudos, escaleras: a dónde llevan; en cualquier nodo)
##
## Las capas gráficas pueden tener tiles de 16 px o de 8 px (tilesets dibujados en tiles de 8,
## como el Outside.png de B2W2): la colisión y la elevación van siempre en casillas de 16.
## Viajes (RpgMapTravel): los warps llevan a otra escena de mapa; las `connections` pegan los
## mapas de al lado, que se ven y se cruzan andando. Al entrar en un mapa suena su `music`
## (RpgMusic) y, si cambia el nombre del lugar, sale su cartel (`map_name`, RpgMapNamePopup).
##
## Todo corre a 60 ticks por segundo en _physics_process (como el GBA a ~60 fps).

signal object_interacted(object: ObjectEvent)
signal message_finished
## Opción elegida en el menú de Start.
signal start_menu_selected(index: int, label: String)
## Se va a cambiar de mapa por un warp (antes del cambio de escena).
signal warp_started(warp: RpgWarp)
## Se acabó de llegar a este mapa por un warp (el jugador ya se puede mover).
signal arrival_finished
## Se va a cruzar a un mapa conectado.
signal connection_crossed(connection: RpgMapConnection)
## Encuentro salvaje (RpgEncounters): {"kind", "pokemon": [{"species", "level"}], "double", "zone",
## "stage"}. Quien lo escuche empieza el combate (la plantilla: map_test.gd).
signal wild_encounter(info: Dictionary)
## Un script pide un combate (trainerbattle, dowildbattle): info {kind: "wild"/"trainer", ...}
## (ver PksScriptContext.start_battle). El juego lo empieza; el script sigue al volver al mapa.
signal battle_requested(info: Dictionary)
## Cambió la estación del mundo (RpgSeason) con este mapa en marcha; sus tiles ya son los nuevos.
signal season_changed(previous: int, season: int)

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
## Segundos del fundido al cambiar de clima al llegar andando desde un mapa conectado.
@export var weather_fade_time := 1.5
## Material propio para el acabado del mapa (vacío = overworld_modern.gdshader con sus valores).
@export var post_fx_material: ShaderMaterial
## Efectos de sonido por nombre (wall_hit, ledge, bike_hop...): StringName -> AudioStream.
@export var sound_effects: Dictionary = {}

@export_group("Lugar")
## Nombre del lugar (cartel al entrar, como el «place» de las zonas de B2W2). Vacío = sin cartel.
@export var map_name := ""
## Escudo del cartel (ciudad, ruta N...: graphics/ui/place_name/).
@export var name_icon: Texture2D
## Enseñar el cartel al entrar si el nombre cambia (false = nunca, como place_display 0).
@export var show_map_name := true
## Cuándo sale el cartel (place_display de las zonas de B2W2, CheckPopupPlaceNameDispAuto): 0 nunca,
## 1 siempre que cambie el nombre, 2 solo al continuar la partida, 3 siempre menos al continuar.
## Al continuar sale aunque el nombre sea el mismo (BeginContinuePlaceNameDisp).
@export_enum("Nunca", "Siempre", "Solo al continuar", "Nunca al continuar") var place_display := 1
## Escena del cartel (vacío = res://scenes/ui/map_name_popup.tscn si existe).
@export var name_popup_scene: PackedScene
## Música del mapa (RpgMusicTrack). Vacío = sigue la que suene.
@export var music: RpgMusicTrack
## Mapas pegados a este por sus lados (RpgMapConnection).
@export var connections: Array[RpgMapConnection] = []
## Encuentros salvajes del mapa (EncounterTable: hierba, hierba oscura, surf, pesca...).
@export var encounter_table: EncounterTable
## Si es false, no hay encuentros al andar (sí al pescar).
@export var wild_encounters := true
## A cuántas casillas del borde de un mapa conectado se precarga (dormido en el árbol), para que
## al cruzar no haya que montar nada.
@export var warm_distance := 6

@export_group("Scripts")
## Scripts .pks del mapa (lenguaje de Poryscript; docs/SCRIPTING.md). Los NPC usan sus etiquetas
## en ObjectEvent.script_label, y sus mapscripts corren al llegar.
@export_file("*.pks") var script_file := ""
## Etiqueta de los mapscripts ("" = los primeros del archivo).
@export var map_scripts_label := ""

@export_group("Estación")
## El mapa cambia con las estaciones (RpgSeason; AreaData_HasSeasons de B2W2): sus capas usan las
## variantes de textura de la estación y, al llegar a él por un warp, la estación del mundo pasa a
## la que toca (con su cartel). Los mapas con environment «indoor» nunca cambian.
@export var seasonal := true
## Variantes propias de las texturas de los tilesets: ruta de la textura original -> [primavera,
## verano, otoño, invierno] (Texture2D o ruta; vacío = la original). Sin esto se buscan por nombre
## (outside.png -> outside_autumn.png, ver RpgSeason.texture_for).
@export var season_textures: Dictionary = {}
## Encuentros de cada estación ([primavera, verano, otoño, invierno]; null = encounter_table), como
## las tablas por estación de B2W2 (EventData_LoadEncData con GameData_GetSeason).
@export var season_encounter_tables: Array[EncounterTable] = []

var objects: Array[ObjectEvent] = []
## Objetos que no salieron al cargar porque su event_flag estaba puesto (FLAG_HIDE_*): fuera del
## árbol, con su padre, para que `addobject` pueda hacerlos aparecer. Se liberan al salir el mapa.
var hidden_objects: Array[Dictionary] = []
## Los warps del mapa (RpgWarp).
var warps: Array[RpgWarp] = []
## Los disparadores de casillas del mapa (RpgCoordEvent).
var coord_events: Array[RpgCoordEvent] = []
## La cámara de evento de los scripts (RpgEventCamera; ver event_cam()).
var event_camera: RpgEventCamera
## El cartel del nombre (o null).
var name_popup: RpgMapNamePopup
## Los encuentros salvajes (RpgEncounters) del mapa.
var encounters: RpgEncounters
## Mapas conectados ya montados: {"connection", "rect" (casillas en este mapa), "offset",
## "permissions", "layers", "size"}.
var connected: Array[Dictionary] = []
## Mapas conectados ya instanciados (fuera del árbol), listos para precargar: ruta -> RpgMap.
var _prepared: Dictionary = {}
## Mapas conectados precargados en el árbol, dormidos (al acercarse a su borde): ruta -> RpgMap.
var _warm: Dictionary = {}
var _crossing := false
## Este mapa está precargado como vecino de otro (ver _ready_dormant).
var dormant := false
var _connections_built := false
## Fundido del próximo cambio de clima (lo pone RpgMapTravel.cross al traer el clima del mapa viejo).
var _weather_fade := 0.0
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
## La estación que tienen puesta las capas (-1 = ninguna todavía).
var season := -1
## El cartel de la estación que se está enseñando (o null).
var season_banner: RpgSeasonBanner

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
	RpgInicioDepuracion.preparar_partida(self)   # «probar desde aquí»: partida de depuración
	apply_season(RpgSeason.current())
	RpgSeason.events().changed.connect(_on_season_changed)
	RpgInput.ensure_actions()
	NovaLanguage.ensure()
	_collect_objects(self)
	if RpgMapTravel.warming == self:
		_ready_dormant()
		return
	_ready_base()
	for o in objects:
		o.spawn(self)
	_finish_setup(null)


## Lo que hace todo mapa al entrar en el árbol, despierto o dormido.
func _ready_base(with_connections := true) -> void:
	RpgRandom.seed(rng_seed if rng_seed != 0 else int(Time.get_ticks_usec() & 0xFFFF))
	field_effects = RpgFieldEffects.new(self)
	add_child(field_effects)
	if permissions != null:
		permissions.visible = show_permissions
	if with_connections:
		_build_connections()
		_connections_built = true


## Dormido: el mapa conectado precargado junto al que se juega (RpgMapTravel.warm). Ya tiene sus
## capas montadas y sus personajes en su sitio (se ven, quietos), pero no corre, ni tiene cámara,
## menús, clima ni música. Sus conexiones están montadas y ocultas (el mapa de al lado se dibuja
## solo). Se despierta al cruzar (activate).
func _ready_dormant() -> void:
	dormant = true
	set_physics_process(false)
	# Las conexiones del dormido se montan un fotograma después, para repartir el coste.
	_ready_base(false)
	_build_dormant_connections.call_deferred()
	for o in objects:
		o.spawn(self)
		o.sync_visual()
	_ensure_name_popup()   # oculto hasta que se enseñe: así al cruzar no hay que crearlo


func _build_dormant_connections() -> void:
	await get_tree().process_frame
	if _connections_built or not dormant or not is_inside_tree():
		return
	_build_connections()
	_connections_built = true
	for c in connected:
		(c["holder"] as Node2D).visible = false


## Despierta un mapa dormido: llega el jugador (y sus seguidores), ya colocados en él por
## RpgMapTravel.cross, y el mapa pasa a ser el que se juega.
func activate(carried: Array, carried_followers: RpgFollowers) -> void:
	if not _connections_built:
		_build_connections()
		_connections_built = true
	dormant = false
	for o in carried:
		if not objects.has(o):
			objects.append(o)
	player = carried[0] if not carried.is_empty() else null
	for c in connected:
		(c["holder"] as Node2D).visible = true
	set_physics_process(true)
	_finish_setup(carried_followers)


## Apaga el mapa que se deja al cruzar: deja de verse y de correr ya; sus capas de pantalla se van
## y él sale del árbol unos fotogramas después (RpgMapTravel.cross).
func deactivate() -> void:
	set_physics_process(false)
	visible = false
	for n in [message_box, start_menu, field_camera, post_fx_layer, weather_node, name_popup, ambient_particles]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	field_camera = null
	if event_camera != null:
		event_camera.bind()
	for m in _warm.values():
		if is_instance_valid(m):
			m.queue_free()
	_warm.clear()


## El resto de la puesta en marcha (al cargar el mapa o al despertarlo).
func _finish_setup(carried_followers: RpgFollowers) -> void:
	message_box = RpgMessageBox.new()
	add_child(message_box)
	message_box.closed.connect(_on_message_closed)
	start_menu = RpgStartMenu.new()
	add_child(start_menu)
	start_menu.closed.connect(release_controls)
	start_menu.selected.connect(func(i: int, label: String) -> void: start_menu_selected.emit(i, label))
	if player != null:
		camera = player.get_node_or_null("Camera") as Camera2D
		if camera == null:
			camera = Camera2D.new()
			camera.name = "Camera"
			player.add_child(camera)
			camera.position = Vector2(8, 8)
		camera.make_current()
	for o in objects:
		o.sync_visual()
	refresh_field_camera()
	_run_arrival_map_scripts()
	refresh_weather()
	refresh_post_fx()
	_arrive()
	if music != null:
		RpgMusic.play(music, get_tree())
	if carried_followers != null:
		followers = carried_followers
	elif player != null and party_followers:
		followers = RpgFollowers.new(self)
		add_child(followers)
		# Después de colocar al jugador (GameState.restore_player en _on_map_ready).
		followers.refresh.call_deferred()
	if player != null and encounters == null:
		encounters = RpgEncounters.new(self)
		add_child(encounters)
	_prepare_connected.call_deferred()
	RpgInicioDepuracion.aplicar(self)   # «probar desde aquí»: el jugador en la casilla pedida
	_on_map_ready()
	# El script que esperaba un combate sigue (ya con el jugador en su sitio).
	NovaScript.resume_pending(self)
	# El que pidió quien trajo aquí al jugador (tras perder: la enfermera; NovaScript.arrival_script).
	NovaScript.run_arrival_script(self)


## Para los scripts que extienden RpgMap: el mapa ya está en marcha, con su jugador. Lo que use al
## jugador va aquí y no en _ready (en _ready el mapa puede estar dormido, precargado como vecino).
func _on_map_ready() -> void:
	pass


## Clima que toca: el forzado en DEBUG (flag weather_override) o el del mapa.
func current_weather() -> RpgWeather.Kind:
	var forced := GameFlags.value("weather_override")
	if forced >= 0:
		return forced as RpgWeather.Kind
	var scripted := NovaScript.map_weather(self)
	return scripted as RpgWeather.Kind if scripted >= 0 else weather


## doweather: pone el clima que toca con su fundido.
func refresh_weather_with_fade() -> void:
	_weather_fade = weather_fade_time
	refresh_weather()


## Pone el clima que toca (y su intensidad, flag weather_intensity).
func refresh_weather() -> void:
	if Engine.is_editor_hint() or player == null:
		return
	if weather_node == null:
		weather_node = RpgWeather.new(self)
		add_child(weather_node)
	var fade := _weather_fade
	_weather_fade = 0.0
	weather_node.set_weather(current_weather(), GameFlags.value("weather_intensity") / 100.0, fade)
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
			# Con su flag puesto no sale (los FLAG_HIDE_* de pokeemerald, removeobject).
			if not c.event_flag.is_empty() and not Engine.is_editor_hint() and NovaScript.get_flag(c.event_flag):
				hidden_objects.append({"node": c, "parent": node})
				node.remove_child(c)
				continue
			objects.append(c)
			if c is PlayerAvatar:
				player = c
		elif c is RpgWarp:
			warps.append(c)
		elif c is RpgCoordEvent:
			coord_events.append(c)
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


## GetMapBorderIdAt(x, y) == CONNECTION_INVALID: fuera de este mapa y de los conectados.
func is_border_invalid(x: int, y: int) -> bool:
	return not is_inside(x, y) and connection_at(x, y).is_empty()


## El mapa conectado que tiene la casilla (x, y) de este mapa ({} si ninguno).
func connection_at(x: int, y: int) -> Dictionary:
	for c in connected:
		if (c["rect"] as Rect2i).has_point(Vector2i(x, y)):
			return c
	return {}


## MapGridGetCollisionAt: 0 pasable, 1..3 bloqueado. Fuera del mapa (y de los conectados), el
## borde es impasable.
func get_collision_at(x: int, y: int) -> int:
	var perm := permissions
	var cell := Vector2i(x, y)
	if not is_inside(x, y):
		var c := connection_at(x, y)
		if c.is_empty():
			return 1
		perm = c["permissions"]
		cell -= c["offset"] as Vector2i
	if perm == null:
		return 0
	var a := perm.get_cell_atlas_coords(cell)
	return a.x if a.x >= 0 else 0


## MapGridGetElevationAt. Fuera del mapa el borde tiene elevación 0.
func get_elevation_at(x: int, y: int) -> int:
	var perm := permissions
	var cell := Vector2i(x, y)
	if not is_inside(x, y):
		var c := connection_at(x, y)
		if c.is_empty():
			return 0
		perm = c["permissions"]
		cell -= c["offset"] as Vector2i
	if perm == null:
		return 0
	return maxi(perm.get_cell_atlas_coords(cell).y, 0)


## MapGridGetMetatileBehaviorAt: custom data "behavior" del tile de la capa gráfica más alta
## que lo defina en esa casilla (en las capas de tiles de 8 px, el de cualquiera de sus 4).
func get_metatile_behavior_at(x: int, y: int) -> int:
	if is_inside(x, y):
		return behavior_in_layers(graphic_layers, Vector2i(x, y))
	var c := connection_at(x, y)
	if c.is_empty():
		return RpgConst.MB_NORMAL
	return behavior_in_layers(c["layers"], Vector2i(x, y) - (c["offset"] as Vector2i))


static func behavior_in_layers(layers: Array, cell: Vector2i) -> int:
	for i in range(layers.size() - 1, -1, -1):
		var layer: TileMapLayer = layers[i]
		var ts := layer.tile_set
		var k := 1 if ts == null or ts.tile_size.x >= TILE else TILE / ts.tile_size.x
		for j in k * k:
			var data := layer.get_cell_tile_data(cell * k + Vector2i(j % k, j / k))
			if data != null and data.has_custom_data("behavior"):
				var b: int = data.get_custom_data("behavior")
				if b != 0:
					return b
	return RpgConst.MB_NORMAL


## Casillas que la cámara puede enseñar: este mapa y los conectados.
func camera_rect() -> Rect2i:
	var r := _rect
	for c in connected:
		r = r.merge(c["rect"])
	return r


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
			if process_player_field_input(input) or try_coord_event(input) or try_trainer_sight(input) or try_warp(input) or try_wild_encounter(input):
				player_controls_locked = true
			else:
				player.player_step(input["dpad_direction"], new_keys, held_keys)
	# --- CB2_Overworld / OverworldBasic: ScriptContext_RunScript, RunTasks, AnimateSprites
	if message_box != null:
		message_box.update(new_keys)
	if start_menu != null and start_menu.is_open():
		start_menu.update(new_keys)
	if not player_controls_locked and tasks.is_empty():
		_check_frame_scripts()
	for t in tasks.duplicate():
		t.run()
	tasks = tasks.filter(func(t: RpgTask) -> bool: return not t.done)
	if event_camera != null:
		event_camera.update()
	for o in objects:
		if o.active:
			o.sprite_callback()
			o.sprite.animate()
	if field_effects != null:
		field_effects.update()
	for o in objects:
		o.sync_visual()
	_check_connection_cross()
	_update_warm()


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
	if not obj.script_label.is_empty() and _run_object_script(obj):
		return
	# Entrenador sin script (solo `trainer`): el script que se genera con su TrainerData.
	if obj.script_label.is_empty() and not obj.trainer.is_empty():
		var s := RpgTrainerSight.builtin_script(obj.trainer)
		if not s.is_empty() and run_trainer_script(obj, s[0], s[1]) != null:
			return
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
						map.message_box.show_message(obj.message, false, "", obj)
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
	if not tasks.any(func(t: RpgTask) -> bool: return t is InteractionScript or t.keeps_controls):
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


# ---------------------------------------------------------------------------
# Warps y conexiones (field_control_avatar.c: TryStartWarpEventScript, TryArrowWarp, TryDoorWarp)
# ---------------------------------------------------------------------------

## El warp de una casilla (de un tipo, o de cualquiera con kind = -1), o null.
func warp_at(t: Vector2i, kind: int = -1) -> RpgWarp:
	for w in warps:
		if w.tile() == t and (kind < 0 or w.kind == kind):
			return w
	return null


## El warp con ese id (para llegar), o null.
func find_warp(warp_id: StringName) -> RpgWarp:
	for w in warps:
		if w.id == warp_id:
			return w
	return null


## Los warps de pokeemerald, en su orden: al dar un paso sobre uno STEP; con la dirección pulsada
## hacia donde mira el jugador, el ARROW de su casilla o la puerta (DOOR) de delante.
func try_warp(input: Dictionary) -> bool:
	if player == null or warps.is_empty():
		return false
	var pos := player.current_coords
	if input["took_step"]:
		var w := warp_at(pos, RpgWarp.Kind.STEP)
		if w != null and not w.target_map.is_empty():
			start_warp(w)
			return true
	var dir: int = input["dpad_direction"]
	if input["held_direction"] and dir != 0 and dir == player.facing_direction:
		var a := warp_at(pos, RpgWarp.Kind.ARROW)
		if a != null and a.enter_direction == dir and not a.target_map.is_empty():
			start_warp(a)
			return true
		var d := warp_at(pos + ObjectEvent.dir_vector(dir), RpgWarp.Kind.DOOR)
		if d != null and d.enter_direction == dir and not d.target_map.is_empty():
			start_warp(d)
			return true
	return false


## Encuentro salvaje al dar un paso (CheckStandardWildEncounter / EventWildBattleCall_CreateRandom).
func try_wild_encounter(input: Dictionary) -> bool:
	if not input["took_step"] or encounters == null or current_encounter_table() == null:
		return false
	var info := encounters.on_step(player.current_coords)
	if info.is_empty() or not (wild_encounters or info["kind"] in ["shaking_grass", "rippling_surf"]):
		return false
	begin_wild_encounter(info)
	return true


## Empieza un encuentro: congela el mapa y avisa (wild_encounter). Sin nadie que lo escuche, no pasa nada.
func begin_wild_encounter(info: Dictionary) -> void:
	if wild_encounter.get_connections().is_empty():
		release_controls()
		return
	player_controls_locked = true
	for o in objects:
		if o != player:
			o.freeze()
	player.player_freeze()
	wild_encounter.emit(info)


## Pesca hacia donde mira el jugador (con cualquier caña: en B2W2 solo hay una). Devuelve false si
## no hay agua delante o el mapa no tiene pesca.
func start_fishing() -> bool:
	if player == null or encounters == null or player_controls_locked or not player.is_standing_still():
		return false
	var front := player.get_in_front_position()
	if not RpgMetatileBehavior.MetatileBehavior_IsSurfableWaterOrUnderwater(get_metatile_behavior_at(front.x, front.y)):
		return false
	var rippling: bool = not encounters.spot.is_empty() and encounters.spot["water"] and encounters.spot["tile"] == front
	player_controls_locked = true
	add_task(RpgFishing.new(self, rippling))
	return true


## Empieza el viaje por un warp (con su animación de puerta o su fundido).
func start_warp(w: RpgWarp) -> void:
	player_controls_locked = true
	player.player_freeze()
	if w.kind == RpgWarp.Kind.DOOR:
		add_task(RpgMapTravel.DoorEnterTask.new(self, w))
	else:
		add_task(RpgMapTravel.FadeWarpTask.new(self, w))


## Monta los mapas conectados: sus capas (gráficas y de permisos) pegadas a este por su lado.
func _build_connections() -> void:
	connected.clear()
	for conn in connections:
		if conn == null or conn.map.is_empty() or not ResourceLoader.exists(conn.map):
			continue
		var other := RpgMapTravel.map_scene(conn.map).instantiate() as RpgMap
		if other == null:
			continue
		other._collect_layers()
		var size: Vector2i = other._rect.size
		var off := Vector2i.ZERO
		match conn.direction:
			RpgMapConnection.Direction.NORTH:
				off = Vector2i(conn.offset, -size.y)
			RpgMapConnection.Direction.SOUTH:
				off = Vector2i(conn.offset, _rect.size.y)
			RpgMapConnection.Direction.WEST:
				off = Vector2i(-size.x, conn.offset)
			RpgMapConnection.Direction.EAST:
				off = Vector2i(_rect.size.x, conn.offset)
		var layers: Array = []
		var holder := Node2D.new()
		holder.name = "Connection_%s" % conn.map.get_file().get_basename()
		holder.position = Vector2(off * TILE)
		add_child(holder)
		for i in other.graphic_layers.size():
			var l := other.graphic_layers[i]
			other.remove_child(l)
			l.owner = null
			holder.add_child(l)
			var prio: int = other.layer_priorities[i] if i < other.layer_priorities.size() else 1
			l.z_index = bg_z(prio)
			layers.append(l)
		if other.is_seasonal():
			RpgSeason.apply_to_layers(layers, RpgSeason.current(), other.season_textures)
		var perm := other.permissions
		if perm != null:
			other.remove_child(perm)
			perm.owner = null
			holder.add_child(perm)
			perm.visible = false
		connected.append({"connection": conn, "rect": Rect2i(off, size), "offset": off, "permissions": perm,
			"layers": layers, "size": size, "holder": holder, "seasonal": other.is_seasonal(),
			"season_textures": other.season_textures})
		other.free()


## Deja instanciados (fuera del árbol) los mapas conectados, para cruzar sin esperas.
func _prepare_connected() -> void:
	if dormant:
		return
	for c in connected:
		var path: String = (c["connection"] as RpgMapConnection).map
		if not _prepared.has(path) and not _warm.has(path) and is_inside_tree():
			_prepared[path] = RpgMapTravel.map_scene(path).instantiate()


## El mapa conectado ya instanciado (y deja de ser de este), o null.
func take_prepared(path: String) -> RpgMap:
	var m: RpgMap = _prepared.get(path)
	_prepared.erase(path)
	return m


## Suelta la cámara del jugador (que se queda con el mapa nuevo al cruzar una conexión).
func detach_camera() -> void:
	if field_camera != null:
		field_camera.map = null
	camera = null


func _exit_tree() -> void:
	if RpgSeason.events().changed.is_connected(_on_season_changed):
		RpgSeason.events().changed.disconnect(_on_season_changed)
	for h in hidden_objects:
		if is_instance_valid(h["node"]) and not (h["node"] as Node).is_inside_tree():
			(h["node"] as Node).free()
	hidden_objects.clear()
	for m in _prepared.values():
		if is_instance_valid(m):
			m.free()
	_prepared.clear()
	for m in _warm.values():
		if is_instance_valid(m):
			m.queue_free()
	_warm.clear()


## Precarga por cercanía: el mapa conectado entra dormido en el árbol cuando el jugador está a
## `warm_distance` casillas o menos de su borde, y sale si se aleja (4 casillas más).
func _update_warm() -> void:
	if dormant or player == null or _crossing or connected.is_empty():
		return
	for c in connected:
		var path: String = (c["connection"] as RpgMapConnection).map
		var r: Rect2i = c["rect"]
		var p := player.current_coords
		var dx := maxi(0, maxi(r.position.x - p.x, p.x - (r.end.x - 1)))
		var dy := maxi(0, maxi(r.position.y - p.y, p.y - (r.end.y - 1)))
		var d := maxi(dx, dy)
		if not _warm.has(path) and d <= warm_distance:
			_warm[path] = null   # en curso (al acabar el fotograma)
			RpgMapTravel.warm.call_deferred(self, c)
			return
		if _warm.get(path) != null and d > warm_distance + 4:
			RpgMapTravel.cool(self, c)


## El mapa conectado precargado (dormido) de una ruta, o null.
func warm_map(path: String) -> RpgMap:
	var m: RpgMap = _warm.get(path)
	return m if m != null and is_instance_valid(m) else null


## Cruza al mapa conectado cuando el jugador acaba de pisarlo.
## En cuanto el jugador pisa (o empieza a pisar) el mapa de al lado, pasa a él sin pararse.
func _check_connection_cross() -> void:
	if _crossing or player == null or player_controls_locked or connected.is_empty():
		return
	var pos := player.current_coords
	if is_inside(pos.x, pos.y):
		return
	var c := connection_at(pos.x, pos.y)
	if c.is_empty():
		return
	_crossing = true
	connection_crossed.emit(c["connection"])
	# Al acabar el fotograma (no se puede sacar del árbol al mapa mientras da su paso).
	RpgMapTravel.cross.call_deferred(self, c)


## Al cargar el mapa: si se viene de un warp o una conexión, coloca al jugador, hace la salida de
## la puerta (o quita el fundido) y enseña el cartel del lugar.
func _arrive() -> void:
	var p := RpgMapTravel.pending
	RpgMapTravel.pending = {}
	var via_warp := false
	if player != null and not p.is_empty():
		match p.get("kind", ""):
			"warp":
				var w := find_warp(p.get("warp", &""))
				if w == null:
					push_warning("RpgMap: no hay warp «%s» en %s" % [p.get("warp", ""), scene_file_path])
				else:
					via_warp = true
					var t := w.tile()
					player.move_to_map_coords(t.x, t.y)
					player_controls_locked = true
					if w.kind == RpgWarp.Kind.DOOR:
						player.object_event_turn(w.exit_direction)
						add_task(RpgMapTravel.DoorExitTask.new(self, w))
					else:
						player.object_event_turn(int(p.get("facing", w.exit_direction)))
						add_task(RpgMapTravel.FadeArrivalTask.new(self, w.fade_time))
			"script_warp":
				# warp / warpsilent / warpteleport: a un warp del mapa, a unas casillas o al centro.
				var wid := String(p.get("warp", ""))
				var w2 := find_warp(StringName(wid)) if not wid.is_empty() else null
				var dest: Vector2i = p.get("coords", Vector2i(-1, -1))
				if w2 != null:
					dest = w2.tile()
				elif dest.x < 0 or dest.y < 0:
					if not wid.is_empty():
						push_warning("RpgMap: no hay warp «%s» en %s" % [wid, scene_file_path])
					dest = _rect.get_center()
				via_warp = true
				player.move_to_map_coords(dest.x, dest.y)
				player.object_event_turn(int(p.get("facing", RpgConst.DIR_SOUTH)))
				player_controls_locked = true
				add_task(RpgMapTravel.FadeArrivalTask.new(self, 0.25))
			"connection":
				var c: Vector2i = p["coords"]
				player.move_to_map_coords(c.x, c.y)
				player.object_event_turn(int(p.get("facing", 1)))
				var fl := int(p.get("flags", 0))
				if fl & RpgConst.PLAYER_AVATAR_FLAG_SURFING:
					player.set_transition_flags(PlayerAvatar.TRANS_SURFING)
				elif fl & RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE:
					player.set_transition_flags(PlayerAvatar.TRANS_MACH_BIKE)
				elif fl & RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE:
					player.set_transition_flags(PlayerAvatar.TRANS_ACRO_BIKE)
	if via_warp:
		_season_on_warp_arrival()
	if RpgMapTravel.is_black() and not via_warp:
		var t := RpgMapTravel.next_arrival_fade
		_fade_in_after_load(t if t >= 0.0 else RpgMapTravel.ARRIVAL_FADE)
	RpgMapTravel.next_arrival_fade = -1.0
	if via_warp:
		arrival_finished.connect(show_place_name.bind(false), CONNECT_ONE_SHOT)
	else:
		show_place_name()


# ---------------------------------------------------------------------------
# Estaciones (RpgSeason; pokebw2 src/system/season.c, src/ov035/event_mapchange.c)
# ---------------------------------------------------------------------------

## ¿Cambia este mapa con las estaciones? (los interiores, no).
func is_seasonal() -> bool:
	return seasonal and environment != "indoor"


## Pone a las capas (y a las de los mapas conectados que cambien con la estación) las texturas de
## la estación `s`.
func apply_season(s: int) -> void:
	season = s
	if is_seasonal():
		RpgSeason.apply_to_layers(graphic_layers, s, season_textures)
	for c in connected:
		if c.get("seasonal", false):
			RpgSeason.apply_to_layers(c["layers"], s, c.get("season_textures", {}))


func _on_season_changed(previous: int, s: int) -> void:
	apply_season(s)
	if not dormant:
		season_changed.emit(previous, s)


## EventMapChange_LoadSeasons + CORE_RUN_CHECKS: al llegar por un warp a un exterior, si la
## estación del mundo no es la que toca, cambia (Season_Set, formas de Deerling...) y sale el cartel
## de cada estación pasada (EventGameTransition_SeasonBanner_Create, en lugar del fundido de entrada).
func _season_on_warp_arrival() -> void:
	if not is_seasonal() or not RpgSeason.has_pending():
		return
	var p := RpgSeason.pending()
	RpgSeason.set_current(p[1])
	if GameFlags.is_on("season_banner"):
		show_season_banner(RpgSeason.next(p[0]), p[1])


## Cambia ya la estación del mundo a la que toca (el menú DEBUG, el comando setseason) y, con
## `banner`, enseña el cartel de las estaciones que pasen. Devuelve si cambió.
func refresh_season(banner := false) -> bool:
	if not RpgSeason.has_pending():
		apply_season(RpgSeason.current())
		return false
	var p := RpgSeason.pending()
	RpgSeason.set_current(p[1])
	if banner and is_seasonal() and player != null:
		show_season_banner(RpgSeason.next(p[0]), p[1])
	return true


## Enseña el cartel de las estaciones de `first` a `last` sobre el mapa (tipo FIELD, a 30 fps). El
## jugador no se mueve hasta que acaba (las llegadas por warp esperan a que acabe).
func show_season_banner(first: int, last: int) -> RpgSeasonBanner:
	if season_banner_active():
		season_banner.queue_free()
	season_banner = RpgSeasonBanner.new(first, last, RpgSeasonBanner.Type.FIELD)
	add_child(season_banner)
	# El cartel empieza en negro y tapa la pantalla: el negro del fundido del warp ya no hace falta
	# (al final el cartel se funde directamente con el mapa, como en B2W2).
	RpgMapTravel.set_black(false)
	var was_locked := player_controls_locked
	player_controls_locked = true
	season_banner.finished.connect(func() -> void:
		season_banner = null
		if not was_locked and tasks.is_empty():
			release_controls())
	return season_banner


func season_banner_active() -> bool:
	return season_banner != null and is_instance_valid(season_banner) and not season_banner.done


## La tabla de encuentros de la estación del mundo (season_encounter_tables) o encounter_table.
func current_encounter_table() -> EncounterTable:
	var s := RpgSeason.current()
	if s >= 0 and s < season_encounter_tables.size() and season_encounter_tables[s] != null:
		return season_encounter_tables[s]
	return encounter_table


## Quita el negro de la llegada tras dos fotogramas: el de la carga del mapa dura mucho y se
## comería el fundido entero (lo mismo que EncounterTransition.play_into_scene).
func _fade_in_after_load(seconds: float) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	RpgMapTravel.fade(0.0, seconds)


## Enseña el cartel del lugar si el nombre es distinto del último enseñado (IsLocNameIdxChanged).
## Al venir de CONTINUAR (RpgMapTravel.continuing) decide `place_display` y no hace falta que cambie.
## El cartel lleva la estación del mundo (RpgSeason.current()).
func show_place_name(force: bool = false) -> void:
	var continuing := RpgMapTravel.continuing
	RpgMapTravel.continuing = false
	if map_name.is_empty() or not show_map_name:
		return
	if not place_display_allows(place_display, continuing):
		return
	if not force and not continuing and map_name == RpgMapTravel.last_place_name:
		return
	RpgMapTravel.last_place_name = map_name
	if _ensure_name_popup():
		name_popup.show_name(tr(map_name), name_icon)


## CheckPopupPlaceNameDispAuto de B2W2: ¿sale el cartel con este place_display?
static func place_display_allows(display: int, continuing: bool) -> bool:
	match display:
		1:
			return true
		2:
			return continuing
		3:
			return not continuing
	return false


## Crea el cartel del lugar (oculto) si falta. Devuelve si lo hay.
func _ensure_name_popup() -> bool:
	if name_popup != null and is_instance_valid(name_popup):
		return true
	if map_name.is_empty() or not show_map_name:
		return false
	var scene := name_popup_scene
	if scene == null and ResourceLoader.exists("res://scenes/ui/map_name_popup.tscn"):
		scene = load("res://scenes/ui/map_name_popup.tscn")
	if scene == null:
		return false
	name_popup = scene.instantiate() as RpgMapNamePopup
	if name_popup == null:
		return false
	add_child(name_popup)
	return true


func add_task(t: RpgTask) -> RpgTask:
	tasks.append(t)
	return t


# ---------------------------------------------------------------------------
# Scripts .pks (NovaScript)
# ---------------------------------------------------------------------------

## El programa de script_file (null si no tiene).
func script_program() -> PksProgram:
	if script_file.is_empty():
		return null
	var p := NovaScript.load_program(script_file)
	return p if p.error.is_empty() else null


## Etiqueta de los mapscripts del mapa ("" si no hay).
func _map_scripts_label(p: PksProgram) -> String:
	if not map_scripts_label.is_empty():
		return map_scripts_label
	return p.mapscripts_labels[0] if not p.mapscripts_labels.is_empty() else ""


## Al llegar (cargar, warp o conexión), antes de poner el clima: se borran los FLAG_TEMP_* / VAR_TEMP_*
## y el clima de script, y corren MAP_SCRIPT_ON_TRANSITION y ON_LOAD (al instante). Al volver de un
## combate no (el mapa sigue como estaba), como en pokeemerald.
func _run_arrival_map_scripts() -> void:
	if Engine.is_editor_hint():
		return
	var from_battle := NovaScript.returning_from_battle
	NovaScript.returning_from_battle = false
	if from_battle:
		return
	NovaScript.clear_temp()
	NovaScript.set_map_weather(self, -1)
	var p := script_program()
	if p == null:
		return
	var label := _map_scripts_label(p)
	for entry in p.map_scripts(label):
		if entry[0] == "MAP_SCRIPT_ON_TRANSITION" or entry[0] == "MAP_SCRIPT_ON_LOAD":
			PksScriptContext.run_immediate(self, p, entry[1])


## MAP_SCRIPT_ON_FRAME_TABLE: si la var de una fila vale lo suyo, corre su script (que debe
## cambiar la var para no repetirse). Solo con el jugador libre y sin otro script.
func _check_frame_scripts() -> void:
	if script_file.is_empty() or player == null:
		return
	var p := script_program()
	if p == null:
		return
	var label := _map_scripts_label(p)
	for entry in p.map_scripts(label):
		if entry[0] != "MAP_SCRIPT_ON_FRAME_TABLE":
			continue
		for row in p.map_script_table(entry[1]):
			if NovaScript.get_var(row[0]) == NovaScript.value(row[1]):
				player_controls_locked = true
				add_task(PksScriptContext.new(self, p, row[2]))
				return


## El script del NPC: su etiqueta en script_file, o "res://otro.pks:Etiqueta". Devuelve false si
## no se pudo (y se hace lo de siempre: su message).
func _run_object_script(obj: ObjectEvent) -> bool:
	var path := script_file
	var label := obj.script_label
	if label.contains(".pks:"):
		path = label.get_slice(".pks:", 0) + ".pks"
		label = label.get_slice(".pks:", 1)
	if path.is_empty():
		push_error("RpgMap: %s tiene script_label pero el mapa no tiene script_file" % obj.name)
		return false
	NovaScript.set_var("VAR_LAST_TALKED", obj.local_id)
	NovaScript.set_var("VAR_FACING", player.facing_direction if player != null else 0)
	return NovaScript.run(self, path, label, obj) != null


## EventTrainerEye_CheckAll de B2W2 (fieldmap_event.c): con el jugador libre, al acabar un paso o
## quieto, si un entrenador le ve se acerca y lucha (RpgTrainerSight).
func try_trainer_sight(input: Dictionary) -> bool:
	if player == null or not tasks.is_empty():
		return false
	if not input.get("took_step", false) and not player.is_standing_still():
		return false
	var found := RpgTrainerSight.find_trainer(self)
	if found.is_empty():
		return false
	RpgTrainerSight.start(self, found)
	return true


## Corre el script de un entrenador (el suyo o el generado), con VAR_LAST_TALKED como al hablarle.
func run_trainer_script(obj: ObjectEvent, path: String, label: String) -> PksScriptContext:
	NovaScript.set_var("VAR_LAST_TALKED", obj.local_id)
	NovaScript.set_var("VAR_FACING", player.facing_direction if player != null else 0)
	return NovaScript.run(self, path, label, obj)


## La cámara de evento (RpgEventCamera), creada al pedirla.
func event_cam() -> RpgEventCamera:
	if event_camera == null:
		event_camera = RpgEventCamera.new(self)
	return event_camera


## TryStartCoordEventScript: al acabar un paso sobre un disparador de casillas (RpgCoordEvent) que
## pueda saltar, corre su script.
func try_coord_event(input: Dictionary) -> bool:
	if not input["took_step"] or coord_events.is_empty() or player == null:
		return false
	var pos := player.current_coords
	for c in coord_events:
		if is_instance_valid(c) and c.covers(pos) and c.can_trigger():
			if _run_label(c.script_label, null):
				return true
	return false


## Corre una etiqueta del script_file del mapa (o "res://otro.pks:Etiqueta").
func _run_label(script_label: String, obj: ObjectEvent) -> bool:
	var path := script_file
	var label := script_label
	if label.contains(".pks:"):
		path = label.get_slice(".pks:", 0) + ".pks"
		label = label.get_slice(".pks:", 1)
	if path.is_empty():
		push_error("RpgMap: «%s» necesita el script_file del mapa" % script_label)
		return false
	return NovaScript.run(self, path, label, obj) != null


## Pide un combate para un script. false si nadie atiende battle_requested.
func request_battle(info: Dictionary) -> bool:
	if battle_requested.get_connections().is_empty():
		push_warning("RpgMap: un script pide un combate, pero nadie atiende battle_requested")
		return false
	player_controls_locked = true
	for o in objects:
		if o != player:
			o.freeze()
	if player != null:
		player.player_freeze()
	battle_requested.emit(info)
	return true


## Quita un objeto del mapa (removeobject).
## addobject: hace aparecer un objeto que no salió al cargar el mapa por su event_flag (TrySpawnObjectEvent).
## Devuelve el objeto, o null si no hay ninguno con ese local_id (o ya está en el mapa).
func spawn_hidden_object(local_id: int) -> ObjectEvent:
	for i in hidden_objects.size():
		var o := hidden_objects[i]["node"] as ObjectEvent
		if o == null or o.local_id != local_id:
			continue
		var parent: Node = hidden_objects[i]["parent"]
		hidden_objects.remove_at(i)
		parent.add_child(o, true)
		objects.append(o)
		o.spawn(self)
		o.sync_visual()
		return o
	return null


func remove_object(o: ObjectEvent) -> void:
	objects.erase(o)
	if is_instance_valid(o):
		o.queue_free()
