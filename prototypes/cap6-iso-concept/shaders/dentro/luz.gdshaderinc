// PROTOTYPE - NOT FOR PRODUCTION
// Toda la luz del piso, con cuentas propias: lo que Josefa ve, la linterna, la luna por las ventanas y las luces chicas. La usan las cosas, los cuerpos y el aire.
uniform sampler2D alcance : filter_nearest, repeat_disable; // hasta dónde llega la vista de Josefa para cada lado
uniform sampler2D planta : filter_linear, repeat_disable; // r: distancia a las paredes (2 m); g: alto de los muebles (2,6 m); b: distancia a todo (1 m)
uniform sampler2D memoria : filter_linear, repeat_disable; // por dónde ya pasó la vista
uniform vec2 ojo = vec2(2.0);
uniform vec3 lin_p = vec3(2.0, 1.1, 2.0);
uniform vec3 lin_d = vec3(1.0, 0.0, 0.0);
uniform float lin_f = 0.0;
uniform float noche = 0.0; // cuánto se ve sin ninguna luz, cerca de él
uniform vec4 vent[5]; // eje (0 mira al sur, 1 al este), desde, hasta, cuánto
uniform vec4 vent_c[5]; // el cuarto al que entra: x0, z0, x1, z1
uniform vec4 luz_p[8]; // dónde y hasta dónde
uniform vec4 luz_c[8]; // color, y si titila
uniform vec4 luz_r[8]; // el cuarto que alumbra
uniform vec4 cuerpos[3]; // los que hacen sombra: x, z, radio, alto
const vec2 TAMANIO = vec2(68.0, 32.0);
uniform vec3 LUNA = vec3(0.90, 0.40, -0.17); // hacia dónde está el sol (o la luna): entra por las ventanas del frente
uniform vec3 C_LUNA = vec3(0.42, 0.56, 1.0);
uniform vec3 dia = vec3(0.0); // la claridad pareja del momento: de la tarde a la noche
uniform vec2 vent_h[5]; // de qué alto a qué alto va cada ventana
const vec3 C_LIN = vec3(1.0, 0.86, 0.62);
float lejos_(float a) { vec2 t = texture(alcance, vec2(fract(a), 0.5)).rg; return (t.r * 65280.0 + t.g * 255.0) / 65535.0 * 48.0; }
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
float luna_en(vec3 p, bool muebles /* con el borde neto y las sombras; el aire va más suave */) {
	float m = 0.0;
	for (int i = 0; i < 5; i++) {
		vec4 v = vent[i]; if (v.w <= 0.0) continue; float k = en_cuarto(p.xz, vent_c[i] + (muebles ? vec4(0.0) : vec4(0.14, 0.14, -0.14, -0.14))); if (k <= 0.0) continue;
		bool h = v.x < 0.5; float t = h ? (vent_c[i].y - p.z) / LUNA.z : ((LUNA.x < 0.0 ? vent_c[i].x : vent_c[i].z) - p.x) / LUNA.x; vec3 q = p + LUNA * t; float u = h ? q.x : q.z;
		float b = (muebles ? 0.025 : 0.085) + 0.006 * t; k *= smoothstep(v.y - b, v.y + b, u) * smoothstep(v.z + b, v.z - b, u) * smoothstep(vent_h[i].x - b, vent_h[i].x + b, q.y) * smoothstep(vent_h[i].y + b, vent_h[i].y - b, q.y);
		if (muebles) k *= smoothstep(0.02, 0.03 + b, abs(u - (v.y + v.z) * 0.5)) * smoothstep(0.01, 0.02 + b, abs(q.y - (vent_h[i].x + vent_h[i].y) * 0.5));
		if (k <= 0.004) continue;
		for (int j = 0; j < 3; j++) k *= sombra_cuerpo(p, LUNA, t, cuerpos[j]);
		if (muebles) for (int j = 1; j <= 8; j++) { float s = float(j) * 0.3; if (s < t) k *= 1.0 - 0.9 * smoothstep(0.0, 0.08, alto_(p.xz + LUNA.xz * s) - p.y - LUNA.y * s - 0.02); }
		m += k * v.w;
	}
	return m;
}
// La luz que le llega a un punto. n: para dónde mira; pared: las paredes no reciben la sombra de los muebles (no hay siluetas en las paredes)
vec3 luz(vec3 p, vec3 n, float pared, float moja) {
	vec2 q = p.xz + n.xz * 0.12; float v = ve(q); vec3 s = vec3(0.0);
	if (v > 0.003) {
		float cerca = length(q - ojo);
		s += vec3(0.50, 0.60, 1.0) * noche * (0.35 + 0.65 * max(0.0, n.y) + 0.25 * max(0.0, n.x)) * (0.18 + 0.82 * exp(-cerca * cerca * 0.16));
		s += dia * (0.62 + 0.38 * max(0.0, n.y) + 0.22 * max(0.0, n.x));
		if (lin_f > 0.001) {
			float l; vec3 h; float c = cono(p, 0.075, l, h) * (0.5 + 0.5 * max(0.0, dot(n, -h)));
			if (c > 0.003) {
				float o = 1.0; vec3 a = p + n * 0.05;
				if (pared < 0.5) for (int i = 1; i <= 14; i++) { float t = float(i) / 15.0; t *= t; vec3 w = mix(a, lin_p, t); o = min(o, 1.0 - 0.94 * smoothstep(0.0, 0.10, alto_(w.xz) - w.y - 0.03)); }
				if (p.y < 0.5) for (int j = 1; j < 3; j++) o *= 0.1 + 0.9 * sombra_cuerpo(p, -h, l, cuerpos[j]);
				s += C_LIN * c * o * lin_f * (4.6 + moja * 1.4);
			}
		}
		s += C_LUNA * luna_en(p + n * 0.03, true) * (0.25 + 0.75 * max(0.0, dot(n, LUNA))) * 2.3;
		for (int i = 0; i < 8; i++) {
			if (luz_p[i].w <= 0.0) continue; vec3 d = luz_p[i].xyz - p; float l = length(d); if (l > luz_p[i].w) continue;
			float k = 1.0 - l / luz_p[i].w; s += luz_c[i].rgb * k * k * (0.45 + 0.55 * max(0.0, dot(n, d / max(l, 0.01)))) * en_cuarto(q, luz_r[i]);
		}
		s *= v;
	}
	return s;
}
