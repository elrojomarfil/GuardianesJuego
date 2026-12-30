// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode specular_disabled, cull_disabled;
// La chapa pintada de la avioneta: el dibujo trae los rincones oscuros en el alfa.
uniform sampler2D dibujo : source_color, filter_linear_mipmap;
#include "luz.gdshaderinc"
void fragment() {
	vec4 t = texture(dibujo, UV / vec2(textureSize(dibujo, 0)));
	ALBEDO = t.rgb * mix(0.45, 1.05, t.a);
	ROUGHNESS = 1.0;
}
