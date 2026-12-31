shader_type canvas_item;
render_mode unshaded;
// El vidrio empañado: afuera pasa la calle, borrosa; donde ya pasó el dedo se ve nítida.
uniform sampler2D trazo : filter_nearest; // r: en qué momento pasa el dedo; a: si pasa
uniform float va = 0.0;
uniform float reloj = 0.0;
const vec2 TAM = vec2(240.0, 135.0);
float azar(float n) { return fract(sin(n * 127.1) * 43758.5453); }
vec3 calle(vec2 p, float r) { // r: 0 empañado, 1 nítido
	float x = p.x + reloj * 78.0, n = floor(x / 58.0), f = fract(x / 58.0) * 58.0;
	vec3 cielo = mix(vec3(0.42, 0.33, 0.36), vec3(0.20, 0.22, 0.34), clamp(1.0 - p.y / 90.0, 0.0, 1.0));
	float alto = 34.0 + 30.0 * azar(n); vec3 c = cielo;
	if (p.y > alto && f > 2.0) { c = mix(vec3(0.13, 0.13, 0.19), vec3(0.20, 0.17, 0.20), azar(n + 7.0)); vec2 v = vec2(mod(f - 6.0, 13.0), mod(p.y - alto - 6.0, 15.0)); if (v.x > 2.0 && v.x < 8.0 && v.y > 2.0 && v.y < 10.0 && p.y < 96.0) c *= 0.6; }
	float x2 = p.x + reloj * 128.0, a = mod(x2, 190.0); // los árboles, más cerca
	if (a > 80.0 && a < 85.0 && p.y > 40.0) c = vec3(0.07, 0.07, 0.10);
	if (length(vec2((a - 82.0) * 0.55, p.y - 26.0)) < 21.0 + 3.0 * azar(floor(a / 4.0) + floor(p.y / 4.0) * 9.0)) c = vec3(0.09, 0.11, 0.12);
	float l = mod(x2 + 95.0, 380.0) - 190.0; c += vec3(1.0, 0.72, 0.38) * smoothstep(mix(52.0, 12.0, r), 0.0, length(vec2(l, (p.y - 34.0) * 1.2))) * mix(0.55, 1.0, r);
	return c;
}
void fragment() {
	vec2 p = floor(UV * TAM) + 0.5; vec4 q = texture(trazo, p / TAM); float ya = q.a > 0.5 && q.r <= va ? 1.0 : 0.0;
	vec3 b = vec3(0.0); for (int i = 0; i < 6; i++) { float a = float(i) * 1.047; b += calle(p + vec2(cos(a), sin(a)) * 13.0, 0.0); } b /= 6.0;
	float g = azar(p.x * 3.1 + p.y * 71.7); vec3 c = mix(b, vec3(0.55, 0.57, 0.62), 0.42) + (g - 0.5) * 0.025;
	float baja = mod(p.x, 37.0); if (baja < 1.0 && p.y > 60.0 + 50.0 * azar(floor(p.x / 37.0)) && p.y < 60.0 + 50.0 * azar(floor(p.x / 37.0)) + min(40.0, reloj * 4.0)) c *= 0.82; // gotas que corren
	if (ya > 0.5) c = calle(p, 1.0) * 1.05;
	c += vec3(1.0, 0.72, 0.38) * 0.10 * smoothstep(120.0, 0.0, abs(mod(p.x + reloj * 128.0 + 95.0, 380.0) - 190.0));
	COLOR = vec4(floor(c * 26.0 + 0.5) / 26.0, 1.0);
}
