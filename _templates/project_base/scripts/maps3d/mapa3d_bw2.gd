class_name Mapa3DBW2
extends Node3D
## Mapa 3D de Black 2 / White 2 recreado con sus propios recursos (tools/rpg/build_bw2_mapa3d.py):
## los trozos de la matriz y sus props están en la escena (Trozos, Props); este script pone el
## terreno (alturas y colisiones de FieldChunkAccessor_GetTerrainCore, src/ov036/field_map_chunk_height.c),
## la cámara del campo de B2W2 (FieldCameraApply_TransRot, src/ov036/field_camera.c), el jugador, el
## color de fondo de la luz del área y los materiales de la DS. Unidades de la DS: una casilla mide 16.
##
## Es donde empieza la partida nueva (NewGameIntro.next_scene) y se abre desde DEBUG > Mapas 3D. El
## juego encima (NPC, hablar, Surf, menú de Start, guardar) lo lleva Campo3DBW2. Esc vuelve a la
## escena desde la que se abrió (`volver_a`) solo si se abrió desde DEBUG o «Probar aquí» de Nova;
## en una partida normal no saca del mapa (Start abre el menú).
## Guía: docs/MAPA_3D_BW2.md.

const TILE := 16.0
const TROZO := 512.0
const SIN_TIPO := 0xffffffff
const CLASE_NINGUNA := 0xff
const FLAG_COLISION := 0x1
## Modos de repetición de glTF (los guarda el generador por material).
const REPETIR := 10497
const ESPEJO := 33648
const RECORTAR := 33071

## Resolución a la que se dibuja el 3D.
enum Resolucion {
	VENTANA, ## La de la ventana, con antialiasing de bordes (como la DS, pero nítido). Dentro de la
			## pestaña Jugar de Nova, la del juego (la ventana real está escondida y mide 64×64).
	JUEGO, ## La interna del juego (640×360), ampliada sin filtrar.
	DS, ## La mitad (320×180), ampliada sin filtrar: el pixelado de las 192 líneas de la DS.
}

## JSON del mapa (data/mapas3d/<zona>.json).
@export_file("*.json") var datos: String = ""
@export var resolucion: Resolucion = Resolucion.VENTANA
## Píxeles de pantalla por píxel de la hoja del jugador; 0 = el entero más cercano al de B2W2.
## El campo de visión se ajusta para que con esa escala el jugador quede en la proporción de B2W2.
@export_range(0, 12) var escala_sprite := 0
## Gráfico del jugador (hoja 3×8 de B2W2: andar arriba, abajo, izquierda, derecha y correr). Vacío =
## según PlayerData.appearance (Nate o Rosa).
@export var hoja_jugador: Texture2D

@export_group("Suelo y encuentros")
## Qué hace cada tipo de suelo al pisarlo (animación, sonido, encuentro): EfectosSueloBW2. Vacío =
## la de la plantilla, data/efectos_suelo/bw2.tres (la hierba de B2W2).
@export var efectos_suelo: EfectosSueloBW2
## Tabla de encuentros salvajes del mapa (EncounterTable, como RpgMap.encounter_table).
@export var tabla_encuentros: EncounterTable
## Encuentros salvajes al andar por la hierba (y al surfear).
@export var encuentros_activos := true
## Pokémon del equipo que siguen al jugador (Seguidor3DBW2; cuántos: GameFlags «followers»). Como
## RpgMap.party_followers: se quitan en un mapa poniéndolo a false.
@export var pokemon_seguidores := true
## Estación de los efectos del suelo (la hierba que se sacude: B2W2 tiene una textura por estación,
## GRASS_TEXTURES). Los modelos del mapa 3D son los de primavera y no cambian, así que por defecto los
## efectos también (0 primavera, 1 verano, 2 otoño, 3 invierno); -1 = la del calendario (RpgSeason),
## para un mapa con sus modelos de cada estación. Si no coinciden, la hierba que se sacude sale de otro
## color que la del mapa (en otoño, amarillenta).
@export_range(-1, 3) var estacion_efectos := 0


## La estación con la que se dibujan los efectos del suelo (RpgSeason.Season).
func estacion() -> int:
	return estacion_efectos if estacion_efectos >= 0 else RpgSeason.current()
## La luz del campo sobre los efectos que la llevan (la hierba que se sacude): B2W2 los dibuja con la
## luz 0 del área (fldeff_grass.c: `lights = 1`; material de BILLBOARD_ACTOR_DEFAULT_CONFIG, difuso
## 31 y ambiente 16, normal hacia la cámara), así que salen más oscuros que el jugador, que va sin
## luz. La calcula tools/rpg/build_bw2_mapa3d.py de las luces del área («luz_efectos» del JSON, que
## manda si está); por defecto, la de día de Ciudad Hiún.
@export var luz_efectos := Color(0.732, 0.732, 0.854)

