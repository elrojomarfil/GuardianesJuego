// La Mendoza que se ve al norte, levantada en Blender desde el mapa de OpenStreetMap (herramientas/ciudad.py). Va después de sierra.gdshaderinc, que tiene las Luces.
uniform sampler2D uCiudadA : filter_nearest, repeat_disable; // la luna, el sol que nace, el cielo; alfa: dónde hay algo
uniform sampler2D uCiudadB : filter_nearest, repeat_disable; // de qué es, qué tan lejos está, ventana (0, no; más, con qué suerte se prende)
const float CIUDAD_W = 1280., PRENDIDAS = .955; // de qué suerte para arriba hay luz en la ventana
const vec3 PALETA[8] = vec3[](vec3(.5, .47, .44), vec3(.48, .4, .31), vec3(.35, .2, .16), vec3(.33, .33, .35), vec3(.2, .2, .22), vec3(.085, .14, .08), vec3(.14, .17, .075), vec3(.14, .2, .27)); // revoque, crema, ladrillo, hormigón, techo, hojas, hojas secas, vidrio
// p: el punto, desde el borde de arriba de la capa, que empieza en la fila y0. Da el color en c, cuánto alumbra la ventana en v, y dice si ahí hay ciudad.
bool ciudad(vec2 p, float y0, Luces l, float by, inout vec3 c, out float v) { v = 0.; if (p.y < 0.) return false; ivec2 q = ivec2(int(clamp(p.x, 0., CIUDAD_W - 1.)), int(min(p.y, 103.) + y0));
	vec4 a = texelFetch(uCiudadA, q, 0); if (a.a < .5) return false; vec4 b = texelFetch(uCiudadB, q, 0); a *= a; vec3 r = PALETA[int(b.r * 255.) / 32] * (l.luna * a.r + l.nace * a.g + l.cielo * a.b);
	if (b.b > .01) { if (b.b > PRENDIDAS) v = 1.; r *= .38; }
	float k = sqrt(max(max(r.r, r.g), max(r.b, .0004))); r = sqrt(r) * floor(k * 13. + .5 + by * .5) / 13. / k; // en pocos tonos, como el resto del dibujo
	c = mix(mix(r, vec3(.95, .74, .42), v), l.bruma, l.cuanta * (.25 + .75 * b.g) * (1. - .5 * v)); return true; }
