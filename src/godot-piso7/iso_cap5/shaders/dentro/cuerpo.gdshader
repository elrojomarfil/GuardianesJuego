shader_type spatial;
render_mode unshaded;
// Los que se mueven: el color va en los vértices. Si Tomero no los ve, no están.
#include "luz.gdshaderinc"
instance uniform float golpe = 0.0;
instance uniform vec4 tinte = vec4(1.0);
instance uniform float propio = 0.0; // Tomero: siempre se la distingue
instance uniform float ojos = 1.0; // lo verde de los poseídos, que brilla en lo oscuro
instance uniform float brasa = 0.0; // el pecho del Forense: luz propia
instance uniform float desde_z = -99.0; // lo que está más atrás no se ve: el que sale de un cajón todavía tiene medio cuerpo adentro de la pared
varying vec3 pos;
varying vec3 pv; // dónde estaba el punto con el cuerpo quieto (en UV y UV2): solo lo trae el Forense
varying flat float que; // 1 piel, 2 tela
varying vec3 nor;
float azar(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float ruido(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(azar(i), azar(i + vec3(1, 0, 0)), f.x), mix(azar(i + vec3(0, 1, 0)), azar(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(azar(i + vec3(0, 0, 1)), azar(i + vec3(1, 0, 1)), f.x), mix(azar(i + vec3(0, 1, 1)), azar(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float linea(float n, float ancho) { return 1.0 - smoothstep(0.0, ancho, abs(n - 0.5)); }
// La misma piel que El Titiritero: manchas, arrugas, venas, llagas y poros.
vec3 piel(vec3 c) {
	vec3 q = pv + 0.16 * vec3(ruido(pv * 3.1), ruido(pv * 3.1 + 7.0), ruido(pv * 3.1 + 13.0)); float l = dot(c, vec3(0.35, 0.45, 0.20)); float rojo = smoothstep(0.24, 0.40, c.r - c.g);
	float arruga = max(linea(ruido(q * vec3(4.0, 4.0, 10.0)), 0.11), 0.8 * linea(ruido(q * vec3(9.0, 9.0, 4.0) + 5.0), 0.09)); float vena = linea(ruido(q * 2.6 + 21.0), 0.04); float poro = azar(floor(pv * 24.0));
	float llaga = max(rojo, smoothstep(0.62, 0.69, ruido(q * 2.3 + 40.0) * 0.7 + ruido(q * 7.0 + 9.0) * 0.3)); vec3 cuero = mix(vec3(0.50, 0.28, 0.26), vec3(0.96, 0.70, 0.56), smoothstep(0.3, 0.7, ruido(q * 1.9 + 3.0) * 0.65 + ruido(q * 5.0) * 0.35)) * (0.50 + 1.15 * l);
	vec3 t = mix(mix(c, cuero, 0.8), mix(vec3(0.24, 0.05, 0.05), vec3(0.56, 0.17, 0.13), ruido(q * 11.0)), llaga); t = mix(t, vec3(0.25, 0.12, 0.20), vena * 0.7 * (1.0 - llaga)); return t * (1.0 - 0.5 * arruga) * (0.88 + 0.24 * poro);
}
vec3 tela(vec3 c) { float h = ruido(vec3(pv.x * 2.0, pv.y * 2.0, pv.z * 1.1) * 3.0 + 4.0); return c * (0.66 + 0.5 * h) * (1.0 - 0.30 * linea(ruido(pv * vec3(7.0, 7.0, 1.3)), 0.10)) * (0.94 + 0.12 * azar(floor(pv * 26.0))); }
void vertex() { pv = vec3(UV.x, UV2.x, UV.y); que = floor(UV2.y + 0.5); nor = normalize(mat3(MODEL_MATRIX) * NORMAL); pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (pos.z < desde_z) discard;
	vec2 centro = MODEL_MATRIX[3].xz; float v = max(ve(pos.xz), ve(centro));
	if (propio < 0.5 && v < 0.35) discard;
	vec3 col = pow(COLOR.rgb * tinte.rgb, vec3(1.0 / 2.2)); // el color llega oscurecido una vez de más
	if (que > 1.5) col = tela(col); else if (que > 0.5) col = piel(col);
	vec3 n = normalize(nor); float verde = step(0.42, col.g - max(col.r, col.b) * 0.72) * step(0.55, col.g);
	if ((CAMERA_VISIBLE_LAYERS & 2u) == 0u) {
		float arriba = n.y * 0.5 + 0.5; float lado = dot(n, normalize(vec3(0.75, 0.0, 0.35)));
		ALBEDO = col * 0.8 * (0.62 + 0.42 * arriba + 0.10 * lado) + golpe * 0.4;
	} else {
		vec3 l = luz(pos, n, 0.0, 0.0);
		if (propio > 0.5) l = l * 1.7 + vec3(0.24, 0.25, 0.33) * (0.55 + 0.45 * n.y) + C_LIN * 0.55 * lin_f * max(0.0, dot(n, normalize(vec3(lin_d.x, 0.2, lin_d.z))));
		else {
			// de cerca el haz le pasa por arriba: se lo alumbra igual si está para el lado de la linterna, y pegado a ella siempre se lo distingue
			vec2 q = centro - ojo; float lq = length(q); float haz = smoothstep(0.62, 0.92, dot(q / max(lq, 0.01), normalize(lin_d.xz + vec2(0.0001))));
			l += C_LIN * lin_f * (haz * smoothstep(3.6, 1.2, lq) * 0.75 + 0.22 * smoothstep(1.4, 0.7, lq)) * (0.5 + 0.5 * max(0.0, dot(n, normalize(vec3(-q.x, 0.6, -q.y)))));
			l = l * 1.8 + vec3(0.20, 0.215, 0.29) * min(noche * 1.9, 1.0) * (0.55 + 0.45 * n.y); l *= v; l += vec3(0.30, 0.42, 0.75) * 0.05 * pow(1.0 - abs(dot(n, normalize(VIEW * mat3(VIEW_MATRIX)))), 2.0) * v * noche * 4.0; if (verde > 0.5) l = max(l, vec3(1.15) * ojos * v); l = max(l, vec3(1.9) * brasa * v); }
		ALBEDO = (l + golpe * 0.5) * 0.5;
	}
}
