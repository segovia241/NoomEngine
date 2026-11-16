shader_type canvas_item;
render_mode blend_add;
// Celda de animación / sprite de Pokémon con los efectos de RGSS (Essentials):
//   hue          giro de tono de la hoja (grados, como Bitmap#hue_change)
//   tone         Sprite#tone: rgb -1..1 se suma, a = gris 0..1
//   flash_color  Sprite#color: se mezcla con rgb según a
uniform float hue = 0.0;
uniform vec4 tone = vec4(0.0);
uniform vec4 flash_color = vec4(0.0);

vec3 hue_rotate(vec3 c, float deg) {
	float a = radians(deg);
	float s = sin(a);
	float k = cos(a);
	mat3 m = mat3(
		vec3(0.299 + 0.701 * k + 0.168 * s, 0.299 - 0.299 * k - 0.328 * s, 0.299 - 0.3 * k + 1.25 * s),
		vec3(0.587 - 0.587 * k + 0.330 * s, 0.587 + 0.413 * k + 0.035 * s, 0.587 - 0.588 * k - 1.05 * s),
		vec3(0.114 - 0.114 * k - 0.497 * s, 0.114 - 0.114 * k + 0.292 * s, 0.114 + 0.886 * k - 0.203 * s));
	return clamp(m * c, 0.0, 1.0);
}

void fragment() {
	vec4 c = COLOR;
	if (hue != 0.0) {
		c.rgb = hue_rotate(c.rgb, hue);
	}
	float g = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(c.rgb, vec3(g), tone.a);
	c.rgb = clamp(c.rgb + tone.rgb, 0.0, 1.0);
	c.rgb = mix(c.rgb, flash_color.rgb, flash_color.a);
	COLOR = c;
}
