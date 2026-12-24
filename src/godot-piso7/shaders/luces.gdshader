shader_type canvas_item;
// Lleva el dibujo a la pantalla, con todos los píxeles iguales y de borde neto, y le suma la luz sin pixelar: los haces, la niebla, los resplandores y los degradés.
render_mode unshaded;
#include "revelado.gdshaderinc"
uniform sampler2D uImagen : filter_linear, repeat_disable; uniform sampler2D uCruda : filter_linear, repeat_disable; uniform sampler2D uResto : filter_linear, repeat_disable;
uniform sampler2D uVelo : filter_linear, repeat_disable; // el aire y los resplandores, de velo.gdshader
uniform float uT; uniform float uHurt; uniform float uNegro; uniform vec3 uCerca = vec3(.5, .5, 1.);
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec3 suave(sampler2D t, vec2 v) { vec2 z = vec2(textureSize(t, 0)), h = .5 / z; return (textureLod(t, v + h * vec2(-1., -1.), 0.).rgb + textureLod(t, v + h * vec2(1., -1.), 0.).rgb + textureLod(t, v + h * vec2(-1., 1.), 0.).rgb + textureLod(t, v + h * vec2(1., 1.), 0.).rgb) * .25; }
void fragment() { vec2 z = vec2(textureSize(uImagen, 0)), u = UV * z, f = floor(u + .5), w = max(fwidth(u), vec2(1e-4)), p = (f + clamp((u - f) / w, -.5, .5)) / z;
	vec3 c = textureLod(uImagen, p, 0.).rgb + (suave(uResto, UV) - .5) * .25, t = textureLod(uCruda, p, 0.).rgb, a = textureLod(uVelo, UV, 0.).rgb; t *= t;
	vec3 l = 1. - (1. - t) * (1. - a * a); // la luz se suma antes del revelado, como en final.gdshader
	c = max(vec3(0.), c + tono(l) - tono(t)); c = mix(c, vec3(.62, .03, .03), uHurt * .26 * smoothstep(.35, 1., length(UV - .5) * 1.4));
	c *= 1. - smoothstep(.5 - (uCerca.z - 1.) * .4, 1.1, length((UV - .5) * vec2(1.2, 1.))) * .9; c += (hh(FRAGCOORD.xy + fract(uT * 7.) * 91.) - .5) * .012; COLOR = vec4(c * (1. - uNegro), 1.); }
