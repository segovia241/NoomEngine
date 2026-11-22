class_name Billboard3DBW2
extends MeshInstance3D
## Un cuadro de una hoja de píxeles que mira a la cámara en un mapa 3D de B2W2 (Mapa3DBW2), con la
## misma técnica que el sprite del jugador (Jugador3DBW2.ajustar_a_pantalla): el texel exacto (sin
## filtrar), un número entero de píxeles de pantalla por píxel de la hoja, el ancla en un borde de
## píxel de la pantalla y adelantado hacia la cámara (como objectProjectionMatrixOffset de B2W2) para
## no meterse en lo que tiene detrás. Lo usan la sombra de los actores (Sombra3DBW2) y el Pokémon
## sobre el que se surfea (Surf3DBW2).

## Hoja de fotogramas y tamaño de cada fotograma (en píxeles de la hoja).
var hoja: Texture2D
var marco := Vector2i(16, 16)
## Fotograma (de izquierda a derecha y de arriba abajo) y si se voltea en horizontal.
var fotograma := 0
var voltear := false
## Opacidad (1 = opaco; menos, translúcido: la sombra de B2W2 va a 19/31).
var alfa := 1.0
## Color por el que se multiplica (la luz del campo en los efectos que la llevan, como la hierba de
## B2W2: Mapa3DBW2.luz_efectos). Blanco = sin cambio.
var tinte := Color.WHITE
## Dónde cae el punto que se le pasa a `colocar` dentro del cuadro: (0,5; 0) = centro del borde de
## abajo (los pies), (0,5; 0,5) = el centro.
var ancla := Vector2(0.5, 0.5)
var _material: ShaderMaterial

static var _shaders: Dictionary = {}


func _init(textura: Texture2D = null, tam_marco := Vector2i(16, 16), opacidad := 1.0) -> void:
	hoja = textura
	marco = tam_marco
	alfa = opacidad


func _ready() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	mesh = quad
	_material = ShaderMaterial.new()
	_material.shader = shader(alfa < 1.0)
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	actualizar_material()


## Pasa la hoja, el fotograma y la opacidad al material (tras cambiarlos).
func actualizar_material() -> void:
	if _material == null:
		return
	_material.set_shader_parameter("hoja", hoja)
	_material.set_shader_parameter("alfa", alfa)
	_material.set_shader_parameter("tinte", tinte)
	if hoja == null:
		return
	_material.set_shader_parameter("tam", Vector2(hoja.get_size()))
	var cols := maxi(1, int(hoja.get_width()) / marco.x)
	var x := (fotograma % cols) * marco.x
	var y := (fotograma / cols) * marco.y
	_material.set_shader_parameter("region", Vector4(x, y, marco.x, marco.y))
	_material.set_shader_parameter("voltear", voltear)


## Coloca el cuadro con `punto` (en el mundo) en su `ancla`, mirando a la cámara, adelantado
## `adelanto` unidades hacia ella por la línea de visión, a `escala` píxeles de pantalla por píxel
## de la hoja. `subir` lo sube en la pantalla esos píxeles de la hoja (p. ej. el Pokémon de Surf, un
## poco por encima de los pies). `alto` es el alto real en píxeles de la imagen 3D.
func colocar(cam: Camera3D, alto: float, punto: Vector3, adelanto: float, escala: int, subir := 0.0) -> void:
	if cam == null or not is_inside_tree():
		return
	var hacia_cam := cam.global_position - punto
	var dist := hacia_cam.length()
	if dist < 1.0:
		return
	var adelante := -cam.global_basis.z
	var tan_mitad := tan(deg_to_rad(cam.fov) / 2.0)
	var pos := punto + hacia_cam / dist * minf(adelanto, dist * 0.5)
	var prof := (pos - cam.global_position).dot(adelante)
	var ppu := alto / (2.0 * prof * tan_mitad)
	var b := cam.global_basis.orthonormalized()
	var tam := Vector2(marco) * escala / ppu
	pos += b.y * (subir * escala / ppu)
	var vista := cam.get_viewport().get_visible_rect().size
	var factor := alto / vista.y if vista.y > 0 else 1.0
	# El ancla, en un borde de píxel de la pantalla (los tamaños de las hojas son pares).
	var px := cam.unproject_position(pos) * factor
	pos += b.x * ((roundf(px.x) - px.x) / ppu) - b.y * ((roundf(px.y) - px.y) / ppu)
	var centro := pos + b.x * (tam.x * (0.5 - ancla.x)) + b.y * (tam.y * (0.5 - ancla.y))
	global_transform = Transform3D(b.scaled_local(Vector3(tam.x, tam.y, 1.0)), centro)


## El texel exacto del cuadro `region` de la hoja; translúcido (mezcla, sin escribir profundidad) u
## opaco (los texels transparentes no se dibujan).
static func shader(translucido: bool) -> Shader:
	if _shaders.has(translucido):
		return _shaders[translucido]
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, %s;
// Billboard3DBW2: el texel exacto de la hoja (sin filtrar) dentro del cuadro `region`.
uniform sampler2D hoja : source_color, filter_nearest, repeat_disable;
uniform vec2 tam = vec2(16.0, 16.0);
uniform vec4 region = vec4(0.0, 0.0, 16.0, 16.0);
uniform float alfa = 1.0;
uniform bool voltear = false;
uniform vec4 tinte : source_color = vec4(1.0);

void fragment() {
	vec2 uv = clamp(vec2(voltear ? 1.0 - UV.x : UV.x, UV.y), 0.0, 0.9999);
	ivec2 t = ivec2(floor(region.xy + uv * region.zw));
	vec4 c = texelFetch(hoja, t, 0);
	if (c.a < 0.5) discard;
	ALBEDO = c.rgb * tinte.rgb;
	%s
}
""" % ["blend_mix, depth_draw_never" if translucido else "depth_draw_opaque",
			"ALPHA = alfa;" if translucido else ""]
	_shaders[translucido] = sh
	return sh
