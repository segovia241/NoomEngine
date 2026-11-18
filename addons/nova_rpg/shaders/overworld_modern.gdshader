shader_type canvas_item;

// Acabado moderno del mapa sin tocar el pixel art: se aplica sobre la imagen ya dibujada (RpgPostFX).
// Cada efecto se enciende con su flag (menú DEBUG > Shaders) y RpgPostFX pasa aquí el interruptor:
//   clouds    sombras de nubes que cruzan el mapa (ancladas al mundo: se quedan al andar)
//   sunrays   rayos de sol diagonales que se mueven
//   water     destellos y líneas de oleaje sobre el agua
//   daynight  amanecer / día / atardecer / noche, con luz alrededor del jugador de noche
//   depth     desenfoque de profundidad (tilt-shift) arriba y abajo; el centro, nítido
//   grading   resplandor suave, etalonado (sombras frías, luces cálidas) y viñeta
// Las muestras del desenfoque son manuales (sin mipmaps): funciona en el renderizador de compatibilidad.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
uniform vec2 pixel_size = vec2(0.0015625, 0.0027778);
// Centro de la cámara en el mundo (px del mapa) y zoom: para anclar nubes y agua al mapa.
uniform vec2 world_center = vec2(0.0);
uniform float world_zoom = 2.0;
uniform vec2 screen_size = vec2(640.0, 360.0);
// Dónde está el jugador en pantalla (0..1), para la luz de noche.
uniform vec2 player_uv = vec2(0.5, 0.52);

uniform bool use_clouds = true;
uniform bool use_sunrays = true;
uniform bool use_water = true;
uniform bool use_daynight = false;
// De noche, luz alrededor del jugador (flag shader_night_light).
uniform bool use_lantern = true;
uniform bool use_depth = true;
uniform bool use_grading = true;

group_uniforms clouds;
uniform float cloud_shadow : hint_range(0.0, 1.0) = 0.32;
uniform float cloud_scale = 0.0045;
uniform vec2 cloud_speed = vec2(6.0, 2.5);
uniform float cloud_cover : hint_range(0.0, 1.0) = 0.52;
uniform vec3 cloud_tint : source_color = vec3(0.55, 0.62, 0.85);

group_uniforms sunrays;
uniform float ray_strength : hint_range(0.0, 1.0) = 0.16;
uniform vec3 ray_color : source_color = vec3(1.0, 0.92, 0.7);
uniform float ray_angle = 0.45;

group_uniforms water;
uniform float water_sparkle : hint_range(0.0, 1.0) = 0.6;
uniform float water_waves : hint_range(0.0, 1.0) = 0.22;

group_uniforms daynight;
// Hora (0..24).
uniform float hour : hint_range(0.0, 24.0) = 12.0;
uniform vec3 night_tint : source_color = vec3(0.32, 0.38, 0.62);
uniform vec3 dusk_tint : source_color = vec3(1.0, 0.72, 0.55);
uniform vec3 dawn_tint : source_color = vec3(1.0, 0.85, 0.75);
uniform float lantern_radius = 0.28;

group_uniforms depth;
uniform float tilt_amount : hint_range(0.0, 1.0) = 0.85;
uniform float tilt_focus : hint_range(0.0, 1.0) = 0.5;
uniform float tilt_radius : hint_range(0.0, 8.0) = 2.5;
uniform float tilt_center : hint_range(-0.5, 0.5) = 0.04;

group_uniforms grading;
uniform float bloom : hint_range(0.0, 2.0) = 0.18;
uniform float bloom_threshold : hint_range(0.0, 1.0) = 0.85;
uniform float bloom_radius : hint_range(0.0, 16.0) = 6.0;
uniform float saturation : hint_range(0.0, 2.0) = 1.15;
uniform float contrast : hint_range(0.5, 1.5) = 1.08;
uniform vec3 shadow_tint : source_color = vec3(0.92, 0.96, 1.05);
uniform vec3 highlight_tint : source_color = vec3(1.04, 1.02, 0.95);
uniform float vignette : hint_range(0.0, 1.0) = 0.28;

const vec2 TAPS[12] = vec2[](
	vec2(1.0, 0.0), vec2(0.866, 0.5), vec2(0.5, 0.866), vec2(0.0, 1.0), vec2(-0.5, 0.866), vec2(-0.866, 0.5),
	vec2(-1.0, 0.0), vec2(-0.866, -0.5), vec2(-0.5, -0.866), vec2(0.0, -1.0), vec2(0.5, -0.866), vec2(0.866, -0.5));

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p = p * 2.03 + vec2(17.0, 9.0);
		a *= 0.5;
	}
	return v;
}

// 1 de noche, 0 de día (con transiciones al amanecer y al atardecer).
float night_amount(float h) {
	return clamp(1.0 - smoothstep(5.0, 7.0, h) + smoothstep(19.0, 21.0, h), 0.0, 1.0);
}

