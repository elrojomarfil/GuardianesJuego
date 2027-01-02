shader_type spatial;
render_mode specular_disabled;
// El suelo visto desde el avión. mapa: en cada medio metro, qué hay (r), para dónde van las hileras (g) y qué lote es (b). Lo escribe herramientas/vuelo_mapa.py.
uniform sampler2D mapa : filter_nearest, repeat_disable;
uniform sampler2D ruido : filter_nearest, repeat_enable;
uniform sampler2D cancha : source_color, filter_nearest, repeat_enable;
uniform vec2 origen; // la esquina de atrás a la izquierda
uniform vec2 lados;
uniform float medio = 0.0; // en qué z está el medio de la cancha
varying vec3 mundo;
#include "luz.gdshaderinc"
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float r1(vec2 p) { return texture(ruido, p / 256.0).r; }
vec3 rampa(vec3 a, vec3 b, vec3 c, float t) { t = floor(clamp(t, 0.0, 0.999) * 5.0) / 4.0; return t < 0.5 ? mix(a, b, t * 2.0) : mix(b, c, t * 2.0 - 1.0); }
void fragment() {
	vec2 p = mundo.xz;
	vec2 q = floor(p * 6.0);
	float n = r1(q), g = r1(floor(p * 0.9)) * 0.5 + r1(floor(p * 0.27) + 90.0) * 0.5, s = r1(floor(p * 3.0) + 40.0);
	vec2 uv = vec2(p.x - origen.x, origen.y - p.y) / lados; uv.y = 1.0 - uv.y;
	uv += (vec2(n, s) - 0.5) * 0.6 / lados; // los bordes, comidos
	vec3 m = texture(mapa, uv).rgb;
	int t = int(m.r * 255.0 / 16.0 + 0.5);
	float ang = m.g * 3.14159265, lote = m.b;
	float hilera = dot(p, vec2(sin(ang), cos(ang))); // al través
	float largo = dot(p, vec2(cos(ang), -sin(ang)));
	vec3 c = rampa(vec3(0.150, 0.118, 0.070), vec3(0.225, 0.180, 0.105), vec3(0.300, 0.250, 0.150), g * 0.7 + n * 0.45 - 0.08); // el monte
	if (n > 0.80 && s > 0.5) c = vec3(0.150, 0.165, 0.070);
	if (t == 0 && lote * 1.25 > g * 0.62 + n * 0.38) c = rampa(vec3(0.085, 0.140, 0.036), vec3(0.135, 0.215, 0.056), vec3(0.215, 0.300, 0.090), s * 0.45 + n * 0.35 + (1.0 - lote) * 0.3); // el pasto, donde la foto satelital lo muestra verde
	if (t == 1) { c = rampa(vec3(0.150, 0.105, 0.065), vec3(0.215, 0.155, 0.095), vec3(0.270, 0.205, 0.130), g * 0.5 + n * 0.5); if (s > 0.62) c = mix(c, vec3(0.120, 0.150, 0.055), 0.6); }
	else if (t == 2) {
		float f = fract(hilera / 1.4); vec3 a = lote > 0.55 ? vec3(0.130, 0.190, 0.060) : lote > 0.3 ? vec3(0.330, 0.270, 0.120) : vec3(0.165, 0.105, 0.065);
		c = rampa(a * 0.72, a, a * 1.35, g * 0.45 + n * 0.3 + (f < 0.5 ? 0.05 : 0.32));
		if (abs(fract(largo / 46.0) - 0.5) < 0.012) c = vec3(0.210, 0.160, 0.105); // el desagüe
	}
	else if (t == 3 || t == 4) { c = rampa(vec3(0.075, 0.115, 0.038), vec3(0.120, 0.170, 0.055), vec3(0.185, 0.230, 0.080), g * 0.55 + n * 0.45); if (t == 3 && fract(hilera / 5.0) > 0.72) c = mix(c, vec3(0.200, 0.150, 0.090), 0.7); }
	else if (t == 5) { c = rampa(vec3(0.190, 0.150, 0.110), vec3(0.260, 0.210, 0.155), vec3(0.330, 0.275, 0.205), g * 0.6 + n * 0.4); if (g > 0.58 && n > 0.35) c = vec3(0.130, 0.165, 0.065); }
	else if (t == 6 || t == 12) { c = rampa(vec3(0.080, 0.078, 0.086), vec3(0.108, 0.105, 0.112), vec3(0.140, 0.136, 0.140), g * 0.6 + n * 0.4); if (t == 12) c = vec3(0.52, 0.49, 0.38); }
	else if (t == 7) { c = rampa(vec3(0.270, 0.200, 0.130), vec3(0.360, 0.275, 0.180), vec3(0.460, 0.365, 0.245), g * 0.6 + n * 0.4); if (lote > 0.02 && lote < 0.04 && abs(abs(p.x) - 1.3) < 0.36) c *= 0.74; }
	if (t == 7 && lote > 0.04 && lote < 0.055) { // la huella de Tunuyán: tierra suelta, dos surcos de camioneta, yuyo en el medio y piedras
		float x = p.x + (r1(vec2(floor(p.y * 0.25), 7.0)) - 0.5) * 0.9, hondo = abs(abs(x) - 1.05);
		c = rampa(vec3(0.120, 0.078, 0.046), vec3(0.185, 0.125, 0.076), vec3(0.265, 0.190, 0.120), g * 0.55 + s * 0.3 + n * 0.25);
		if (hondo < 0.34) c *= hondo < 0.17 ? 0.58 : 0.78; else if (hondo < 0.52) c *= 1.28; // el surco y la tierra que corre a los costados
		if (abs(x) < 0.5 && n * 0.6 + g * 0.5 > 0.50) c = mix(vec3(0.120, 0.165, 0.055), vec3(0.200, 0.215, 0.085), n);
		if (abs(x) > 2.2 && g * 0.7 + s * 0.3 > 0.66) c = mix(c, vec3(0.135, 0.180, 0.060), 0.85); // el pasto que se mete
		if (n > 0.93) c = vec3(0.330, 0.290, 0.235);
		c *= r1(floor(p * 0.55) + 20.0) > 0.78 ? 0.74 : 1.0; // tierra húmeda
	}
	else if (t == 8) { float o = r1(floor(p * vec2(3.0, 3.0) + vec2(-TIME * 6.0, TIME * 2.0))); c = mix(vec3(0.060, 0.095, 0.120), vec3(0.120, 0.180, 0.210), step(0.5, o)); c = mix(c, vec3(0.26, 0.33, 0.37), step(0.82, o)); }
	else if (t == 9) { c = rampa(vec3(0.240, 0.215, 0.185), vec3(0.330, 0.300, 0.260), vec3(0.430, 0.400, 0.350), g * 0.5 + n * 0.55); }
	else if (t == 10) { c = rampa(vec3(0.270, 0.245, 0.215), vec3(0.330, 0.300, 0.265), vec3(0.390, 0.360, 0.320), n); if (fract(p.x * 0.5) < 0.09 || fract(p.y * 0.5) < 0.09) c *= 0.86; }
	else if (t == 13) c = rampa(vec3(0.250, 0.245, 0.235), vec3(0.310, 0.300, 0.290), vec3(0.370, 0.360, 0.345), g * 0.6 + n * 0.4);
	else if (t == 14) { float o = r1(floor(p * 2.0 + vec2(TIME * 1.1, TIME * 0.7))); c = lote > 0.5 ? mix(vec3(0.050, 0.250, 0.360), vec3(0.130, 0.420, 0.520), step(0.55, o)) : lote > 0.2 ? vec3(0.050, 0.130, 0.330) * (0.9 + 0.2 * n) : vec3(0.48, 0.50, 0.52); } // las piletas, las canchas azules del club y lo blanco
	else if (t == 11) { c = texture(cancha, p * 6.0 / 256.0).rgb; c *= mod(floor((p.y - medio) / 5.5), 2.0) < 0.5 ? 1.22 : 0.95; }
	ALBEDO = c * (t == 11 ? 0.72 : t == 1 ? 1.8 : 1.5);
	ROUGHNESS = 1.0;
	if (t == 8 || (t == 14 && lote > 0.5)) EMISSION = c * 0.25;
}
