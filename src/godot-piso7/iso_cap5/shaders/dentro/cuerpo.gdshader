shader_type spatial;
render_mode unshaded;
// Los que se mueven: el color va en los vértices. Si Tomero no los ve, no están.
#include "luz.gdshaderinc"
instance uniform float golpe = 0.0;
instance uniform vec4 tinte = vec4(1.0);
instance uniform float propio = 0.0; // Tomero: siempre se la distingue
instance uniform float ojos = 1.0; // lo verde del Conglomerado, que brilla en lo oscuro
instance uniform float desde_z = -99.0; // lo que está más atrás no se ve: el que sale de un cajón todavía tiene medio cuerpo adentro de la pared
varying vec3 pos;
varying vec3 nor;
void vertex() { nor = normalize(mat3(MODEL_MATRIX) * NORMAL); pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (pos.z < desde_z) discard;
	vec2 centro = MODEL_MATRIX[3].xz; float v = max(ve(pos.xz), ve(centro));
	if (propio < 0.5 && v < 0.35) discard;
	vec3 col = pow(COLOR.rgb * tinte.rgb, vec3(1.0 / 2.2)); // el color llega oscurecido una vez de más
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
			l = l * 1.8 + vec3(0.20, 0.215, 0.29) * min(noche * 1.9, 1.0) * (0.55 + 0.45 * n.y); l *= v; l += vec3(0.30, 0.42, 0.75) * 0.05 * pow(1.0 - abs(dot(n, normalize(VIEW * mat3(VIEW_MATRIX)))), 2.0) * v * noche * 4.0; if (verde > 0.5) l = max(l, vec3(1.15) * ojos * v); }
		ALBEDO = (l + golpe * 0.5) * 0.5;
	}
}
