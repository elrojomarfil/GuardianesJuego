shader_type spatial;
render_mode specular_disabled, cull_disabled;
// La carne del Ente: el color va en los vértices, y el alfa dice cuánta luz propia tiene (0 es piel; el ojo y las bolsas brillan).
// La textura de la piel se calcula acá, pegada al modelo: arrugas que dan la vuelta, venas, llagas, costras y poros, a la escala de un píxel del juego.
uniform float golpe = 0.0;
uniform float textura : hint_range(0.0, 1.0) = 1.0; // 0 es la piel lisa de antes
varying vec3 pv;
uniform float paso = 0.0; // y a qué distancia van uno del otro
uniform float tramos = 1.0; // en cuántos pedazos se parte un tentáculo
#include "luz.gdshaderinc"
float azar(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float ruido(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(azar(i), azar(i + vec3(1, 0, 0)), f.x), mix(azar(i + vec3(0, 1, 0)), azar(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(azar(i + vec3(0, 0, 1)), azar(i + vec3(1, 0, 1)), f.x), mix(azar(i + vec3(0, 1, 1)), azar(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float linea(float n, float ancho) { return 1.0 - smoothstep(0.0, ancho, abs(n - 0.5)); } // una raya fina donde el ruido cruza la mitad
void vertex() {
	float id = float(INSTANCE_ID); float miembro = floor(id / tramos); float i = id - miembro * tramos;
	vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	if (tramos > 1.0) VERTEX.yz *= 1.0 + textura * (0.10 * sin(i * 1.9 + miembro) + 0.09 * sin(atan(VERTEX.z, VERTEX.y) * 3.0 + i * 1.1)); // que no sean anillos todos iguales
	pv = VERTEX * s; if (tramos > 1.0) pv = VERTEX * vec3(paso, vec2(mix(0.33, 0.12, pow(i / tramos, 0.8)))) + vec3(i * paso, miembro * 5.3, 0.0); // el dibujo sigue de un pedazo al otro, y no resbala cuando se estira
}
void fragment() {
	vec3 c = COLOR.rgb * 2.6;
	float bolsa = step(COLOR.r, COLOR.g) * step(0.08, COLOR.a);
	float piel = step(COLOR.a, 0.03) * textura;
	if (piel > 0.0) {
		vec3 q = pv + 0.16 * vec3(ruido(pv * 3.1), ruido(pv * 3.1 + 7.0), ruido(pv * 3.1 + 13.0));
		float mancha = ruido(q * 1.9 + 3.0) * 0.65 + ruido(q * 5.0) * 0.35;
		float arruga = max(linea(ruido(q * vec3(9.0, 3.2, 3.2)), 0.10), 0.8 * linea(ruido(q * vec3(4.0, 8.0, 8.0) + 5.0), 0.09));
		float vena = linea(ruido(q * 2.6 + 21.0), 0.035);
		float poro = azar(floor(pv * 24.0));
		float l = dot(c, vec3(0.35, 0.45, 0.20));
		vec3 cuero = mix(vec3(0.46, 0.24, 0.16), vec3(0.98, 0.66, 0.44), smoothstep(0.32, 0.68, mancha)) * (0.30 + 1.9 * l); // pálida y vieja
		float llaga = smoothstep(0.60, 0.68, ruido(q * 2.3 + 40.0) * 0.7 + ruido(q * 7.0 + 9.0) * 0.3);
		vec3 viva = mix(vec3(0.17, 0.03, 0.025), vec3(0.46, 0.13, 0.09), ruido(q * 11.0));
		vec3 t = mix(mix(c, cuero, 0.78), viva, llaga);
		t = mix(t, vec3(0.17, 0.05, 0.10), vena * 0.75 * (1.0 - llaga));
		t *= 1.0 - 0.58 * arruga * (1.0 - 0.5 * llaga);
		t *= 0.87 + 0.26 * poro; t += vec3(0.20, 0.16, 0.12) * step(0.97, poro); // poros, y algún brillo húmedo
		c = mix(c, t, piel);
	} else if (bolsa > 0.0 && textura > 0.0) {
		float v = linea(ruido(pv * 5.0 + 3.0), 0.07);
		vec3 t = c * vec3(1.0, 0.74, 0.42) * (0.60 + 0.75 * ruido(pv * 7.0));
		c = mix(c, mix(t, vec3(0.20, 0.05, 0.03), v * 0.8), textura);
	}
	c += vec3(0.016, 0.013, 0.018);
	float borde = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	ALBEDO = c * (1.0 - 0.45 * smoothstep(0.5, 0.95, borde));
	ROUGHNESS = 1.0;
	EMISSION = mix(COLOR.rgb, c * 0.4, bolsa * textura) * COLOR.a * (1.0 + 0.4 * sin(TIME * 3.0)) + vec3(0.25, 0.42, 0.28) * golpe;
}
