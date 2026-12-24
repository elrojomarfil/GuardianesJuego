shader_type canvas_item;
// Cada píxel del juego pasa al color más parecido de la paleta de la escena (herramientas/paletas.py). Se calcula a un píxel del juego.
render_mode unshaded, blend_disabled;
#include "revelado.gdshaderinc"
uniform sampler2D uImagen : filter_nearest, repeat_disable;
uniform sampler2D uPalA : filter_nearest, repeat_disable; uniform sampler2D uPalB : filter_nearest, repeat_disable; // cubos de 32 x 32 x 32, desplegados en 1024 x 32, por la raíz del color
uniform float uPasa = 0.; // de la paleta A a la B: se cruzan píxel por píxel, sin colores intermedios
uniform float uTrama = 0.; // cuánto se mezclan dos colores vecinos en damero
uniform float uFirme = .65; // cuánto manda la paleta: con 1, la luz sobre las paredes queda en manchas
uniform float uHay = 1.;
uniform sampler2D uSil : filter_nearest, repeat_disable; // los personajes van sin trama
float bay(ivec2 p) { ivec2 i = p & ivec2(1); return (float(i.x ^ i.y) * 2. + float(i.y)) * .25 + .125; } // de a dos: una trama pareja, sin puntos sueltos
float azar(ivec2 p) { return fract(52.9829189 * fract(dot(vec2(p), vec2(.06711056, .00583715)))); }
vec3 busca(sampler2D p, vec3 c) { ivec3 i = ivec3(sqrt(clamp(c, 0., 1.)) * 31. + .5); return texelFetch(p, ivec2(i.r + i.b * 32, i.g), 0).rgb; }
void fragment() { ivec2 s = ivec2(UV * vec2(textureSize(uImagen, 0))); vec3 c = texelFetch(uImagen, s, 0).rgb; c = tono(c * c); if (uHay > .5) { float l = max(c.r, max(c.g, c.b)), t = texelFetch(uSil, s, 0).g > .3 ? 0. : uTrama; vec3 o = c, q = c + (bay(s) - .5) * t * (.12 + l * 1.1); c = azar(s) < uPasa ? busca(uPalB, q) : busca(uPalA, q); c = mix(o, c, texelFetch(uSil, s, 0).g > .3 ? 1. : uFirme); } COLOR = vec4(c, 1.); }
