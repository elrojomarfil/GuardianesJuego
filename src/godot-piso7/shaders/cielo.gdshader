shader_type spatial;
// Lo que se ve detrás del valle: cielo, estrellas, luna, la tormenta con el portal, la nave que sale de adentro, la cordillera y las nubes. Se calcula a un píxel del juego y tapa todo el fondo.
render_mode unshaded, depth_draw_never, cull_disabled;
#include "luz.gdshaderinc"
#include "nubes.gdshaderinc"
uniform sampler2D uTorA : filter_nearest, repeat_disable; uniform sampler2D uTorB : filter_nearest, repeat_disable; // herramientas/tormenta.py: atrás (fila 0), adelante (136) y la nave (272)
uniform vec2 uPortalP = vec2(300., 44.); // dónde está el portal en la pantalla
uniform vec4 uRayo = vec4(0.); // cuánto alumbra cada relámpago adentro de la nube y cuál toca (tormenta.gd)
uniform vec2 uNave = vec2(0.); // cuánto salió la nave de la nube y cuánto sube o baja
uniform sampler2D uCapas : filter_nearest, repeat_disable; // herramientas/cielo.py: filas 0, 104, 150 y 200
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
const vec3 VERDE = vec3(.2, 1., .5);
bool trozo(vec2 p, float fila, float alto, out vec4 a, out vec4 b) { if (p.x < 0. || p.x >= 400. || p.y < 0. || p.y >= alto) return false; ivec2 q = ivec2(p + vec2(0., fila)); a = texelFetch(uTorA, q, 0); b = texelFetch(uTorB, q, 0); return a.a > .5; }
vec3 pasos(vec3 c, float n, float by) { float l = max(max(c.r, c.g), max(c.b, .004)); return c * floor(l * n + .5 + by * .8) / n / l; }
// La tormenta: apenas la toca la luna; lo demás es el portal y los relámpagos, que la prenden desde adentro.
vec3 tormenta(vec4 a, vec4 b, float by, out float e) { vec3 r = b.rgb * b.rgb * uRayo.xyz; float k = (r.x + r.y + r.z) * 1.15 + b.g * b.g * .1 * uPortal; vec3 c = vec3(.028, .04, .066) * (.4 + .6 * a.g) + vec3(.3, .39, .56) * pow(a.r, 4.5) + VERDE * a.b * a.b * (.4 + .05 * sin(uT * 1.3)) * uPortal;
	c = pasos(c, 22., by * .6); vec3 f = mix(VERDE * .85, vec3(.82, 1., .88), smoothstep(.35, 1.1, k)) * k; f = pasos(f, 14., by * .7); e = smoothstep(.45, 1.3, k) * .5; return c + f; }
// Un relámpago que se ve: un hilo quebrado que baja de la nube.
float quiebre(float y, float p, float sem) { float n = floor(y / p); return mix(hn(vec2(n, sem)), hn(vec2(n + 1., sem)), fract(y / p)) - .5; }
float hilo(vec2 q, float sem) { float y = q.y, m = hn(vec2(sem, 8.)) - .5, x = (hn(vec2(sem, 1.)) - .5) * 200. + m * y * .9; if (y < 6. || y > 100.) return 0.; x += quiebre(y, 11., sem) * 15. + quiebre(y, 4., sem + 3.) * 7.;
	float d = abs(q.x - x), y0 = 24. + 22. * hn(vec2(sem, 7.)), w = y - y0, r = 0.; if (w > 0. && w < 34.) r = step(abs(q.x - x + sign(m) * w * .75 - quiebre(y, 5., sem + 6.) * 7.), .55) * .55 * (1. - w / 40.); return max(d < .8 ? 1. : .28 * exp(-d * .45), r); }
