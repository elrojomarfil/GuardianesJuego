shader_type spatial;
// Lo que se ve detrás del valle: cielo, estrellas, luna, el portal, las nubes y la cordillera. Se calcula a un píxel del juego y tapa todo el fondo.
render_mode unshaded, depth_draw_never, cull_disabled;
#include "luz.gdshaderinc"
uniform sampler2D uCapas : filter_nearest, repeat_disable; // herramientas/cielo.py: filas 0, 104, 150 y 200
uniform float uAlba = 0.; // de 0 (noche) a 1 (amanece)
uniform float uPortal = 1.; uniform float uSierra = 1.; // uSierra: 0 mirando a lo largo del valle, sin la cordillera
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const float LEJOS = -.99999; // la profundidad va al revés: lo más lejano es -1 en la web y 0 en los gráficos completos
#else
const float LEJOS = .00001;
#endif
void vertex() { POSITION = vec4(VERTEX.xy * 2., LEJOS, 1.); }
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec4 capa(vec2 p, float y0, float alto) { return p.y < 0. || p.y >= alto ? vec4(0.) : texelFetch(uCapas, ivec2(int(p.x), int(p.y + y0)), 0); }
// El portal: un remolino de tres brazos visto de costado, con su agujero negro en el medio. e: cuánto brilla.
vec3 portal(vec2 q, vec3 c, out float e) { vec2 u = q / vec2(1.6, .42); float r = length(u), a = atan(u.y, u.x); e = 0.;
	float n = 0.; { float g = r / 86., lit = max(0., 1. - r / 80.); float m = hh(vec2(floor(a * 9. + uT * .35 / sqrt(r + 4.) * 9.), floor(r / 5.))); if (r > 24. && g < 1. && m > .42 + g * .4) c = mix(c, vec3(20. + 40. * lit, 40. + 120. * lit, 46. + 70. * lit) / 255., .55); }
	if (r < 50. && r > 9.) { float v = a + uT * 5. / pow(r, .75), brazo = .5 + .5 * cos(3. * (a - 2.4 * log(r) - uT * 1.1)); float t = 1. - min(1., r / 48.), k = brazo * (.6 + t * .4); vec2 id = vec2(floor(mod(v, 6.2832) * r * .8), floor(r * .9 + uT * 1.5)); float m = hh(id);
		if (brazo > .4 && m < .35 + t * .55) { vec3 w = t > .78 ? vec3(.92, 1., .96) : k > .8 ? vec3(.59, 1., .75) : k > .6 ? vec3(.27, .86, .55) : vec3(.12, .47, .38); c = mix(c, w, .4 + k * .6); e = .3 + k * (.5 + t); } }
	float an = length(q / vec2(9.5, 3.6)) / (1. + sin(uT * 3.) * .06); if (an < 1.) { c = vec3(.01, .05, .03); e = 0.; } else if (an < 1.24) { c = vec3(.8, 1., .88); e = 1.6; }
	for (int i = 0; i < 18; i++) { float s = float(i), f = fract(uT * (.06 + .05 * hh(vec2(s, 1.))) + hh(vec2(s, 2.))); float d = pow(1. - f, 1.4) * (90. + 90. * hh(vec2(s, 3.))), b = 1.9 + (hh(vec2(s, 4.)) - .5) * 2.2 + f * f * 5.; vec2 p = floor(vec2(cos(b) * d, sin(b) * d * .5)); vec2 z = abs(q - p - .5); if (z.x < .6 && z.y < 1.1) { c = q.y - p.y < .5 ? vec3(.31, .86, .55) : vec3(.16, .24, .21); e = max(e, .3 * f); } } // los cascotes que suben de la cordillera
	return c; }
void fragment() { vec2 s = floor(SCREEN_UV * uR); s.y = floor(SCREEN_UV.y * uR.y); float cam = uCamX, f = s.y / 150.; vec3 c = f < .7 ? mix(vec3(4., 7., 14.), vec3(13., 24., 40.), f / .7) : mix(vec3(13., 24., 40.), vec3(27., 42., 60.), clamp((f - .7) / .3, 0., 1.)); c /= 255.; float e = 0.;
	c += (bay(s) - .5) * .008;
	{ vec2 g = vec2(mod(s.x + floor(cam * .02), 540.), s.y); vec2 id = floor(g / 9.); float m = hh(id); if (m > .8 && s.y < 92.) { vec2 p = id * 9. + floor(vec2(hh(id + 3.), hh(id + 7.)) * 9.); if (g == p) { float t = .4 + .6 * abs(sin(uT * (1. + floor(m * 50.) / 10.) + m * 90.)); c = mix(c, vec3(.78, .84, 1.), t * .8); } } }
	vec2 l = s - floor(vec2(uR.x * .32 - cam * .02, 22.)); float dl = length(l); c += vec3(.05, .07, .12) * exp(-dl * .035); if (dl < 9.) { c = vec3(.91, .93, .99); if ((l.x > -4. && l.x < 0. && l.y > -3. && l.y < 0.) || (l.x > 1. && l.x < 4. && l.y > 2. && l.y < 5.) || (l.x > -6. && l.x < -3. && l.y == 4.)) c = vec3(.76, .8, .89); e = .7; }
	vec2 pc = floor(vec2(uR.x * .74 - cam * .3, 46.)); vec2 q = s - pc; float verde = 0.; if (uPortal > 0. && pc.x > -190.) { float ep; c = portal(q, c, ep); e = max(e, ep); verde = exp(-length(q * vec2(.6, 1.)) * .03); c += vec3(.05, .3, .16) * verde * .45 * uPortal; }
	vec4 t = capa(vec2(s.x + floor(cam * .05) + 60., s.y - 42.), 0., 104.); if (t.a * uSierra > .5) { c = t.rgb * .62 + vec3(.0, .1, .05) * exp(-abs(q.x) * .012) * smoothstep(110., 50., s.y); e = 0.; }
	for (int i = 0; i < 2; i++) { float k = float(i); vec2 p = vec2(mod(s.x + floor(cam * (.025 + .025 * k) + uT * (1.4 + k)), 1280.), s.y); t = capa(p, 150. + 50. * k, 50. + 30. * k); if (t.a > .5) { c = mix(t.rgb * .92, vec3(.27, .78, .47), .42 * uPortal * step(-190., pc.x) * max(0., 1. - length(q) / 120.)); e *= .1; } }
	t = capa(vec2(s.x + floor(cam * .1) + 20., s.y - 98.), 104., 46.); if (t.a > .5) { c = t.rgb * .7; e = 0.; }
	c = mix(c, vec3(34., 50., 76.) / 255., clamp((s.y - 84.) / 50., 0., 1.) * .6);
	ALBEDO = sale(-log(1. - min(c, vec3(.97))) / 1.75 + c * e * 1.6); }
