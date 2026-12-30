// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// La hélice girando rápido: un disco apenas visible, a cuadritos.
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	vec2 q = floor(FRAGCOORD.xy);
	float a = atan(UV.y - 0.5, UV.x - 0.5) + TIME * 21.0;
	float s = 0.5 + 0.5 * cos(a * 2.0);
	if (r > 1.0 || r < 0.12 || mod(q.x + q.y * 2.0, 4.0) > 0.6 + s * 1.6) discard;
	ALBEDO = r > 0.88 ? vec3(0.75, 0.22, 0.16) : vec3(0.30, 0.30, 0.34);
}
