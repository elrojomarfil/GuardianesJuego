shader_type spatial;
// La hélice girando rápido: un disco casi transparente, con las puntas rojas y dos palas borrosas que parecen ir despacio.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
#include "luz.gdshaderinc"
uniform vec3 uAmb; uniform float uGira;
void fragment() { vec2 p = UV * 2. - 1.; float r = length(p), a = atan(p.y, p.x) - uT * 9.; if (r > 1. || r < .16) discard; float b = pow(abs(cos(a)), 14.) * .42 + pow(abs(cos(a * 1. + 1.1)), 22.) * .2; vec3 c = mix(vec3(.16, .17, .2), vec3(.8, .2, .14), smoothstep(.86, .9, r)); ALBEDO = sale(c * (uAmb * 1.4 + uLunaC * .8)); ALPHA = (.06 + b * .8) * uGira; }
