shader_type canvas_item;
// El aire, los haces y los resplandores, juntos y a un píxel del juego: luces.gdshader los estira suaves. Guarda la raíz de cuánto tapan.
render_mode unshaded, blend_disabled;
#include "revelado.gdshaderinc"
uniform sampler2D uAire : filter_linear, repeat_disable; uniform sampler2D uB1 : filter_linear, repeat_disable; uniform sampler2D uB2 : filter_linear, repeat_disable;
uniform vec2 uR; uniform float uFlash; uniform vec3 uCerca = vec3(.5, .5, 1.);
void fragment() { vec2 v = uCerca.xy + (UV - uCerca.xy) / uCerca.z; COLOR = vec4(sqrt(1. - exp(-aire(uAire, uB1, uB2, v, uR, uFlash) * 1.75)), 1.); }
