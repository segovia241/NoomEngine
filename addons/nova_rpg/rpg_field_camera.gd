class_name RpgFieldCamera
extends CanvasLayer
## Vista del mapa como la cámara de Black 2 / White 2 (RpgCameraSettings).
##
## Normal (perspective = 0, por defecto): acerca la Camera2D del mapa con un zoom entero (B2W2 da
## ×2,09 en la fila del jugador: ×2) y la deja dentro de los límites del mapa, como la cámara de
## B2W2 se queda dentro de la zona. Sin remuestrear nada: las casillas 2D y los sprites se ven
## nítidos, cada píxel del mapa es un bloque exacto de píxeles de pantalla.
##
## Con perspectiva (perspective > 0, opcional): el mapa se dibuja a ×1 y esta capa (por debajo de
## los textos y menús del mapa) lo vuelve a pintar ampliado y con la escala de la inclinación:
##   escala s(y) = zoom * (1 + k*y);  mapa_x = x / s(y);  mapa_y = ln(1 + k*y) / (zoom*k)
## No recomendada con casillas 2D: remuestrea a escalas no enteras.
##
## RpgMap la crea sola (`b2w2_camera`, flag `camera_b2w2` del menú DEBUG). `refresh()` aplica los
## cambios de los ajustes; al quitarla, la cámara vuelve a ×1.

const SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec2 view_size = vec2(640.0, 360.0);
uniform float zoom = 2.0;
uniform float slope = 0.0;
uniform float center_offset = 0.0;
void fragment() {
	vec2 p = SCREEN_UV * view_size - view_size * 0.5 - vec2(0.0, center_offset);
	float s = 1.0 + slope * p.y;
	float my = abs(slope) < 1e-6 ? p.y / zoom : log(s) / (zoom * slope);
	float mx = p.x / (zoom * s);
	vec2 src = view_size * 0.5 + vec2(mx, my);
	if (src.x < 0.0 || src.y < 0.0 || src.x >= view_size.x || src.y >= view_size.y) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		COLOR = vec4(texture(screen_tex, src / view_size).rgb, 1.0);
	}
}
"""

var settings: RpgCameraSettings
var map: RpgMap
var rect: ColorRect
var _mat: ShaderMaterial


func _init(s: RpgCameraSettings = null, m: RpgMap = null) -> void:
	map = m
	name = "FieldCamera"
	layer = 5   # por encima del mapa y por debajo de la caja de mensajes (10) y el menú (11)
	settings = s if s != null else RpgCameraSettings.new()
	rect = ColorRect.new()
	rect.name = "View"
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = SHADER
	_mat.shader = sh
	rect.material = _mat
	add_child(rect)


func _ready() -> void:
	get_viewport().size_changed.connect(refresh)
	refresh()


func _exit_tree() -> void:
	_apply_camera(1.0, false)


## ¿Con la capa de perspectiva (remuestreo) o solo con el zoom de la Camera2D?
func uses_perspective() -> bool:
	return settings.perspective > 0.0


func refresh() -> void:
	var vs := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(640, 360)
	var z := settings.zoom_for(vs.y)
	rect.visible = uses_perspective()
	if uses_perspective():
		_apply_camera(1.0, settings.keep_inside_map)
		_mat.set_shader_parameter("view_size", vs)
		_mat.set_shader_parameter("zoom", z)
		_mat.set_shader_parameter("slope", settings.slope_for(vs.y))
		_mat.set_shader_parameter("center_offset", settings.center_offset)
	else:
		_apply_camera(z, settings.keep_inside_map)


## Zoom, desplazamiento y límites de la Camera2D del mapa.
func _apply_camera(z: float, limits: bool) -> void:
	var cam: Camera2D = map.camera if map != null else null
	if cam == null or not is_instance_valid(cam):
		return
	cam.zoom = Vector2(z, z)
	cam.offset = Vector2(0, -settings.center_offset / z) if z > 1.0 else Vector2.ZERO
	var big := 10000000
	if limits and map.permissions != null:
		# El mapa y los conectados (RpgMap.camera_rect).
		var r := map.camera_rect()
		# En píxeles del mundo: el mapa puede no estar en el origen (tras cruzar una conexión).
		var px := Rect2i(r.position * RpgMap.TILE + Vector2i(map.global_position.round()), r.size * RpgMap.TILE)
		cam.limit_left = px.position.x
		cam.limit_top = px.position.y
		cam.limit_right = px.end.x
		cam.limit_bottom = px.end.y
	else:
		cam.limit_left = -big
		cam.limit_top = -big
		cam.limit_right = big
		cam.limit_bottom = big


## Píxel de pantalla donde se ve un punto del mapa dado respecto al centro de la cámara (para
## colocar cosas de la interfaz sobre el mapa).
func map_to_screen(offset: Vector2) -> Vector2:
	var vs := get_viewport().get_visible_rect().size
	var z := settings.zoom_for(vs.y)
	var k := settings.slope_for(vs.y)
	if not uses_perspective():
		k = 0.0
	var y := offset.y * z if absf(k) < 1e-6 else (exp(offset.y * z * k) - 1.0) / k
	var s := z * (1.0 + k * y)
	return vs * 0.5 + Vector2(offset.x * s, y + settings.center_offset)
