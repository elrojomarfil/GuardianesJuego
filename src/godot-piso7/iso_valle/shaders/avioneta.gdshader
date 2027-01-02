shader_type spatial;
render_mode specular_disabled, cull_disabled;
// La chapa pintada de la avioneta: el dibujo trae los rincones oscuros en el alfa.
uniform sampler2D dibujo : source_color, filter_linear_mipmap;
uniform bool vuela = false; // en el vuelo no va espejada: la cara se da vuelta sola para el lado de la cámara, así el sol le pega donde corresponde
varying vec3 cara;
#include "luz.gdshaderinc"
void vertex() { cara = (MODELVIEW_NORMAL_MATRIX * NORMAL); }
void fragment() {
	if (vuela) { vec3 n = normalize(cara); NORMAL = dot(n, VIEW) < 0.0 ? -n : n; }
	vec4 t = texture(dibujo, UV / vec2(textureSize(dibujo, 0)));
	ALBEDO = t.rgb * mix(0.45, 1.05, t.a);
	ROUGHNESS = 1.0;
}
