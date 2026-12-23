shader_type spatial;
// Gráficos completos (PC y app). Igual que mundo.gdshader, pero la luz va como emisión para que Godot le sume rebote en vivo y sombras de contacto.
// Las habitaciones: textura de píxeles, luz calculada en el centro de cada texel y en escalones tramados.
render_mode cull_disabled, ambient_light_disabled;
#include "luz.gdshaderinc"
#include "superficie.gdshaderinc"
uniform sampler2D uAt : filter_linear, repeat_disable; uniform float uRel = 1.5; uniform sampler2D uLuz : filter_linear, repeat_disable;
varying vec3 vP; varying flat vec3 vN; varying flat vec4 vM; varying vec4 vL;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vP = vec3(w.x - uCamX, -w.y, -w.z); vec3 n = mat3(MODEL_MATRIX) * NORMAL; vN = vec3(n.x, -n.y, -n.z); vM = CUSTOM0; vL = CUSTOM1; }
vec4 pix(sampler2D s, vec2 u) { vec2 f = floor(u + .5), w = max(fwidth(u), vec2(1e-4)); vec2 q = mix(f + clamp((u - f) / w, -.5, .5), u, step(vec2(1.), w)); return texture(s, q / vec2(textureSize(s, 0))); }
float lum(vec2 u) { return dot(texelFetch(uAt, ivec2(u), 0).rgb, vec3(.3, .6, .1)); }
void fragment() {
	vec4 t = pix(uAt, UV); if (t.a < .5) discard; vec3 al = t.rgb; al *= al * .55 + .45;
	vec2 c = floor(UV) + .5, du = c - UV, a = dFdx(UV), b = dFdy(UV); vec3 px = dFdx(vP), py = dFdy(vP);
	if (vM.x > 0. && vM.z < .5) { ALBEDO = vec3(0.); EMISSION = al * vM.x; ROUGHNESS = 1.; SPECULAR = 0.; }
	else {
		float det = a.x * b.y - a.y * b.x; vec3 P = vP; vec2 u2 = UV2, ax = dFdx(UV2), ay = dFdy(UV2);
		if (abs(det) > 1e-6) { vec2 k = vec2(du.x * b.y - du.y * b.x, a.x * du.y - a.y * du.x) / det; if (max(abs(k.x), abs(k.y)) < 8.) { P += px * k.x + py * k.y; u2 += ax * k.x + ay * k.y; } }
		vec3 N = normalize(vN); if (vL.a > -.5 && dot(N, uEye - vP) < 0.) N = -N;
		if (vM.w > 0.) { float l = lum(c), gx = lum(c + vec2(1, 0)) - l, gy = lum(c + vec2(0, 1)) - l; vec3 tu = abs(N.y) > .5 ? vec3(1, 0, 0) : vec3(-N.z, 0, N.x); vec3 tv = abs(N.y) > .5 ? vec3(0, 0, -1) : vec3(0, 1, 0); N = normalize(N - (tu * gx + tv * gy) * uRel * vM.w); }
		vec4 luz = vL.a < -.5 ? texture(uLuz, u2) : vL; luz.rgb *= luz.rgb;
		ALBEDO = al; EMISSION = al * ilumina_con(P, N, bay(c), luz) + al * vM.x; NORMAL = normalize(mat3(VIEW_MATRIX) * vec3(N.x, -N.y, -N.z)); ROUGHNESS = vM.y > 0. ? mix(.5, .12, vM.y) + bay(c) * .05 : 1.; SPECULAR = vM.y > 0. ? .8 : .1; METALLIC = 0.;
	}
}