vec3 blur(vec2 uv, float radius) {
	vec3 sum = texture(screen_tex, uv).rgb;
	for (int i = 0; i < 12; i++) {
		sum += texture(screen_tex, uv + TAPS[i] * radius * pixel_size).rgb;
		sum += texture(screen_tex, uv + TAPS[i] * radius * 0.5 * pixel_size).rgb;
	}
	return sum / 25.0;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	// Píxel del mapa (anclado al mundo, a la resolución del pixel art).
	vec2 world = floor(world_center + (uv - 0.5) * screen_size / world_zoom);
	vec3 sharp = texture(screen_tex, uv).rgb;
	vec3 col = sharp;
	float luma0 = dot(sharp, vec3(0.299, 0.587, 0.114));

	// Desenfoque de profundidad.
	if (use_depth) {
		float d = abs(uv.y - 0.5 - tilt_center) * 2.0;
		float t = smoothstep(tilt_focus, 1.0, d) * tilt_amount;
		if (t > 0.001) {
			col = mix(col, blur(uv, tilt_radius * t + 0.5), t);
		}
	}

	// Agua: destellos y líneas de oleaje (píxeles azules del mapa).
	if (use_water) {
		float water = smoothstep(0.08, 0.2, sharp.b - max(sharp.r, sharp.g * 0.92)) * step(0.35, sharp.b);
		if (water > 0.0) {
			float wave = sin(world.y * 0.55 + sin(world.x * 0.12 + TIME * 0.8) * 2.0 - TIME * 1.6);
			col += vec3(0.75, 0.9, 1.0) * smoothstep(0.88, 1.0, wave) * water_waves * water;
			// Destellos en cruz que aparecen y se apagan (uno por celda de 6 px, cada uno a su ritmo).
			vec2 cell = floor(world / 6.0);
			vec2 local = world - cell * 6.0 - 2.5;
			float seed = hash(cell);
			float phase = fract(TIME * (0.35 + seed * 0.4) + seed * 7.0);
			float twinkle = smoothstep(0.0, 0.25, phase) * (1.0 - smoothstep(0.25, 0.5, phase)) * step(0.8, seed);
			float cross_shape = max(step(abs(local.x), 0.5) * step(abs(local.y), 1.5), step(abs(local.y), 0.5) * step(abs(local.x), 1.5));
			col += vec3(1.0) * cross_shape * twinkle * water_sparkle * water;
		}
	}

	// Sombras de nubes (se mueven con el viento; ancladas al mapa).
	if (use_clouds) {
		float n = fbm(world * cloud_scale + TIME * cloud_speed * cloud_scale);
		float shade = smoothstep(cloud_cover, cloud_cover + 0.18, n) * cloud_shadow;
		col = mix(col, col * cloud_tint, shade);
	}

	// Rayos de sol.
	if (use_sunrays) {
		vec2 p = uv * screen_size;
		vec2 dir = normalize(vec2(1.0, ray_angle * 2.0));
		float across = dot(p, vec2(-dir.y, dir.x));
		float bands = noise(vec2(across * 0.025, TIME * 0.12)) * noise(vec2(across * 0.06 + 31.0, TIME * 0.07));
		float fall = clamp(1.0 - (uv.x * 0.6 + uv.y * 0.9), 0.0, 1.0);
		// De noche no hay sol; al amanecer y al atardecer, más anaranjado.
		float day = use_daynight ? 1.0 - night_amount(hour) : 1.0;
		vec3 rc = use_daynight ? mix(ray_color, dusk_tint, smoothstep(15.0, 19.0, hour) + 1.0 - smoothstep(6.0, 9.0, hour)) : ray_color;
		col += rc * smoothstep(0.18, 0.6, bands) * fall * ray_strength * day;
	}

	// Resplandor, etalonado y viñeta.
	if (use_grading) {
		if (bloom > 0.0) {
			vec3 glow = blur(uv, bloom_radius);
			glow = max(glow - bloom_threshold, 0.0) / max(1.0 - bloom_threshold, 0.001);
			col += glow * bloom;
		}
		float l = dot(col, vec3(0.299, 0.587, 0.114));
		col = mix(vec3(l), col, saturation);
		col = (col - 0.5) * contrast + 0.5;
		col *= mix(shadow_tint, highlight_tint, smoothstep(0.15, 0.85, l));
	}

	// Día y noche.
	if (use_daynight) {
		float night = night_amount(hour);
		float dawn = smoothstep(5.0, 6.5, hour) * (1.0 - smoothstep(7.0, 9.0, hour));
		float dusk = smoothstep(16.5, 18.5, hour) * (1.0 - smoothstep(19.0, 20.5, hour));
		col *= mix(vec3(1.0), dawn_tint, dawn * 0.6);
		col *= mix(vec3(1.0), dusk_tint, dusk * 0.7);
		// De noche, oscuro y azulado salvo alrededor del jugador, y las luces cálidas brillan.
		float lamp = use_lantern ? 1.0 - smoothstep(lantern_radius * 0.4, lantern_radius, length((uv - player_uv) * vec2(screen_size.x / screen_size.y, 1.0))) : 0.0;
		vec3 dark = col * night_tint;
		vec3 lit = col * mix(night_tint, vec3(1.0, 0.92, 0.75), lamp);
		float warm = smoothstep(0.75, 0.95, luma0) * step(sharp.b, sharp.r);
		col = mix(col, max(lit, dark) + sharp * warm * 0.6, night);
	}

	if (use_grading) {
		vec2 p = (uv - 0.5) * vec2(1.6, 0.9) + 0.5;
		col *= mix(1.0 - vignette, 1.0, smoothstep(0.95, 0.35, length(p - 0.5)));
	}
	COLOR = vec4(mix(sharp, clamp(col, 0.0, 1.0), strength), 1.0);
}
