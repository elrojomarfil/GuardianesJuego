shader_type canvas_item;
render_mode unshaded;
// Agranda el dibujo por un número entero y le suma la luz, que nunca se pixela: el sol con volumen entre los árboles, la bruma, el resplandor y el desenfoque de los bordes.
uniform sampler2D chico : filter_nearest, repeat_disable;
uniform sampler2D chicos : filter_linear, repeat_disable; // el mismo, suave
uniform sampler2D sol : filter_linear, repeat_disable; // dónde llega el sol al suelo
uniform vec2 pantalla = vec2(1280, 720);
uniform vec2 tam = vec2(642, 362); // del dibujo chico
uniform float escala = 2.0;
uniform float espejo = 1.0; // -1: dado vuelta de izquierda a derecha
uniform vec2 corre = vec2(0.0); // lo que le falta a la cámara para el píxel siguiente
uniform vec3 centro = vec3(0.0); // el punto del suelo en el medio de la pantalla
uniform vec3 der = vec3(1, 0, 0);
uniform vec3 arr = vec3(0, 1, 0);
uniform vec3 mira = vec3(0, -1, 0); // para dónde mira la cámara
uniform vec3 asol = vec3(0.7, 0.5, 0.3);
uniform float ppm = 26.0;
uniform vec2 lados = vec2(384.0, 160.0);
uniform vec3 color_sol : source_color = vec3(1.0, 0.78, 0.48);
uniform vec3 color_bruma : source_color = vec3(0.55, 0.52, 0.66);
uniform float rayos = 0.52;
uniform float bruma = 0.10;
uniform float borde = 1.0;
uniform float negro = 0.0;
uniform float nube = 0.0; // el vuelo: la nube que se cruza entre un lugar y el otro
uniform float velo = 0.0; // y las que pasan, flojas
uniform vec3 color_nube : source_color = vec3(0.4, 0.45, 0.6);
uniform vec3 astro = vec3(0.0); // el vuelo al sur: dónde está el sol (en partes de la pantalla) y cuánto encandila
uniform float dolor = 0.0;
uniform float adentro = 0.0;
uniform int pasos = 6;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 px = UV * pantalla;
	vec2 q = (px - pantalla * 0.5) / escala * vec2(espejo, 1.0) + corre + tam * 0.5; // en píxeles del dibujo
	vec3 c = texture(chico, (floor(q) + 0.5) / tam).rgb;
	// los bordes de arriba y abajo, fuera de foco
	float f = smoothstep(0.30, 0.5, abs(UV.y - 0.47)) * borde;
	vec2 u = q / tam, e = 1.0 / tam;
	vec3 s = vec3(0.0);
	vec3 g = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.7854 + 0.4;
		vec2 d = vec2(cos(a), sin(a));
		s += texture(chicos, u + d * e * (0.8 + 1.7 * f)).rgb;
		g += max(texture(chicos, u + d * e * (3.5 + 3.0 * mod(float(i), 2.0))).rgb - 0.62, 0.0);
	}
	c = mix(c, s / 8.0, f * 0.9);
	c += g / 8.0 * 0.55 * color_sol;
	// el aire: cuánto sol cruza la mirada desde el suelo hasta los cinco metros
	vec2 k = (px - pantalla * 0.5) / escala * vec2(espejo, 1.0) + corre;
	vec3 plano = centro + der * (k.x / ppm) - arr * (k.y / ppm);
	vec3 piso = plano + mira * (plano.y / -mira.y);
	float luz = 0.0;
	for (int i = 0; i < pasos; i++) {
		float y = (float(i) + 0.5) / float(pasos) * 5.0;
		vec3 p = piso - mira * (y / -mira.y);
		vec2 donde = p.xz - asol.xz * (y / asol.y); // adónde va a caer ese rayo
		float d = suave(p.xz * 0.35 + vec2(TIME * 0.10, TIME * 0.04) + y * 0.3);
		luz += texture(sol, donde / lados + 0.5).r * (0.45 + 0.9 * d) * (1.0 - 0.12 * y);
	}
	luz /= float(pasos);
	float lejos = 1.0 - UV.y;
	float fuerza = (1.0 - adentro * 0.7);
	c = mix(c, color_bruma, bruma * (0.5 + lejos) * (1.0 - luz) * fuerza);
	c += color_sol * pow(luz, 1.4) * rayos * (0.42 + 0.75 * lejos) * fuerza;
	if (astro.z > 0.001) { // el resplandor tapa de a poco lo que se le cruza, y se abre en rayos
		vec2 w = (u - astro.xy) * vec2(tam.x / tam.y, 1.0); float d = length(w), an = atan(w.y, w.x);
		float r = 0.55 + 0.45 * sin(an * 9.0 + TIME * 0.07 + 1.6 * sin(an * 4.0 - TIME * 0.05));
		c += vec3(1.0, 0.56, 0.24) * astro.z * (0.34 * exp(-d * 9.0) + 0.16 * r * exp(-d * 2.6));
	}
	c = min(c, vec3(1.0)); // pasado de blanco, la curva de abajo se da vuelta y el sol salía verde
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.35);
	c *= 1.0 - 0.38 * pow(length((UV - 0.5) * vec2(1.05, 1.15)), 2.4) * 2.2;
	c = mix(c, vec3(0.45, 0.02, 0.02), dolor * smoothstep(0.25, 0.75, length(UV - 0.5)));
	if (nube + velo > 0.001) {
		vec2 w = (UV - 0.5) * vec2(pantalla.x / pantalla.y, 1.0); vec2 z = w * 2.2 + vec2(-TIME * 0.62, TIME * 0.62);
		float h = suave(z) * 0.5 + suave(z * 2.1 + 7.0) * 0.28 + suave(z * 4.3 - TIME * 0.2) * 0.15 + suave(z * 9.0) * 0.07;
		float d = max(smoothstep(1.02 - nube * 1.05, 1.22 - nube * 1.05, h + 0.12), velo * smoothstep(0.52, 0.86, h) * 0.55);
		c = mix(c, color_nube * (0.62 + 0.75 * h), d);
	}
	c += (azar(px + fract(TIME)) - 0.5) / 255.0;
	COLOR = vec4(c * (1.0 - negro), 1.0);
}
