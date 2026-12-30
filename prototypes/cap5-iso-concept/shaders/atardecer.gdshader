// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// El cielo del campamento, para la vuelta que da la cámara al llegar: la cordillera con el relieve de verdad (la del juego publicado) y la última luz atrás.
#include "sierra.gdshaderinc"
uniform float tarde = 1.0;
uniform vec2 uR = vec2(642., 362.);
uniform float abre = 0.35; // la tangente de medio campo de visión, de alto
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const float LEJOS = -.99999;
#else
const float LEJOS = .00001;
#endif
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { POSITION = vec4(VERTEX.xy * 2., LEJOS, 1.); }
void fragment() {
	vec3 r = normalize(mat3(INV_VIEW_MATRIX) * vec3((SCREEN_UV * vec2(2., -2.) + vec2(-1., 1.)) * abre * vec2(uR.x / uR.y, 1.), -1.)); float grado = uR.y / degrees(2. * atan(abre)); // píxeles por grado; el rayo sale de la pantalla porque adentro de un SubViewport el cuadro va dado vuelta
	vec2 a = vec2(degrees(atan(-r.z, -r.x)), degrees(asin(r.y))); // 0 al oeste, 90 al norte
	vec2 p = floor(a * grado); float by = mod(p.x + 2. * p.y, 4.) / 4. - .375, h = clamp(a.y / 34., 0., 1.);
	h = floor((h + by * .02) * 28.) / 28.; float oeste = exp(-a.x * a.x / 4200.);
	vec3 alto = mix(vec3(.02, .03, .075), vec3(.13, .13, .34), tarde), bajo = mix(vec3(.05, .08, .16), mix(vec3(.42, .28, .46), vec3(.98, .52, .34), oeste), tarde);
	vec3 c = mix(bajo, alto, pow(h, .62));
	vec2 id = floor(p / 7.); float m = hh(id); if (m > .86 && a.y > 5. && p == id * 7. + floor(vec2(hh(id + 3.), hh(id + 7.)) * 7.)) c += vec3(.5, .55, .7) * (1. - tarde * .75) * smoothstep(5., 20., a.y);
	Luces l = Luces(vec3(.30, .36, .55) * (1. - tarde), vec3(.95, .42, .34) * tarde * .55, vec3(0.), mix(vec3(.05, .07, .14), vec3(.20, .16, .34), tarde), vec3(.95, .45, .30) * tarde * .5, mix(vec3(.04, .06, .12), vec3(.46, .30, .42), tarde), .55);
	float baja = pow(max(0., abs(a.x - 8.) - 42.) / 30., 2.) * 60.; // para el norte y para el sur la cordillera se pierde
	vec2 s = vec2(1390. + p.x, 104. - 4. - p.y - baja); if (a.x > -90. && a.x < 118.) sierra(s, LEJANA, l, by, c);
	l.nace *= .5; l.atras *= .3; l.cuanta = .3; if (a.x > -90. && a.x < 128.) sierra(vec2(1000. + p.x * 1.0, 46. - 12. - p.y - baja * .4), CERCANA, l, by, c);
	float casa = floor(p.x / 11.), alta = -9. + floor(hh(vec2(casa, 1.)) * 9.) + step(.86, hh(vec2(casa, 5.))) * 9.; // los techos del barrio, atrás de las tribunas
	if (p.y < alta) { c = mix(vec3(.03, .04, .07), vec3(.13, .10, .17), tarde); if (hh(floor(p / 2.)) > .985 && p.y < alta - 2.) c = vec3(.75, .55, .30); }
	ALBEDO = max(c, vec3(0.));
}
