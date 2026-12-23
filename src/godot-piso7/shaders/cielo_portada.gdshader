shader_type spatial;
// El cielo de la portada: noche, estrellas, la luna tras las nubes, la cordillera nevada y la precordillera. Se calcula a un píxel del juego.
render_mode unshaded, depth_draw_never, cull_disabled;
#include "luz.gdshaderinc"
uniform sampler2D uCapas : filter_nearest, repeat_disable; // herramientas/cielo.py: filas 0 (cordillera), 104 (precordillera), 150 y 200 (nubes)
uniform vec2 uLunaP = vec2(300., 30.); // dónde está la luna en la pantalla
uniform float uLejosY = 0.; // cuánto baja lo lejano cuando la cámara sube
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const float LEJOS = -.99999; // la profundidad va al revés: lo más lejano es -1 en la web y 0 en los gráficos completos
#else
const float LEJOS = .00001;
#endif
void vertex() { POSITION = vec4(VERTEX.xy * 2., LEJOS, 1.); }
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec4 capa(vec2 p, float y0, float alto, float ancho) { if (p.y < 0. || p.y >= alto) return vec4(0.); float x = mod(p.x, ancho * 2.); return texelFetch(uCapas, ivec2(int(x < ancho ? x : ancho * 2. - 1. - x), int(p.y + y0)), 0); }
void fragment() {
	vec2 s = floor(SCREEN_UV * uR); float eye = uEye.x - uR.x * .5, corre = floor(eye * .955), f = s.y / 150.;
	vec3 c = f < .55 ? mix(vec3(6., 8., 20.), vec3(17., 23., 46.), f / .55) : mix(vec3(17., 23., 46.), vec3(44., 54., 86.), clamp((f - .55) / .45, 0., 1.)); c /= 255.; float e = 0.;
	c += (bay(s) - .5) * .008;
	{ vec2 id = floor(s / 9.); float m = hh(id); if (m > .8 && s.y < 88. && s == id * 9. + floor(vec2(hh(id + 3.), hh(id + 7.)) * 9.)) { float t = .3 + .7 * abs(sin(uT * (.6 + floor(m * 40.) / 20.) + m * 90.)); c = mix(c, vec3(.77, .82, .98), t * .7); } }
	vec2 l = s - floor(uLunaP); float dl = length(l); c += vec3(.12, .155, .25) * pow(max(0., 1. - dl / 84.), 1.8);
	if (dl < 9.) { c = vec3(.93, .95, .99); if ((l.x > -4. && l.x < 0. && l.y > -3. && l.y < 0.) || (l.x > 1. && l.x < 4. && l.y > 2. && l.y < 5.) || (l.x > -6. && l.x < -3. && l.y == 4.)) c = vec3(.78, .81, .9); e = .7; }
	float cerca = exp(-dl * .02);
	for (int i = 0; i < 2; i++) { float k = float(i); vec2 p = vec2(s.x - corre + floor(uT * (2.6 + 1.7 * k)) + 330. + 260. * k, s.y + 4. + 14. * k - uLejosY); vec4 t = capa(p, 150. + 50. * k, 50. + 30. * k, 1280.); if (t.a > .5) { c = t.rgb * (.62 + .5 * cerca); e = 0.; } }
	vec4 t = capa(vec2(s.x - corre + 44., s.y - 41. - uLejosY), 0., 104., 1100.); if (t.a > .5) { c = t.rgb * .8; e = 0.; }
	t = capa(vec2(s.x - floor(eye * .943) + 139., s.y - 101. - uLejosY), 104., 46., 1100.); if (t.a > .5) { c = t.rgb * .66; e = 0.; }
	c = mix(c, vec3(.085, .115, .205) * 1.25, clamp((s.y - uLejosY - 96.) / 52., 0., 1.) * .62);
	ALBEDO = sale(-log(1. - min(c, vec3(.97))) / 1.75 + c * e * 1.6); }
