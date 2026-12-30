shader_type canvas_item;
render_mode unshaded, blend_disabled;
// La luz con volumen: cuánta linterna, luna y lucecita cruza la mirada desde el piso hasta el techo. Se dibuja chica y se agranda suave: nunca se ve pixelada.
#include "luz.gdshaderinc"
uniform vec3 centro = vec3(0.0);
uniform vec3 der = vec3(1, 0, 0);
uniform vec3 arr = vec3(0, 1, 0);
uniform vec3 mira = vec3(0, -1, 0);
uniform vec2 metros = vec2(20.0, 11.0); // cuánto se ve
uniform float niebla = 1.0; // cuánta hay adentro del haz: en la escalera, menos, para que no tape
uniform int pasos = 16;
uniform float base = 0.0; // a qué altura está el piso: en la escalera cambia
uniform sampler2D chico : filter_linear, repeat_disable;
uniform sampler2D clara : filter_linear, repeat_disable;
uniform vec2 tam = vec2(320.0, 180.0);
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 k = (UV - 0.5) * metros; vec3 pl = centro + der * k.x - arr * k.y; vec3 piso = pl + mira * ((pl.y - base) / -mira.y); vec3 s = vec3(0.0); 
	for (int i = 0; i < pasos; i++) {
		float y = (float(i) + 0.5) / float(pasos) * 2.4; vec3 p = piso - mira * (y / -mira.y); if (any(lessThan(p.xz, vec2(0.0))) || any(greaterThan(p.xz, TAMANIO))) continue;
		float v = ve(p.xz); if (v < 0.01) continue;
		float polvo = 0.55 + 0.9 * suave(p.xz * 1.6 + vec2(TIME * 0.12, y * 1.4 - TIME * 0.05)); vec3 a = vec3(0.0);
		if (lin_f > 0.001) { float l; vec3 h; float c = cono(p, 0.0, l, h); if (c > 0.004) { float o = 1.0; for (int j = 1; j < 3; j++) o *= sombra_cuerpo(p, -h, l, cuerpos[j]); a += C_LIN * c * lin_f * o * smoothstep(0.1, 0.8, l) * 0.17; } }
		float m = luna_en(p, false, vec3(0.0));
		if (m > 0.002) { float n = suave(p.xz * 1.3 + vec2(-TIME * 0.16, y * 1.7 + TIME * 0.05)) * 0.6 + suave(p.zx * 3.1 + vec2(y * 2.6 - TIME * 0.10, TIME * 0.13)) * 0.4; a += C_LUNA * m * niebla * (0.07 + 0.215 * smoothstep(0.22, 0.80, n)); } // la niebla: bancos que se corren despacio adentro del haz
		for (int j = 0; j < 8; j++) { if (luz_p[j].w <= 0.0) continue; float l = distance(p, luz_p[j].xyz) / luz_p[j].w; if (l < 1.0) a += luz_c[j].rgb * pow(1.0 - l, 3.0) * 0.09 * en_cuarto(p.xz, luz_r[j]); }
		s += a * polvo * v;
	}
	s /= float(pasos); vec3 g = vec3(0.0); // el resplandor de lo que quedó muy claro
	for (int x = -2; x <= 2; x++) for (int y = -2; y <= 2; y++) { vec2 u = UV + vec2(float(x), float(y)) * 1.7 / tam; vec3 b = pow(texture(clara, u).rgb, vec3(2.2)) * 2.0; g += max(b - 0.8, 0.0) * pow(texture(chico, u).rgb, vec3(2.2)) * exp(-float(x * x + y * y) * 0.28); }
	COLOR = vec4(sqrt(clamp(s + g * 0.035, 0.0, 1.0)), 1.0);
}
