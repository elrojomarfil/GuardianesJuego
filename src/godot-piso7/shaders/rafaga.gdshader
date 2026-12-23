shader_type canvas_item;
// La ráfaga de lluvia y nube que tapa el cambio de escena en la portada.
uniform float uA = 0.; uniform float uDe_costado = 0.; uniform vec2 uR = vec2(384., 216.); uniform float uT;
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() { vec2 s = floor(UV * uR); vec3 c = UV.y < .6 ? mix(vec3(20., 27., 50.), vec3(46., 58., 92.), UV.y / .6) : mix(vec3(46., 58., 92.), vec3(70., 82., 116.), (UV.y - .6) / .4); c /= 255.; float g = 0.;
	vec2 q = uDe_costado > .5 ? vec2(s.x, s.y - floor(s.x * .1)) : vec2(-s.y, s.x + floor(s.y * .06)); // a lo largo y a lo ancho de las gotas
	for (int i = 0; i < 4; i++) { float k = float(i), cerca = step(2.5, k), fila = floor(q.y / (1. + cerca)); float v = mix(320., 900., cerca) + 420. * hh(vec2(fila, k)), paso = mix(130., 420., cerca); float x = q.x - uT * v + 977. * hh(vec2(fila, k + 9.)); float n = floor(x / paso), u = x - n * paso, r = hh(vec2(n, fila + k * 31.)); float largo = mix(4., 26., cerca) + mix(22., 40., cerca) * hh(vec2(r, 5.)); if (r > .45 + .3 * cerca && u < largo) g = max(g, .2 + .6 * hh(vec2(r, 8.))); }
	COLOR = vec4(mix(c, vec3(.74, .79, .91), g), min(1., uA * 1.4)); }