## Lo que en el 2D es el grupo «Lugar» de RpgMap (map_name, name_icon, show_map_name,
## name_popup_scene, music), con el clima (weather, weather_fade_time) y el entorno (environment).
## Lo vacío (o «Del JSON») sale del JSON del mapa, que lo copia de la zona de B2W2
## (tools/rpg/build_bw2_mapa3d.py: «nombre», «icono_nombre», «cartel», «pista_musica», «clima»).
@export_group("Lugar")
## Nombre del lugar del cartel al entrar (el «place» de la zona de B2W2). Vacío = «nombre» del JSON.
@export var nombre_lugar := ""
## Escudo del cartel (graphics/ui/place_name/). Vacío = el de «icono_nombre» del JSON (el name_icon de
## la zona de B2W2; ver icono_de_b2w2).
@export var icono_lugar: Texture2D
## Enseñar el cartel al entrar (como RpgMap.show_map_name). Con false no sale nunca.
@export var mostrar_nombre := true
## Cuándo sale el cartel: el place_display de las zonas de B2W2 (CheckPopupPlaceNameDispAuto,
## src/ov036/field_place_name.c). Al entrar desde otro sitio sale solo si el nombre cambia (como
## RpgMap.show_place_name: RpgMapTravel.last_place_name); al continuar la partida sale aunque no cambie.
@export_enum("Del JSON:-1", "Nunca:0", "Siempre:1", "Solo al continuar:2", "Nunca al continuar:3") var cartel := -1
## Escena del cartel (RpgMapNamePopup). Vacío = res://scenes/ui/map_name_popup.tscn si existe.
@export var escena_cartel: PackedScene
## Música del mapa (RpgMusicTrack), como RpgMap.music. Vacío = «pista_musica» del JSON; si tampoco,
## la de MUSICA_BW2 para su «musica» (SEQ_BGM_...); si no hay ninguna, sigue la que suene.
@export var musica: RpgMusicTrack
## Clima del mapa (RpgWeather.Kind; se puede forzar en DEBUG > Clima y en los scripts con setweather).
## «Del JSON» = «clima» del JSON (el weather de la zona de B2W2), o despejado.
@export_enum("Del JSON:-1", "Despejado:0", "Lluvia:1", "Tormenta eléctrica:2", "Lluvia con ráfagas:3",
	"Nieve:4", "Copos revoloteantes:5", "Ventisca:6", "Polvo de diamante:7", "Tormenta de arena:8",
	"Niebla:9", "Sol intenso:10") var clima := -1
## Segundos del fundido al cambiar de clima con refresh_weather_with_fade (RpgMap.weather_fade_time).
@export var fundido_clima := 1.5
## Entorno del mapa para la transición de los combates de entrenador cuando no se surfea
## (EncounterEffects: «trainer_indoor» en cueva o interior), como RpgMap.environment.
@export_enum("ground", "cave", "indoor") var entorno: String = "ground"

## Escena a la que vuelve Esc (la pone quien abre el mapa, DEBUG; el mapa la recoge al empezar).
static var volver_a: String = ""
static var _shaders: Dictionary = {}

var info: Dictionary = {}
var planos: Array = []
## Vector2i(columna, fila) de la matriz -> datos del trozo.
var trozos: Dictionary = {}
var camara: Camera3D
var jugador: Jugador3DBW2
## Capa de terreno editable (el hijo «TerrenoEditable», TerrenoEditableBW2) o null.
var capa: TerrenoEditableBW2
## Tiles 3D del mapa (el hijo «Tiles3D», CapaTiles3D del addon nova_tiles3d) o null: mandan en sus
## casillas antes que la capa de terreno y los trozos (docs/EDITOR_MAPAS_3D_TILES.md).
var tiles: CapaTiles3D
var _cam: Dictionary = {}
## Campo de visión vertical de B2W2 (40°) y escala del sprite elegida en el último ajuste.
var fov_bw2 := 40.0
var escala := 1
var _vista: Viewport
var _escala_antes := -1
var _msaa_antes := -1
## El juego encima del mapa (Campo3DBW2): NPC, hablar, Surf, menú.
var campo: Campo3DBW2
## A dónde vuelve Esc ("" = en partida normal no se sale; ver `puede_salir`).
var _volver := ""
## Tipo de casilla que ponen los props (la hierba alta de la paleta pone hierba con encuentros):
## Vector2i(casilla) -> tipo de B2W2. Del JSON del mapa, `tipo_casilla_modelos` {modelo: tipo}.
var tipos_de_props: Dictionary = {}
const EFECTOS_POR_DEFECTO := "res://data/efectos_suelo/bw2.tres"
const CARTEL_POR_DEFECTO := "res://scenes/ui/map_name_popup.tscn"
## Música de B2W2 (el «bgm» de la zona) -> RpgMusicTrack de la plantilla, para los JSON sin
## «pista_musica». tools/rpg/build_bw2_mapa3d.py toca la de cada mapa a data/music/<zona>.tres.
const MUSICA_BW2 := {
	"SEQ_BGM_SW_C_12": "res://data/music/aspertia_city.tres",
	"SEQ_BGM_T_01": "res://data/music/nuvema_town.tres",
	"SEQ_BGM_R_A": "res://data/music/route_1.tres",
	"SEQ_BGM_POKECEN": "res://data/music/pokemon_center.tres",
}
const DIR_CARTEL := "res://graphics/ui/place_name/"

## Las animaciones de patrón de las texturas (AnimacionesPatronBW2) o null.
var animaciones_patron: AnimacionesPatronBW2
## El clima del mapa (RpgWeather, en modo pantalla: no hay Camera2D; ver centro_clima).
var weather_node: RpgWeather
## El cartel del lugar (RpgMapNamePopup) y cuántas veces se ha enseñado (lo miran las pruebas).
var cartel_lugar: RpgMapNamePopup
var carteles_mostrados := 0
var _fundido_clima := 0.0


