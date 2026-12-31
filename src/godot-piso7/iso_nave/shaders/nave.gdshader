shader_type spatial;
render_mode unshaded, cull_disabled;
// La nave, de noche: la luna de un lado, sus propias luces y las ventanas, que respiran.
varying vec3 nor; varying vec3 lugar;
void vertex() { nor = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); lugar = VERTEX; }
void fragment() {
	vec3 n = normalize(nor); vec3 c = COLOR.rgb;
	float luna = clamp(dot(n, normalize(vec3(-0.55, 0.70, 0.45))), 0.0, 1.0), panza = clamp(-n.y * 0.6 + 0.4, 0.0, 1.0);
	c = c * (vec3(0.20, 0.24, 0.42) + vec3(0.9, 1.05, 1.5) * luna * 1.2 + vec3(1.0, 0.45, 0.16) * panza * 0.65);
	if (abs(COLOR.a - 0.5) < 0.1) c = vec3(1.0, 0.62, 0.26) * (1.05 + 0.25 * sin(TIME * 1.1 + lugar.x * 0.05));
	ALBEDO = c;
}
