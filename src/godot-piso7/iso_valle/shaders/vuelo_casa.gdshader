shader_type spatial;
render_mode specular_disabled, cull_disabled;
// Las casas y los autos vistos desde el avión: el color va en los vértices; con alfa 1, las paredes llevan puertas y ventanas; con 0, es un techo.
uniform sampler2D ruido : filter_nearest, repeat_enable;
uniform float noche = 1.0;
varying vec3 normal; // hacia afuera: sin esto, a las caras dadas vuelta (los techos) no les pegaba el sol
#include "luz.gdshaderinc"
void vertex() { normal = (MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; }
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2)) * 0.62;
	float n = texture(ruido, floor(UV * 6.0) / 256.0).r;
	c *= 0.86 + 0.26 * floor(n * 4.0) / 3.0;
	if (COLOR.a > 0.8) {
		vec2 k = vec2(floor(UV.x / 3.1), floor(UV.y / 3.0)), f = vec2(fract(UV.x / 3.1) * 3.1, mod(UV.y, 3.0));
		float a = azar(k + floor(COLOR.rg * 50.0));
		bool puerta = k.y < 0.5 && a < 0.28;
		if ((puerta && f.x > 1.0 && f.x < 2.0 && f.y < 2.1) || (!puerta && a < 0.8 && f.x > 0.9 && f.x < 2.2 && f.y > 1.0 && f.y < 2.2)) {
			c = puerta ? vec3(0.09, 0.055, 0.035) : vec3(0.035, 0.045, 0.065);
			if (a > 0.76) EMISSION = vec3(0.9, 0.52, 0.2) * noche * 0.7; // en alguna queda una luz
		}
		c *= 0.8 + 0.2 * smoothstep(0.0, 0.7, UV.y);
	} else if (COLOR.a < 0.2) {
		if (COLOR.r > COLOR.b * 1.4) c *= mod(floor(UV.x * 3.0), 2.0) < 0.5 ? 1.0 : 0.8; // tejas
		else if (COLOR.a > 0.05) { c *= mod(floor(UV.x * 1.4), 2.0) < 0.5 ? 1.0 : 0.86; if (mod(floor(UV.x * 0.16), 3.0) < 0.5 && fract(UV.y / 9.0) < 0.5) c *= 1.35; } // el galpón: chapa acanalada, con sus tragaluces
		else if (texture(ruido, floor(UV * 0.7) / 256.0 + 0.4).r > 0.68) c *= 0.78;
	}
	NORMAL = normalize(normal);
	ALBEDO = c * 1.35;
	ROUGHNESS = 1.0;
}
