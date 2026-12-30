// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Los pájaros: posados, con las alas juntas; volando, aletean.
varying flat vec2 q;
void vertex() {
	q = INSTANCE_CUSTOM.xy;
	float ala = step(0.2, abs(VERTEX.z));
	VERTEX.y += ala * (q.x > 0.5 ? sin(TIME * 34.0 + q.y * 20.0) * 0.17 : 0.02);
	VERTEX.z *= q.x > 0.5 ? 1.0 : 0.35;
}
void fragment() { ALBEDO = mix(vec3(0.16, 0.12, 0.11), vec3(0.42, 0.33, 0.24), step(0.6, q.y)); ROUGHNESS = 1.0; }
