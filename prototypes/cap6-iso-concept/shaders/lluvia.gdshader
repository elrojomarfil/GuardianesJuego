// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform;
// Cada gota cae en su lugar de un cuadrado de 34 metros que va con la cámara; una de cada tres es la salpicadura en el suelo.
uniform vec3 foco = vec3(0.0);
uniform float cuanta = 0.0;
uniform float ppm = 26.0;
varying float a;
void vertex() {
	vec4 q = INSTANCE_CUSTOM;
	float salpica = step(0.66, fract(q.w * 331.0));
	float vel = 1.5 + 0.4 * q.z;
	float t = TIME * vel + q.z * 7.0;
	float n = floor(t);
	vec2 azar = fract(sin(vec2(dot(vec2(q.x, n), vec2(12.9898, 78.233)), dot(vec2(q.y, n), vec2(39.346, 11.135)))) * 43758.5453);
	vec2 p = foco.xz + mod(azar * 34.0 - foco.xz, 34.0) - 17.0;
	float f = fract(t);
	vec3 der = INV_VIEW_MATRIX[0].xyz;
	vec3 m;
	if (salpica > 0.5) { // una coronita de dos píxeles que se abre
		m = vec3(p.x, 0.19, p.y) + der * VERTEX.x * (1.0 + floor(f * 6.0)) / ppm + vec3(0.0, (VERTEX.y + 0.5) / ppm * 1.5, 0.0);
		a = f < 0.45 ? 0.7 : 0.0;
	} else {
		float y = 13.0 * (1.0 - f);
		m = vec3(p.x + y * 0.10, y, p.y) + der * VERTEX.x / ppm + vec3(0.10, 1.0, 0.0) * VERTEX.y * 0.75;
		a = 0.38;
	}
	a *= step(q.w, cuanta);
	VERTEX = (VIEW_MATRIX * vec4(m, 1.0)).xyz;
}
void fragment() { if (a < 0.01) discard; ALBEDO = vec3(0.62, 0.72, 0.92); ALPHA = a; }
