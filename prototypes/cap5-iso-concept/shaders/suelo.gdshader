// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode specular_disabled;
// El terreno. Los dibujos van alineados a la pantalla (la cámara no gira), así cada píxel del suelo es un píxel entero.
uniform sampler2D mapa : filter_linear, repeat_disable; // tierra, pasto alto, humedad, rincones
uniform sampler2D pasto : source_color, filter_nearest, repeat_enable;
uniform sampler2D tierra : source_color, filter_nearest, repeat_enable;
uniform sampler2D barro : source_color, filter_nearest, repeat_enable;
uniform sampler2D ruido : filter_nearest, repeat_enable;
uniform vec4 marco = vec4(0.0, 0.0, 1.0, 1.0);
uniform float ppm = 26.0;
uniform float franja = 0.0; // el corte del pasto de la cancha: una franja clara y una oscura
uniform vec3 der = vec3(1, 0, 0);
uniform vec3 arr = vec3(0, 1, 0);
uniform sampler2D huellas : filter_nearest, repeat_enable;
uniform float reloj = 0.0;
#include "viento.gdshaderinc"
varying vec3 mundo;
#include "luz.gdshaderinc"
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = floor(vec2(dot(mundo, der), -dot(mundo, arr)) * ppm + 0.01);
	vec4 m = texture(mapa, (mundo.xz - marco.xy) / marco.zw);
	float n = texture(ruido, p / 256.0).r - 0.5;
	float n2 = texture(ruido, floor(p / 3.0) / 256.0 + 0.37).r - 0.5;
	float f_ = racha(mundo.xz + vec2(n2, n) * 3.0, reloj); // el pasto corto también se peina con la ráfaga
	float peina = floor(f_ * 2.4 + sin(reloj * 5.2 - dot(mundo.xz, VIENTO) * 1.7 + n2 * 5.0) * (0.35 + 0.9 * f_) + 0.5);
	vec3 v = texture(pasto, (p - vec2(peina, 0.0)) / 256.0).rgb * (0.88 + 0.32 * f_ * (0.75 + n));
	vec3 t = texture(tierra, p / 256.0).rgb;
	vec3 b = texture(barro, p / 128.0).rgb;
	float manchas = texture(ruido, mundo.xz / 97.0).r;
	v = mix(v, v * vec3(1.28, 1.08, 0.72), smoothstep(0.35, 0.7, manchas + n2 * 0.3) * 0.75); // pasto que se está secando
	v *= 1.0 + franja * (step(0.5, fract(mundo.x / 11.0 + 0.25)) - 0.5);
	v *= mix(1.0, 0.72, m.g); // abajo del pasto alto hay sombra
	float k = m.r + n * 0.55 + n2 * 0.5;
	vec3 c = k > 0.5 ? t : v;
	if (k > 0.5 && k < 0.60) c = t * 0.74; // el borde, más hundido
	if (k <= 0.5 && k > 0.43) c = v * 1.1;
	float h = m.b + n * 0.35 + n2 * 0.3;
	c = mix(c, b, h > 0.62 ? 1.0 : h > 0.45 ? 0.5 : 0.0);
	float pisado = 1.0 - smoothstep(20.0, 70.0, reloj - texture(huellas, mundo.xz / 64.0 + vec2(n, n2) * 0.008).r); // la senda que va quedando
	c *= 1.0 - pisado * (k > 0.5 ? 0.13 * step(0.02, n) : 0.10);
	float ao = mix(0.42, 1.0, smoothstep(0.15, 0.95, m.a));
	ALBEDO = c * ao;
	ROUGHNESS = 1.0;
}