void fragment() { vec2 s = floor(SCREEN_UV * uR); s.y = floor(SCREEN_UV.y * uR.y); float cam = uCamX, by = bay(s) - .5, f = s.y / 150.; vec3 c = f < .7 ? mix(vec3(4., 7., 14.), vec3(13., 24., 40.), f / .7) : mix(vec3(13., 24., 40.), vec3(27., 42., 60.), clamp((f - .7) / .3, 0., 1.)); c /= 255.; float e = 0.;
	c += by * .008;
	{ vec2 g = vec2(mod(s.x + floor(cam * .02), 540.), s.y); vec2 id = floor(g / 9.); float m = hh(id); if (m > .8 && s.y < 92.) { vec2 p = id * 9. + floor(vec2(hh(id + 3.), hh(id + 7.)) * 9.); if (g == p) { float t = .4 + .6 * abs(sin(uT * (1. + floor(m * 50.) / 10.) + m * 90.)); c = mix(c, vec3(.78, .84, 1.), t * .8); } } }
	vec2 l = s - uAstro.xy; float dl = length(l); c += vec3(.07, .095, .16) * exp(-dl * .03) + vec3(.1, .13, .2) * exp(-dl * .11); if (dl < 9.) { c = vec3(.91, .93, .99); if ((l.x > -4. && l.x < 0. && l.y > -3. && l.y < 0.) || (l.x > 1. && l.x < 4. && l.y > 2. && l.y < 5.) || (l.x > -6. && l.x < -3. && l.y == 4.)) c = vec3(.76, .8, .89); e = .7; }
	vec4 t, b; vec2 q = s - floor(uPortalP); float hay = uPortal > 0. ? 1. : 0., relumbra = uRayo.x + uRayo.y + uRayo.z;
	t = nube(0, s); if (t.a > .5) { c = pintaNube(t, vec3(.05, .068, .12), vec3(.24, .3, .45), vec3(.5, .6, .8) * exp(-dl * .02), by); e *= .1; }
	if (hay > 0.) { c += VERDE * (.16 * uPortal + relumbra * .1) * exp(-length(q * vec2(.55, 1.)) * .022); // el resplandor en el cielo
		float et = 0.; if (trozo(q + vec2(245., 46.), 0., 136., t, b)) { c = tormenta(t, b, by, et); e = et; }
		if (uRayo.w > 0. && max(uRayo.x, max(uRayo.y, uRayo.z)) > .55) { float h = hilo(q + vec2(0., 20.), uRayo.w); if (h > 0.) { c = mix(c, h > .5 ? vec3(.88, 1., .92) : vec3(.4, 1., .62), h); e = max(e, 1.5 * h); } }
		float ep; c = portal(q, c, ep); e = max(e, ep);
		bool suya = trozo(q + vec2(392., 44.) - floor(uNave), 272., 104., t, b);
		if (suya) { vec3 n = (vec3(.13, .15, .19) * (.12 + 1.2 * t.g * t.g) + vec3(.5, .53, .6) * t.r * t.r) * mix(vec3(1.06, 1., .9), vec3(1.1, .62, .42), b.b * b.b) + VERDE * t.b * t.b * .3 * uPortal + mix(VERDE, vec3(.8, 1., .85), .4) * b.r * b.r * relumbra * .4; // la nave
			c = mix(pasos(n, 26., by), vec3(.05, .08, .1), .14); e = 0.; float v = b.g * b.g * (.8 + .2 * sin(uT * 1.1 + floor(q.x / 9.))); if (v > .3) { c = mix(c, v > .7 ? vec3(1., .84, .5) : vec3(1., .66, .26), min(1., v * 1.5)); e = v * .45; } }
		{ vec2 p = q + vec2(192., -8.) - floor(uNave); for (int i = 0; i < 12; i++) { float k = float(i), a = uT * (.10 + .09 * hh(vec2(k, 3.))) * (hh(vec2(k, 4.)) > .5 ? 1. : -1.) + k * 1.9; vec2 m = floor(vec2(cos(a) * (76. + 44. * hh(vec2(k, 6.))), sin(a * 1.7 + k) * (14. + 18. * hh(vec2(k, 7.))) + 4.)); vec2 d = p - m; if (d.y == 0. && abs(d.x) < 1.5) { c = d.x == 0. ? vec3(.8, .52, .22) : vec3(.10, .10, .11); e = 0.; } } } // los drones, que le dan vueltas
		if (!(uNave.x < 70. && suya) && trozo(q + vec2(326., 88.), 136., 136., t, b)) { // en el Cap. 1 esta nube tapa la nave; en el 2 ya salió y le queda atrás
		 c = tormenta(t, b, by, et); e = et * .6; } }
	t = capa(vec2(s.x + floor(cam * .05) + 60., s.y - 46.), 0., 104.); if (t.a * uSierra > .5) { c = t.rgb * .6 + VERDE * (.13 * uPortal + relumbra * .12) * hay * exp(-abs(q.x) * .011) * smoothstep(112., 46., s.y) * (.4 + t.b); e = 0.; }
	if (uSierra > .5) for (int i = 1; i < 3; i++) { t = nube(i, s); if (t.a > .5) { float k = float(i); c = pintaNube(t, vec3(.05, .066, .11), vec3(.26, .33, .48) * (.7 + .15 * k), vec3(.6, .7, .9) * exp(-dl * .018) + VERDE * (.1 * uPortal + relumbra * .2) * hay * exp(-length(q) * .009), by); e *= .1; } }
	t = capa(vec2(s.x + floor(cam * .1) + 20., s.y - 98.), 104., 46.); if (t.a > .5) { c = t.rgb * .7; e = 0.; }
	c = mix(c, vec3(34., 50., 76.) / 255., clamp((s.y - 84.) / 50., 0., 1.) * .6);
	ALBEDO = sale(-log(1. - min(c, vec3(.97))) / 1.75 + c * e * 1.6); }
