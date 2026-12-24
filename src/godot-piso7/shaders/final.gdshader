shader_type canvas_item;
// El armado: escena, reflejos en el piso, aire, resplandor y revelado.
render_mode unshaded;
uniform sampler2D uE : filter_linear, repeat_disable; uniform sampler2D uGuia : filter_nearest, repeat_disable; uniform sampler2D uAire : filter_linear, repeat_disable; uniform sampler2D uB1 : filter_linear, repeat_disable; uniform sampler2D uB2 : filter_linear, repeat_disable; uniform sampler2D uSil : filter_nearest, repeat_disable;
uniform vec3 uEye; uniform vec2 uR; uniform float uT; uniform float uCamX; uniform float uHurt; uniform float uFlash; uniform float uNegro; uniform float uHdr; uniform vec3 uCerca = vec3(.5, .5, 1.); /* a dónde y cuánto se acerca la cámara en el remate */ const float PISO = 183.; const float D = 400.; const float uZF = 84.;
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec3 saca(vec3 s) { return s * s * 4.; }
uniform float uPixel = 0.; // 1: un solo tamaño de píxel; cada uno es el promedio de lo que la escena tiene adentro
vec3 esc(vec2 s) { if (uPixel > .5) { ivec2 z = textureSize(uE, 0); int k = max(1, z.y / int(uR.y)); ivec2 o = ivec2(floor(s)) * k; vec3 a = vec3(0.); for (int y = 0; y < k; y++) for (int x = 0; x < k; x++) { vec3 m = texelFetch(uE, clamp(o + ivec2(x, y), ivec2(0), z - 1), 0).rgb; a += uHdr > .5 ? min(m, vec3(1.5)) : min(saca(m), vec3(1.5)); } return a / float(k * k); } vec3 c = textureLod(uE, s / uR, 0.).rgb; return uHdr > .5 ? min(c, vec3(4.)) : saca(c); }
void fragment() { vec2 v = uCerca.xy + (UV - uCerca.xy) / uCerca.z, s = v * uR; vec3 c = esc(s); float ea = texelFetch(uGuia, ivec2(s), 0).b;
	if (ea > .02 && s.y > uEye.y + 4.) { vec2 dir = (s - uEye.xy) / D; float zp = (PISO - s.y) / dir.y, xp = s.x + dir.x * zp; vec3 r = vec3(0.); float hit = 0.;
		if (zp < -1.) { vec2 q = vec2(s.x, 2. * PISO - s.y); q.x += (hh(vec2(floor(xp + uCamX), floor(zp))) - .5) * 1.5; if (textureLod(uSil, q / uR, 0.).g > .4) { r = esc(q); hit = 1.; } }
		if (hit < .5) { vec2 q = s + dir * uZF; q.y = 2. * PISO - q.y; vec2 p = uEye.xy + (q - uEye.xy) * D / (D + uZF); p.x += (hh(vec2(floor(xp + uCamX), floor(zp) + 7.)) - .5) * 2.; if (p.y > 0.) r = esc(p) * .8; }
		c += min(r, vec3(1.6)) * ea * .5 * mix(.45, 1., smoothstep(-160., uZF, zp)); }
	vec3 a = vec3(0.); vec2 ba = floor(s); for (int y = 0; y < 2; y++) for (int x = 0; x < 2; x++) a += saca(textureLod(uAire, (ba + vec2(float(x), float(y)) * 2.) / uR, 0.).rgb); c += a * .25;
	c += (saca(texture(uB1, v).rgb) * .6 + saca(texture(uB2, v).rgb) * .8) * .75; c += vec3(.9, .7, .45) * uFlash * .05;
	c = mix(c, vec3(.8, .05, .05), uHurt * .26 * smoothstep(.35, 1., length(UV - .5) * 1.4));
	c = 1. - exp(-c * 1.75); float l = dot(c, vec3(.299, .587, .114)); c = mix(c, c * vec3(.86, .97, 1.12) + vec3(0., .006, .018), 1. - smoothstep(0., .5, l)); c = mix(c, c * c * (3. - 2. * c), .35);
	c *= 1. - smoothstep(.5 - (uCerca.z - 1.) * .4, 1.1, length((UV - .5) * vec2(1.2, 1.))) * .9; c += (hh(FRAGCOORD.xy + fract(uT * 7.) * 91.) - .5) * .012; COLOR = vec4(c * (1. - uNegro), 1.); }
