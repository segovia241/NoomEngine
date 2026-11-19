class_name RpgPostFX
extends CanvasLayer
## Posprocesado del mapa (shaders de pantalla completa) por encima del mapa y por debajo de los
## textos y menús del mapa (capa 6: sobre la vista de la cámara, capa 5; bajo la caja de
## mensajes, 10). El shader es res://addons/nova_rpg/shaders/overworld_modern.gdshader y cada uno
## de sus efectos se enciende con su flag de GameFlags (menú DEBUG > Shaders):
##   shader_overworld           todo el acabado (y shader_overworld_strength, su intensidad 0..100)
##   shader_clouds              sombras de nubes        shader_sunrays   rayos de sol
##   shader_water               agua viva               shader_depth     desenfoque de profundidad
##   shader_grading             resplandor, color, viñeta
##   shader_daynight            día y noche (shader_daynight_hour: hora fija, -1 = el reloj)
##   shader_night_light         de noche, luz alrededor del jugador
## Cada fotograma le pasa al shader dónde está la cámara en el mundo (para anclar nubes y agua al
## mapa), dónde está el jugador en pantalla y la hora. RpgMap lo pone y lo quita (refresh_post_fx).

const SHADER := "res://addons/nova_rpg/shaders/overworld_modern.gdshader"
const TOGGLES := {"use_clouds": "shader_clouds", "use_sunrays": "shader_sunrays", "use_water": "shader_water",
	"use_daynight": "shader_daynight", "use_depth": "shader_depth", "use_grading": "shader_grading",
	"use_lantern": "shader_night_light"}

var map: RpgMap
var rect: ColorRect
var material: ShaderMaterial


## Cuánto más fuertes son los rayos de sol con sol intenso (RpgWeather.Kind.SUNNY).
var sunny_ray_boost := 2.0
var _ray_tween: Tween


func _init(m: RpgMap = null, custom: ShaderMaterial = null) -> void:
	map = m
	name = "PostFX"
	layer = 6
	rect = ColorRect.new()
	rect.name = "Overworld"
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	if custom != null:
		material = custom
	else:
		material = ShaderMaterial.new()
		material.shader = load(SHADER)
	rect.material = material
	add_child(rect)


func _ready() -> void:
	get_viewport().size_changed.connect(refresh)
	refresh()


## Aplica los flags (efectos encendidos e intensidad) y el tamaño de la pantalla.
func refresh() -> void:
	var vs := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(640, 360)
	material.set_shader_parameter("pixel_size", Vector2(1.0 / vs.x, 1.0 / vs.y))
	material.set_shader_parameter("screen_size", vs)
	material.set_shader_parameter("strength", GameFlags.value("shader_overworld_strength") / 100.0)
	for u in TOGGLES:
		material.set_shader_parameter(u, GameFlags.is_on(TOGGLES[u]))
	# Con lluvia, nieve, arena o niebla no hay rayos de sol; con sol intenso son más fuertes.
	var wx: RpgWeather = map.weather_node if map != null and is_instance_valid(map) else null
	if wx != null and wx.blocks_sun():
		material.set_shader_parameter("use_sunrays", false)
	if not material.has_meta("base_ray_strength"):
		var base: Variant = material.get_shader_parameter("ray_strength")
		material.set_meta("base_ray_strength", float(base) if base != null else 0.16)   # 0,16: el del shader
	var rays: float = material.get_meta("base_ray_strength") * (sunny_ray_boost if wx != null and wx.kind == RpgWeather.Kind.SUNNY else 1.0)
	if _ray_tween != null and _ray_tween.is_valid():
		_ray_tween.kill()
	_ray_tween = create_tween()
	RpgWeather.tween_shader_parameter(_ray_tween, material, "ray_strength", rays, 1.0)
	_process(0.0)


## Hora del día y noche: la del flag shader_daynight_hour o, con -1, la del reloj.
static func current_hour() -> float:
	var h := GameFlags.value("shader_daynight_hour")
	if h >= 0:
		return float(h)
	var t := Time.get_time_dict_from_system()
	return float(t["hour"]) + float(t["minute"]) / 60.0


func _process(_delta: float) -> void:
	if map == null or not is_instance_valid(map) or map.camera == null:
		return
	var cam := map.camera
	var vs := get_viewport().get_visible_rect().size
	var center := cam.get_screen_center_position()
	var zoom := cam.zoom.x
	material.set_shader_parameter("world_center", center)
	material.set_shader_parameter("world_zoom", zoom)
	if map.player != null:
		var p := map.player.position + Vector2(8, 4)
		material.set_shader_parameter("player_uv", (p - center) * zoom / vs + Vector2(0.5, 0.5))
	material.set_shader_parameter("hour", current_hour())
