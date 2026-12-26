// Las técnicas que propuso Cris, cada una con su perilla de 0 a 1: ruido procedural, relieve (normal mapping), sombras suaves. Los reflejos y la oclusión
// ambiental van en el armado (final_tecnicas.gdshader), porque necesitan la imagen entera.
uniform float uRuidoK = 0.; uniform float uNormal = 0.; uniform float uSuave = 0.;
uniform sampler2D uRuido : filter_linear, repeat_enable; // ruido de FastNoiseLite que empalma consigo mismo: rojo, manchas grandes; verde, detalle
float mancha(vec2 p) { return textureLod(uRuido, p / 760., 0.).r * .72 + textureLod(uRuido, p / 170., 0.).g * .28; }
// Dónde se junta agua en la calle, de 0 a 1. p: x del mundo y profundidad (los charcos se ven alargados porque el piso está de canto).
float charco(vec2 p) { return smoothstep(.5, .57, mancha(p * vec2(1., 2.2))) * uRuidoK; }
// Cuánto oscurece la humedad: sube del piso por las paredes, chorrea desde arriba y deja el asfalto más negro donde está mojado.
float humedad(vec2 p, vec3 P, vec3 N, float moja) { if (uRuidoK <= 0.) return 1.; if (abs(N.y) > .5) return 1. - .42 * moja - .16 * uRuidoK * smoothstep(.42, .55, mancha(p * 1.7 + 90.));
	float alto = PISO - P.y, sube = smoothstep(4., -10., alto - 46. * mancha(p * vec2(2.4, .5))), baja = smoothstep(.52, .66, mancha(p * vec2(4.2, .34) + 40.)); return 1. - uRuidoK * (.34 * sube + .2 * baja); }
#ifdef TECNICAS
// La luz de los faroles viene calculada de Blender, sin dirección: acá se busca de qué lado llega, para que el relieve la reciba de ese lado.
float hacia_los_faroles(vec3 P, vec3 N, vec3 Nl) { float a = .06, b = .06; for (int i = 0; i < 8; i++) { vec4 q = uLp[i]; if (q.w <= 0.) continue; vec3 v = q.xyz - P; float d = length(v), f = max(0., 1. - d / (q.w * 1.5)); f *= f; v /= d; a += f * (max(dot(N, v), 0.) + .12); b += f * (max(dot(Nl, v), 0.) + .12); } return mix(1., clamp(a / b, .3, 2.2), uNormal); }
#endif
