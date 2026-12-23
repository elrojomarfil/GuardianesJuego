shader_type spatial;
// El vidrio de la cabina: deja ver adentro y refleja un poco el cielo.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
#include "luz.gdshaderinc"
uniform vec3 uAmb; uniform vec3 uCie;
varying vec3 vP; varying vec3 vN;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vP = vec3(w.x - uCamX, -w.y, -w.z); vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL); vN = vec3(n.x, -n.y, -n.z); }
void fragment() { vec3 N = normalize(vN), V = normalize(uEye - vP); if (dot(N, V) < 0.) N = -N; float r = step(.62, fract((vP.x + vP.y * .8 + uCamX) * .035)) * .5; // las rayas del reflejo
	float s = pow(max(dot(N, normalize(normalize(-uLunaD) + V)), 0.), 20.); ALBEDO = sale(uAmb * .5 + uLunaC * (.12 + r * .22 + s * 1.2)); ALPHA = .26 + r * .2 + s * .5; }
