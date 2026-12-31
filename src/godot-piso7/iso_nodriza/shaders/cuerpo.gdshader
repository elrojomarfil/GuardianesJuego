shader_type spatial;
render_mode unshaded;
// Los que se mueven: el color va en los vértices. Si Tomero no los ve, no están.
#include "luz.gdshaderinc"
instance uniform float golpe = 0.0;
instance uniform vec4 tinte = vec4(1.0);
instance uniform float propio = 0.0; // Tomero: siempre se la distingue
instance uniform float ojos = 1.0; // cuánto prende lo que tiene luz propia (el ojo del dron)
instance uniform vec4 luz_ojos = vec4(1.0, 0.62, 0.24, 1.0); // ámbar, o rojo cuando va a tirar
instance uniform float tubo = 0.0; // los de los tubos: la membrana los cubre del cuello para abajo
instance uniform float mojado = 0.0;
instance uniform float deshace = 0.0; // las copias de Tomero: les faltan pedacitos
varying vec3 pos;
varying vec3 nor;
void vertex() { nor = normalize(mat3(MODEL_MATRIX) * NORMAL); pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 centro = MODEL_MATRIX[3].xz; float v = max(ve(pos.xz), ve(centro));
	if (propio < 0.5 && v < 0.35) discard;
	if (deshace > 0.0) { vec3 q = floor((pos - MODEL_MATRIX[3].xyz) * 12.0); if (fract(sin(dot(q, vec3(12.9898, 78.233, 37.719)) + floor(TIME * 7.0)) * 43758.5453) < deshace) discard; }
	vec3 col = pow(COLOR.rgb * tinte.rgb, vec3(1.0 / 2.2)); // el color llega oscurecido una vez de más
	vec3 n = normalize(nor); float prende = step(COLOR.a, 0.75); if (prende > 0.5) col = luz_ojos.rgb;
	if (tubo > 0.5) col = mix(vec3(0.60, 0.70, 0.72) * (0.82 + 0.18 * step(0.5, fract(pos.y * 6.0))), col, step(1.36, pos.y - MODEL_MATRIX[3].y));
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
			l = l * 1.8 + vec3(0.20, 0.215, 0.29) * min(noche * 1.9, 1.0) * (0.55 + 0.45 * n.y); l *= v; l += vec3(0.30, 0.42, 0.75) * 0.05 * pow(1.0 - abs(dot(n, normalize(VIEW * mat3(VIEW_MATRIX)))), 2.0) * v * noche * 4.0; }
		if (tubo > 0.5) l = max(l, vec3(0.75, 1.0, 1.1) * v);
		if (prende > 0.5) l = max(l, vec3(1.9) * ojos * max(v, 0.2)); l += vec3(0.5, 0.75, 0.9) * mojado * pow(max(0.0, n.y), 6.0) * 0.5;
		ALBEDO = (l + golpe * 0.5) * 0.5;
	}
}
