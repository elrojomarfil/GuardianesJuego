shader_type spatial;
render_mode unshaded, fog_disabled;
// El valle de la nave, de noche: nieve a la luz de la luna, roca y el resplandor de la nave, que lo tiñe de cerca.
uniform sampler2D nube : filter_linear_mipmap, repeat_enable;
uniform vec3 nave = vec3(0.0); // en el mundo
varying float hay; varying vec3 mundo; varying vec3 nor;
void vertex() { hay = COLOR.r; mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nor = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 n = normalize(nor); float g = texture(nube, mundo.xz * 0.009).r + 0.5 * texture(nube, mundo.xy * 0.05).r; n.xz += (vec2(texture(nube, mundo.xz * 0.022).r, texture(nube, mundo.zx * 0.022).r) - 0.5) * 0.7; n = normalize(n);
	float nieve = smoothstep(0.36, 0.56, hay + (g - 0.75) * 0.5);
	float luna = clamp(dot(n, normalize(vec3(-0.62, 0.55, 0.28))), 0.0, 1.0);
	vec3 c = mix(vec3(0.020, 0.024, 0.045), vec3(0.075, 0.095, 0.17), nieve) + mix(vec3(0.03, 0.035, 0.05), vec3(0.24, 0.30, 0.48), nieve) * luna * luna;
	vec3 v = nave - mundo; float l = length(v); c += vec3(1.0, 0.42, 0.13) * clamp(dot(n, v / l) * 0.7 + 0.3, 0.0, 1.0) * (0.25 + nieve) * exp(-l * 0.0085) * 0.85;
	c = mix(c, vec3(0.040, 0.055, 0.115), clamp((length(mundo - CAMERA_POSITION_WORLD) - 200.0) / 1100.0, 0.0, 0.65));
	ALBEDO = c;
}
