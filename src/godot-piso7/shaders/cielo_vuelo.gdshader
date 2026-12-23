shader_type spatial;
// El cielo de los dos vuelos del Cap. 2, de la noche a la mañana (uAlba). Al norte se vuela con la cordillera al fondo: se pone rosada cuando
// el sol, que sale a la espalda, le pega en las cumbres. Al sur se mira al llano del este: el sol asoma de frente, entre la bruma y las nubes.
render_mode unshaded, depth_draw_never, cull_disabled;
#include "luz.gdshaderinc"
uniform sampler2D uCapas : filter_nearest, repeat_disable; // herramientas/cielo.py: la cordillera en la fila 0, los cerros en la 104
uniform float uAlba; uniform float uSur; uniform float uDist; uniform float uHor = 156.; // uHor: la altura del horizonte
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const float LEJOS = -.99999;
#else
const float LEJOS = .00001;
#endif
void vertex() { POSITION = vec4(VERTEX.xy * 2., LEJOS, 1.); }
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ru(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(hh(i), hh(i + vec2(1, 0)), f.x), mix(hh(i + vec2(0, 1)), hh(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { return ru(p) * .55 + ru(p * 2.1 + 7.) * .28 + ru(p * 4.3 + 19.) * .17; }
vec3 hora(vec3 a, vec3 b, vec3 c) { float t = uAlba * 2.; return t < 1. ? mix(a, b, smoothstep(0., 1., t)) : mix(b, c, smoothstep(0., 1., t - 1.)); }
// La capa sigue sin costura: al terminar se repite espejada.
vec4 capa(vec2 p, float y0, float alto) { p.x = mod(p.x, 2560.); if (p.x >= 1280.) p.x = 2559. - p.x; return p.y < 0. || p.y >= alto ? vec4(0.) : texelFetch(uCapas, ivec2(int(p.x), int(p.y + y0)), 0); }
// Un banco de nubes largas: espesor en p, con la panza casi recta y el lomo desparejo.
float nube(vec2 p, float y0, float gr, float sem) { float base = y0 + (ru(vec2(p.x * .012, sem)) - .5) * 9., h = base - p.y; float cab = smoothstep(.46, .72, ru(vec2(p.x * .0062 + sem * 3.1, sem + .5))) * gr * (.45 + .9 * fbm(vec2(p.x * .03, sem + 3.)));
	return h < 0. ? -1. : cab - h; }
void fragment() { vec2 s = floor(SCREEN_UV * uR); s.y = floor(SCREEN_UV.y * uR.y); float by = bay(s) - .5, e = 0.;
	float f = clamp((s.y + by * 5.) / uHor, 0., 1.); f = floor(f * 26.) / 26.;
	vec3 a = uSur > .5 ? hora(vec3(3., 5., 13.), vec3(24., 22., 56.), vec3(92., 52., 84.)) : hora(vec3(4., 7., 15.), vec3(26., 26., 74.), vec3(44., 90., 172.));
	vec3 m = uSur > .5 ? hora(vec3(8., 14., 30.), vec3(104., 44., 72.), vec3(232., 96., 54.)) : hora(vec3(13., 24., 42.), vec3(92., 58., 122.), vec3(122., 134., 196.));
	vec3 h = uSur > .5 ? hora(vec3(18., 27., 44.), vec3(228., 104., 72.), vec3(255., 196., 92.)) : hora(vec3(27., 42., 62.), vec3(226., 124., 134.), vec3(240., 198., 190.));
	vec3 c = (f < .55 ? mix(a, m, f / .55) : mix(m, h, pow((f - .55) / .45, 1.4))) / 255.;
	float noche = clamp(1. - uAlba * 2.4, 0., 1.);
	{ vec2 g = vec2(mod(s.x + floor(uDist * .01), 540.), s.y), id = floor(g / 8.); float k = hh(id); if (k > .78 && s.y < uHor - 30.) { vec2 p = id * 8. + floor(vec2(hh(id + 3.), hh(id + 7.)) * 8.); if (g == p) { float t = (.4 + .6 * abs(sin(uT * (1. + floor(k * 50.) / 12.) + k * 90.))) * noche; c = mix(c, vec3(.8, .86, 1.), t * .85); e = t * .3; } } }
	vec2 sol = vec2(floor(uR.x * .62), floor(uHor + 13. - 52. * smoothstep(.45, 1., uAlba)));
	vec2 luna = floor(vec2(uR.x * .3 - uDist * .012, 32.));
	if (uSur < .5) { vec2 l = s - luna; float d = length(l), q = 1. - uAlba * .75; c += vec3(.05, .07, .12) * exp(-d * .035) * q; if (d < 9.) { c = mix(c, vec3(.91, .93, .99), q); if ((l.x > -4. && l.x < 0. && l.y > -3. && l.y < 0.) || (l.x > 1. && l.x < 4. && l.y > 2. && l.y < 5.)) c *= .9; e = 1.1 * q * q; } }
	else { float d = length(s - sol), q = smoothstep(.3, .6, uAlba); c += vec3(1., .5, .18) * (exp(-d * .022) * .55 + exp(-d * .008) * .22) * q; if (d < 10.5 && s.y < uHor + 2.) { c = mix(vec3(1., .72, .4), vec3(1., .97, .82), smoothstep(.5, .9, uAlba)); e = 1.8; } }
	// los rayos que se abren entre las nubes
	{ vec2 o = uSur > .5 ? sol : vec2(uR.x * 1.1, -70.); vec2 v = s - o; float an = atan(v.y, v.x), r = ru(vec2(an * 13. + uT * .02, 2.)) * ru(vec2(an * 31. - uT * .03, 5.)); float q = uSur > .5 ? smoothstep(.5, .8, uAlba) * exp(-length(v) * .009) * step(s.y, sol.y + 4.) : sin(clamp(uAlba, 0., 1.) * 3.14) * .5; c += (uSur > .5 ? vec3(1., .55, .25) : vec3(.9, .5, .55)) * floor(smoothstep(.3, .62, r) * q * 8. + by + .5) / 8. * .34; }
	// tres bancos de nubes: los de más arriba, más cerca
	for (int i = 0; i < 4; i++) { float k = float(i), y0 = uHor * (.78 - k * .2), v = .02 + k * .028; vec2 p = vec2(s.x + floor(uDist * v + uT * (1. + k)), s.y); float gr = 7. + k * 6.; float d = nube(p, y0, gr, k * 7.3 + 1.); if (uSur < .5) d -= 26. * (1. - smoothstep(14., 46., abs(s.x - luna.x))) * step(abs(y0 - gr * .4 - luna.y), 26.); if (d < 0.) continue;
		vec3 cu = uSur > .5 ? hora(vec3(18., 24., 44.), vec3(58., 34., 66.), vec3(104., 48., 74.)) : hora(vec3(28., 38., 66.), vec3(70., 54., 98.), vec3(150., 146., 190.)); vec3 cl = uSur > .5 ? hora(vec3(44., 56., 92.), vec3(240., 120., 96.), vec3(255., 170., 88.)) : hora(vec3(76., 94., 142.), vec3(246., 158., 146.), vec3(255., 226., 206.));
		float luz = uSur > .5 ? 1. - smoothstep(0., 3.5 + k, (y0 + 6.) - s.y) : 1. - smoothstep(0., 2.5 + k * .6, d); // al sur les pega de abajo y de frente; al norte, de arriba
		if (uSur > .5) luz = max(luz, (1. - smoothstep(0., 1.6, d)) * .75 * exp(-abs(s.x - sol.x) * .006)); float cuerpo = fbm(vec2(p.x * .09, p.y * .2 + k)); vec3 n = mix(cu * (.8 + .4 * floor(cuerpo * 4. + by) / 4.), cl, floor(clamp(luz + (cuerpo - .5) * .5, 0., 1.) * 3. + .5 + by * .6) / 3.) / 255.;
		c = mix(c, n, .94); e *= .15; }
	if (uSur < .5) { vec4 t = capa(vec2(s.x + floor(uDist * .05) + 60., s.y - uHor + 100.), 0., 104.); if (t.a > .5) { vec3 al = hora(vec3(.62), vec3(1.2, .74, .82), vec3(1.16, 1., 1.02)); float alto = smoothstep(uHor - 20., uHor - 86., s.y); c = t.rgb * mix(hora(vec3(.6), vec3(.62, .52, .8), vec3(.86, .88, 1.08)), al, alto); c = mix(c, h / 255., smoothstep(uHor - 46., uHor + 6., s.y) * .5); e = 0.; }
		t = capa(vec2(s.x + floor(uDist * .1) + 20., s.y - uHor + 44.), 104., 46.); if (t.a > .5) { c = mix(t.rgb * hora(vec3(.7), vec3(.95, .74, 1.05), vec3(1.25, 1.25, 1.3)), h / 255., .1 + .25 * uAlba + smoothstep(uHor - 22., uHor + 4., s.y) * .3); e = 0.; } }
	else { for (int i = 0; i < 2; i++) { float k = float(i), x = s.x + floor(uDist * (.03 + .04 * k)); float hg = 5. - k * 2. + floor(ru(vec2(x * .02, k * 9.)) * (5. - k) + (k > .5 ? hh(vec2(x, 4.)) * 2.2 : 0.)); if (s.y > uHor - hg) { c = mix(hora(vec3(9., 15., 26.), vec3(60., 34., 52.), vec3(150., 78., 60.)), h, .28 * uAlba * (1. - k * .5)) / 255. * (1. - .25 * k); e = 0.;
			if (k > .5) { float gr = step(.62, ru(vec2(x * .015, 31.))); if (hh(vec2(x, floor(s.y))) > .93 && gr > .5) { c = mix(c, vec3(1., .8, .45), noche); e = noche * .5; } } } } }
	ALBEDO = sale(-log(1. - min(c, vec3(.97))) / 1.75 + c * e * 1.6); }
