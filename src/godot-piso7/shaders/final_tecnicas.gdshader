shader_type canvas_item;
// final.gdshader con reflejos de verdad y oclusión ambiental (ver tecnicas.gdshaderinc).
render_mode unshaded;
uniform sampler2D uE : filter_linear, repeat_disable; uniform sampler2D uGuia : filter_nearest, repeat_disable; uniform sampler2D uAire : filter_linear, repeat_disable; uniform sampler2D uB1 : filter_linear, repeat_disable; uniform sampler2D uB2 : filter_linear, repeat_disable; uniform sampler2D uSil : filter_nearest, repeat_disable;
uniform vec3 uEye; uniform vec2 uR; uniform float uT; uniform float uCamX; uniform float uHurt; uniform float uFlash; uniform float uNegro; uniform float uHdr; uniform vec3 uCerca = vec3(.5, .5, 1.); /* a dónde y cuánto se acerca la cámara en el remate */ const float PISO = 183.; const float D = 400.; const float uZF = 84.;
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
#include "revelado.gdshaderinc"
#include "tecnicas.gdshaderinc"
uniform float uPixel = 0.; // 1: solo la escena, a un tamaño de píxel (cada uno es el promedio de sus muestras), sin aire ni tono: los suma luces.gdshader
vec3 esc(vec2 s) { if (uPixel > .5) { ivec2 z = textureSize(uE, 0); int k = max(1, z.y / int(uR.y)); ivec2 o = ivec2(floor(s)) * k; vec3 a = vec3(0.); for (int y = 0; y < k; y++) for (int x = 0; x < k; x++) { vec3 m = texelFetch(uE, clamp(o + ivec2(x, y), ivec2(0), z - 1), 0).rgb; a += uHdr > .5 ? min(m, vec3(1.5)) : min(saca(m), vec3(1.5)); } return a / float(k * k); } vec3 c = textureLod(uE, s / uR, 0.).rgb; return uHdr > .5 ? min(c, vec3(4.)) : saca(c); }
uniform float uReflejo = 0.; uniform float uOclu = 0.; uniform int uMuestras = 24; // cuántos pasos da el reflejo: menos en el celu
float hondo(vec2 q) { vec2 g = texelFetch(uGuia, ivec2(q), 0).rg; return (g.r * 255. + g.g) / 255. * 1000. - 350.; } // la distancia de lo que se ve en q
// Los rincones: cuánto tapan a un punto los que tiene alrededor. De a pares enfrentados, para que un plano de canto no se oscurezca solo.
float rincon(vec2 s) { float z = hondo(s), o = 0.; if (z > 620.) return 0.; for (int i = 0; i < 12; i++) { float a = (float(i % 4) + .5 * float(i / 4)) * .785, r = float(i / 4) * 3. + 2.; vec2 d = vec2(cos(a), sin(a)) * r; vec2 A = s + d, B = s - d; if (min(min(A.x, A.y), min(B.x, B.y)) < 0. || max(A.x, B.x) >= uR.x || max(A.y, B.y) >= uR.y) continue; float za = z - hondo(A), zb = z - hondo(B), m = (za + zb) * .5; o += smoothstep(1., 9., m) * smoothstep(40., 16., max(za, zb)); } return min(1., o / 5.); }
// El reflejo de verdad: el rayo rebota en el piso y avanza hasta chocar con algo de lo que se ve; si no choca, refleja el cielo.
vec3 espejo(vec2 s, vec2 dir, float zp, out float lejos) { float a = zp, b, paso = 10.; lejos = 1.; vec2 q = s; for (int i = 0; i < uMuestras; i++) { b = a + paso; vec3 P = vec3(uEye.xy + dir * (D + b), b); P.y = 2. * PISO - P.y; q = uEye.xy + (P.xy - uEye.xy) * D / (D + b); if (q.y < 1. || q.x < 0. || q.x >= uR.x) break; float z = hondo(q); if (z < b + 1. && z > a - 26.) { lejos = clamp((b - zp) / 420., 0., 1.); return esc(q); } a = b; paso *= uMuestras > 16 ? 1.12 : 1.3; if (b > 900.) break; }
	return esc(clamp(q, vec2(0., 1.), uR - 1.)) * .8; }
