// La luz de adentro de la nave, la misma del hospital del Cap. 5 (iso_cap5/shaders/dentro) sin ventanas: lo que se ve, la linterna y las lámparas. La usan las cosas, los cuerpos y el aire.
uniform sampler2D alcance : filter_nearest, repeat_disable; // hasta dónde llega la vista de Tomero para cada lado
uniform sampler2D planta : filter_linear, repeat_disable; // r: distancia a las paredes (2 m); g: alto de los muebles (2,6 m); b: distancia a todo (1 m)
uniform sampler2D memoria : filter_linear, repeat_disable; // por dónde ya pasó la vista
uniform vec2 ojo = vec2(2.0);
uniform vec3 lin_p = vec3(2.0, 1.1, 2.0);
uniform vec3 lin_d = vec3(1.0, 0.0, 0.0);
uniform float lin_f = 0.0;
uniform float noche = 0.0; // cuánto se ve sin ninguna luz, cerca de él
uniform vec4 luz_p[8]; // dónde y hasta dónde
uniform vec4 luz_c[8]; // color, y si titila
uniform vec4 luz_r[8]; // el cuarto que alumbra
uniform vec4 cuerpos[3]; // los que hacen sombra: x, z, radio, alto
const vec2 TAMANIO = vec2(80.0, 80.0);
uniform vec3 c_lin = vec3(1.0, 0.86, 0.62); // la linterna de Tomero, tibia; el arma de Josefa, celeste
#define C_LIN c_lin
uniform float cielo = 0.0; // afuera: la claridad pareja de la nieve
uniform float corte = 1.0; // 1, o casi nada después del apagón: lo ámbar se muere y lo celeste sigue
float lejos_(float a) { vec2 t = texture(alcance, vec2(fract(a), 0.5)).rg; return (t.r * 65280.0 + t.g * 255.0) / 65535.0 * 36.0; }
// 1 si Tomero puede ver ese punto del plano
float ve(vec2 p) {
	vec2 d = p - ojo; float l = length(d); if (l < 0.25) return 1.0;
	float a = atan(d.y, d.x) / TAU + 0.5, e = min(0.035 / l, 0.02) / TAU * 1.6, v = 0.0;
	for (int i = -1; i <= 1; i++) v += smoothstep(-0.05, 0.07, lejos_(a + e * float(i)) - l + 0.03);
	return v / 3.0;
}
float recuerda(vec2 p) { return texture(memoria, p / TAMANIO).r; }
float alto_(vec2 p) { return texture(planta, p / TAMANIO).g * 2.6; }
float en_cuarto(vec2 p, vec4 r) { vec2 a = smoothstep(r.xy - 0.12, r.xy - 0.02, p) * smoothstep(r.zw + 0.12, r.zw + 0.02, p); return a.x * a.y; }
// la sombra que hace un cuerpo parado, para una luz que está en la dirección d (hasta l metros)
float sombra_cuerpo(vec3 p, vec3 d, float l, vec4 c) {
	if (c.z <= 0.0) return 1.0;
	float dd = dot(d.xz, d.xz), s = dot(c.xy - p.xz, d.xz) / max(dd, 0.0001); if (s < 0.02 || s > l) return 1.0;
	float h = p.y + d.y * s; return 1.0 - (1.0 - smoothstep(c.z * 0.7, c.z * 1.25, distance(p.xz + d.xz * s, c.xy))) * smoothstep(c.w + 0.1, c.w - 0.1, h);
}
float cono(vec3 p, float derrame, out float l, out vec3 h) {
	vec3 d = p - lin_p; l = length(d); h = d / max(l, 0.001); float c = dot(h, lin_d);
	return (0.85 * smoothstep(0.905, 0.965, c) + 0.5 * smoothstep(0.955, 0.995, c) + derrame * smoothstep(0.35, 0.93, c)) * smoothstep(12.0, 5.0, l) / (1.25 + 0.05 * l * l);
}
// La luz que le llega a un punto. n: para dónde mira; pared: las paredes no reciben la sombra de los muebles (no hay siluetas en las paredes)
vec3 luz(vec3 p, vec3 n, float pared, float moja) {
	vec2 q = p.xz + n.xz * 0.12; float v = ve(q); vec3 s = vec3(0.0);
	if (v > 0.003) {
		float cerca = length(q - ojo);
		s += vec3(0.50, 0.60, 1.0) * noche * (0.35 + 0.65 * max(0.0, n.y) + 0.25 * max(0.0, n.x)) * (0.18 + 0.82 * exp(-cerca * cerca * 0.16));
		s += vec3(0.62, 0.72, 0.95) * cielo * (0.45 + 0.55 * max(0.0, n.y) + 0.2 * max(0.0, n.x));
		if (lin_f > 0.001) {
			float l; vec3 h; float c = cono(p, 0.075, l, h) * (0.5 + 0.5 * max(0.0, dot(n, -h)));
			if (c > 0.003) {
				float o = 1.0; vec3 a = p + n * 0.05;
				if (pared < 0.5) for (int i = 1; i <= 14; i++) { float t = float(i) / 15.0; t *= t; vec3 w = mix(a, lin_p, t); o = min(o, 1.0 - 0.94 * smoothstep(0.0, 0.10, alto_(w.xz) - w.y - 0.03)); }
				if (p.y < 0.5) for (int j = 1; j < 3; j++) o *= 0.1 + 0.9 * sombra_cuerpo(p, -h, l, cuerpos[j]);
				s += C_LIN * c * o * lin_f * (4.6 + moja * 1.4);
			}
		}
		for (int i = 0; i < 8; i++) {
			if (luz_p[i].w <= 0.0) continue; vec3 d = luz_p[i].xyz - p; float l = length(d); if (l > luz_p[i].w) continue;
			float k = 1.0 - l / luz_p[i].w; s += luz_c[i].rgb * k * k * (0.45 + 0.55 * max(0.0, dot(n, d / max(l, 0.01)))) * en_cuarto(q, luz_r[i]);
		}
		s *= v;
	}
	return s;
}
