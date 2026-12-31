shader_type canvas_item;
render_mode unshaded;
// Agranda el dibujo por un número entero y le suma lo que no se pixela: el aire, el humo, el resplandor y los bordes. Cada escena le pone lo suyo.
uniform sampler2D chico : filter_nearest, repeat_disable;
uniform sampler2D chicos : filter_linear, repeat_disable;
uniform vec2 pantalla = vec2(1280, 720);
uniform vec2 tam = vec2(642, 362);
uniform float escala = 2.0;
uniform float espejo = 1.0;
uniform vec2 corre = vec2(0.0);
uniform vec2 lugar = vec2(0.0); // por dónde va la cámara, en píxeles: para que el humo quede quieto en el mundo
uniform float negro = 0.0;
uniform float blanco = 0.0;
uniform float dolor = 0.0;
uniform float rincon = 1.0; // cuánto se oscurecen los bordes
uniform float foco = 1.0; // cuánto se desenfocan arriba y abajo
uniform float resplandor = 0.5;
uniform float pintura = 0.0; // pinceladas
uniform float bruma = 0.0;
uniform vec3 color_bruma : source_color = vec3(0.5);
uniform float humo = 0.0; // 0 a 1; en 1 tapa todo
uniform vec3 color_humo : source_color = vec3(0.8, 0.72, 0.55);
uniform vec3 filtro : source_color = vec3(1.0);
uniform float gris = 0.0;
uniform float agua = 0.0;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 px = UV * pantalla; vec2 q = (px - pantalla * 0.5) / escala * vec2(espejo, 1.0) + corre + tam * 0.5; vec2 g0 = floor(q);
	if (agua > 0.0) g0.x += floor(sin(g0.y * 0.09 + TIME * 1.6) * 2.4 * agua + 0.5);
	if (pintura > 0.0) { vec2 m = g0 + floor(lugar); float a = suave(m * 0.035) * 6.28; vec2 d = vec2(cos(a), sin(a)); vec2 t = floor(vec2(dot(m, d) / 7.0, dot(m, vec2(-d.y, d.x)) / 2.0)); g0 += floor((vec2(azar(t), azar(t + 9.0)) - 0.5) * 4.6 * pintura + 0.5); }
	vec3 c = texture(chico, (g0 + 0.5) / tam).rgb; vec2 u = q / tam, e = 1.0 / tam; float f = smoothstep(0.30, 0.5, abs(UV.y - 0.47)) * foco; vec3 s = vec3(0.0), g = vec3(0.0);
	for (int i = 0; i < 8; i++) { float a = float(i) * 0.7854 + 0.4; vec2 d = vec2(cos(a), sin(a)); s += texture(chicos, u + d * e * (0.8 + 1.7 * f)).rgb; g += max(texture(chicos, u + d * e * (3.5 + 3.0 * mod(float(i), 2.0))).rgb - 0.62, 0.0); }
	c = mix(c, s / 8.0, f * 0.9); c += g / 8.0 * resplandor; if (gris > 0.0) c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))), gris);
	vec2 w = (lugar + (px - pantalla * 0.5) / escala * vec2(espejo, 1.0)) / 26.0;
	if (bruma > 0.0) c = mix(c, color_bruma, bruma * (0.35 + 0.9 * (1.0 - UV.y)) * (0.6 + 0.7 * suave(w * 0.22 + vec2(TIME * 0.12, -TIME * 0.03))));
	if (humo > 0.0) {
		vec2 z = w * 0.16 + vec2(-TIME * 0.10, TIME * 0.035); float h = suave(z) * 0.5 + suave(z * 2.1 + 7.0) * 0.28 + suave(z * 4.3 - TIME * 0.12) * 0.15 + suave(z * 9.0) * 0.07;
		c = mix(c, color_humo * (0.68 + 0.6 * h), smoothstep(0.98 - humo * 1.02, 1.30 - humo * 1.14, h + 0.10)); }
	c = clamp(c, 0.0, 1.0); c = mix(c, c * c * (3.0 - 2.0 * c), 0.30) * filtro; c *= 1.0 - rincon * 0.80 * pow(length((UV - 0.5) * vec2(1.05, 1.15)), 2.4);
	c = mix(c, vec3(0.45, 0.02, 0.02), dolor * smoothstep(0.25, 0.75, length(UV - 0.5))); c = mix(c, vec3(0.955, 0.96, 0.965), blanco); c += (azar(px + fract(TIME)) - 0.5) / 255.0;
	COLOR = vec4(c * (1.0 - negro), 1.0);
}
