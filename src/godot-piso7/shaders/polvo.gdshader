shader_type spatial;
// Motas de polvo con profundidad que solo se ven donde hay luz.
render_mode unshaded, blend_add, depth_draw_never;
#include "luz.gdshaderinc"
uniform float uK = 3.; varying vec3 vC;
void vertex() { vec4 a = CUSTOM0; float t = uT, an = uR.x * 1.5; vec3 p; p.z = a.z * 230. - 150.; p.x = mod(a.x * an + sin(t * .31 + a.w * 40.) * 9. + t * (a.w - .5) * 5. - uCamX, an) - an * .17; p.y = mix(44., PISO - 2., fract(a.y + t * .006 * (a.w + .4))) + sin(t * .5 + a.w * 30.) * 4.;
	float th, d; float I = uLamp.w > 0. ? haz(p, th, d) * muro(vec3(uLamp.xy, uLampZ), p) * uLamp.w : 0.; vC = uLampC * I * .9 + uLunaC * luna(p, 1.6) * lunaSombra(p, .1) * .42; if (uExt > .5) vC *= step(.62, a.w) * .4; vC *= .55 + .45 * sin(t * 1.7 + a.w * 60.);
	POSITION = dot(vC, vec3(1.)) < .02 ? vec4(9., 9., 9., 1.) : PROJECTION_MATRIX * VIEW_MATRIX * vec4(p.x + uCamX, -p.y, -p.z, 1.); POINT_SIZE = uK * (p.z < -70. ? 2. : 1.); }
void fragment() { ALBEDO = sale((vC) * .55); }
