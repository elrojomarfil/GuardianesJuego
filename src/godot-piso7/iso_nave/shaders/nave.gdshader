shader_type spatial;
render_mode unshaded, cull_disabled;
// La nave, de noche: la luna de un lado, sus propias luces y las ventanas, que respiran.
uniform float detalle = 0.0; // de cerca: paneles, óxido, ventanitas y la gente parada en el ventanal
varying vec3 nor; varying vec3 lugar;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { nor = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); lugar = VERTEX; }
void fragment() {
	vec3 n = normalize(nor); vec3 c = COLOR.rgb;
	float luna = clamp(dot(n, normalize(vec3(-0.55, 0.70, 0.45))), 0.0, 1.0), panza = clamp(-n.y * 0.6 + 0.4, 0.0, 1.0);
	c = c * (vec3(0.20, 0.24, 0.42) + vec3(0.9, 1.05, 1.5) * luna * 1.2 + vec3(1.0, 0.45, 0.16) * panza * 0.65);
	bool luz = abs(COLOR.a - 0.5) < 0.1; bool gente = detalle > 0.0 && lugar.z > 20.0 && length(vec2(max(0.0, abs(lugar.x - 37.84) - 6.0), lugar.y - 7.7)) < 5.5; luz = luz || gente; vec2 u = vec2(lugar.x, lugar.y + abs(lugar.z) * 0.45);
	if (detalle > 0.0 && !luz) {
		float fila = floor(u.y / 4.3), ancho = 9.0 + 13.0 * azar(vec2(fila, 9.0)); vec2 q = vec2(u.x / ancho + azar(vec2(fila, 3.0)), u.y / 4.3); vec2 k = vec2(floor(q.x), fila), r = fract(q); float a = azar(k);
		c *= 0.80 + 0.34 * a; c = mix(c, c * vec3(1.05, 0.66, 0.46), step(0.72, azar(k + 7.0)) * 0.6); c *= 1.0 - 0.38 * max(step(r.x * ancho, 0.5), step(r.y * 4.3, 0.5) * step(0.35, azar(k + 5.0))); // las juntas
		vec2 m = floor(vec2(u.x / 1.7, u.y / 0.9)); c *= 1.0 - 0.24 * step(0.84, azar(m + 4.0)) + 0.16 * step(azar(m + 6.0), 0.10); // cajas y tapas
		vec2 w = floor(vec2(u.x / 0.55, u.y / 0.55)); if (azar(w + 11.0) > 0.988 && azar(k + 2.0) > 0.35) c = vec3(1.0, 0.66, 0.30) * 0.95;
		c = mix(c, vec3(0.055, 0.050, 0.105), 0.32 * detalle); c += vec3(0.20, 0.085, 0.03) * smoothstep(-12.0, -30.0, lugar.y) * 0.5; // el aire, y lo que sube de la nieve
	}
	if (luz) c = vec3(1.0, 0.62, 0.26) * (1.05 + 0.25 * sin(TIME * 1.1 + lugar.x * 0.05));
	if (gente) { // los pisos del ventanal y los que están parados
		float p = (lugar.y - 2.1) / 2.8, h = fract(p), x = floor(lugar.x / 0.55); if (h < 0.16 || h < 0.40 + 0.18 * azar(vec2(x, floor(p))) && azar(vec2(x, floor(p) + 5.0)) > 0.22) c = vec3(0.05, 0.025, 0.02);
	}
	ALBEDO = c;
}
