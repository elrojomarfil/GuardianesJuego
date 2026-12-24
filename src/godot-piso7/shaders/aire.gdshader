shader_type canvas_item;
// El aire: la linterna y la luna vistas de costado, con las siluetas que las cortan. Se calcula a un píxel del juego.
render_mode unshaded, blend_disabled;
#include "luz.gdshaderinc"
#include "nubes.gdshaderinc"
uniform sampler2D uGuia : filter_nearest, repeat_disable; uniform vec4 uVol; uniform float uFlo; uniform float uHalo = .13; /* el resplandor de los faroles en el aire */ const int PL = 12; const int PH = 9;
void fragment() { vec2 s = floor(UV * uR) + .5; vec4 g = texelFetch(uGuia, ivec2(s), 0); float zs = min((g.r * 255. + g.g) / 255. * 1000. - 350., uZF); if (g.r + g.g < .001) zs = uZF; vec2 dir = (s - uEye.xy) / DIST; float by = bay(s); vec3 c = vec3(0.);
	if (uExt > .5) { float z1 = min(zs, 700.), z0 = -120., st = (z1 - z0) / 9., a = 0.; // la bruma, baja, que se mueve despacio
		for (int i = 0; i < 9; i++) { float z = z0 + (float(i) + by) * st; vec3 p = vec3(s + dir * z, z); float hh = PISO - p.y; if (hh < -2.) continue; a += exp(-max(0., hh) / uNiebla.z * 2.2) * (.25 + 1.1 * n3(vec3((p.x + uCamX) * .012 + uT * .05, p.y * .03, p.z * .012 - uT * .02))) * (p.z < 0. ? lunaSombra(p, .45) : 1.); } c += uNieC * a * st * uNiebla.w;
		c += uAstroC * rayos(floor(s), by) * smoothstep(-60., 640., zs); } // los rayos de la luna o del sol, que pasan entre las nubes
	if (uVen.z > 0. && uExt < .5) { float z0 = -150., st = (zs - z0) / float(PL), a = 0.; for (int i = 0; i < PL; i++) { float z = z0 + (float(i) + by) * st; vec3 p = vec3(s + dir * z, z); if (p.y > PISO || p.y < TECHO) continue; float l = luna(p, 1.6); if (l > 0.) a += l * lunaSombra(p, uVol.w) * (.55 + .9 * n3(vec3(p.x + uCamX, p.y, p.z) * .035 + vec3(uT * .12, -uT * .05, 0.))); } c += uLunaC * a * st * uVol.x; }
	if (uLamp.w > 0.) { vec2 q = s - uLamp.xy; float d2 = length(q); if (d2 < uLampK.x * 1.1) { float zc = d2 * uLampK.y, r = d2 * .40 + 3., z0 = zc - r, z1 = min(zc + r, zs); if (z1 > z0) { float st = (z1 - z0) / float(PH), a = 0.;
		for (int i = 0; i < PH; i++) { float z = z0 + (float(i) + by) * st; vec3 p = vec3(s + dir * z, z); if (p.y > PISO || p.y < TECHO) continue; float th, d; float I = haz(p, th, d); if (I < .003) continue; I *= muro(vec3(uLamp.xy, uLampZ), p) * (.35 + 1.3 * n3(vec3(p.x + uCamX, p.y, p.z) * .05 + vec3(-uT * .2, uT * .06, uT * .1)));
			float tap = 0.; for (int k = 1; k <= 8; k++) { float t = (float(k) - .5 + by * .6) / 8.; vec3 m = mix(vec3(uLamp.xy, uLampZ), p, t); if (d * t > 6.) tap = max(tap, silu(m.xy).r * smoothstep(30., 8., abs(m.z))); } a += I * (1. - tap * .92); }
		c += uLampC * a * st * uFlo * uLamp.w * 30. / (r + 9.); } } }
	for (int i = 0; i < 8; i++) { vec4 q = uLp[i]; if (q.w <= 0. || uLc[i].w < .25) continue; float t = clamp(q.z, -120., zs); vec3 p = vec3(s + dir * t, t); float d = length(p - q.xyz); if (d < q.w) { float f = 1. - d / q.w; c += uLc[i].rgb * f * f * f * (uExt > .5 ? uHalo : .05) * muro(q.xyz, p); } }
	COLOR = vec4(guarda(c), 1.); }
