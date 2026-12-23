shader_type spatial;
// Sangre y baba pegadas en las superficies: un color liso por instancia. INSTANCE_CUSTOM: brillo propio, brillo solo donde le da la linterna.
render_mode unshaded, cull_disabled;
#include "luz.gdshaderinc"
#include "superficie.gdshaderinc"
uniform vec4 uTinte = vec4(1.); uniform float uSuelto; // uSuelto: objetos y partículas, sin brillo propio
varying vec3 vP; varying flat vec3 vN; varying flat vec4 vC; varying flat vec2 vE;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vP = vec3(w.x - uCamX, -w.y, -w.z); vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL); vN = vec3(n.x, -n.y, -n.z); vC = COLOR * uTinte; vE = uSuelto > .5 ? vec2(0.) : INSTANCE_CUSTOM.xy; }
void fragment() { vec3 al = vC.rgb; al *= al * .55 + .45; vec3 L = ilumina(vP, vN, .5); float e = vE.x; if (vE.y > 0. && uLamp.w > 0.) { float th, d; haz(vP, th, d); e += vE.y * max(0., cos(th) - .86) / .14 * max(0., 1. - d / 280.); } ALBEDO = sale((al * (L + e))); }
