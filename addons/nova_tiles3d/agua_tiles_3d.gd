class_name AguaTiles3D
extends RefCounted
## El agua «nativa» de un mapa por tiles (docs/EDITOR_MAPAS_3D_TILES.md, «Agua con shader»): las casillas
## cuyo tile de agua lleva `"agua_nativa": true` se siguen pintando como tiles (son de Surf, tienen su
## altura), pero ni su superficie ni su orilla las dibujan los tiles: las pone UNA malla aparte con un shader
## de Godot. La usan el juego (CapaTiles3D) y el editor: lo mismo.
##
## La orilla es REDONDA, no la de las casillas. El agua es la zona «abierta» con un radio (`radio` en el campo
## `agua` del tile): los puntos a menos de ese radio de alguno que esté a radio + TALUD o más de la tierra.
## Alrededor, un TALUD de tierra sube del agua a la altura del suelo, y lo que queda entre el talud y las
## casillas de tierra (las esquinas) se rellena de hierba a la altura del suelo: el hoyo sale redondeado. Los
## tiles de tierra no ponen canto contra el agua nativa (MallaTiles3D._lado).
##
## La malla: cada casilla de agua en PARTES × PARTES cuadros. Su altura sigue ese perfil (agua, talud,
## suelo) y en el color de cada vértice van dos distancias que el shader interpola:
##   - rojo: lo cerca que está de la tierra (1 en el borde, 0 a ORILLA casillas): aclara el agua;
##   - verde: la distancia con signo a la orilla del agua (0,5 = la orilla; más, agua; menos, talud y hierba).
## El shader: ondas que avanzan, reflejo (el de la escena si hay ReflejoAgua3D; si no, nubes), brillos,
## espuma que va y viene en la orilla, el talud de tierra y la hierba (la textura del suelo de al lado).

const TILE := 16.0
## Casillas desde la tierra en las que el agua se aclara.
const ORILLA := 1.5
## Lo que la malla queda por encima de la tapa del tile (sin pelea de profundidad con su fondo).
const ALZA := 0.05
## Cuadros por lado en cada casilla.
const PARTES := 4
## Radio (en unidades) con el que se redondea la orilla si el tile no dice otro, y ancho del talud de tierra.
const RADIO := 10.0
const TALUD := 8.0