func _ready() -> void:
	cargar(datos)
	# Lo que la cabecera del editor de Nova pone en el JSON (si la escena no lo dice).
	var t_enc := String(info.get("encuentros", ""))
	if tabla_encuentros == null and not t_enc.is_empty() and ResourceLoader.exists(t_enc):
		tabla_encuentros = load(t_enc) as EncounterTable
	if info.has("entorno") and entorno == "ground":
		entorno = String(info["entorno"])
	capa = get_node_or_null("TerrenoEditable") as TerrenoEditableBW2
	# Árboles y adornos horneados en los trozos que el editor quitó (antes de los materiales de la DS).
	if capa != null:
		capa.leer()
		capa.recortar_trozos(self, get_node_or_null("Trozos"), _altura_base)
	preparar_materiales()
	# La capa de terreno editable, antes de las animaciones: su orilla (kawa_fuchi) también se anima.
	if capa != null:
		capa.construir(_altura_base)
	# Los tiles 3D (sobre lo de debajo: la capa de terreno y los trozos).
	tiles = get_node_or_null("Tiles3D") as CapaTiles3D
	if tiles != null:
		tiles.leer()
		tiles.construir(_altura_bajo_tiles)
	# Flores, orillas, espuma y cascadas animadas (paquete de patrones del área; AnimacionesPatronBW2).
	if info.has("animacion_patron"):
		animaciones_patron = AnimacionesPatronBW2.new()
		animaciones_patron.name = "AnimacionesPatron"
		add_child(animaciones_patron)
		animaciones_patron.preparar(self, int(info["animacion_patron"]))
	_tipos_de_props()
	if efectos_suelo == null and ResourceLoader.exists(EFECTOS_POR_DEFECTO):
		efectos_suelo = load(EFECTOS_POR_DEFECTO)
	# Los interiores (área sin «exterior»): la transición de los combates de entrenador de interior.
	if not bool(info.get("exterior", true)) and entorno == "ground":
		entorno = "indoor"
	camara = Camera3D.new()
	camara.name = "CamaraBW2"
	var c: Dictionary = info.get("camara", {})
	# fov es medio campo de visión vertical en índices de ángulo de la DS (65536 = vuelta).
	fov_bw2 = rad_to_deg(_idx(int(c.get("fov", 3640)))) * 2.0
	camara.fov = fov_bw2
	camara.near = float(c.get("cerca", 1.0))
	camara.far = float(c.get("lejos", 1024.0))
	var entorno := Environment.new()
	entorno.background_mode = Environment.BG_COLOR
	var f: Array = info.get("fondo", [0.5, 0.7, 1.0])
	entorno.background_color = Color(f[0], f[1], f[2])
	camara.environment = entorno
	add_child(camara)
	jugador = Jugador3DBW2.new()
	jugador.name = "Jugador"
	jugador.mapa = self
	jugador.hoja = hoja_jugador if hoja_jugador != null else _hoja_por_aspecto()
	add_child(jugador)
	var llegada: Array = info.get("llegada", [0, 0])
	var pedido := inicio_pedido()
	if pedido.is_empty():
		jugador.colocar(Vector2i(int(llegada[0]), int(llegada[1])), RpgConst.DIR_SOUTH)
	else:
		jugador.colocar(pedido["casilla"], pedido["direccion"])
	camara.current = true
	_vista = get_viewport()
	if DisplayServer.get_name() != "headless" and not Engine.is_editor_hint():
		_aplicar_resolucion()
	actualizar_camara()
	# Cómo se llega (antes de que el campo lo recoja): de un combate o continuando la partida.
	var de_combate := NovaScript.returning_from_battle
	# CONTINUAR lo avisa con RpgMapTravel.continuing (GameState.resume_location), como al RpgMap.
	var continuando := not de_combate and RpgMapTravel.continuing
	RpgMapTravel.continuing = false
	_iniciar_campo()
	_al_llegar(de_combate, continuando)


## Al llegar, como RpgMap._ready: los temporales y el clima de script se borran (no al volver de un
## combate: el mapa sigue como estaba), el clima, la música y el cartel del lugar.
func _al_llegar(de_combate: bool, continuando: bool) -> void:
	if not de_combate:
		NovaScript.clear_temp()
		NovaScript.set_map_weather(self, -1)
	refresh_weather()
	var pista := musica_del_mapa()
	if pista != null:
		RpgMusic.play(pista, get_tree())
	# Llegando por un warp, el cartel sale al acabar la entrada (Warps3DBW2).
	var por_warp := campo != null and campo.warps != null and campo.warps.pasando
	if not de_combate and not por_warp:
		mostrar_lugar(continuando)


# --- Lugar: nombre, cartel y música ------------------------------------------

## Nombre del lugar: `nombre_lugar` o el «nombre» del JSON.
func nombre_del_lugar() -> String:
	return nombre_lugar if not nombre_lugar.is_empty() else String(info.get("nombre", ""))


## Escudo del cartel: `icono_lugar` o el de «icono_nombre» del JSON.
func icono_del_lugar() -> Texture2D:
	if icono_lugar != null:
		return icono_lugar
	return icono_de_b2w2(int(info.get("icono_nombre", -1)))


