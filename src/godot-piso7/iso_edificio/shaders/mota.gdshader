shader_type spatial;
render_mode unshaded;
// El polvo que flota: cada mota anda sola por el aire y solo se la ve cuando la cruza una luz.
#include "luz.gdshaderinc"
varying vec3 pos;
varying float titila;
void vertex() {
	vec4 q = INSTANCE_CUSTOM; float t = TIME * (0.5 + q.w * 0.6);
	vec3 c = MODEL_MATRIX[3].xyz + vec3(sin(t * 0.31 + q.x * 40.0) * 0.45, sin(t * 0.23 + q.y * 40.0) * 0.32, cos(t * 0.27 + q.z * 40.0) * 0.45);
	if (cada > 0.0) c.y += floor(lin_p.y / cada) * cada; // en la bajada, las del piso por donde va
	pos = c; titila = 0.55 + 0.45 * sin(t * 1.7 + q.x * 90.0); VERTEX += transpose(mat3(MODEL_MATRIX)) * (c - MODEL_MATRIX[3].xyz) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz);
}
void fragment() {
	float l; vec3 h; float luna = luna_en(pos, false, vec3(0.0)); float lin = lin_f > 0.001 ? cono(pos, 0.0, l, h) * lin_f : 0.0;
	float k = max(luna * 1.1, lin * 1.3) * titila; if (k < 0.16 || ve(pos.xz) < 0.5) discard;
	if ((CAMERA_VISIBLE_LAYERS & 2u) == 0u) ALBEDO = mix(vec3(0.80, 0.88, 1.0), vec3(1.0, 0.92, 0.76), step(luna, lin));
	else ALBEDO = vec3(clamp(k, 0.0, 1.0)) * 0.62;
}