const SHADER := """
shader_type spatial;
render_mode unshaded, cull_back;

uniform vec3 color_hondo : source_color = vec3(0.24, 0.55, 0.82);
uniform vec3 color_claro : source_color = vec3(0.50, 0.80, 0.93);
uniform vec3 color_nubes : source_color = vec3(0.86, 0.95, 0.99);
uniform vec3 color_brillo : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 color_espuma : source_color = vec3(0.93, 0.98, 1.0);
// El talud: tierra seca arriba y mojada junto al agua.
uniform vec3 color_tierra : source_color = vec3(0.66, 0.50, 0.26);
uniform vec3 color_tierra_mojada : source_color = vec3(0.45, 0.36, 0.22);
// La hierba de alrededor (la textura del suelo de al lado, en coordenadas del mundo).
uniform sampler2D hierba : source_color, filter_nearest, repeat_enable;
uniform vec2 hierba_tam = vec2(16.0, 16.0);
// Tamaño del «texel» del agua en unidades del mundo (1 = como las texturas de B2W2).
uniform float texel = 1.0;
uniform float velocidad = 1.0;
uniform float nubes = 0.45;
uniform float espuma = 1.0;
// Reflejo de la escena (ReflejoAgua3D): la vista desde debajo del agua y cuánto se mezcla.
uniform sampler2D reflejo : source_color, filter_linear, repeat_disable;
uniform float reflexion = 0.0;
// Radio del redondeo y ancho del talud (los de la malla).
uniform float radio = 10.0;
uniform float talud = 8.0;

varying vec3 mundo;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), f.x), mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = floor(mundo.xz / texel) * texel;
	float t = TIME * velocidad;
	float cerca = COLOR.r;
	// Distancia (en unidades) a la orilla del agua: positiva, agua; negativa, talud y hierba.
	float dentro = (COLOR.g - 0.5) * 2.0 * radio;
	float roto = (ruido(p * 0.45) - 0.5) * 1.6;
	vec3 c;
	if (dentro + roto * 0.4 > 0.0) {
		// --- Agua. Ondas: dos capas de ruido que se cruzan y una ondulación que avanza.
		float o1 = ruido(p * 0.13 + vec2(t * 0.9, t * 0.35));
		float o2 = ruido(p * 0.27 - vec2(t * 0.6, -t * 0.8));
		float ondas = o1 * 0.6 + o2 * 0.4;
		float cresta = sin((p.x * 0.35 + p.y * 0.8) + ondas * 5.0 - t * 2.2) * 0.5 + 0.5;
		c = mix(color_hondo, color_claro, clamp(cerca * 0.7 + (ondas - 0.5) * 0.5 + smoothstep(0.75, 1.0, cresta) * 0.18, 0.0, 1.0));
		// Reflejo: la escena vista desde debajo del agua, que tiembla con las ondas; sin ella, nubes que pasan.
		vec2 temblor = vec2(ondas - 0.5, o2 - 0.5) * 0.012 + vec2(sin(p.y * 0.6 + t * 2.5), 0.0) * 0.0025;
		vec3 espejo = texture(reflejo, vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y) + temblor).rgb;
		float cielo = ruido(p * 0.035 + vec2(t * 0.10, t * 0.04)) * 0.65 + ruido(p * 0.08 + vec2(t * 0.16, -t * 0.03)) * 0.35;
		vec3 con_nubes = mix(c, color_nubes, smoothstep(0.52, 0.72, cielo) * nubes);
		c = mix(con_nubes, mix(c, espejo, 0.85), reflexion);
		// Brillos: rayitas horizontales que aparecen y desaparecen.
		vec2 celda = floor(vec2(p.x / 6.0 + floor(p.y / 2.0) * 0.37, p.y / 2.0));
		float fase = azar(celda);
		float chispa = step(0.92, fase) * step(0.5, fract(t * 0.5 + fase * 7.0));
		c = mix(c, color_brillo, chispa * 0.75);
		// Espuma: la orilla, que va y viene, y una resaca que se aleja de ella.
		float vaiven = sin(t * 1.6 + ruido(p * 0.2) * 3.0) * 0.9;
		float linea = 1.0 - step(1.8 + vaiven + roto * 0.5, dentro);
		float viaja = fract(dentro / 9.0 - t * 0.22);
		float resaca = step(0.86, viaja) * (1.0 - smoothstep(4.0, 11.0, dentro)) * step(0.35, ruido(p * 0.3 + t * 0.2));
		c = mix(c, color_espuma, max(linea, resaca * 0.65) * espuma);
	} else {
		// --- Talud y hierba. `sube`: 0 junto al agua, 1 arriba del talud.
		float sube = clamp(-dentro / talud, 0.0, 1.0);
		vec3 tierra = mix(color_tierra_mojada, color_tierra, smoothstep(0.1, 0.45, sube + roto * 0.05));
		tierra *= 0.92 + 0.16 * step(0.5, ruido(p * 0.8));
		vec3 verde = texture(hierba, mundo.xz / hierba_tam).rgb;
		// La hierba cuelga un poco sobre el talud, con el borde dentado, y le hace sombra.
		float borde = sube + roto * 0.14 + (step(0.5, fract(p.x * 0.25 + p.y * 0.125)) - 0.5) * 0.12;
		c = mix(tierra, verde * 0.72, step(0.74, borde));
		c = mix(c, verde, step(0.84, borde));
	}
	ALBEDO = c;
}
"""

static var _shader: Shader
static var _materiales := {}


## ¿Se dibuja la casilla `c` con el agua nativa? (su tile es agua y lleva `agua_nativa`).
static func es_nativa(r: RejillaTiles3D, ts: Tileset3D, c: Vector2i) -> bool:
	if ts == null or not r.celdas.has(c):
		return false
	var id := r.suelo_en(c)
	return ts.clase(id) == Tileset3D.CLASE_AGUA and bool(ts.tile(id).get("agua_nativa", false))


## Los parámetros del agua del tile `id` (su campo `agua`).
static func parametros(ts: Tileset3D, id: int) -> Dictionary:
	var t: Dictionary = ts.tile(id) if ts != null else {}
	return t.get("agua", {}) if t.get("agua", {}) is Dictionary else {}


