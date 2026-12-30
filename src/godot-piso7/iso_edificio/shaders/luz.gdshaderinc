// Toda la luz del piso, con cuentas propias: lo que Josefa ve, la linterna, la luna por las ventanas y las luces chicas. La usan las cosas, los cuerpos y el aire.
uniform sampler2D alcance : filter_nearest, repeat_disable; // hasta dónde llega la vista de Josefa para cada lado
uniform sampler2D planta : filter_linear, repeat_disable; // r: distancia a las paredes (2 m); g: alto de los muebles (2,6 m); b: distancia a todo (1 m)
uniform sampler2D memoria : filter_linear, repeat_disable; // por dónde ya pasó la vista
uniform vec2 ojo = vec2(2.0);
uniform vec3 lin_p = vec3(2.0, 1.1, 2.0);
uniform vec3 lin_d = vec3(1.0, 0.0, 0.0);
uniform float lin_f = 0.0;
uniform float noche = 0.0; // cuánto se ve sin ninguna luz, cerca de ella
uniform vec4 vent[4]; // eje (0 mira al sur, 1 al este), desde, hasta, cuánto
uniform vec4 vent_c[4]; // el cuarto al que entra: x0, z0, x1, z1
uniform float cada = 0.0; // en la bajada, cada cuántos metros se repite la ventana
uniform vec4 luz_p[8]; // dónde y hasta dónde
uniform vec4 luz_c[8]; // color, y si titila
uniform vec4 luz_r[8]; // el cuarto que alumbra
uniform vec4 cuerpos[3]; // los que hacen sombra: x, z, radio, alto
const vec2 TAMANIO = vec2(21.0, 10.0);
// De dónde viene la luz de la luna: entra derecho por cada ventana, hacia adentro del cuarto (Cris, 2026-12-30). Para el lado que mira la cámara, una sola dirección para todas la hacía caer como una cortina pegada a la pared.
const vec3 LUNA_H = vec3(-0.09, 0.405, -0.910); // las ventanas de la pared del fondo
const vec3 LUNA_V = vec3(-0.910, 0.405, -0.09); // las de la pared de la izquierda
const vec3 C_LUNA = vec3(0.42, 0.56, 1.0);
const vec3 C_LIN = vec3(1.0, 0.86, 0.62);
float lejos_(float a) { vec2 t = texture(alcance, vec2(fract(a), 0.5)).rg; return (t.r * 65280.0 + t.g * 255.0) / 65535.0 * 24.0; }
// 1 si Josefa puede ver ese punto del plano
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
// r: cuánto se ladea la superficie respecto de n, por el relieve; b: el brillo; o: hacia dónde está la cámara. Con r y b en cero da lo mismo que sin relieve.
float ladea(vec3 r, vec3 d) { return clamp(1.0 + 1.5 * dot(r, d), 0.35, 1.9); }
float brilla(vec3 n, vec3 d, vec3 o) { return pow(max(0.0, dot(n, normalize(d + o))), 26.0); }
// La luz de la luna en un punto. da: de qué lado le da a lo que mira para n.
float luna_rel(vec3 p, bool muebles /* con el borde neto y las sombras; el aire va más suave */, vec3 n, vec3 r, float b_, vec3 o) {
	float m = 0.0;
	for (int i = 0; i < 4; i++) {
		vec4 v = vent[i]; if (v.w <= 0.0) continue; float k = en_cuarto(p.xz, vent_c[i] + (muebles ? vec4(0.0) : vec4(0.14, 0.14, -0.14, -0.14))); if (k <= 0.0) continue;
		bool h = v.x < 0.5; vec3 LUNA = h ? LUNA_H : LUNA_V; float t = h ? (vent_c[i].y - p.z) / LUNA.z : (vent_c[i].x - p.x) / LUNA.x; vec3 q = p + LUNA * t; if (cada > 0.0) q.y = mod(q.y, cada); float u = h ? q.x : q.z;
		float b = muebles ? 0.025 + 0.012 * t : 0.05 + 0.035 * t; float ancho = 0.0;
		if (!muebles) { float a = 0.45; ancho = k * 0.10 * smoothstep(v.y - a, v.y + a, u) * smoothstep(v.z + a, v.z - a, u) * smoothstep(0.9 - a, 0.9 + a, q.y) * smoothstep(2.15 + a, 2.15 - a, q.y); } // la niebla de alrededor también se aclara
		k *= smoothstep(v.y - b, v.y + b, u) * smoothstep(v.z + b, v.z - b, u) * smoothstep(0.9 - b, 0.9 + b, q.y) * smoothstep(2.15 + b, 2.15 - b, q.y);
		if (muebles) k *= smoothstep(0.02, 0.03 + b, abs(u - (v.y + v.z) * 0.5)) * smoothstep(0.01, 0.02 + b, abs(q.y - 1.57));
		else k = (k * (0.45 + 0.55 * smoothstep(0.0, 0.05 + 0.03 * t, abs(u - (v.y + v.z) * 0.5))) + ancho) * mix(1.25, 0.6, clamp(t / 5.2, 0.0, 1.0)); // el parante parte el haz en dos
		if (k <= 0.004) continue;
		for (int j = 0; j < 3; j++) k *= sombra_cuerpo(p, LUNA, t, cuerpos[j]);
		if (muebles) for (int j = 1; j <= 12; j++) { float s = float(j) * 0.19; if (s < t) k *= 1.0 - 0.9 * smoothstep(0.0, 0.08, alto_(p.xz + LUNA.xz * s) - p.y - LUNA.y * s - 0.02); }
		m += k * v.w * (muebles ? (0.25 + 0.75 * max(0.0, dot(n, LUNA))) * ladea(r, LUNA) + (b_ > 0.0 ? b_ * 0.9 * brilla(normalize(n + r), LUNA, o) : 0.0) : 1.0);
	}
	return m;
}
float luna_en(vec3 p, bool muebles, vec3 n) { return luna_rel(p, muebles, n, vec3(0.0), 0.0, vec3(0.0, 1.0, 0.0)); }
// La luz que le llega a un punto. n: para dónde mira; pared: las paredes no reciben la sombra de los muebles (no hay siluetas en las paredes)
vec3 luz_rel(vec3 p, vec3 n, vec3 r, float b, vec3 o_, float pared, float moja) {
	vec2 q = p.xz + n.xz * 0.12; float v = ve(q); vec3 s = vec3(0.0);
	if (v > 0.003) {
		float cerca = length(q - ojo);
		s += vec3(0.50, 0.60, 1.0) * noche * (0.35 + 0.65 * max(0.0, n.y) + 0.25 * max(0.0, n.x)) * (0.18 + 0.82 * exp(-cerca * cerca * 0.16));
		if (lin_f > 0.001) {
			float l; vec3 h; float c = cono(p, 0.075, l, h) * (0.5 + 0.5 * max(0.0, dot(n, -h)));
			if (c > 0.003) {
				float o = 1.0; vec3 a = p + n * 0.05;
				if (pared < 0.5) for (int i = 1; i <= 14; i++) { float t = float(i) / 15.0; t *= t; vec3 w = mix(a, lin_p, t); o = min(o, 1.0 - 0.94 * smoothstep(0.0, 0.10, alto_(w.xz) - w.y - 0.03)); }
				if (p.y < 0.5) for (int j = 1; j < 3; j++) o *= 0.1 + 0.9 * sombra_cuerpo(p, -h, l, cuerpos[j]);
				s += C_LIN * c * o * lin_f * (4.6 * ladea(r, -h) + moja * 1.4 + (b > 0.0 ? b * 3.0 * brilla(normalize(n + r), -h, o_) : 0.0));
			}
		}
		s += C_LUNA * luna_rel(p + n * 0.03, true, n, r, b, o_) * 2.6;
		for (int i = 0; i < 8; i++) {
			if (luz_p[i].w <= 0.0) continue; vec3 d = luz_p[i].xyz - p; float l = length(d); if (l > luz_p[i].w) continue;
			float k = 1.0 - l / luz_p[i].w; s += luz_c[i].rgb * k * k * (0.45 + 0.55 * max(0.0, dot(n, d / max(l, 0.01)))) * en_cuarto(q, luz_r[i]) * ladea(r, d / max(l, 0.01));
		}
		s *= v;
	}
	return s;
}
vec3 luz(vec3 p, vec3 n, float pared, float moja) { return luz_rel(p, n, vec3(0.0), 0.0, vec3(0.0, 1.0, 0.0), pared, moja); }
