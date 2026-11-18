shader_type canvas_item;

// Capa de pantalla del clima (RpgWeather): oscuridad del cielo, tinte, niebla o bruma que se
// desplaza (anclada al mundo), vetas de viento (arena, ventisca) y el destello de los relámpagos.
// Se dibuja encima del mapa y por debajo de los textos.

uniform vec2 world_center = vec2(0.0);
uniform float world_zoom = 2.0;
uniform vec2 screen_size = vec2(640.0, 360.0);

// Oscurecer el cielo (tormenta).
uniform float darken : hint_range(0.0, 1.0) = 0.0;
uniform vec3 darken_color : source_color = vec3(0.05, 0.07, 0.15);
// Tinte de todo (B2W2: los climas de tinte, 0x7f5f al 50 %).
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.0);
// Niebla o bruma que se desplaza.
uniform float fog_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 fog_color : source_color = vec3(1.0, 1.0, 1.0);
uniform float fog_scale = 0.012;
uniform vec2 fog_speed = vec2(10.0, 2.0);
// Vetas de viento (arena, ventisca): bandas horizontales que pasan.
uniform float streaks : hint_range(0.0, 1.0) = 0.0;
uniform vec3 streak_color : source_color = vec3(1.0, 1.0, 1.0);
uniform float streak_speed = 220.0;
// Relámpago (0..1).
uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Sol intenso (WEATHER_DROUGHT de pokeemerald): la pantalla se aclara hacia un blanco cálido,
// más arriba (de donde viene el sol) que abajo.
uniform float sun_glow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_color : source_color = vec3(1.0, 0.93, 0.72);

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
		p = p * 2.07 + vec2(13.0, 7.0);
		a *= 0.5;
	}
	return v;
}

// Pone una capa (color, opacidad) encima de lo que hay.
void over(inout vec3 c, inout float a, vec3 lc, float la) {
	c = lc * la + c * (1.0 - la);
	a = la + a * (1.0 - la);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 world = world_center + (uv - 0.5) * screen_size / world_zoom;
	vec3 c = vec3(0.0);
	float a = 0.0;
	if (darken > 0.0) {
		over(c, a, darken_color, darken);
	}
	if (tint.a > 0.0) {
		over(c, a, tint.rgb, tint.a);
	}
	if (fog_amount > 0.0) {
		float n = fbm(world * fog_scale + TIME * fog_speed * fog_scale);
		over(c, a, fog_color, clamp(fog_amount * (0.45 + n * 0.9), 0.0, 1.0));
	}
	if (streaks > 0.0) {
		float band = noise(vec2((world.x - TIME * streak_speed) * 0.01, world.y * 0.18));
		over(c, a, streak_color, smoothstep(0.55, 0.9, band) * streaks);
	}
	if (sun_glow > 0.0) {
		over(c, a, sun_color, clamp(sun_glow * (1.25 - uv.y * 0.5 - uv.x * 0.15), 0.0, 1.0));
	}
	if (flash > 0.0) {
		over(c, a, vec3(1.0, 1.0, 0.95), flash);
	}
	COLOR = vec4(a > 0.0 ? c / a : c, a);
}
