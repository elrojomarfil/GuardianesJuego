shader_type spatial;
// Un sprite parado en z = 0 con su mapa de relieve. uCuadro: x, y, ancho y alto en la hoja. uPos: esquina de arriba a la izquierda (del piso).
render_mode unshaded, cull_disabled;
#include "luz.gdshaderinc"
uniform vec3 uAmb; uniform vec3 uCie; uniform float uPasos = 14.;
uniform sampler2D uHoja : filter_nearest, repeat_disable; uniform sampler2D uRelieve : filter_nearest, repeat_disable;
uniform vec4 uCuadro; uniform vec2 uPos; uniform float uEspejo; uniform float uGolpe; uniform float uHondoZ; uniform int uApagados = 0; uniform vec3 uApaga[35]; uniform float uVerde = 0.; uniform float uDestello = 0.; uniform float uDeshace; // de 0 a 1: el cuerpo de un poseído que se deshace, píxel por píxel
void fragment() {
	vec2 q = floor(UV * uCuadro.zw), s = q; if (uEspejo > .5) s.x = uCuadro.z - 1. - q.x; ivec2 e = ivec2(uCuadro.xy + s);
	vec4 t = texelFetch(uHoja, e, 0); if (t.a < .3) discard; float az = fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453) * .8 + .2 * (1. - q.y / uCuadro.w); if (az < uDeshace) discard; vec3 al = t.rgb * vec3(.925, .94, 1.); al *= al * .35 + .65;
	bool ve = t.g > t.r * 1.5 && t.g > t.b * 1.1; float prende = ve ? uVerde * smoothstep(.4, .85, t.g) : 0.; if (ve) for (int i = 0; i < uApagados; i++) if (distance(s + .5, uApaga[i].xy) < uApaga[i].z * 2.6 + 1.) { al = vec3(.17, .13, .16) * (.6 + t.g); prende = 0.; break; } // los forúnculos del Conglomerado: con luz propia, o ya reventados
	vec4 nm = texelFetch(uRelieve, e, 0); vec3 N = vec3(0., 0., -1.); float bri = 0.; if (nm.a > .6) { vec2 m = nm.rg * 2. - 1.; if (uEspejo > .5) m.x = -m.x; N = normalize(vec3(m * 1.25, -sqrt(max(.05, 1. - dot(m, m))))); bri = nm.b; }
	vec2 c = uPos + q + .5 - vec2(uCamX, 0.); vec3 P = vec3(c, uHondoZ); float by = bay(floor(uPos) + q);
	vec3 L = uAmb * (1.75 + .85 * (-N.y) - .35 * N.x) + uCie * max(0., -N.y);
	float lu = luna(P, 1.); L += uLunaC * lu * (.42 + .5 * max(dot(N, normalize(-uLunaD * vec3(1, 1, -.6))), 0.)); L += uLunaC * lu * 1.1 * pow(max(0., dot(N, normalize(-uLunaD * vec3(1, 1, -.1)))), 3.) * (.5 + bri);
	if (uLamp.w > 0.) { float th, d; float I = haz_de(P, 0., 1., th, d) * .8 + derrame(th, d) * .5; vec3 l = normalize(vec3(uLamp.xy, -26.) - P); I *= (max(dot(N, l), 0.) * .94 + .06) * muro(vec3(uLamp.xy, uLampZ), P) * uLamp.w; L += uLampC * esc2(I, uPasos, by) * (1. + bri * pow(max(dot(N, normalize(l + vec3(0, 0, -1))), 0.), 14.) * 1.6); }
	for (int i = 0; i < 8; i++) { vec4 w = uLp[i]; if (w.w <= 0.) continue; vec3 v = w.xyz - P; v.z = min(v.z, -16.); float d = length(v); if (d > w.w) continue; float f = 1. - d / w.w; f *= f; L += uLc[i].rgb * f * (max(dot(N, v / d), 0.) * .85 + .2) * (uLc[i].w > .5 ? muro(w.xyz, P) : 1.); }
	L *= 1. / (1. + max(0., dot(L, vec3(.3, .55, .15)) - .75) * .62); L = max(L, vec3(prende)); L *= 1. + uGolpe * 3.; if (uDeshace > 0.) L += vec3(.1, .9, .3) * smoothstep(.12, 0., az - uDeshace);
	ALBEDO = mix(sale((al * L)), vec3(.6, .62, .57) * (.5 + .5 * al), uDestello); }
