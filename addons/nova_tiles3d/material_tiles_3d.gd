class_name MaterialTiles3D
extends RefCounted
## Material de los tiles 3D: como el de la DS de los mapas de B2W2 (Mapa3DBW2.material_ds): el texel
## exacto sin filtrar, repetir o recortar, por el color de vértice (la luz de las caras), sin sombrear y
## sin dibujar los texels transparentes. Además, una tira horizontal de `fotogramas` que se anima a `fps`
## (el agua). Las uv de la malla van en «fotogramas» (0..1 = un fotograma).

static var _shader: Shader
static var _materiales: Dictionary = {}


## El material de una textura (uno por textura y modo, compartido por todas las mallas).
## `solo_h`: repite a lo largo y recorta en vertical (las tiras de borde de B2W2).
static func material(tex: Texture2D, repetir: bool = true, fotogramas: int = 1, fps: float = 0.0, solo_h: bool = false) -> ShaderMaterial:
	var clave := "%d_%s_%d_%s_%s" % [tex.get_instance_id() if tex != null else 0, repetir, fotogramas, fps, solo_h]
	var m: ShaderMaterial = _materiales.get(clave)
	if m != null:
		return m
	m = ShaderMaterial.new()
	m.shader = shader()
	m.set_shader_parameter("textura", tex)
	m.set_shader_parameter("con_textura", tex != null)
	m.set_shader_parameter("repetir", repetir)
	m.set_shader_parameter("solo_h", solo_h)
	m.set_shader_parameter("fotogramas", maxi(1, fotogramas))
	m.set_shader_parameter("fps", fps)
	_materiales[clave] = m
	return m


static func vaciar_cache() -> void:
	_materiales.clear()


static func shader() -> Shader:
	if _shader != null:
		return _shader
	_shader = Shader.new()
	_shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
// Tiles 3D de Nova (MaterialTiles3D): el material de la DS con fotogramas.
uniform sampler2D textura : source_color, filter_nearest;
uniform bool con_textura = true;
uniform bool repetir = true;
uniform bool solo_h = false;
uniform int fotogramas = 1;
uniform float fps = 0.0;

void fragment() {
	vec4 c = COLOR;
	if (con_textura) {
		ivec2 tam = textureSize(textura, 0);
		int ancho = max(1, tam.x / max(1, fotogramas));
		ivec2 t = ivec2(floor(UV * vec2(float(ancho), float(tam.y))));
		if (repetir) {
			t = ivec2(((t.x % ancho) + ancho) % ancho, solo_h ? clamp(t.y, 0, tam.y - 1) : ((t.y % tam.y) + tam.y) % tam.y);
		} else {
			t = clamp(t, ivec2(0), ivec2(ancho - 1, tam.y - 1));
		}
		int f = fotogramas > 1 ? int(floor(TIME * fps)) % fotogramas : 0;
		c *= texelFetch(textura, ivec2(t.x + f * ancho, t.y), 0);
	}
	if (c.a < 0.5) discard;
	ALBEDO = c.rgb;
}
"""
	return _shader
