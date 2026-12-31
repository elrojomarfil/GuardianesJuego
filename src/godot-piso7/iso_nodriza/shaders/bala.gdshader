shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
// Una descarga: el centro blanco y el color alrededor. También la raya que avisa por dónde va a tirar.
#include "luz.gdshaderinc"
instance uniform vec4 color = vec4(1.0, 0.55, 0.2, 1.0);
varying vec3 pos;
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (ve(pos.xz) < 0.2) discard; float c = pow(abs(dot(normalize(NORMAL), VIEW)), 2.0);
	if ((CAMERA_VISIBLE_LAYERS & 2u) == 0u) ALBEDO = mix(color.rgb, vec3(1.0), smoothstep(0.55, 1.0, c) * 0.8) * color.a; else ALBEDO = vec3(1.0) * color.a;
}
