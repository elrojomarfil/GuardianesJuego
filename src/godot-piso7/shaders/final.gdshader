shader_type canvas_item;
// El armado: escena, reflejos en el piso, aire, resplandor y revelado.
render_mode unshaded;
uniform sampler2D uE : filter_linear, repeat_disable; uniform sampler2D uGuia : filter_nearest, repeat_disable; uniform sampler2D uAire : filter_linear, repeat_disable; uniform sampler2D uB1 : filter_linear, repeat_disable; uniform sampler2D uB2 : filter_linear, repeat_disable; uniform sampler2D uSil : filter_nearest, repeat_disable;
uniform vec3 uEye; uniform vec2 uR; uniform float uT; uniform float uCamX; uniform float uHurt; uniform float uFlash; uniform float uNegro; uniform float uHdr; uniform vec3 uCerca = vec3(.5, .5, 1.); /* a dónde y cuánto se acerca la cámara en el remate */ const float PISO = 183.; const float D = 400.; const float uZF = 84.;
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
#include "revelado.gdshaderinc"
uniform float uPixel = 0.; // 1: solo la escena, a un tamaño de píxel (cada uno es el promedio de sus muestras), sin aire ni tono: los suma luces.gdshader
vec3 esc(vec2 s) { if (uPixel > .5) { ivec2 z = textureSize(uE, 0); int k = max(1, z.y / int(uR.y)); ivec2 o = ivec2(floor(s)) * k; vec3 a = vec3(0.); for (int y = 0; y < k; y++) for (int x = 0; x < k; x++) { vec3 m = texelFetch(uE, clamp(o + ivec2(x, y), ivec2(0), z - 1), 0).rgb; a += uHdr > .5 ? min(m, vec3(1.5)) : min(saca(m), vec3(1.5)); } return a / float(k * k); } vec3 c = textureLod(uE, s / uR, 0.).rgb; return uHdr > .5 ? min(c, vec3(4.)) : saca(c); }
void fragment() { vec2 v = uCerca.xy + (UV - uCerca.xy) / uCerca.z, s = v * uR; vec3 c = esc(s); float ea = texelFetch(uGuia, ivec2(s), 0).b;
	if (ea > .02 && s.y > uEye.y + 4.) { vec2 dir = (s - uEye.xy) / D; float zp = (PISO - s.y) / dir.y, xp = s.x + dir.x * zp; vec3 r = vec3(0.); float hit = 0.;
		if (zp < -1.) { vec2 q = vec2(s.x, 2. * PISO - s.y); q.x += (hh(vec2(floor(xp + uCamX), floor(zp))) - .5) * 1.5; if (textureLod(uSil, q / uR, 0.).g > .4) { r = esc(q); hit = 1.; } }
		if (hit < .5) { vec2 q = s + dir * uZF; q.y = 2. * PISO - q.y; vec2 p = uEye.xy + (q - uEye.xy) * D / (D + uZF); p.x += (hh(vec2(floor(xp + uCamX), floor(zp) + 7.)) - .5) * 2.; if (p.y > 0.) r = esc(p) * .8; }
		c += min(r, vec3(1.6)) * ea * .5 * mix(.45, 1., smoothstep(-160., uZF, zp)); }
	if (uPixel < .5) c += aire(uAire, uB1, uB2, v, uR, uFlash);
	if (uPixel > .5) COLOR = vec4(sqrt(1. - exp(-c * 1.75)), 1.); else {
	c = mix(c, vec3(.8, .05, .05), uHurt * .26 * smoothstep(.35, 1., length(UV - .5) * 1.4));
	c = 1. - exp(-c * 1.75); c = tono(c);
	c *= 1. - smoothstep(.5 - (uCerca.z - 1.) * .4, 1.1, length((UV - .5) * vec2(1.2, 1.))) * .9; c += (hh(FRAGCOORD.xy + fract(uT * 7.) * 91.) - .5) * .012; COLOR = vec4(c * (1. - uNegro), 1.); } }
