// Cuánta luz recibe un punto P de una superficie que mira hacia N. by: tramado del texel.
uniform vec3 uAmb; uniform vec3 uCie; uniform float uPasos = 14.;
// luz: lo que calculó Blender para ese punto. rgb = lo que rebota de la luna y del cartel; a = cuán abierto está (los rincones quedan oscuros).
uniform vec3 uFaro = vec3(1., .6, .28); // el color de faroles, ventanas y fogones, con su titilar
float uRel2(vec3 N, float nl) { return clamp(.55 + nl * .9, .5, 1.35); } // el relieve de los píxeles, sobre la luz ya calculada
uniform float uRebote = 1.; uniform float uRincon = 1.;
// La sombra de la linterna, en su profundidad: lo que hay entre la luz y P, sea Ramírez (uSil) o un mueble (uProf, la distancia de cada píxel).
// Queda pegada a lo que la hace, sobre el piso y lo de atrás; no se dibuja una silueta grande en la pared.
uniform sampler2D uProf : filter_nearest, repeat_disable; uniform float uSombra; const int PASOS_S = 18;
float sombra(vec3 P) { vec3 a = vec3(uLamp.xy, uLampZ); float d = length(P - a), s = 0.;
	for (int i = 0; i < PASOS_S; i++) { float t = (float(i) + .5) / float(PASOS_S); if (d * t < 12.) continue; vec3 m = mix(a, P, t); float w = smoothstep(150., 35., d * (1. - t)); if (w <= 0.) continue; // lejos de lo que la hace, la sombra se deshace
		s = max(s, w * silu(m.xy).r * smoothstep(34., 12., abs(m.z)));
		vec2 q = (uEye.xy + (m.xy - uEye.xy) * DIST / (DIST + m.z)) / uR; if (q.x < 0. || q.x > 1. || q.y < 0. || q.y > 1.) continue;
		vec2 g = textureLod(uProf, q, 0.).rg; float dz = m.z - ((g.r * 255. + g.g) / 255. * 1000. - 350.); s = max(s, w * .85 * smoothstep(3., 9., dz) * smoothstep(46., 30., dz)); }
	return 1. - s * uSombra; }
vec3 ilumina_con(vec3 P, vec3 N, float by, vec4 luz) {
	float ab = mix(1., luz.a, uRincon); vec3 L = uAmb + uCie * max(0., -N.y); L *= 1. - .35 * smoothstep(0., uZF * 1.6, P.z + 40.);
	if (uExt > .5) { // al aire libre: rojo, la luna que llega; verde, los faroles; azul, lo que rebota. Con alfa 2, algo que se mueve: se calcula acá
		bool suelta = luz.a > 1.5; vec3 M = normalize(-uLunaD); float nl = max(dot(N, M), 0.), lu = suelta ? nl * .85 + .1 : luz.r * uRel2(N, nl) + .045 * ab; L = (uAmb + uCie * max(0., -N.y)) * min(1., ab * .8 + .2);
		L += uLunaC * (esc2(lu * lunaSombra(P, .08), uPasos, by) + luz.b * .33) + uFaro * esc2(suelta ? 0. : luz.g * 4., uPasos * 1.6, by);
		if (N.y < -.5 && P.y > PISO - 1. && abs(P.z) < 13.) { float s = 0.; for (int i = -2; i <= 2; i++) s += silu(vec2(P.x + float(i) * 2., PISO - 3.)).g; L *= 1. - .7 * min(1., s * .3) * (1. - abs(P.z + 1.) / 13.); }
		for (int i = 0; i < 8; i++) { vec4 q = uLp[i]; if (q.w <= 0. || (!suelta && uLc[i].w > .29 && uLc[i].w < .31)) continue; vec3 v = q.xyz - P; float d = length(v); if (d > q.w) continue; float f = 1. - d / q.w; L += uLc[i].rgb * esc2(f * f * (max(dot(N, v / d), 0.) * .8 + .2) * mix(1., ab, .7), uPasos * 1.6, by); }
		return L; }
	float re = dot(luz.rgb, vec3(.34)); if (re > .0005) L += luz.rgb / re * esc2(re * uRebote, uPasos * 2.5, by);
	L *= ab;
	if (N.y < -.5 && P.y > PISO - 1. && abs(P.z) < 13.) { float s = 0.; for (int i = -2; i <= 2; i++) s += silu(vec2(P.x + float(i) * 2., PISO - 3.)).g; float k = 1. - abs(P.z + 1.) / 13.; L *= 1. - .8 * min(1., s * .3) * k; }
	float lu = luna(P, 1.); if (lu > 0.) { float nl = max(dot(N, normalize(-uLunaD)), 0.) * .9 + .1 * step(0., -N.z); if (P.z > uZF - 1.5) nl = 0.; lu *= nl * lunaSombra(P, .08); L += uLunaC * esc2(lu, uPasos, by); }
	if (uLamp.w > 0.) { float th, d; float I = haz(P, th, d); I += derrame(th, d); if (I > .002) { vec3 l = normalize(vec3(uLamp.xy, uLampZ - 34.) - P); float nl = max(dot(N, l), 0.); I *= (nl * .8 + .2 * smoothstep(-.3, .2, dot(N, l))) * muro(vec3(uLamp.xy, uLampZ), P) * uLamp.w * mix(1., ab, .45); if (uSombra > 0. && I > .05) I *= sombra(P); L += uLampC * esc2(I, uPasos, by); } }
	for (int i = 0; i < 8; i++) { vec4 q = uLp[i]; if (q.w <= 0.) continue; vec3 v = q.xyz - P; float d = length(v); if (d > q.w) continue; float f = 1. - d / q.w; f *= f; float nl = max(dot(N, v / d), 0.) * .8 + .2; float I = f * nl * (uLc[i].w > .5 ? muro(q.xyz, P) : 1.) * mix(1., ab, .7); L += uLc[i].rgb * esc2(I, uPasos * 1.6, by); }
	return L; }
vec3 ilumina(vec3 P, vec3 N, float by) { return ilumina_con(P, N, by, vec4(0., 0., 0., uExt > .5 ? 2. : 1.)); } // personajes y cosas que se mueven
