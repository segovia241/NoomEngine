class_name Billboard3DBW2
extends MeshInstance3D
## Un cuadro de una hoja de píxeles que mira a la cámara en un mapa 3D de B2W2 (Mapa3DBW2), con la
## misma técnica que el sprite del jugador (Jugador3DBW2.ajustar_a_pantalla): el texel exacto (sin
## filtrar), un número entero de píxeles de pantalla por píxel de la hoja, el ancla en un borde de
## píxel de la pantalla y con la profundidad de un plano vertical por su pie (VERTEX_PLANO, como
## objectProjectionMatrixOffset de B2W2) para no meterse en lo que tiene detrás. Lo usan la sombra de los actores (Sombra3DBW2) y el Pokémon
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

## Trozo de shader común a todos los sprites de los mapas 3D (este y el de Jugador3DBW2): la posición
## en pantalla no cambia, pero la profundidad (z del clip) es la de un **plano vertical** que pasa por
## el pie (`plano_pie`), mirando a la cámara en horizontal y adelantado `plano_adelanto` unidades hacia
## ella. Así el billboard, que se inclina hacia atrás para mirar a la cámara, no se mete en lo que tiene
## detrás, y lo que tiene delante (una roca, un cartel) sí lo tapa. Es lo que hace B2W2 con
## objectProjectionMatrixOffset (FieldRenderPhase2_Fieldmap, src/ov036/fieldmap.c): solo mueve la
## profundidad, un poco, los actores un paso y los efectos medio (la montura del Surf queda detrás del
## jugador). Al ser un plano, la profundidad interpolada en pantalla es la exacta.
## POSITION se escribe **siempre**, también sin plano (la proyección de siempre): en cuanto un shader
## espacial usa POSITION, Godot toma `gl_Position = position` con `position` empezando en vec4(1.0), así
## que si solo se escribiera dentro del `if`, sin plano todos los vértices caerían en el mismo punto y
## el cuadro no se vería (le pasó a la sombra de los actores, que no usa el plano).
const VERTEX_PLANO := """
uniform bool plano_activo = false;
uniform vec3 plano_pie = vec3(0.0);
uniform float plano_adelanto = 0.0;

void vertex() {
	vec3 mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 clip = PROJECTION_MATRIX * VIEW_MATRIX * vec4(mundo, 1.0);
	if (plano_activo) {
		vec3 cam = INV_VIEW_MATRIX[3].xyz;
		vec3 n = vec3(cam.x - plano_pie.x, 0.0, cam.z - plano_pie.z);
		float ln = length(n);
		if (ln > 0.001) {
			n /= ln;
			vec3 p0 = plano_pie + n * plano_adelanto;
			vec3 dir = mundo - cam;
			float den = dot(dir, n);
			if (abs(den) > 0.0001) {
				vec3 hit = cam + dir * (dot(p0 - cam, n) / den);
				vec4 ch = PROJECTION_MATRIX * VIEW_MATRIX * vec4(hit, 1.0);
				clip.z = ch.z / ch.w * clip.w;
			}
		}
	}
	POSITION = clip;
}
"""


## Pone el plano de profundidad (ver VERTEX_PLANO) de un material con ese trozo de shader.
static func poner_plano(mat: ShaderMaterial, pie: Vector3, adelanto: float) -> void:
	if mat == null:
		return
	mat.set_shader_parameter("plano_activo", adelanto >= 0.0)
	mat.set_shader_parameter("plano_pie", pie)
	mat.set_shader_parameter("plano_adelanto", maxf(adelanto, 0.0))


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
func colocar(cam: Camera3D, alto: float, punto: Vector3, adelanto: float, escala: int, subir := 0.0,
		plano := -1.0, pie_plano := Vector3.INF) -> void:
	if cam == null or not is_inside_tree():
		return
	# Con `plano` >= 0, la profundidad es la del plano vertical por el pie (VERTEX_PLANO).
	poner_plano(_material, punto if pie_plano == Vector3.INF else pie_plano, plano)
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
%s
void fragment() {
	vec2 uv = clamp(vec2(voltear ? 1.0 - UV.x : UV.x, UV.y), 0.0, 0.9999);
	ivec2 t = ivec2(floor(region.xy + uv * region.zw));
	vec4 c = texelFetch(hoja, t, 0);
	if (c.a < 0.5) discard;
	ALBEDO = c.rgb * tinte.rgb;
	%s
}
""" % ["blend_mix, depth_draw_never" if translucido else "depth_draw_opaque", VERTEX_PLANO,
			"ALPHA = alfa;" if translucido else ""]
	_shaders[translucido] = sh
	return sh
