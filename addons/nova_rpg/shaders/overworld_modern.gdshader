shader_type canvas_item;

// Mapa con un acabado moderno (estilo «HD-2D» ligero) sin tocar el pixel art: se aplica sobre la
// imagen ya dibujada del mapa (RpgPostFX). El centro de la pantalla queda nítido píxel a píxel.
//   - desenfoque de profundidad (tilt-shift) en las franjas de arriba y abajo
//   - resplandor suave de las zonas claras
//   - etalonado: sombras frías, luces cálidas, saturación y contraste
//   - luz de sol suave desde una esquina y viñeta
// Todo se mezcla con `strength` (0 = la imagen tal cual). Las muestras del desenfoque son manuales
// (sin mipmaps), para que funcione también en el renderizador de compatibilidad.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
uniform vec2 pixel_size = vec2(0.0015625, 0.0027778);

group_uniforms tilt_shift;
uniform float tilt_amount : hint_range(0.0, 1.0) = 0.85;
// Parte central nítida (0..1 del alto) y radio máximo del desenfoque (px).
uniform float tilt_focus : hint_range(0.0, 1.0) = 0.5;
uniform float tilt_radius : hint_range(0.0, 8.0) = 2.5;
// Desplaza la franja nítida (negativo = más arriba).
uniform float tilt_center : hint_range(-0.5, 0.5) = 0.04;

group_uniforms bloom;
uniform float bloom : hint_range(0.0, 2.0) = 0.18;
uniform float bloom_threshold : hint_range(0.0, 1.0) = 0.85;
uniform float bloom_radius : hint_range(0.0, 16.0) = 6.0;

group_uniforms grading;
uniform float saturation : hint_range(0.0, 2.0) = 1.18;
uniform float contrast : hint_range(0.5, 1.5) = 1.1;
uniform vec3 shadow_tint : source_color = vec3(0.9, 0.95, 1.06);
uniform vec3 highlight_tint : source_color = vec3(1.05, 1.02, 0.94);

group_uniforms light;
uniform float sun : hint_range(0.0, 1.0) = 0.1;
uniform vec2 sun_position = vec2(0.1, -0.15);
uniform vec3 sun_color : source_color = vec3(1.0, 0.9, 0.7);
uniform float vignette : hint_range(0.0, 1.0) = 0.3;

const vec2 TAPS[12] = vec2[](
	vec2(1.0, 0.0), vec2(0.866, 0.5), vec2(0.5, 0.866), vec2(0.0, 1.0), vec2(-0.5, 0.866), vec2(-0.866, 0.5),
	vec2(-1.0, 0.0), vec2(-0.866, -0.5), vec2(-0.5, -0.866), vec2(0.0, -1.0), vec2(0.5, -0.866), vec2(0.866, -0.5));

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
	vec3 sharp = texture(screen_tex, uv).rgb;
	vec3 col = sharp;
	// Tilt-shift: arriba y abajo se desenfocan poco a poco.
	float d = abs(uv.y - 0.5 - tilt_center) * 2.0;
	float t = smoothstep(tilt_focus, 1.0, d) * tilt_amount;
	if (t > 0.001) {
		col = mix(col, blur(uv, tilt_radius * t + 0.5), t);
	}
	// Resplandor de lo claro.
	if (bloom > 0.0) {
		vec3 glow = blur(uv, bloom_radius);
		glow = max(glow - bloom_threshold, 0.0) / max(1.0 - bloom_threshold, 0.001);
		col += glow * bloom;
	}
	// Etalonado.
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(l), col, saturation);
	col = (col - 0.5) * contrast + 0.5;
	col *= mix(shadow_tint, highlight_tint, smoothstep(0.15, 0.85, l));
	// Luz de sol y viñeta.
	vec2 p = (uv - 0.5) * vec2(1.6, 0.9) + 0.5;
	col += sun_color * sun * clamp(1.0 - length(uv - sun_position) * 1.1, 0.0, 1.0);
	col *= mix(1.0 - vignette, 1.0, smoothstep(0.95, 0.35, length(p - 0.5)));
	COLOR = vec4(mix(sharp, clamp(col, 0.0, 1.0), strength), 1.0);
}
