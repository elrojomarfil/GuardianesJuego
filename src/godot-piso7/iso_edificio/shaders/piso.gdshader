shader_type spatial;
render_mode unshaded;
// El lugar. La misma malla se dibuja dos veces: la cámara chica (capa 1) saca el color de cada píxel, y la de la luz (capa 2), a más resolución, saca cuánta luz le llega. final.gdshader las multiplica.
#include "luz.gdshaderinc"
uniform sampler2DArray capas : source_color, filter_nearest, repeat_enable;
uniform sampler2DArray relieves : filter_linear, repeat_enable; // para dónde se inclina cada tabla, junta o revoque (herramientas/relieve.py)
uniform float relieve = 0.0; // 0: todo liso
instance uniform float corta = 9.0; // hasta qué alto se ve: así se bajan las paredes que tapan
instance uniform float pared = 0.0;
instance uniform float moja = 0.0; // la baba: brilla solo cuando le da la linterna
uniform vec4 agua = vec4(-9.0); // el piso inundado: x0, z0, x1, z1
uniform float reloj = 0.0;
varying vec3 pos;
varying vec3 nor;
varying flat float capa;
varying flat float prende;
varying flat float tapa;
void vertex() {
	float y = VERTEX.y; if (UV2.y > corta - 0.03) VERTEX = vec3(0.0, -60.0, 0.0); else VERTEX.y = min(y, corta);
	nor = normalize(mat3(MODEL_MATRIX) * NORMAL); pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	capa = floor(UV2.x + 0.03); prende = max(0.0, UV2.x - capa); tapa = step(0.5, pared) * step(0.9, nor.y);
}
bool mojado() { return abs(pos.y) < 0.03 && nor.y > 0.5 && pos.x > agua.x && pos.x < agua.z && pos.z > agua.y && pos.z < agua.w; }
// el lomo de las ondas, de 0 a 1: olitas que se cruzan, y las que salen de donde cae el chorro
float onda(vec2 p) {
	float a = sin(p.x * 7.0 + reloj * 1.7 + sin(p.y * 3.1 + reloj * 0.6) * 1.4) + sin(p.y * 6.1 - reloj * 1.3 + sin(p.x * 2.7 - reloj * 0.5) * 1.6) + sin((p.x + p.y) * 4.3 + reloj * 1.1);
	float d = length(p - vec2(9.75, 6.8)); a += sin(d * 17.0 - reloj * 9.0) * 1.8 * exp(-d * 1.1);
	return clamp(a / 6.0 + 0.5, 0.0, 1.0);
}
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	if ((CAMERA_VISIBLE_LAYERS & 2u) == 0u) {
		bool m = mojado(); float o = m ? onda(floor(pos.xz * 26.0) / 26.0) : 0.0;
		vec3 c = texture(capas, vec3(UV + (m ? vec2(floor((o - 0.5) * 5.0) / 128.0) : vec2(0.0)), capa)).rgb; if (m) c = mix(c * vec3(0.42, 0.50, 0.56), vec3(0.16, 0.22, 0.26), 0.35);
		c *= nor.y > 0.6 ? 1.0 : abs(nor.x) > abs(nor.z) ? 0.80 : 0.92;
		if (capa < 0.5 || abs(capa - 19.0) < 0.5) { // los colores lisos: las capas 0 y 19
			 vec3 g = floor(pos * 26.0 + 0.01); c *= 0.94 + 0.12 * azar(g.xz + g.y * 7.3); }
		if (prende < 0.02 && abs(pos.y) < 0.03 && nor.y > 0.5) c *= 0.55 + 0.45 * smoothstep(0.0, 0.32, texture(planta, pos.xz / TAMANIO).b); // el rincón, más oscuro
		else if (pared > 0.5 && nor.y < 0.5) c *= 0.72 + 0.28 * smoothstep(0.0, 0.5, pos.y);
		ALBEDO = c;
	} else {
		vec3 l; float m = recuerda(pos.xz + nor.xz * 0.12);
		if (tapa > 0.5) l = vec3(0.10, 0.12, 0.19) * m * 1.6;
		else {
			vec3 r = vec3(0.0); float b = 0.0;
			if (relieve > 0.0 && tapa < 0.5) { // va suave, sin los cuadraditos del dibujo: la luz nunca se pixela
				vec3 px = dFdx(pos), py = dFdy(pos); vec2 ux = dFdx(UV), uy = dFdy(UV); float d = ux.x * uy.y - ux.y * uy.x;
				if (abs(d) > 1e-9) { vec3 q = texture(relieves, vec3(UV, capa)).rgb; vec3 T = normalize((px * uy.y - py * ux.y) * sign(d) + 1e-9), B = normalize((py * ux.x - px * uy.x) * sign(d) + 1e-9); r = -(T * (q.r - 0.502) + B * (q.g - 0.502)) * 2.0 * relieve; b = q.b * min(relieve, 1.0); }
			}
			l = luz_rel(pos, nor, r, b, INV_VIEW_MATRIX[2].xyz, pared, moja);
			l = max(l, vec3(0.010, 0.013, 0.024) * m); // lo que ya vio y ahora no ve: apenas, sin nada que se mueva
			if (mojado()) l *= 1.0 + 2.6 * smoothstep(0.62, 0.95, onda(pos.xz)); // el brillo del agua, solo donde le da una luz
			if (prende > 0.02) l = max(l, vec3(prende * 1.9) * (0.06 + 0.94 * ve(pos.xz + nor.xz * 0.12)));
		}
		ALBEDO = l * 0.5;
	}
}
