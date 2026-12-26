shader_type spatial;
// mundo.gdshader con las técnicas de tecnicas.gdshaderinc (scripts/tecnicas.gd dice dónde van). Lo que cambie en uno, va en los dos.
render_mode unshaded, cull_disabled;
#define TECNICAS
#include "luz.gdshaderinc"
#include "tecnicas.gdshaderinc"
#include "superficie.gdshaderinc"
uniform sampler2D uAt : filter_linear, repeat_disable; uniform float uRel = 1.5; uniform sampler2D uLuz : filter_linear, repeat_disable; uniform sampler2D uLuzS : filter_linear, repeat_disable; // uLuzS: la luna con la sombra de borde blando
varying vec3 vP; varying flat vec3 vN; varying flat vec4 vM; varying vec4 vL;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vP = vec3(w.x - uCamX, -w.y, -w.z); vec3 n = mat3(MODEL_MATRIX) * NORMAL; vN = vec3(n.x, -n.y, -n.z); vM = CUSTOM0; vL = CUSTOM1; }
vec4 pix(sampler2D s, vec2 u) { vec2 f = floor(u + .5), w = max(fwidth(u), vec2(1e-4)); vec2 q = mix(f + clamp((u - f) / w, -.5, .5), u, step(vec2(1.), w)); return texture(s, q / vec2(textureSize(s, 0))); }
float lisa(vec2 u) { return dot(texture(uAt, u / vec2(textureSize(uAt, 0))).rgb, vec3(.3, .6, .1)); } // promedia los texeles vecinos: el volumen grande, no el grano
float lum(vec2 u) { return dot(texelFetch(uAt, ivec2(u), 0).rgb, vec3(.3, .6, .1)); }
void fragment() {
	vec4 t = pix(uAt, UV); if (t.a < .5) discard; vec3 al = t.rgb; al *= al * .55 + .45;
	vec2 c = floor(UV) + .5, du = c - UV, a = dFdx(UV), b = dFdy(UV); vec3 px = dFdx(vP), py = dFdy(vP);
	if (vM.x > 0. && vM.z < .5) { ALBEDO = sale(mix(al * vM.x, uNieC, neblina(vP) * step(vM.x, 1.2))); }
	else {
		float det = a.x * b.y - a.y * b.x; vec3 P = vP; vec2 u2 = UV2, ax = dFdx(UV2), ay = dFdy(UV2);
		if (abs(det) > 1e-6) { vec2 k = vec2(du.x * b.y - du.y * b.x, a.x * du.y - a.y * du.x) / det; if (max(abs(k.x), abs(k.y)) < 8.) { P += px * k.x + py * k.y; u2 += ax * k.x + ay * k.y; } }
		vec3 N = normalize(vN); if (vL.a > -.5 && dot(N, uEye - vP) < 0.) N = -N;
		vec3 T = abs(N.y) > .5 ? vec3(1, 0, 0) : vec3(-N.z, 0, N.x), B = abs(N.y) > .5 ? vec3(0, 0, -1) : vec3(0, 1, 0);
		vec2 lugar = abs(N.y) > .5 ? vec2(P.x + uCamX, P.z) : vec2(P.x + uCamX + P.z, P.y); float moja = N.y < -.5 && P.y > PISO - 6. ? charco(lugar) * step(uDesde + .001, vM.y) : 0.;
		vec3 Nl = N; if (vM.w > 0.) { float l = lum(c), gx = lum(c + vec2(1, 0)) - l, gy = lum(c + vec2(0, 1)) - l; vec2 h = vec2(gx, gy);
			if (uNormal * uFina > 0.) h = mix(h, h * .7 + vec2(lisa(c + vec2(3.5, 0)) - lisa(c - vec2(2.5, 0)), lisa(c + vec2(0, 3.5)) - lisa(c - vec2(0, 2.5))) * 1.5, uNormal);
			N = normalize(N - (T * h.x + B * h.y) * uRel * (1. + uNormal * .5) * vM.w * (1. - moja)); }
		al *= humedad(lugar, P, Nl, moja) * (abs(Nl.y) < .5 ? 1. + uFrente : 1.);
		vec4 luz = vL.a < -.5 ? texture(uLuz, u2) : vL; luz.rgb *= luz.rgb; if (uSuave > 0. && vL.a < -.5) { float s = texture(uLuzS, u2).r; luz.r = mix(luz.r, s * s, uSuave); } if (uNormal * uFina > 0. && vL.a < -.5) luz.g *= hacia_los_faroles(P, N, Nl); if (uExt > .5 && vL.a > .999 && vL.r > .5) luz.a = 2.;
		ALBEDO = sale(mix(al * ilumina_con(P, N, bay(c), luz) + al * vM.x, uNieC, neblina(P)));
	}
}
