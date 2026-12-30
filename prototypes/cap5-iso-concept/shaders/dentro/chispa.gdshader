// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode unshaded;
#include "luz.gdshaderinc"
varying vec3 pos;
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float v = ve(pos.xz); if (v < 0.3) discard;
	if ((CAMERA_VISIBLE_LAYERS & 2u) == 0u) ALBEDO = COLOR.rgb;
	else ALBEDO = max(luz(pos, vec3(0.0, 1.0, 0.0), 0.0, 0.0) + 0.03, vec3(smoothstep(0.55, 0.8, max(COLOR.r, COLOR.g)) * 2.0)) * 0.5; // lo claro (fogonazos, chispas) prende solo; la sangre no
}