## El escudo de un name_icon de las zonas de B2W2 (place_name_letter.c: el archivo name_icon + 2 de
## res/graphics/field_place_name), que tools/rpg/build_place_name.py deja en
## graphics/ui/place_name/emblema_NNN.png (11 ciudad, 15 vacío, 19 puente, 107 pueblo...). null si no lo hay.
static func icono_de_b2w2(n: int) -> Texture2D:
	if n < 0:
		return null
	var ruta := DIR_CARTEL + "emblema_%03d.png" % n
	return load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null


## La regla del cartel (0 nunca, 1 siempre, 2 solo al continuar, 3 nunca al continuar): `cartel` o
## «cartel» del JSON (place_display; 1 si no lo trae, el de casi todas las zonas de B2W2).
func regla_cartel() -> int:
	return cartel if cartel >= 0 else int(info.get("cartel", 1))


## CheckPopupPlaceNameDispAuto: ¿sale el cartel solo, según la regla, al entrar o al continuar?
static func cartel_permitido(regla: int, continuando: bool) -> bool:
	match regla:
		1: return true
		2: return continuando
		3: return not continuando
	return false


## Enseña el cartel del lugar al llegar. Como B2W2: al entrar desde otro sitio (PlaceName_OnZoneChange)
## solo si el nombre cambia (IsLocNameIdxChanged; RpgMapTravel.last_place_name, el del 2D); al
## continuar (BeginContinuePlaceNameDisp) aunque no cambie; `forzar` (BeginForcePlaceNameDisp) sin
## mirar la regla. Devuelve si lo ha enseñado.
func mostrar_lugar(continuando := false, forzar := false) -> bool:
	var nombre := nombre_del_lugar()
	if nombre.is_empty() or not mostrar_nombre:
		return false
	var cambia := nombre != RpgMapTravel.last_place_name
	# SetPlaceNameDispZone: la zona en la que se está cambia aunque la regla no enseñe el cartel.
	RpgMapTravel.last_place_name = nombre
	if not forzar and (not cartel_permitido(regla_cartel(), continuando) or (not continuando and not cambia)):
		return false
	if not _asegurar_cartel():
		return false
	cartel_lugar.show_name(tr(nombre), icono_del_lugar())
	carteles_mostrados += 1
	return true


## Crea el cartel (oculto) si falta, como RpgMap._ensure_name_popup. Devuelve si lo hay.
func _asegurar_cartel() -> bool:
	if cartel_lugar != null and is_instance_valid(cartel_lugar):
		return true
	var escena := escena_cartel
	if escena == null and ResourceLoader.exists(CARTEL_POR_DEFECTO):
		escena = load(CARTEL_POR_DEFECTO)
	if escena == null:
		return false
	cartel_lugar = escena.instantiate() as RpgMapNamePopup
	if cartel_lugar == null:
		return false
	cartel_lugar.name = "CartelLugar"
	add_child(cartel_lugar)
	return true


## Música del mapa: `musica` o la del JSON (musica_de_info, con la estación del calendario, como
## FieldSnd_SetZoneBGM con la de B2W2). null si no hay.
func musica_del_mapa() -> RpgMusicTrack:
	if musica != null:
		return musica
	return musica_de_info(info, RpgSeason.current())


## La música de un JSON de mapa 3D: de «pistas_musica» la de la estación `estacion_actual` (las zonas
## con música por estación, como la Ruta 19), si no «pista_musica», y si no la de MUSICA_BW2 para su
## «musica». null si no hay ninguna. La usa también la salida por un warp (Warps3DBW2), que pone la
## música del destino antes de cambiar de mapa.
static func musica_de_info(datos: Dictionary, estacion_actual: int) -> RpgMusicTrack:
	var ruta := ""
	var pistas: Array = datos.get("pistas_musica", [])
	if not pistas.is_empty():
		ruta = String(pistas[clampi(estacion_actual, 0, pistas.size() - 1)])
	if ruta.is_empty():
		ruta = String(datos.get("pista_musica", ""))
	if ruta.is_empty():
		ruta = String(MUSICA_BW2.get(String(datos.get("musica", "")), ""))
	return load(ruta) as RpgMusicTrack if not ruta.is_empty() and ResourceLoader.exists(ruta) else null


# --- Clima (RpgWeather) ------------------------------------------------------

## El clima propio del mapa: `clima` o «clima» del JSON (nombre de RpgWeather.Kind; despejado si no).
func clima_del_mapa() -> RpgWeather.Kind:
	if clima >= 0:
		return clima as RpgWeather.Kind
	return RpgWeather.Kind.get(String(info.get("clima", "CLEAR")), RpgWeather.Kind.CLEAR) as RpgWeather.Kind


## Clima que toca, como RpgMap.current_weather: el forzado en DEBUG (flag weather_override), el de
## script (NovaScript.map_weather, setweather) o el del mapa.
func current_weather() -> RpgWeather.Kind:
	var forzado := GameFlags.value("weather_override")
	if forzado >= 0:
		return forzado as RpgWeather.Kind
	var de_script := NovaScript.map_weather(self)
	return de_script as RpgWeather.Kind if de_script >= 0 else clima_del_mapa()


