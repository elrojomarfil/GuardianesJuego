shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Dónde va a pegar: un rastro en el piso, a cuadritos, que se llena mientras amaga.
instance uniform vec4 tinta : source_color = vec4(1.0);
instance uniform float k = 0.0;
void fragment() {
	vec2 q = floor(FRAGCOORD.xy);
	float m = mod(q.x + 2.0 * q.y, 4.0) / 4.0;
	vec2 d = abs(UV - 0.5) * 2.0;
	float lejos = max(d.y, d.x * d.x);
	if (m > 0.12 + 0.55 * k * (1.0 - lejos * 0.6) || d.y > 1.0) discard;
	ALBEDO = tinta.rgb * (0.5 + 0.6 * k);
}
