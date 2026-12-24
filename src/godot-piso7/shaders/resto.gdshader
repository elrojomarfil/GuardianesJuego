shader_type canvas_item;
// Lo que la paleta le sacó a la luz: la diferencia con la imagen sin limitar, promediada de a zonas. Los detalles se compensan solos y quedan los degradés.
render_mode unshaded, blend_disabled;
#include "revelado.gdshaderinc"
uniform sampler2D uCruda : filter_nearest, repeat_disable; uniform sampler2D uImagen : filter_nearest, repeat_disable;
void fragment() { ivec2 z = textureSize(uImagen, 0); ivec2 o = ivec2(UV * vec2(z)) - 3; vec3 d = vec3(0.);
	for (int y = 0; y < 6; y++) for (int x = 0; x < 6; x++) { ivec2 q = clamp(o + ivec2(x, y), ivec2(0), z - 1); vec3 c = texelFetch(uCruda, q, 0).rgb; d += tono(c * c) - texelFetch(uImagen, q, 0).rgb; }
	COLOR = vec4(clamp(d / 36. * 4. + .5, 0., 1.), 1.); }
