shader_type spatial;
render_mode specular_disabled;
// La nave nodriza (modelos/nave.glb, la de la muestra de la nieve): el color va en los vértices; con alfa a la mitad, prende.
#include "res://iso_cap6/shaders/luz.gdshaderinc"
void fragment() { vec3 c = pow(COLOR.rgb, vec3(1.0 / 2.2)); ALBEDO = c * 0.9; EMISSION = COLOR.a < 0.75 ? c * 1.3 : vec3(0.0); ROUGHNESS = 1.0; }
