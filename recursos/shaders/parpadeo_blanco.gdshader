shader_type canvas_item;
// Tine el sprite de un color (blanco por defecto) sin perder la transparencia.
// Se usa para el parpadeo al recibir un golpe.

uniform float intensidad : hint_range(0.0, 1.0) = 0.0;
uniform vec4 color_parpadeo : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	vec4 base = texture(TEXTURE, UV) * COLOR;
	COLOR = vec4(mix(base.rgb, color_parpadeo.rgb, intensidad), base.a);
}
