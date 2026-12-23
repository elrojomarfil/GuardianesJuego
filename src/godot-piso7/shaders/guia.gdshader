shader_type spatial;
// Una pasada chiquita del mundo que guarda la distancia (rojo y verde) y cuánto refleja (azul). La usan el aire y el armado final.
render_mode unshaded, cull_disabled;
#include "luz.gdshaderinc"
uniform sampler2D uAt : filter_nearest, repeat_disable;
uniform float uEntero; varying float vZ; varying flat vec4 vM;
void vertex() { vZ = -(MODEL_MATRIX * vec4(VERTEX, 1.)).z; vM = CUSTOM0; }
void fragment() { if (uEntero < .5 && texelFetch(uAt, ivec2(UV), 0).a < .5) discard; float k = clamp((vZ + 350.) / 1000., 0., .999) * 255.; ALBEDO = (vec3(floor(k) / 255., fract(k), clamp(vM.y, 0., 1.))); }
