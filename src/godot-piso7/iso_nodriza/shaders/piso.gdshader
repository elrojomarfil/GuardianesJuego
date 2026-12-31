shader_type spatial;
render_mode unshaded;
// El lugar. La misma malla se dibuja dos veces: la cámara chica (capa 1) saca el color de cada píxel, y la de la luz (capa 2), a más resolución, saca cuánta luz le llega. final.gdshader las multiplica.
#include "luz.gdshaderinc"
uniform sampler2DArray capas : source_color, filter_nearest, repeat_enable;
instance uniform float corta = 9.0; // hasta qué alto se ve: así se bajan las paredes que tapan
instance uniform float pared = 0.0;
instance uniform float moja = 0.0;
instance uniform float vive = -1.0; // cuánto prende lo suyo; menos de cero: lo ámbar sigue al corte de la nave y lo celeste no
instance uniform float golpe = 0.0;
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
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	if ((CAMERA_VISIBLE_LAYERS & 2u) == 0u) {
		vec3 c = texture(capas, vec3(UV, capa)).rgb;
		c *= nor.y > 0.6 ? 1.0 : abs(nor.x) > abs(nor.z) ? 0.80 : 0.92;
		if (capa < 0.5) { vec3 g = floor(pos * 26.0 + 0.01); c *= 0.94 + 0.12 * azar(g.xz + g.y * 7.3); }
		if (prende < 0.02 && pos.y < 0.03 && nor.y > 0.5) c *= 0.55 + 0.45 * smoothstep(0.0, 0.32, texture(planta, pos.xz / TAMANIO).b); // el rincón, más oscuro
		else if (pared > 0.5 && nor.y < 0.5) c *= 0.72 + 0.28 * smoothstep(0.0, 0.5, pos.y);
		ALBEDO = c + golpe * 0.4;
	} else {
		vec3 l; float m = recuerda(pos.xz + nor.xz * 0.12);
		if (tapa > 0.5) l = vec3(0.10, 0.12, 0.19) * m * 1.6;
		else {
			l = luz(pos, nor, pared, moja);
			l = max(l, vec3(0.010, 0.013, 0.024) * m); // lo que ya vio y ahora no ve: apenas, sin nada que se mueva
			if (prende > 0.02) { vec3 c = texture(capas, vec3(UV, capa)).rgb; float k = vive >= 0.0 ? vive : c.r > c.b ? corte : 1.0; l = max(l, vec3(prende * 2.0 * k) * (0.06 + 0.94 * ve(pos.xz + nor.xz * 0.12))); }
			l += golpe * 0.6;
		}
		ALBEDO = l * 0.5;
	}
}