## doweather: pone el clima que toca con su fundido (`fundido_clima`).
func refresh_weather_with_fade() -> void:
	_fundido_clima = fundido_clima
	refresh_weather()


## Pone el clima que toca (y su intensidad, flag weather_intensity), como RpgMap.refresh_weather. Lo
## llaman el menú DEBUG > Clima y los scripts.
func refresh_weather() -> void:
	if Engine.is_editor_hint() or jugador == null:
		return
	if weather_node == null:
		weather_node = RpgWeather.new(self)
		add_child(weather_node)
	var fundido := _fundido_clima
	_fundido_clima = 0.0
	weather_node.set_weather(current_weather(), GameFlags.value("weather_intensity") / 100.0, fundido)


## Para RpgWeather en modo pantalla: el punto del mundo en el centro de la pantalla, en píxeles de
## un plano X-Z (el jugador; 1 unidad de la DS = 1), para que la lluvia y la niebla se queden en su
## sitio al andar.
func centro_clima() -> Vector2:
	return Vector2(jugador.global_position.x, jugador.global_position.z) if jugador != null else Vector2.ZERO


## Para RpgWeather: píxeles de pantalla por unidad del mundo a la distancia de los pies del jugador
## (~2,3 a 360 líneas, cerca del zoom ×2 de los mapas 2D).
func zoom_clima() -> float:
	var alto := get_viewport().get_visible_rect().size.y if is_inside_tree() else 360.0
	if camara == null or jugador == null:
		return alto / 180.0
	var d := (jugador.global_position - camara.global_position).dot(-camara.global_basis.z)
	if d <= 0.0:
		return alto / 180.0
	return alto / (2.0 * d * tan(deg_to_rad(camara.fov) / 2.0))


## Recoge a dónde vuelve Esc y pone el juego encima del mapa (Campo3DBW2).
func _iniciar_campo() -> void:
	_volver = volver_a
	volver_a = ""
	if _volver.is_empty() and not inicio_pedido().is_empty():
		_volver = "res://scenes/maps/map_test.tscn"
	campo = Campo3DBW2.new()
	add_child(campo)
	campo.iniciar(self)


## ¿Saca Esc del mapa? Solo si se abrió desde DEBUG o desde «Probar aquí» del editor de Nova.
func puede_salir() -> bool:
	return not _volver.is_empty()


func _exit_tree() -> void:
	var raiz := get_tree().root if is_inside_tree() else null
	if raiz != null and _escala_antes >= 0:
		raiz.content_scale_mode = _escala_antes as Window.ContentScaleMode
		raiz.msaa_3d = _msaa_antes as Viewport.MSAA


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and puede_salir() and (campo == null or not campo.ocupado):
		get_viewport().set_input_as_handled()
		salir()


## La casilla de inicio que pide «Probar aquí» del editor de mapas 3D de Nova: el argumento
## `--nova-mapa3d=<x>,<z>,<dir>` (vacío si no está). {"casilla": Vector2i, "direccion": int}.
static func inicio_pedido() -> Dictionary:
	var args := OS.get_cmdline_user_args()
	args.append_array(OS.get_cmdline_args())
	for a in args:
		if a.begins_with("--nova-mapa3d="):
			var p := a.trim_prefix("--nova-mapa3d=").split(",")
			if p.size() >= 2:
				return {"casilla": Vector2i(int(p[0]), int(p[1])),
					"direccion": int(p[2]) if p.size() >= 3 else RpgConst.DIR_SOUTH}
	return {}


func salir() -> void:
	var destino := _volver if _volver != "" else "res://scenes/maps/map_test.tscn"
	get_tree().change_scene_to_file(destino)


## La cámara y el sprite del jugador se colocan al dibujar, después de que el jugador se mueva.
func _process(_delta: float) -> void:
	actualizar_camara()


# --- Datos y terreno ---------------------------------------------------------

func cargar(ruta: String) -> void:
	var texto := FileAccess.get_file_as_string(ruta)
	var parsed: Variant = JSON.parse_string(texto)
	if not parsed is Dictionary:
		push_error("Mapa3DBW2: no se pudo leer " + ruta)
		return
	info = parsed
	planos = info.get("planos", [])
	_cam = info.get("camara", {})
	var luz: Array = info.get("luz_efectos", [])
	if luz.size() >= 3:
		luz_efectos = Color(float(luz[0]), float(luz[1]), float(luz[2]))
	trozos.clear()
	for t: Dictionary in info.get("trozos", []):
		var m: Array = t["matriz"]
		trozos[Vector2i(int(m[0]), int(m[1]))] = t


## Casilla del mundo (columna, fila) que contiene la posición.
static func casilla_de(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x / TILE), floori(pos.z / TILE))


## Centro de una casilla del mundo, a altura 0.
static func centro_casilla(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * TILE, 0.0, (c.y + 0.5) * TILE)


