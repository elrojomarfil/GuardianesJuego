shader_type spatial;
render_mode specular_disabled;
// El terreno: las alturas vienen en una imagen, un punto cada medio metro. La nieve, la ruta pisada, la roca que asoma y las huellas.
uniform sampler2D alturas : filter_nearest, repeat_disable;
uniform sampler2D datos : filter_linear, repeat_disable; // rojo, ruta; verde, cuánto se corre del medio; azul, roca; alfa, los huecos
uniform sampler2D marcas : filter_linear, repeat_enable; // las huellas: una ventana de 64 metros que da la vuelta
uniform sampler2D nube : filter_linear_mipmap, repeat_enable;
uniform vec2 centro = vec2(0.0);
uniform float noche = 0.0;
varying vec3 mundo;
varying vec3 nor;
#include "luz.gdshaderinc"
float a(ivec2 q) { return texelFetch(alturas, clamp(q, ivec2(0), textureSize(alturas, 0) - 1), 0).r; }
void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ivec2 q = ivec2(round(mundo.xz * 2.0));
	VERTEX.y = a(q); mundo.y = VERTEX.y;
	nor = normalize(vec3(a(q - ivec2(1, 0)) - a(q + ivec2(1, 0)), 2.0, a(q - ivec2(0, 1)) - a(q + ivec2(0, 1))) * vec3(1.0, 0.5, 1.0));
	NORMAL = nor;
}
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 p = mundo.xz;
	vec4 d = texture(datos, (p * 2.0 + 0.5) / vec2(textureSize(datos, 0)));
	vec3 n = normalize(nor);
	float g1 = texture(nube, p * 0.021).r, g2 = texture(nube, p * vec2(0.09, 0.05)).r, g3 = texture(nube, p * 0.31).r;
	// las ondas que deja el viento
	vec2 e = vec2(0.012, 0.0);
	vec2 onda = vec2(texture(nube, p * vec2(0.11, 0.05) + e).r - texture(nube, p * vec2(0.11, 0.05) - e).r, texture(nube, p * vec2(0.11, 0.05) + e.yx).r - texture(nube, p * vec2(0.11, 0.05) - e.yx).r);
	n.xz -= onda * 0.55 * (1.0 - d.r * 0.6);
	// las huellas viejas de la ruta, medio tapadas
	float s = (d.g - 0.5) * 24.0, viejo = 0.0;
	for (int i = 0; i < 2; i++) { float q = s - (i == 0 ? -0.8 : 0.8) - (g1 - 0.5) * 0.7; float w = exp(-q * q / 0.028) * d.r * smoothstep(0.32, 0.6, g2 + 0.12); viejo += w; n.x += q * w * 3.2; }
	// las de ahora
	vec2 u = p / 64.0; float h = 1.0 / 512.0;
	float cerca = 1.0 - smoothstep(27.0, 31.0, max(abs(p.x - centro.x), abs(p.y - centro.y)));
	float m = texture(marcas, u).r * cerca;
	vec2 gm = vec2(texture(marcas, u + vec2(h, 0.0)).r - texture(marcas, u - vec2(h, 0.0)).r, texture(marcas, u + vec2(0.0, h)).r - texture(marcas, u - vec2(0.0, h)).r) * cerca;
	n.xz += gm * 0.95;
	vec3 nieve = mix(vec3(0.80, 0.83, 0.90), vec3(0.90, 0.92, 0.95), g1);
	nieve = mix(nieve, vec3(0.66, 0.655, 0.68), d.r * (0.45 + 0.45 * g3)); // la ruta, pisada y sucia
	nieve *= 1.0 - 0.20 * viejo - 0.34 * m;
	nieve = mix(nieve, nieve * vec3(0.74, 0.80, 0.95), smoothstep(0.54, 0.9, d.a)); // los huecos
	float r = smoothstep(0.35, 0.62, d.b + (g3 - 0.5) * 0.7 + (g2 - 0.5) * 0.4);
	vec3 roca = mix(vec3(0.105, 0.080, 0.070), vec3(0.23, 0.175, 0.145), g3 * 0.7 + g2 * 0.4);
	n.xz += (vec2(g3, g2) - 0.5) * r * 1.1;
	ALBEDO = mix(nieve, roca, r);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n), 0.0)).xyz);
	ROUGHNESS = 1.0;
	// algún cristal que brilla
	vec2 c = floor(p * 14.0); float b = azar(c); EMISSION = vec3(0.75, 0.82, 1.0) * step(0.9975, b) * (0.5 + 0.5 * sin(TIME * 1.7 + b * 9000.0)) * (1.0 - r) * mix(0.55, 0.16, noche);
}
