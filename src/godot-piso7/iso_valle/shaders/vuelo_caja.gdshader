shader_type spatial;
render_mode specular_disabled;
// Las casas y los edificios de más lejos (herramientas/vuelo_lejos.py): una caja por casa. El color es el del frente; en INSTANCE_CUSTOM, el del techo y el alto.
uniform float noche = 1.0;
varying flat vec3 pared; varying flat vec3 techo; varying flat float alto; varying flat float cual;
varying vec3 uv; // a lo ancho y para arriba, en metros; z: 1 en el techo
#include "luz.gdshaderinc"
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() {
	pared = COLOR.rgb; cual = COLOR.a; techo = INSTANCE_CUSTOM.rgb; alto = INSTANCE_CUSTOM.a;
	float w = length(MODEL_MATRIX[0].xyz), l = length(MODEL_MATRIX[2].xyz);
	uv = abs(NORMAL.y) > 0.5 ? vec3(VERTEX.x * w, VERTEX.z * l, 1.0) : vec3(abs(NORMAL.z) > 0.5 ? (VERTEX.x + 0.5) * w : (VERTEX.z + 0.5) * l, VERTEX.y * alto, 0.0);
}
void fragment() {
	vec3 c = pared;
	float d = -VERTEX.z;
	if (uv.z > 0.5) { c = techo * (0.86 + 0.24 * floor(azar(floor(uv.xy * 0.5) + cual) * 3.0) / 2.0); }
	else {
		float paso = alto > 14.0 ? 2.9 : 3.3; vec2 k = floor(uv.xy / vec2(paso, 3.0)), f = mod(uv.xy, vec2(paso, 3.0)); float a = azar(k + floor(cual * 90.0));
		bool balcon = alto > 14.0 && cual > 0.45;
		if (uv.y < alto - 0.9 && a < 0.84 && f.x > 0.8 && f.x < paso - 0.7 && f.y > 0.9 && f.y < 2.3) {
			c = mix(vec3(0.045, 0.06, 0.085), vec3(0.14, 0.18, 0.24), step(0.6, a)) ;
			if (a > 0.79) EMISSION = vec3(0.9, 0.52, 0.2) * noche * 0.9;
		} else if (balcon && f.y < 0.7) c *= f.y < 0.18 ? 0.6 : 1.12;
		if (uv.y > alto - 0.45) c *= 1.12; // el borde de la azotea
		c *= 0.82 + 0.18 * smoothstep(0.0, 1.0, uv.y);
	}
	ALBEDO = c * 0.72;
	ROUGHNESS = 1.0;
}