## El terreno bajo la posición: {"altura", "tipo", "normal"}; vacío fuera del mapa. La capa de terreno
## editable manda en sus casillas; en las demás, el de los trozos (terreno_base_en).
func terreno_en(pos: Vector3) -> Dictionary:
	var t: Dictionary = {}
	if tiles != null:
		t = tiles.terreno_en(pos)
	if t.is_empty() and capa != null:
		t = capa.terreno_en(pos)
	if t.is_empty():
		t = terreno_base_en(pos)
	# Los props que ponen su tipo de casilla (hierba alta…), donde el suelo no bloquea.
	if not t.is_empty() and not tipos_de_props.is_empty():
		var c := casilla_de(pos)
		if tipos_de_props.has(c) and ((int(t["tipo"]) >> 16) & FLAG_COLISION) == 0:
			t = t.duplicate()
			t["tipo"] = tipos_de_props[c]
	return t


## Las casillas que pisan los props con `tipo_casilla_modelos` en el JSON (la hierba alta…).
func _tipos_de_props() -> void:
	tipos_de_props.clear()
	var por_modelo: Dictionary = info.get("tipo_casilla_modelos", {})
	var props := get_node_or_null("Props")
	if por_modelo.is_empty() or props == null:
		return
	for p in props.get_children():
		if p is Node3D and por_modelo.has(p.scene_file_path):
			tipos_de_props[casilla_de((p as Node3D).position)] = int(por_modelo[p.scene_file_path])


## El plano de los trozos de B2W2 bajo la posición y su tipo de casilla (sin la capa editable).
func terreno_base_en(pos: Vector3) -> Dictionary:
	var clave := Vector2i(floori(pos.x / TROZO), floori(pos.z / TROZO))
	if not trozos.has(clave):
		return {}
	var t: Dictionary = trozos[clave]
	var ter: Dictionary = t["terreno"]
	var centro: Array = t["centro"]
	# Posición relativa al centro del trozo, como la recibe GetTerrainCore.
	var lx := pos.x - float(centro[0])
	var lz := pos.z - float(centro[2])
	var x := lx + TROZO / 2.0
	var z := lz + TROZO / 2.0
	var ancho := int(ter["ancho"])
	var i := clampi(int(x / TILE), 0, ancho - 1) + ancho * clampi(int(z / TILE), 0, int(ter["alto"]) - 1)
	var p0 := int(ter["plano0"][i])
	var p1 := int(ter["plano1"][i])
	var plano := p0
	if p1 >= 0:
		var tx := fposmod(x, TILE)
		var tz := fposmod(z, TILE)
		if int(ter["diagonal"][i]) == 0:
			plano = p0 if tx + tz < TILE else p1
		else:
			plano = p0 if tx > tz else p1
	var altura := float(centro[1])
	var normal := Vector3.UP
	if plano >= 0:
		var p: Array = planos[plano]
		normal = Vector3(p[0], p[1], p[2])
		altura += -(float(p[3]) + normal.x * lx + normal.z * lz) / normal.y
	return {"altura": altura, "tipo": int(ter["tipo"][i]), "normal": normal}


## Altura de lo que hay bajo los tiles (la capa de terreno o los trozos), o null (para sus paredes).
func _altura_bajo_tiles(pos: Vector3) -> Variant:
	if capa != null:
		var t := capa.terreno_en(pos)
		if not t.is_empty():
			return t["altura"]
	return _altura_base(pos)


## Altura de los trozos bajo el punto, o null fuera de ellos (para la capa editable).
func _altura_base(pos: Vector3) -> Variant:
	var t := terreno_base_en(pos)
	return null if t.is_empty() else t["altura"]


## Altura para un actor: la del tablero si va por un puente; si no, la del suelo.
func altura_actor(pos: Vector3, en_puente: bool) -> float:
	if en_puente and tiles != null:
		var h: Variant = tiles.altura_actor(pos, true)
		if h != null:
			return float(h)
	return altura_en(pos)


## ¿El paso de `desde` a `hacia` es un salto de saliente? (tiles: RejillaTiles3D.es_salto).
func es_salto(desde: Vector2i, hacia: Vector2i) -> bool:
	return tiles != null and tiles.es_salto(desde, hacia)


## ¿Tras el paso se va por encima de un puente?
func sobre_puente_tras(desde: Vector2i, hacia: Vector2i, en_puente: bool) -> bool:
	return tiles != null and tiles.sobre_puente_tras(desde, hacia, en_puente)


func altura_en(pos: Vector3) -> float:
	var t := terreno_en(pos)
	return float(t.get("altura", 0.0))


## ¿La casilla bloquea el paso? (MapTile_BlocksCollision: sin tipo, clase ninguna o flag de colisión).
func bloquea(c: Vector2i) -> bool:
	var t := terreno_en(centro_casilla(c))
	if t.is_empty():
		return true
	# Colisión pintada en el editor (bloquear o dejar pisar sin tocar el suelo).
	if tiles != null and tiles.tiene(c):
		var forzada_tiles := tiles.colision_en(c)
		if forzada_tiles >= 0:
			return forzada_tiles == 1
	elif capa != null:
		var forzada := capa.colision_en(c)
		if forzada >= 0:
			return forzada == 1
	var tipo := int(t["tipo"])
	return tipo == SIN_TIPO or (tipo & 0xffff) == CLASE_NINGUNA or ((tipo >> 16) & FLAG_COLISION) != 0