## El radio con el que se redondea la orilla del agua del tile `id`: `radio` en su campo `agua`, o RADIO.
static func radio_de(ts: Tileset3D, id: int) -> float:
	return maxf(1.0, float(parametros(ts, id).get("radio", RADIO)))


## Las casillas de agua nativa por tile: {id del tile: [casillas]}.
static func casillas(r: RejillaTiles3D, ts: Tileset3D) -> Dictionary:
	var por_tile := {}
	for c: Vector2i in r.celdas:
		if es_nativa(r, ts, c):
			var id := r.suelo_en(c)
			if not por_tile.has(id):
				por_tile[id] = []
			(por_tile[id] as Array).append(c)
	return por_tile


## Distancia (en unidades) del punto de muestra (mx, mz) (en 1/PARTES de casilla) a la tierra más cercana
## (una casilla que no es agua), hasta `tope`.
static func _a_tierra(r: RejillaTiles3D, ts: Tileset3D, mx: int, mz: int, tope: float, cache: Dictionary) -> float:
	var k := Vector2i(mx, mz)
	if cache.has(k):
		return cache[k]
	var pos := Vector2(mx, mz) / float(PARTES)
	var base := Vector2i(floori(pos.x), floori(pos.y))
	var alcance := ceili(tope / TILE) + 1
	var mejor := tope
	for dz in range(-alcance, alcance + 1):
		for dx in range(-alcance, alcance + 1):
			var v := base + Vector2i(dx, dz)
			if r.celdas.has(v) and ts.clase(r.suelo_en(v)) == Tileset3D.CLASE_AGUA:
				continue
			var cerca := Vector2(clampf(pos.x, v.x, v.x + 1.0), clampf(pos.y, v.y, v.y + 1.0))
			mejor = minf(mejor, pos.distance_to(cerca) * TILE)
	cache[k] = mejor
	return mejor


## Distancia con signo (en unidades) a la orilla del agua: el agua es la zona «abierta» con `radio`, TALUD
## más adentro que la tierra. Positiva dentro del agua; negativa en el talud (hasta -TALUD) y en la hierba
## de las esquinas (menos). Si cerca no hay agua lo bastante ancha (un canal de una casilla), la orilla
## es la de las casillas (TALUD adentro).
static func _a_orilla(r: RejillaTiles3D, ts: Tileset3D, mx: int, mz: int, radio: float, tierra: Dictionary, cache: Dictionary) -> float:
	var k := Vector2i(mx, mz)
	if cache.has(k):
		return cache[k]
	var paso := TILE / PARTES
	var hondo := radio + TALUD
	var tope := hondo * 2.0
	var d := _a_tierra(r, ts, mx, mz, tope, tierra)
	var valor := d - TALUD
	if d < hondo:
		# El punto más cercano que está a radio + TALUD o más de la tierra (se busca hasta 3 veces eso: los
		# entrantes estrechos de un estanque ancho son orilla, no charcos sueltos).
		var n := ceili(hondo * 3.0 / paso)
		var mejor := INF
		for dz in range(-n, n + 1):
			for dx in range(-n, n + 1):
				var lejos := Vector2(dx, dz).length() * paso
				if lejos >= mejor:
					continue
				if _a_tierra(r, ts, mx + dx, mz + dz, tope, tierra) >= hondo - 0.01:
					mejor = lejos
		if mejor < INF:
			valor = radio - mejor
	cache[k] = valor
	return valor


