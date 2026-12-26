shader_type spatial;
// El televisor de la casa de electrodomésticos: el mismo negocio visto desde atrás, con Tomero de espaldas, y el que se le va acercando.
// Un píxel del vidrio es uno del juego: se ven 36 x 28 del dibujo de 46 x 36. Los dibujos salen de herramientas/preparar_cap5.py.
render_mode unshaded, cull_disabled;
#include "luz.gdshaderinc"
uniform sampler2D uDibujos : filter_nearest, repeat_disable;
uniform float uX = 23.0; // dónde está él, en píxeles del vidrio
uniform float uPaso = 0.0; // 0 parado, 1 y 2 caminando
uniform float uCuero = 0.0;
uniform float uCerca = 0.0; // el otro: 0 no está, 1 lo tiene atrás
uniform float uNieve = 0.0;
uniform float uPrende = 1.0;
float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec4 pone(vec2 p, vec2 donde, vec4 r, float k) { vec2 q = floor((p - donde) / k); return q.x < 0. || q.y < 0. || q.x >= r.z || q.y >= r.w ? vec4(0.) : texelFetch(uDibujos, ivec2(q + r.xy), 0); }
void fragment() {
	vec2 p = floor(UV * vec2(36., 28.)) + vec2(5., 6.); float t = floor(uT * 18.);
	p.x += floor((azar(vec2(p.y, t)) - .5) * 9. * uNieve); // la imagen se corre de a renglones
	vec3 c = texelFetch(uDibujos, ivec2(clamp(p, vec2(0.), vec2(45., 35.))), 0).rgb;
	if (uCerca > 0.) { float k = mix(.5, .86, uCerca); vec4 s = pone(p, vec2(mix(33., floor(uX) - 1., uCerca) - 8. * k, mix(29., 37., uCerca) - 44. * k), vec4(60., 38., 16., 44.), k); if (s.a > .5 && uCerca < .5) c = mix(c, s.rgb, .92); }
	vec4 h = pone(p, vec2(floor(uX) - 8., 7.), vec4(uPaso * 16., 38. + uCuero * 32., 16., 30.), 1.); if (h.a > .5) c = h.rgb * .8;
	if (uCerca >= .5) { float k = mix(.5, .86, uCerca); vec4 s = pone(p, vec2(mix(33., floor(uX) - 1., uCerca) - 8. * k, mix(29., 37., uCerca) - 44. * k), vec4(60., 38., 16., 44.), k); if (s.a > .5) c = mix(c, s.rgb, .94); }
	float g = dot(c, vec3(.3, .59, .11)); c = mix(c, vec3(g) * vec3(.8, 1.02, 1.12), .62) * (.9 + .1 * mod(p.y, 2.)) + .02; // lavada, con renglones
	float ruido = azar(p + t * 3.7); c = mix(c, vec3(ruido) * vec3(.85, .95, 1.), clamp(uNieve + .07, 0., 1.)); if (mod(p.y + t * 1.5, 52.) < 3.) c *= 1.35;
	c *= 1.25 * (1. - .5 * pow(length((UV - .5) * vec2(1.25, 1.2)), 3.) * 2.); vec3 gris = vec3(.045, .055, .065); ALBEDO = sale(mix(gris, c, uPrende)); }
