shader_type spatial;
// El cielo de los dos vuelos del Cap. 2, de la noche a la mañana (uAlba). Al norte se vuela con la cordillera al fondo: se pone rosada cuando
// el sol, que sale a la espalda, le pega en las cumbres. Al sur se mira al llano del este: el sol asoma de frente, entre la bruma y las nubes.
render_mode unshaded, depth_draw_never, cull_disabled;
#include "luz.gdshaderinc"
#include "nubes.gdshaderinc"
#include "sierra.gdshaderinc"
uniform sampler2D uCapas : filter_nearest, repeat_disable; // la ciudad que se ve al norte (herramientas/ciudad.py): lejos en la fila 0, cerca en la 104
uniform float uTarde = 0.; // 1: el sol se pone atrás de la cordillera, en vez de nacer enfrente
uniform float uCiudad = 0.; // 1 si va la ciudad en vez de la cordillera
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
vec4 capa(vec2 p, float y0, float alto, float ancho) { p.x = mod(p.x, ancho * 2.); if (p.x >= ancho) p.x = ancho * 2. - 1. - p.x; return p.y < 0. || p.y >= alto ? vec4(0.) : texelFetch(uCapas, ivec2(int(p.x), int(p.y + y0)), 0); }
// Una nube suelta con los colores de la hora. Al sur el sol está atrás y le prende los bordes; al norte le pega de arriba.
vec3 vapor(vec4 t, float d, float by) { vec3 so = uSur > .5 ? hora(vec3(14., 18., 34.), vec3(58., 32., 62.), vec3(122., 62., 80.)) : hora(vec3(16., 22., 40.), vec3(70., 54., 100.), vec3(128., 136., 180.));
	vec3 lu = uSur > .5 ? hora(vec3(44., 54., 88.), vec3(84., 40., 66.), vec3(84., 48., 50.)) : hora(vec3(66., 84., 126.), vec3(130., 72., 92.), vec3(104., 88., 66.)); vec3 bo = uSur > .5 ? hora(vec3(24., 30., 50.), vec3(230., 92., 58.), vec3(240., 160., 84.)) * (.2 + 1.1 * exp(-d * .012)) : hora(vec3(130., 150., 200.) * exp(-d * .02), vec3(40., 22., 26.), vec3(16., 14., 14.));
	return pintaNube(t, so / 255., lu / 255., bo / 255., by); }
