// Las nubes sueltas de todo el juego (herramientas/tormenta.py) y los rayos de luz que se abren entre ellas. Van en bancos, de más lejos a más cerca.
// Las usan los cielos, para dibujarlas, y el aire, para saber por dónde pasa la luz: así los rayos se mueven con las nubes.
uniform sampler2D uNubes : filter_nearest, repeat_disable; // ocho de 200 x 64: rojo, la luz de arriba; verde, el cielo; azul, la luz de atrás
uniform vec4 uBan[3]; // cada banco: cuánto se corrió, a qué altura va la panza, cada cuántos píxeles hay una (0: no hay) y su semilla
uniform vec4 uClaro = vec4(0.); // por acá no pasan: x, y, medio ancho y medio alto
uniform vec4 uAstro = vec4(0.); // la luna o el sol: dónde está en la pantalla, cuánto alumbran sus rayos y hasta dónde llegan
uniform vec3 uAstroC = vec3(.5, .62, .9);
float hn(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec4 nube(int i, vec2 s) { vec4 b = uBan[i]; if (b.z < 1.) return vec4(0.); float x = s.x + floor(b.x), c = floor(x / b.z), k = floor(hn(vec2(c, b.w)) * 9.); if (k > 7.) return vec4(0.);
	vec2 l = vec2(x - c * b.z - floor((b.z - 200.) * hn(vec2(c, b.w + 5.))), s.y - floor(b.y + (hn(vec2(c, b.w + 9.)) - .5) * 26.) + 59.); if (l.x < 0. || l.x >= 200. || l.y < 0. || l.y >= 64.) return vec4(0.);
	if (hn(vec2(c, b.w + 2.)) > .5) l.x = 199. - l.x; vec4 t = texelFetch(uNubes, ivec2(l + vec2(mod(k, 2.) * 200., floor(k * .5) * 64.)), 0);
	if (uClaro.z > 0.) t.a *= smoothstep(.75, 1.25, length((s - uClaro.xy) / uClaro.zw)); return t; }
// Cuánta luz del astro llega por el aire hasta s: lo que dejan pasar las nubes que hay en el camino.
float rayos(vec2 s, float by) { vec2 v = s - uAstro.xy; float d = length(v); if (uAstro.z <= 0. || d > uAstro.w) return 0.; vec2 u = v / max(d, 1.); float pasa = 1.;
	for (int i = 0; i < 7; i++) { float r = 11. + (float(i) + by) * 9.5; if (r > d) break; vec2 p = floor(uAstro.xy + u * r); pasa *= 1. - .5 * max(nube(1, p).a, max(nube(2, p).a, nube(0, p).a)); }
	float an = atan(u.y, u.x), n = .5 + .5 * sin(an * 23. + uT * .05 + sin(an * 9. - uT * .03) * 2.); n = .35 + .9 * n * (.5 + .5 * sin(an * 51. - uT * .04)); float f = 1. - d / uAstro.w; return pasa * n * f * f * uAstro.z; }
// Pinta un pedazo de nube: el color de la sombra, el de la luz que le pega y el del borde a contraluz.
vec3 pintaNube(vec4 t, vec3 sombra, vec3 luz, vec3 borde, float by) { vec3 c = sombra * (.45 + .55 * t.g) + luz * t.r * t.r + borde * t.b * t.b; float l = max(max(c.r, c.g), max(c.b, .004)); return c * floor(l * 14. + .5 + by * .8) / 14. / l; }
