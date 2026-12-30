// La cordillera y la precordillera, modeladas en Blender con el relieve de verdad (herramientas/montanas.py). Cada luz viene calculada aparte y acá se
// prenden según la hora, así las sombras de las quebradas cambian de lado. Las usan los tres cielos.
uniform sampler2D uSierraA : filter_nearest, repeat_disable; // la luna, el sol que nace, el sol alto; alfa: dónde hay cerro
uniform sampler2D uSierraB : filter_nearest, repeat_disable; // el cielo, la luz de atrás, qué tan lejos está; alfa: roca o nieve
uniform float uDesde = 0.; // qué parte se ve: 0 es el sur (el Marmolejo), 870 el Tupungato, 1390 el Cordón del Plata, 1840 el Aconcagua
const float SIERRA_W = 1920.;
const vec2 LEJANA = vec2(0., 104.), CERCANA = vec2(104., 46.); // fila y alto de cada una
struct Luces { vec3 luna, nace, alto, cielo, atras, bruma; float cuanta; }; // cuanta: la bruma que separa un filo del que tiene atrás
// p: el punto, desde el borde de arriba de la capa. Al terminar se repite espejada. Da el color en c y dice si ahí hay cerro.
bool sierra(vec2 p, vec2 capa, Luces l, float by, inout vec3 c) { if (p.y < 0. || p.y >= capa.y) return false; float x = mod(p.x, SIERRA_W * 2.); ivec2 q = ivec2(int(x < SIERRA_W ? x : SIERRA_W * 2. - 1. - x), int(p.y + capa.x));
	vec4 a = texelFetch(uSierraA, q, 0); if (a.a < .5) return false; vec4 b = texelFetch(uSierraB, q, 0); float n = b.a * 255.; vec3 de = n > 127.5 ? vec3(.8, .86, .95) : mix(vec3(.1, .085, .085), vec3(.34, .27, .225), n / 127.);
	a *= a; vec3 r = de * (l.luna * a.r + l.nace * a.g + l.alto * a.b + l.cielo * b.r * b.r + l.atras * b.g * b.g);
	float v = sqrt(max(max(r.r, r.g), max(r.b, .0004))); r = sqrt(r) * floor(v * 13. + .5 + by * .5) / 13. / v; // en pocos tonos, como el resto del dibujo
	c = mix(r, l.bruma, l.cuanta * floor(b.b * 6. + .5) / 6.); return true; }