void fragment() { vec2 s = floor(SCREEN_UV * uR); s.y = floor(SCREEN_UV.y * uR.y); float by = bay(s) - .5, e = 0.;
	float f = clamp((s.y + by * 5.) / uHor, 0., 1.); f = floor(f * 26.) / 26.;
	vec3 a = uSur > .5 ? hora(vec3(3., 5., 13.), vec3(24., 22., 56.), vec3(92., 52., 84.)) : hora(vec3(4., 7., 15.), vec3(26., 26., 74.), vec3(44., 90., 172.));
	vec3 m = uSur > .5 ? hora(vec3(8., 14., 30.), vec3(104., 44., 72.), vec3(232., 96., 54.)) : hora(vec3(13., 24., 42.), vec3(92., 58., 122.), vec3(122., 134., 196.));
	vec3 h = uSur > .5 ? hora(vec3(18., 27., 44.), vec3(228., 104., 72.), vec3(255., 196., 92.)) : hora(vec3(27., 42., 62.), vec3(226., 124., 134.), vec3(240., 198., 190.));
	vec3 c = (f < .55 ? mix(a, m, f / .55) : mix(m, h, pow((f - .55) / .45, 1.4))) / 255.;
	float noche = clamp(1. - uAlba * 2.4, 0., 1.);
	{ vec2 g = vec2(mod(s.x + floor(uDist * .01), 540.), s.y), id = floor(g / 8.); float k = hh(id); if (k > .78 && s.y < uHor - 30.) { vec2 p = id * 8. + floor(vec2(hh(id + 3.), hh(id + 7.)) * 8.); if (g == p) { float t = (.4 + .6 * abs(sin(uT * (1. + floor(k * 50.) / 12.) + k * 90.))) * noche; c = mix(c, vec3(.8, .86, 1.), t * .85); e = t * .3; } } }
	if (uSur < .5) { vec2 l = s - uAstro.xy; float d = length(l), q = 1. - uAlba * .75; c += vec3(.05, .07, .12) * exp(-d * .035) * q; if (d < 9.) { c = mix(c, vec3(.91, .93, .99), q); if ((l.x > -4. && l.x < 0. && l.y > -3. && l.y < 0.) || (l.x > 1. && l.x < 4. && l.y > 2. && l.y < 5.)) c *= .9; e = .9 * q * q; } }
	else { vec2 l = s - uAstro.xy; float d = length(l), q = smoothstep(.3, .6, uAlba), dia = smoothstep(.6, 1., uAlba); c += mix(vec3(1., .3, .12), vec3(1., .62, .26), dia) * (exp(-d * .034) * .5 + exp(-length(l * vec2(.5, 1.3)) * .016) * .3) * q; // el resplandor, más ancho que alto por la bruma
		float r = length(l * vec2(1., 1.06)); if (r < 12.5) { float g = clamp(l.y / 25. + .5 + by * .12, 0., 1.); c = mix(mix(vec3(1., .66, .3), vec3(1., .9, .62), dia), mix(vec3(.9, .22, .12), vec3(1., .62, .28), dia), floor(g * 6. + .5) / 6.); e = .35 + .5 * dia; } // el disco, más colorado abajo
		for (int i = 0; i < 3; i++) { float k = float(i), y = uHor - 9. - k * 9., x = s.x + uDist * .02 + uT * (.6 + k * .4), an = 90. + 60. * sin(k * 2.4 + 1.), m = abs(mod(x + k * 137., 310.) - 155.); float gr = (1.8 - k * .3) * sqrt(max(0., 1. - m * m / an / an)); if (abs(s.y - floor(y + sin(x * .02 + k) * 1.2)) < gr) { c = mix(c, hora(vec3(14., 18., 34.), vec3(120., 48., 66.), vec3(214., 112., 74.)) / 255., .8); e *= .2; } } } // las hilachas que lo cruzan
	float da = length(s - uAstro.xy); vec4 n = nube(0, s); if (n.a > .5) { c = vapor(n, da, by); e *= .1; }
	if (uSur > .5) for (int i = 1; i < 3; i++) { n = nube(i, s); if (n.a > .5) { c = vapor(n, da, by); e *= .1; } }
	Luces lu;
	if (uSur < .5 && uCiudad < .5) { float sube = smoothstep(0., .5, uAlba), dia = smoothstep(.5, 1., uAlba); vec3 hb = h / 255.; // el sol nace a la espalda: primero les pega a las cumbres y la luz va bajando
		lu = Luces(vec3(.42, .53, .82) * (1. - sube), mix(vec3(1.02, .42, .42), vec3(.9, .7, .5), dia) * sube * (1. - .8 * dia), vec3(1., .92, .78) * dia, hora(vec3(.02, .03, .06), vec3(.13, .1, .26), vec3(.075, .12, .27)), vec3(0.), hora(mix(m, h, .25), mix(m, h, .3), vec3(142., 160., 204.)) / 255., .3); hb = mix(hb, lu.bruma, .6 * dia);
		lu.nace *= smoothstep(uHor - mix(70., -10., smoothstep(.2, .8, uAlba)), uHor - mix(92., 30., smoothstep(.2, .8, uAlba)), s.y);
		lu.atras = vec3(1.7, .62, .34) * sube * uTarde; lu.nace *= 1. - uTarde * .9; // a la tarde quedan a contraluz, con los filos prendidos
		if (sierra(vec2(s.x + floor(uDist * .05) + uDesde, s.y - uHor + 100.), LEJANA, lu, by, c)) { c = mix(c, hb, smoothstep(uHor - 46., uHor + 6., s.y) * .5); e = 0.; }
		for (int i = 1; i < 3; i++) { n = nube(i, s); if (n.a > .5) { c = vapor(n, da, by); e *= .1; } } // estas pasan delante de los picos
		lu.luna *= .55; lu.cuanta = .35; if (sierra(vec2(s.x + floor(uDist * .1) + 20., s.y - uHor + 44.), CERCANA, lu, by, c)) { c = mix(c, hb, .06 + .2 * uAlba + smoothstep(uHor - 22., uHor + 4., s.y) * .3); e = 0.; } }
	else if (uSur < .5) { vec4 t = capa(vec2(s.x + floor(uDist * .05) + 60., s.y - uHor + 100.), 0., 104., 1280.); if (t.a > .5) { vec3 al = hora(vec3(.62), vec3(1.2, .74, .82), vec3(1.16, 1., 1.02)); float alto = smoothstep(uHor - 20., uHor - 86., s.y); c = t.rgb * mix(hora(vec3(.6), vec3(.62, .52, .8), vec3(.86, .88, 1.08)), al, alto); c = mix(c, h / 255., smoothstep(uHor - 46., uHor + 6., s.y) * .5); e = 0.; }
		for (int i = 1; i < 3; i++) { n = nube(i, s); if (n.a > .5) { c = vapor(n, da, by); e *= .1; } } // estas pasan delante de los picos
		t = capa(vec2(s.x + floor(uDist * .1) + 20., s.y - uHor + 44.), 104., 46., 1100.); if (t.a > .5) { c = mix(t.rgb * hora(vec3(.7), vec3(.95, .74, 1.05), vec3(1.25, 1.25, 1.3)), h / 255., .1 + .25 * uAlba + smoothstep(uHor - 22., uHor + 4., s.y) * .3); e = 0.; } }
	else { for (int i = 0; i < 2; i++) { float k = float(i), x = s.x + floor(uDist * (.03 + .04 * k)); float hg = 5. - k * 2. + floor(ru(vec2(x * .02, k * 9.)) * (5. - k) + (k > .5 ? hh(vec2(x, 4.)) * 2.2 : 0.)); if (s.y > uHor - hg) { c = mix(hora(vec3(9., 15., 26.), vec3(60., 34., 52.), vec3(150., 78., 60.)), h, .28 * uAlba * (1. - k * .5)) / 255. * (1. - .25 * k); e = 0.;
			if (k > .5) { float gr = step(.62, ru(vec2(x * .015, 31.))); if (hh(vec2(x, floor(s.y))) > .93 && gr > .5) { c = mix(c, vec3(1., .8, .45), noche); e = noche * .5; } } } } }
	ALBEDO = sale(-log(1. - min(c, vec3(.97))) / 1.75 + c * e * 1.6); }
