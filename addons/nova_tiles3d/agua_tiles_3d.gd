class_name AguaTiles3D
extends RefCounted
## El agua «nativa» de un mapa por tiles (docs/EDITOR_MAPAS_3D_TILES.md, «Agua con shader»): las casillas
## cuyo tile de agua lleva `"agua_nativa": true` no se dibujan con la textura del tile (MallaTiles3D las
## salta) sino con UNA malla aparte y un shader de Godot: ondas y reflejos de nubes que se mueven, brillos,
## y espuma en la orilla. La casilla sigue siendo un tile (se pinta igual, es de Surf, tiene su altura y su
## canto): solo cambia cómo se dibuja la superficie. La usan el juego (CapaTiles3D) y el editor: lo mismo.
##
## La malla: cada casilla de agua, en PARTES × PARTES cuadros, a la altura del agua (RejillaTiles3D.altura_real).
## En el color de cada vértice van dos distancias que el shader interpola:
##   - rojo: lo cerca que está de la tierra (1 en el borde, 0 a ORILLA casillas o más): aclara el agua;
##   - verde: la distancia a la ORILLA REDONDEADA (0,5 = la línea del agua; más = agua adentro; menos = playa).
##     La orilla no sigue el cuadrado de las casillas: es el agua «abierta» con un radio RADIO (los puntos a
##     menos de RADIO de alguno que esté a RADIO o más de la tierra), así que las esquinas salen en arco y en
##     ellas queda una playita de arena mojada. Donde el agua es más estrecha que eso (un canal de una
##     casilla), la orilla es la de las casillas.
## Los parámetros del shader (colores, velocidad…) salen del campo `agua` del tile, si lo trae.

const TILE := 16.0
## Casillas desde la orilla en las que el agua se aclara.
const ORILLA := 1.5
## Lo que el agua nativa queda por encima de la superficie del tile (sin pelea de profundidad con su fondo).
const ALZA := 0.05
## Cuadros por lado en cada casilla y radio (en unidades) con el que se redondea la orilla si el tile no dice
## otro (`radio` en su campo `agua`).
const PARTES := 4
const RADIO := 10.0

