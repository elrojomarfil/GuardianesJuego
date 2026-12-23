shader_type spatial;
// La fogata: llamas de un píxel del juego en cuatro tonos, que suben y se cortan, con alguna chispa.
render_mode unshaded, cull_disabled;
#include "luz.gdshaderinc"
const vec2 LADO = vec2(26., 36.);
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float nn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(hh(i), hh(i + vec2(1, 0)), f.x), mix(hh(i + vec2(0, 1)), hh(i + vec2(1, 1)), f.x), f.y); }
void fragment() { float t = floor(uT * 14.) / 14.; vec2 p = floor(vec2(UV.x, 1. - UV.y) * LADO); float x = p.x - LADO.x * .5 + .5, y = p.y;
	x += (nn(vec2(y * .16 - t * 3.2, 3.)) - .5) * y * .34; // se mece más arriba que abajo
	float an = 9.5 * (1. - y / 27.) * (.75 + .5 * nn(vec2(x * .5 + 40., t * 2.))), f = 1. - abs(x) / max(an, .1) - y * .012 + (nn(vec2(x * .42, y * .24 - t * 5.5)) - .5) * 1.15;
	vec3 c = f > .78 ? vec3(1., .93, .62) : f > .48 ? vec3(1., .67, .2) : f > .2 ? vec3(.96, .36, .08) : vec3(.6, .12, .04); bool hay = f > .02 && y < 28.;
	for (int i = 0; i < 5; i++) { float s = float(i), k = fract(uT * (.35 + .1 * s) + s * .37); vec2 q = floor(vec2(LADO.x * .5 + sin(uT * 2. + s * 9.) * (2. + k * 7.), 6. + k * 30.)); if (p == q && k < .95) { hay = true; c = vec3(1., .55, .2) * (1.2 - k); } }
	if (!hay) discard; ALBEDO = sale(c * 1.9); }