// Si en s se ve el piso, y no un auto ni las piernas de alguien que están adelante.
bool es_piso(vec2 s) { float zp = (PISO - s.y) * D / (s.y - uEye.y); return abs(hondo(s) - zp) < 7. + abs(zp) * .12 && textureLod(uSil, s / uR, 0.).g < .4; }
void fragment() { vec2 v = uCerca.xy + (UV - uCerca.xy) / uCerca.z, s = v * uR; vec3 c = esc(s); float ea = texelFetch(uGuia, ivec2(s), 0).b;
	if (uOclu > 0. && uPixel > .5) c *= 1. - uOclu * .62 * pocos(rincon(s), 3.);
	if (uReflejo * uAgua > 0. && uPixel > .5 && ea > uDesde && s.y > uEye.y + 4. && es_piso(s)) { vec2 dir = (s - uEye.xy) / D; float zp = (PISO - s.y) / dir.y, xp = s.x + dir.x * zp; vec2 w = vec2(xp + uCamX, zp);
		float ch = uRuidoK > 0. ? charco(w) : .35, t = uT * 2.2; vec2 o = vec2(sin(w.y * .7 + t + sin(w.x * .13) * 2.), 0.) * mix(1.6, .5, ch); o = floor(o + .5); // el agua tiembla, de a píxeles enteros
		vec3 r = vec3(0.); float lj = 0.; vec2 q0 = vec2(s.x + o.x, 2. * PISO - s.y);
		if (zp < -1. && textureLod(uSil, q0 / uR, 0.).g > .4) r = esc(q0); else { float x; r = espejo(s + o, dir + o / D, zp, lj); // en lo mojado el reflejo se estira para abajo; en el charco es un espejo
			if (ch < .8) { vec3 u = espejo(s + o * 2. + vec2(0., 3.), (s + vec2(0., 3.) - uEye.xy) / D, (PISO - s.y - 3.) / ((s.y + 3. - uEye.y) / D), x); r = mix((r + u) * .5, r, ch); } }
		float ras = mix(.55, 1., smoothstep(-150., 90., zp)); c = c * (1. - .35 * ch * uReflejo) + min(r, vec3(2.)) * uReflejo * uAgua * mix(.26, .8, ch) * ras * (1. - lj * .35); }
	else if (ea > .02 && s.y > uEye.y + 4.) { vec2 dir = (s - uEye.xy) / D; float zp = (PISO - s.y) / dir.y, xp = s.x + dir.x * zp; vec3 r = vec3(0.); float hit = 0.;
		if (zp < -1.) { vec2 q = vec2(s.x, 2. * PISO - s.y); q.x += (hh(vec2(floor(xp + uCamX), floor(zp))) - .5) * 1.5; if (textureLod(uSil, q / uR, 0.).g > .4) { r = esc(q); hit = 1.; } }
		if (hit < .5) { vec2 q = s + dir * uZF; q.y = 2. * PISO - q.y; vec2 p = uEye.xy + (q - uEye.xy) * D / (D + uZF); p.x += (hh(vec2(floor(xp + uCamX), floor(zp) + 7.)) - .5) * 2.; if (p.y > 0.) r = esc(p) * .8; }
		c += min(r, vec3(1.6)) * ea * .5 * mix(.45, 1., smoothstep(-160., uZF, zp)); }
	if (uPixel < .5) c += aire(uAire, uB1, uB2, v, uR, uFlash);
	if (uPixel > .5) COLOR = vec4(sqrt(1. - exp(-c * 1.75)), 1.); else {
	c = mix(c, vec3(.8, .05, .05), uHurt * .26 * smoothstep(.35, 1., length(UV - .5) * 1.4));
	c = 1. - exp(-c * 1.75); c = tono(c);
	c *= 1. - smoothstep(.5 - (uCerca.z - 1.) * .4, 1.1, length((UV - .5) * vec2(1.2, 1.))) * .9; c += (hh(FRAGCOORD.xy + fract(uT * 7.) * 91.) - .5) * .012; COLOR = vec4(c * (1. - uNegro), 1.); } }
