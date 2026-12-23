// Cuánta luz recibe un punto P de una superficie que mira hacia N. by: tramado del texel.
uniform vec3 uAmb; uniform vec3 uCie; uniform float uPasos = 14.;
// luz: lo que calculó Blender para ese punto. rgb = lo que rebota de la luna y del cartel; a = cuán abierto está (los rincones quedan oscuros).
uniform float uRebote = 1.; uniform float uRincon = 1.;
vec3 ilumina_con(vec3 P, vec3 N, float by, vec4 luz) {
	float ab = mix(1., luz.a, uRincon); vec3 L = uAmb + uCie * max(0., -N.y); L *= 1. - .35 * smoothstep(0., uZF * 1.6, P.z + 40.);
	float re = dot(luz.rgb, vec3(.34)); if (re > .0005) L += luz.rgb / re * esc2(re * uRebote, uPasos * 2.5, by);
	L *= ab;
	if (N.y < -.5 && P.y > PISO - 1. && abs(P.z) < 13.) { float s = 0.; for (int i = -2; i <= 2; i++) s += silu(vec2(P.x + float(i) * 2., PISO - 3.)).g; float k = 1. - abs(P.z + 1.) / 13.; L *= 1. - .8 * min(1., s * .3) * k; }
	float lu = luna(P, 1.); if (lu > 0.) { float nl = max(dot(N, normalize(-uLunaD)), 0.) * .9 + .1 * step(0., -N.z); if (P.z > uZF - 1.5) nl = 0.; lu *= nl * lunaSombra(P, .08); L += uLunaC * esc2(lu, uPasos, by); }
	if (uLamp.w > 0.) { float th, d; float I = haz(P, th, d); I += derrame(th, d); if (I > .002) { vec3 l = normalize(vec3(uLamp.xy, uLampZ) - P); float nl = max(dot(N, l), 0.); I *= (nl * .8 + .2 * smoothstep(-.3, .2, dot(N, l))) * muro(vec3(uLamp.xy, uLampZ), P) * uLamp.w * mix(1., ab, .45); L += uLampC * esc2(I, uPasos, by); } }
	for (int i = 0; i < 8; i++) { vec4 q = uLp[i]; if (q.w <= 0.) continue; vec3 v = q.xyz - P; float d = length(v); if (d > q.w) continue; float f = 1. - d / q.w; f *= f; float nl = max(dot(N, v / d), 0.) * .8 + .2; float I = f * nl * (uLc[i].w > .5 ? muro(q.xyz, P) : 1.) * mix(1., ab, .7); L += uLc[i].rgb * esc2(I, uPasos * 1.6, by); }
	return L; }
vec3 ilumina(vec3 P, vec3 N, float by) { return ilumina_con(P, N, by, vec4(0., 0., 0., 1.)); } // personajes y cosas que se mueven