## ¿Se puede pasar de la casilla `desde` a la casilla `hacia` (vecinas)? Es el único sitio que
## decide el paso del jugador (Jugador3DBW2.intentar_paso): cada sistema añade aquí su regla
## (colisión del terreno, desniveles, agua y surf, NPC que ocupan casilla…). También lo usan los NPC
## (Personaje3DBW2): quien se mueve es quien está en `desde`.
## `en_puente`: el actor va por encima de un puente de los tiles (RejillaTiles3D.puentes): por encima solo
## cuentan el tablero y quien ocupe la casilla; por debajo, lo de siempre.
func puede_pasar(desde: Vector2i, hacia: Vector2i, en_puente := false) -> bool:
	if tiles != null:
		var pp := tiles.paso_puente(desde, hacia, en_puente)
		if pp == 0:
			return false
		if pp == 1:
			return campo == null or not campo.ocupada(hacia)
	# Capa editable: no se cruza un desnivel de más de 8 (salvo por los extremos de rampas y escaleras).
	if capa != null and not capa.permite_paso(desde, hacia):
		return false
	# Tiles 3D: lo mismo (acantilados de 16 no; escalones de 8 y rampas por sus extremos sí).
	if tiles != null and not tiles.permite_paso(desde, hacia):
		return false
	# Colisión del terreno; NPC que ocupan casilla, agua y Surf (Campo3DBW2).
	return not bloquea(hacia) and (campo == null or campo.permite_paso(desde, hacia))


# --- Cámara ------------------------------------------------------------------

static func _idx(angulo: int) -> float:
	return float(angulo) / 65536.0 * TAU


## FieldCameraApply_TransRot: el ojo a `distancia` del objetivo (el jugador + target), en la dirección
## (sin yaw · cos pitch, sin pitch, cos yaw · cos pitch). Después coloca el sprite del jugador.
func actualizar_camara() -> void:
	if camara == null or jugador == null:
		return
	var off: Array = _cam.get("objetivo", [0.0, 4.0, 0.0])
	var objetivo := jugador.position + Vector3(off[0], off[1], off[2])
	var pitch := _idx(int(_cam.get("pitch", 9688)))
	var yaw := _idx(int(_cam.get("yaw", 0)))
	var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)).normalized()
	camara.position = objetivo + dir * float(_cam.get("distancia", 237))
	camara.look_at(objetivo, Vector3.UP)
	_ajustar_campo_de_vision(alto_en_pixeles())
	jugador.ajustar_a_pantalla(camara, alto_en_pixeles())


## El sprite del jugador solo se ve como en su hoja a un número entero de píxeles de pantalla por
## píxel de la hoja, y el tamaño de B2W2 casi nunca lo es (1,8 a 360 líneas, 3,65 a 720). En vez de
## cambiar el tamaño del jugador, se cambia el campo de visión (sin mover la cámara: misma posición,
## inclinación y perspectiva que B2W2, solo otro encuadre) hasta que el tamaño de B2W2 dé el entero
## más cercano. Así el jugador queda en la proporción de B2W2 respecto al mapa y a escala entera.
func _ajustar_campo_de_vision(alto: float) -> void:
	var prof_pie := (jugador.global_position - camara.global_position).dot(-camara.global_basis.z)
	var tan_bw2 := tan(deg_to_rad(fov_bw2) / 2.0)
	# Píxeles de pantalla por píxel de la hoja con el campo de visión de B2W2.
	var exacta := Jugador3DBW2.PIXEL_BW2 * alto / (2.0 * prof_pie * tan_bw2)
	escala = escala_sprite if escala_sprite > 0 else escala_cercana(exacta)
	camara.fov = rad_to_deg(2.0 * atan(Jugador3DBW2.PIXEL_BW2 * alto / (2.0 * prof_pie * escala)))


## El entero más cercano en proporción (lo que menos cambia el encuadre): 1,8 -> 2; 3,65 -> 4; 5,3 -> 5.
static func escala_cercana(exacta: float) -> int:
	var abajo := maxi(1, floori(exacta))
	var arriba := abajo + 1
	return abajo if absf(log(exacta / abajo)) <= absf(log(arriba / exacta)) else arriba


## Alto real en píxeles de la imagen 3D (la ventana, el juego o el SubViewport de la DS).
func alto_en_pixeles() -> float:
	var vp := camara.get_viewport() if camara != null and camara.is_inside_tree() else get_viewport()
	if vp is Window:
		var w := vp as Window
		if w.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT and w.content_scale_size.y > 0:
			return float(w.content_scale_size.y)
		return float(w.size.y)
	if vp is SubViewport:
		return float((vp as SubViewport).size.y)
	return 360.0


# --- Aspecto -----------------------------------------------------------------

## Cambia cada material de los modelos por el de la DS (ver `material_ds`).
func preparar_materiales() -> void:
	var repeticion: Dictionary = info.get("repeticion", {})
	var hechos: Dictionary = {}
	for grupo in ["Trozos", "Props"]:
		var nodo := get_node_or_null(grupo)
		if nodo == null:
			continue
		for inst in nodo.get_children():
			var modos: Dictionary = repeticion.get(inst.scene_file_path, {})
			for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
				if mi.mesh == null:
					continue
				for s in mi.mesh.get_surface_count():
					var m := mi.mesh.surface_get_material(s) as BaseMaterial3D
					if m == null:
						continue
					if not hechos.has(m):
						var w: Array = modos.get(m.resource_name, [REPETIR, REPETIR])
						hechos[m] = material_ds(m, int(w[0]), int(w[1]))
					mi.set_surface_override_material(s, hechos[m])