## La malla de unas casillas de agua (con su orilla): el perfil en la altura y las distancias en el color.
static func malla(r: RejillaTiles3D, ts: Tileset3D, celdas_agua: Array, radio: float) -> ArrayMesh:
	var v := PackedVector3Array()
	var col := PackedColorArray()
	var tierra := {}
	var orillas := {}
	var paso := TILE / PARTES
	var tope := (radio + TALUD) * 2.0
	for c: Vector2i in celdas_agua:
		var y := r.altura_real(c) + ALZA
		var sube := r.hundido(c)
		for sz in PARTES:
			for sx in PARTES:
				var mx := c.x * PARTES + sx
				var mz := c.y * PARTES + sz
				var q := [Vector2i(mx, mz), Vector2i(mx + 1, mz), Vector2i(mx + 1, mz + 1), Vector2i(mx, mz + 1)]
				for i: int in [0, 1, 2, 0, 2, 3]:
					var m: Vector2i = q[i]
					var dentro := _a_orilla(r, ts, m.x, m.y, radio, tierra, orillas)
					# El perfil: agua llana, talud que sube TALUD de ancho, y arriba el suelo.
					v.append(Vector3(m.x * paso, y + sube * clampf(-dentro / TALUD, 0.0, 1.0), m.y * paso))
					var cerca := 1.0 - clampf(_a_tierra(r, ts, m.x, m.y, tope, tierra) / (ORILLA * TILE), 0.0, 1.0)
					col.append(Color(cerca, clampf(dentro / radio * 0.5 + 0.5, 0.0, 1.0), 0.0))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_COLOR] = col
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## La textura del suelo que rodea esas casillas de agua (la tapa de la primera casilla de tierra vecina): la
## hierba con la que se rellenan las esquinas del hoyo.
static func _tapa_vecina(r: RejillaTiles3D, ts: Tileset3D, celdas_agua: Array) -> Texture2D:
	for c: Vector2i in celdas_agua:
		for lado: Array in RejillaTiles3D.LADOS:
			var v: Vector2i = c + (lado[0] as Vector2i)
			if r.celdas.has(v) and ts.clase(r.suelo_en(v)) != Tileset3D.CLASE_AGUA:
				var tapa := str(ts.tile(r.suelo_en(v)).get("tapa", ""))
				var tex := ts.textura(tapa) if not tapa.is_empty() else null
				if tex != null:
					return tex
	return null


## El material del agua de un tile: el shader con los parámetros de su campo `agua` (colores como
## [r, g, b] o "#rrggbb"; números tal cual) y la textura del suelo de alrededor. Se comparte.
static func material(ts: Tileset3D, id: int, hierba: Texture2D = null) -> ShaderMaterial:
	var t: Dictionary = ts.tile(id) if ts != null else {}
	var params := parametros(ts, id)
	var clave := "%s|%d|%s|%s" % [ts.ruta if ts != null else "", id, JSON.stringify(params), hierba.resource_path if hierba != null else ""]
	if _materiales.has(clave):
		return _materiales[clave]
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	mat.resource_name = str(t.get("nombre", "Agua"))
	for k: String in params:
		if k in ["radio", "reflejo"]:
			continue
		var valor: Variant = params[k]
		if valor is String:
			valor = Color.from_string(valor, Color.WHITE)
		elif valor is Array and (valor as Array).size() >= 3:
			valor = Color(float(valor[0]), float(valor[1]), float(valor[2]))
		mat.set_shader_parameter(k, valor)
	mat.set_shader_parameter("radio", radio_de(ts, id))
	mat.set_shader_parameter("talud", TALUD)
	if hierba != null:
		mat.set_shader_parameter("hierba", hierba)
		mat.set_shader_parameter("hierba_tam", Vector2(hierba.get_size()) / (ts.texels if ts != null else 1.0))
	_materiales[clave] = mat
	return mat


## Los nodos del agua nativa (un MeshInstance3D por tile de agua), listos para colgar: con la meta
## `agua_tiles` para poder quitarlos al rehacer, `agua_altura` (la del agua) y `agua_reflejo` (cuánto refleja
## la escena: `reflejo` en el campo `agua` del tile; lo usa ReflejoAgua3D).
static func nodos(r: RejillaTiles3D, ts: Tileset3D) -> Array:
	var out := []
	var por_tile := casillas(r, ts)
	var ids: Array = por_tile.keys()
	ids.sort()
	for id: int in ids:
		var mi := MeshInstance3D.new()
		mi.name = "Agua_%d" % id
		mi.mesh = malla(r, ts, por_tile[id], radio_de(ts, id))
		mi.material_override = material(ts, id, _tapa_vecina(r, ts, por_tile[id]))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("agua_tiles", true)
		mi.set_meta("agua_altura", r.altura_real(por_tile[id][0]) + ALZA)
		mi.set_meta("agua_reflejo", float(parametros(ts, id).get("reflejo", 0.0)))
		out.append(mi)
	return out
