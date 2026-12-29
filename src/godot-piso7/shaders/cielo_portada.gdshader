shader_type spatial;
// El cielo de la portada: noche, estrellas, la luna tras las nubes, la cordillera nevada y la precordillera. Se calcula a un píxel del juego.
render_mode unshaded, depth_draw_never, cull_disabled;
#include "luz.gdshaderinc"
#include "nubes.gdshaderinc"
#include "sierra.gdshaderinc"
uniform float uLejosY = 0.; // cuánto baja lo lejano cuando la cámara sube
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const float LEJOS = -.99999; // la profundidad va al revés: lo más lejano es -1 en la web y 0 en los gráficos completos
#else
const float LEJOS = .00001;
#endif
void vertex() { POSITION = vec4(VERTEX.xy * 2., LEJOS, 1.); }
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec3 nocturna(vec4 t, float d, float by) { return pintaNube(t, vec3(.062, .076, .135), vec3(.27, .33, .48), vec3(.6, .68, .9) * exp(-d * .02), by); }
void fragment() {
	vec2 s = floor(SCREEN_UV * uR); float eye = uEye.x - uR.x * .5, corre = floor(eye * .955), f = s.y / 150., by = bay(s) - .5;
	vec3 c = f < .55 ? mix(vec3(6., 8., 20.), vec3(17., 23., 46.), f / .55) : mix(vec3(17., 23., 46.), vec3(44., 54., 86.), clamp((f - .55) / .45, 0., 1.)); c /= 255.; float e = 0.;
	c += by * .008;
	{ vec2 id = floor(s / 9.); float m = hh(id); if (m > .8 && s.y < 88. && s == id * 9. + floor(vec2(hh(id + 3.), hh(id + 7.)) * 9.)) { float t = .3 + .7 * abs(sin(uT * (.6 + floor(m * 40.) / 20.) + m * 90.)); c = mix(c, vec3(.77, .82, .98), t * .7); } }
	vec2 l = s - uAstro.xy; float dl = length(l); c += vec3(.12, .155, .25) * pow(max(0., 1. - dl / 84.), 1.8);
	if (dl < 9.) { c = vec3(.93, .95, .99); if ((l.x > -4. && l.x < 0. && l.y > -3. && l.y < 0.) || (l.x > 1. && l.x < 4. && l.y > 2. && l.y < 5.) || (l.x > -6. && l.x < -3. && l.y == 4.)) c = vec3(.78, .81, .9); e = .7; }
	vec2 sn = vec2(s.x - corre + 330., s.y - uLejosY); vec4 n = nube(0, sn); if (n.a > .5) { c = nocturna(n, dl, by); e *= .1; }
	Luces lu = Luces(vec3(.55, .66, .95), vec3(0.), vec3(0.), vec3(.022, .032, .068), vec3(.16, .2, .32) * exp(-abs(l.x) * .008), vec3(.09, .115, .2), .4); // la luna está atrás y arriba: les prende también los filos
	if (sierra(vec2(s.x - corre + uDesde, s.y - 41. - uLejosY), LEJANA, lu, by, c)) e = 0.;
	for (int i = 1; i < 3; i++) { n = nube(i, sn); if (n.a > .5) { c = nocturna(n, dl, by); e *= .1; } } // estas pasan delante de los picos
	lu.luna *= .5; lu.cuanta = .3; if (sierra(vec2(s.x - floor(eye * .943) + 139., s.y - 101. - uLejosY), CERCANA, lu, by, c)) e = 0.;
	c = mix(c, vec3(.085, .115, .205) * 1.25, clamp((s.y - uLejosY - 96.) / 52., 0., 1.) * .62);
	ALBEDO = sale(-log(1. - min(c, vec3(.97))) / 1.75 + c * e * 1.6); }
