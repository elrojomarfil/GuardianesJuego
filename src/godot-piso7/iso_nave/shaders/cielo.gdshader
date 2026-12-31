shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// Noche de montaña: estrellas quietas, la Vía Láctea y unas nubes finas que la nave alumbra de abajo.
uniform sampler2D nube : filter_linear_mipmap, repeat_enable;
varying vec3 d;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { d = VERTEX; }
void fragment() {
	vec3 n = normalize(d); vec2 u = vec2(atan(n.x, -n.z), asin(n.y));
	vec3 c = mix(vec3(0.050, 0.066, 0.135), vec3(0.008, 0.012, 0.034), smoothstep(0.0, 0.7, u.y));
	float via = exp(-pow((u.x * 0.55 - u.y + 0.42) * 4.2, 2.0)); c += vec3(0.055, 0.06, 0.095) * via * (0.4 + texture(nube, u * 0.9).r);
	for (int i = 0; i < 2; i++) { vec2 q = u * (i == 0 ? 120.0 : 210.0); vec2 k = floor(q); float a = azar(k + float(i) * 9.0); vec2 o = fract(q) - 0.5 - (vec2(azar(k + 2.0), azar(k + 5.0)) - 0.5) * 0.6; c += step(0.94 - via * 0.06, a) * smoothstep(0.16, 0.02, length(o)) * (0.3 + 0.7 * azar(k + 8.0)) * vec3(0.8, 0.88, 1.0); }
	float t = texture(nube, u * vec2(0.55, 1.7) + vec2(TIME * 0.0025, 0.0)).r; float banda = smoothstep(0.45, 0.72, t) * smoothstep(0.55, 0.12, u.y); c = mix(c, vec3(0.060, 0.070, 0.12) + vec3(0.42, 0.17, 0.05) * exp(-dot(u - vec2(0.02, 0.2), u - vec2(0.02, 0.2)) * 9.0), banda * 0.75);
	ALBEDO = c;
}
