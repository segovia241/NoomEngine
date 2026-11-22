shader_type canvas_item;
// Texto con la fuente de B2W2 (fuente_bw2, fuente_bw2_pequena): la letra viene en rojo, la sombra en
// verde y el tercer color en azul (PrintSys); aquí se pintan con los colores de cada texto.
uniform vec4 letra : source_color = vec4(1.0);
uniform vec4 sombra : source_color = vec4(0.514, 0.514, 0.514, 1.0);
uniform vec4 extra : source_color = vec4(0.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5) discard;
	COLOR = c.r > 0.5 ? letra : (c.g > 0.5 ? sombra : extra);
}
