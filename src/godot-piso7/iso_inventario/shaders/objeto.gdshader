shader_type canvas_item;
// El objeto en 3D, ya dibujado chico: menos tonos y un borde oscuro de un píxel, como los demás dibujos del juego.
uniform vec4 borde : source_color = vec4(0.04, 0.03, 0.06, 1.0);
void fragment() {
	vec4 c = texture(TEXTURE, UV); vec2 p = TEXTURE_PIXEL_SIZE;
	if (c.a > 0.5) { vec3 g = pow(c.rgb / c.a, vec3(0.9)); g = floor(g * 22.0 + 0.5) / 22.0; COLOR = vec4(g, 1.0); }
	else { float v = max(max(texture(TEXTURE, UV + vec2(p.x, 0.0)).a, texture(TEXTURE, UV - vec2(p.x, 0.0)).a), max(texture(TEXTURE, UV + vec2(0.0, p.y)).a, texture(TEXTURE, UV - vec2(0.0, p.y)).a)); COLOR = v > 0.5 ? borde : vec4(0.0); }
}