## Material como lo dibuja la DS: el texel exacto (sin filtrar) con el modo de repetición de cada eje
## (repetir, espejo o recortar; Godot no tiene el espejo y solo un modo para los dos ejes), por el
## color de vértice (la luz horneada del mapa), sin sombrear; los texels transparentes no se dibujan.
static func material_ds(base: BaseMaterial3D, wrap_s: int, wrap_t: int) -> ShaderMaterial:
	var mezcla := base.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA \
			or base.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	var dos_caras := base.cull_mode == BaseMaterial3D.CULL_DISABLED
	var mat := ShaderMaterial.new()
	mat.resource_name = base.resource_name
	mat.shader = _shader_ds(mezcla, dos_caras)
	mat.set_shader_parameter("textura", base.albedo_texture)
	mat.set_shader_parameter("con_textura", base.albedo_texture != null)
	mat.set_shader_parameter("color", base.albedo_color)
	mat.set_shader_parameter("repeticion", Vector2i(_modo(wrap_s), _modo(wrap_t)))
	mat.set_shader_parameter("corte", 0.5 if base.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR else 0.02)
	return mat


static func _modo(gl: int) -> int:
	match gl:
		RECORTAR: return 0
		ESPEJO: return 2
	return 1


static func _shader_ds(mezcla: bool, dos_caras: bool) -> Shader:
	var clave := "%s_%s" % [mezcla, dos_caras]
	if _shaders.has(clave):
		return _shaders[clave]
	var modos := "unshaded, %s, %s" % ["cull_disabled" if dos_caras else "cull_back",
			"blend_mix, depth_draw_opaque" if mezcla else "depth_draw_opaque"]
	var codigo := """shader_type spatial;
render_mode %s;
// Material de la DS (Mapa3DBW2.material_ds).
uniform sampler2D textura : source_color, filter_nearest;
uniform bool con_textura = true;
uniform vec4 color : source_color = vec4(1.0);
uniform ivec2 repeticion = ivec2(1, 1); // 0 recortar, 1 repetir, 2 espejo
uniform float corte = 0.5;

int envolver(int i, int n, int modo) {
	if (modo == 0) return clamp(i, 0, n - 1);
	if (modo == 1) return ((i %% n) + n) %% n;
	int m = ((i %% (2 * n)) + 2 * n) %% (2 * n);
	return m < n ? m : 2 * n - 1 - m;
}

void fragment() {
	vec4 c = color * COLOR;
	if (con_textura) {
		ivec2 tam = textureSize(textura, 0);
		ivec2 t = ivec2(floor(UV * vec2(tam)));
		c *= texelFetch(textura, ivec2(envolver(t.x, tam.x, repeticion.x), envolver(t.y, tam.y, repeticion.y)), 0);
	}
	if (c.a < corte) discard;
	ALBEDO = c.rgb;
	%s
}
""" % [modos, "ALPHA = c.a;" if mezcla else ""]
	var sh := Shader.new()
	sh.code = codigo
	_shaders[clave] = sh
	return sh


func _hoja_por_aspecto() -> Texture2D:
	var chica := PlayerData.current != null and PlayerData.current.appearance == 1
	var ruta := "res://graphics/characters/bw2/%s/andar_correr.png" % ("rosa" if chica else "nate")
	return load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null


## VENTANA: el 3D a la resolución de la ventana (la interfaz 2D sigue escalada) con antialiasing;
## DS: a 320×180 en un SubViewport ampliado ×2; JUEGO: como está el proyecto.
func _aplicar_resolucion() -> void:
	var raiz := get_tree().root
	var modo := resolucion
	# Dentro de Nova (pestaña Jugar, autoload NovaEmbed activo) la ventana real está escondida a 64×64
	# y Nova recibe el viewport a la resolución del juego: se queda a esa resolución.
	if modo == Resolucion.VENTANA and en_nova():
		modo = Resolucion.JUEGO
	match modo:
		Resolucion.VENTANA:
			_escala_antes = raiz.content_scale_mode
			_msaa_antes = raiz.msaa_3d
			raiz.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
			raiz.msaa_3d = Viewport.MSAA_4X
		Resolucion.DS:
			_a_resolucion_ds()


## ¿Se está jugando dentro de la pestaña Jugar de Nova? (docs/JUGAR_EN_NOVA.md)
func en_nova() -> bool:
	var embed := get_tree().root.get_node_or_null("NovaEmbed")
	return embed != null and bool(embed.get("active"))


## Mueve el mundo 3D a un SubViewport de la mitad de tamaño, ampliado ×2 sin filtrar.
func _a_resolucion_ds() -> void:
	var cont := SubViewportContainer.new()
	cont.name = "PantallaDS"
	cont.stretch = true
	cont.stretch_shrink = 2
	cont.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cont.set_anchors_preset(Control.PRESET_FULL_RECT)
	var vp := SubViewport.new()
	vp.name = "Mundo"
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_DISABLED
	cont.add_child(vp)
	var capa := CanvasLayer.new()
	capa.name = "CapaDS"
	capa.layer = -1
	capa.add_child(cont)
	add_child(capa)
	for h in get_children():
		if h != capa:
			h.reparent(vp, false)
	camara.current = true