const SHADER := """
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque;

// Colores: lo hondo, lo poco hondo (junto a la orilla), los reflejos de nubes, los brillos y la espuma.
uniform vec3 color_hondo : source_color = vec3(0.30, 0.62, 0.86);
uniform vec3 color_claro : source_color = vec3(0.55, 0.82, 0.93);
uniform vec3 color_nubes : source_color = vec3(0.86, 0.95, 0.99);
uniform vec3 color_brillo : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 color_espuma : source_color = vec3(0.93, 0.98, 1.0);
// La playa de las esquinas (arena mojada) y su borde oscuro junto al agua.
uniform vec3 color_playa : source_color = vec3(0.80, 0.72, 0.52);
uniform vec3 color_playa_mojada : source_color = vec3(0.62, 0.58, 0.46);
// Radio del redondeo de la orilla (el de la malla: AguaTiles3D.RADIO).
uniform float radio = 10.0;
// Tamaño del «texel» del agua en unidades del mundo (1 = como las texturas de B2W2: se ve pixelada).
uniform float texel = 1.0;
uniform float velocidad = 1.0;
// Cuánto reflejo de nubes (0 nada) y cuánta espuma en la orilla (0 nada).
uniform float nubes = 0.55;
uniform float espuma = 1.0;
// Transparencia del agua junto a la orilla (deja ver el fondo): 1 opaca.
uniform float opacidad = 1.0;

varying vec3 mundo;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Ruido de valores suave (0..1).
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
	// Posición cuantizada: el agua se dibuja en «texels» como el resto del mapa.
	vec2 p = floor(mundo.xz / texel) * texel;
	float t = TIME * velocidad;
	float orilla = COLOR.r;
	// Distancia (en unidades) a la orilla redondeada: positiva, agua; negativa, playa.
	float dentro = (COLOR.g - 0.5) * 2.0 * radio + (ruido(p * 0.3) - 0.5) * 1.2;
	// Ondas: dos capas de ruido que se cruzan.
	float ondas = ruido(p * 0.11 + vec2(t * 0.35, t * 0.12)) * 0.6 + ruido(p * 0.23 - vec2(t * 0.22, -t * 0.3)) * 0.4;
	vec3 c = mix(color_hondo, color_claro, clamp(orilla * 0.75 + (ondas - 0.5) * 0.35, 0.0, 1.0));
	// Reflejo de nubes: manchas grandes que pasan despacio.
	float cielo = ruido(p * 0.035 + vec2(t * 0.06, t * 0.025)) * 0.65 + ruido(p * 0.08 + vec2(t * 0.09, -t * 0.02)) * 0.35;
	c = mix(c, color_nubes, smoothstep(0.52, 0.72, cielo) * nubes * (1.0 - orilla * 0.5));
	// Brillos: rayitas horizontales cortas que aparecen y desaparecen (como las del agua de B2W2).
	vec2 celda = floor(vec2(p.x / 6.0 + floor(p.y / 2.0) * 0.37, p.y / 2.0));
	float fase = azar(celda);
	float chispa = step(0.93, fase) * step(0.5, fract(t * 0.35 + fase * 7.0));
	c = mix(c, color_brillo, chispa * 0.8);
	// Espuma: una franja en la orilla que respira, con el borde roto por el ruido.
	float vaiven = sin(t * 1.3) * 0.5;
	float linea = (1.0 - step(1.6 + vaiven, dentro)) * espuma;
	float resaca = step(3.4 + vaiven, dentro) * (1.0 - step(4.4 + vaiven, dentro)) * espuma * 0.6;
	c = mix(c, color_espuma, max(linea, resaca));
	float alfa = mix(1.0, opacidad, orilla * (1.0 - max(linea, resaca)));
	// La playa: fuera de la orilla redondeada, arena (más oscura, mojada, junto al agua).
	if (dentro < 0.0) {
		c = mix(color_playa_mojada, color_playa, step(dentro, -2.0));
		alfa = 1.0;
	}
	ALBEDO = c;
	ALPHA = alfa;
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


## El radio con el que se redondea la orilla del agua del tile `id`: `radio` en su campo `agua`, o RADIO.
static func radio_de(ts: Tileset3D, id: int) -> float:
	var t: Dictionary = ts.tile(id) if ts != null else {}
	var params: Dictionary = t.get("agua", {}) if t.get("agua", {}) is Dictionary else {}
	return maxf(1.0, float(params.get("radio", RADIO)))


## Las mallas del agua nativa: una por tile de agua distinto, {id del tile: ArrayMesh} (vacío si no hay).
static func mallas(r: RejillaTiles3D, ts: Tileset3D) -> Dictionary:
	var por_tile := {}
	for c: Vector2i in r.celdas:
		if es_nativa(r, ts, c):
			var id := r.suelo_en(c)
			if not por_tile.has(id):
				por_tile[id] = []
			(por_tile[id] as Array).append(c)
	var out := {}
	for id: int in por_tile:
		out[id] = _malla(r, ts, por_tile[id], radio_de(ts, id))
	return out


## Distancia (en unidades) del punto de muestra (mx, mz) (en 1/PARTES de casilla) a la tierra más cercana
## (una casilla que no es agua, con el labio de su canto, que tapa el borde del agua), hasta `tope`.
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
	# La tierra llega hasta el final de su labio (MallaTiles3D.LABIO): el agua se ve desde ahí.
	mejor = maxf(0.0, mejor - MallaTiles3D.LABIO)
	cache[k] = mejor
	return mejor


## Distancia con signo (en unidades) a la orilla redondeada: el agua «abierta» con RADIO. Positiva dentro del
## agua, negativa en la playa de las esquinas y de los entrantes estrechos. Si cerca no hay agua lo bastante
## ancha (un canal de una casilla), la orilla es la de las casillas.
static func _a_orilla(r: RejillaTiles3D, ts: Tileset3D, mx: int, mz: int, radio: float, tierra: Dictionary, cache: Dictionary) -> float:
	var k := Vector2i(mx, mz)
	if cache.has(k):
		return cache[k]
	var paso := TILE / PARTES
	var tope := radio * 2.0
	var d := _a_tierra(r, ts, mx, mz, tope, tierra)
	var valor := d
	if d < radio:
		# El punto más cercano que está a radio o más de la tierra.
		# (se busca hasta 3 × radio: los entrantes estrechos de un estanque ancho son playa, no charcos sueltos)
		var n := ceili(radio * 3.0 / paso)
		var mejor := INF
		for dz in range(-n, n + 1):
			for dx in range(-n, n + 1):
				var lejos := Vector2(dx, dz).length() * paso
				if lejos >= mejor:
					continue
				if _a_tierra(r, ts, mx + dx, mz + dz, tope, tierra) >= radio - 0.01:
					mejor = lejos
		valor = radio - mejor if mejor < INF else d
	cache[k] = valor
	return valor


static func _malla(r: RejillaTiles3D, ts: Tileset3D, casillas: Array, radio: float) -> ArrayMesh:
	var v := PackedVector3Array()
	var col := PackedColorArray()
	var tierra := {}
	var orillas := {}
	var paso := TILE / PARTES
	for c: Vector2i in casillas:
		var y := r.altura_real(c) + ALZA
		for sz in PARTES:
			for sx in PARTES:
				var mx := c.x * PARTES + sx
				var mz := c.y * PARTES + sz
				var q := [Vector2i(mx, mz), Vector2i(mx + 1, mz), Vector2i(mx + 1, mz + 1), Vector2i(mx, mz + 1)]
				for i: int in [0, 1, 2, 0, 2, 3]:
					var m: Vector2i = q[i]
					v.append(Vector3(m.x * paso, y, m.y * paso))
					var cerca := 1.0 - clampf(_a_tierra(r, ts, m.x, m.y, radio * 2.0, tierra) / (ORILLA * TILE), 0.0, 1.0)
					var dentro := clampf(_a_orilla(r, ts, m.x, m.y, radio, tierra, orillas) / radio * 0.5 + 0.5, 0.0, 1.0)
					col.append(Color(cerca, dentro, 0.0))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_COLOR] = col
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## El material del agua de un tile: el shader con los parámetros de su campo `agua` (colores como
## [r, g, b] o "#rrggbb"; números tal cual). Se comparte entre los mapas.
static func material(ts: Tileset3D, id: int) -> ShaderMaterial:
	var t: Dictionary = ts.tile(id) if ts != null else {}
	var params: Dictionary = t.get("agua", {}) if t.get("agua", {}) is Dictionary else {}
	var clave := "%s|%d|%s" % [ts.ruta if ts != null else "", id, JSON.stringify(params)]
	if _materiales.has(clave):
		return _materiales[clave]
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	mat.resource_name = str(t.get("nombre", "Agua"))
	for k: String in params:
		var valor: Variant = params[k]
		if valor is String:
			valor = Color.from_string(valor, Color.WHITE)
		elif valor is Array and (valor as Array).size() >= 3:
			valor = Color(float(valor[0]), float(valor[1]), float(valor[2]))
		mat.set_shader_parameter(k, valor)
	mat.set_shader_parameter("radio", radio_de(ts, id))
	_materiales[clave] = mat
	return mat


## Los nodos del agua nativa (un MeshInstance3D por tile de agua), listos para colgar: con la meta
## `agua_tiles` para poder quitarlos al rehacer.
static func nodos(r: RejillaTiles3D, ts: Tileset3D) -> Array:
	var out := []
	var ms := mallas(r, ts)
	var ids: Array = ms.keys()
	ids.sort()
	for id: int in ids:
		var mi := MeshInstance3D.new()
		mi.name = "Agua_%d" % id
		mi.mesh = ms[id]
		mi.material_override = material(ts, id)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("agua_tiles", true)
		out.append(mi)
	return out
