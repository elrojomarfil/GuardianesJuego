shader_type canvas_item;
render_mode unshaded;
// Agranda el dibujo y le suma el aire, que nunca se pixela: la bruma, los conos de los faros, el resplandor, y las cortinas del viento blanco. Los copos van aparte (copo.gdshader).
uniform sampler2D chico : filter_nearest, repeat_disable;
uniform sampler2D chicos : filter_linear, repeat_disable;
uniform sampler2D nube : filter_linear_mipmap, repeat_enable;
uniform vec2 pantalla = vec2(1280, 720);
uniform vec2 tam = vec2(642, 362);
uniform float escala = 2.0;
uniform float unidad = 2.0; // píxeles de pantalla por píxel del juego: el tamaño de los copos
uniform float liso = 0.0;
uniform vec2 corre = vec2(0.0);
uniform vec3 centro = vec3(0.0);
uniform vec3 der = vec3(1, 0, 0);
uniform vec3 arr = vec3(0, 1, 0);
uniform vec3 mira = vec3(0, -1, 0);
uniform float ppm = 26.0; // píxeles del dibujo por metro
uniform vec3 color_bruma : source_color = vec3(0.55, 0.52, 0.66);
uniform float bruma = 0.10;
uniform float tarde = 1.0;
uniform float blanco = 0.0; // el viento blanco
uniform float racha = 0.0;
uniform vec2 rumbo = vec2(1.0, 0.0); // para dónde sopla
uniform vec2 llevado = vec2(0.0); // cuánto corrió ya
uniform float suelta = 0.0; // la cámara libre, del final
uniform vec4 cono[3]; // de dónde sale cada haz de luz; w, cuánto
uniform vec4 conod[3]; // para dónde; w, el coseno de cuánto abre
uniform vec3 conoc[3];
uniform vec4 faros[8]; // resplandores: dónde en la pantalla, radio, cuánto
uniform vec3 faroc[8];
uniform float negro = 0.0;
uniform float dolor = 0.0;
uniform int pasos = 8;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float haz(int i, vec3 p) {
	vec3 v = p - cono[i].xyz; float l = length(v) + 0.001; float c = dot(v / l, conod[i].xyz);
	return cono[i].w * smoothstep(conod[i].w, mix(conod[i].w, 1.0, 0.75), c) / (1.0 + l * 0.16 + l * l * 0.006) * smoothstep(0.0, 0.8, l);
}
void fragment() {
	vec2 px = UV * pantalla;
	vec2 k = (px - pantalla * 0.5) / escala + corre;
	vec2 q = k + tam * 0.5;
	vec3 c = mix(texture(chico, (floor(q) + 0.5) / tam).rgb, texture(chicos, q / tam).rgb, liso);
	float f = smoothstep(0.36, 0.52, abs(UV.y - 0.47)) * (1.0 - suelta * 0.6);
	vec2 u = q / tam, e = unidad / escala / tam;
	vec3 s = vec3(0.0), g = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.7854 + 0.4; vec2 d = vec2(cos(a), sin(a));
		s += texture(chicos, u + d * e * (0.7 + 1.4 * f)).rgb;
		g += max(texture(chicos, u + d * e * (4.0 + 4.0 * mod(float(i), 2.0))).rgb - 0.70, 0.0);
	}
	c = mix(c, s / 8.0, f * 0.85);
	c += g / 8.0 * 0.40 * mix(vec3(0.8, 0.9, 1.0), vec3(1.0, 0.75, 0.5), tarde);
	vec3 plano = centro + der * (k.x / ppm) - arr * (k.y / ppm);
	vec3 piso = plano + mira * ((plano.y - centro.y) / -mira.y);
	float lejos = 1.0 - UV.y;
	// los haces, a través del aire frío
	vec3 aire = vec3(0.0); float humo = 0.0;
	if (suelta < 0.5) {
		humo = texture(nube, piso.xz * 0.030 + llevado * 0.030).r * 0.6 + texture(nube, piso.xz * 0.083 + llevado * 0.083).r * 0.55;
		for (int i = 0; i < 3; i++) {
			if (cono[i].w <= 0.001) continue;
			float l = 0.0; float alto = i == 2 ? 8.0 : 3.0;
			for (int j = 0; j < pasos; j++) { float y = (float(j) + 0.5) / float(pasos) * alto; l += haz(i, piso - mira * ((y - 0.8) / -mira.y)); }
			aire += conoc[i] * (i == 2 ? 2.6 : 1.0) * l / float(pasos);
		}
		c += aire * (0.35 + 0.75 * humo) * 0.62;
	}
	c = mix(c, color_bruma, bruma * (0.35 + 0.9 * lejos) * (0.55 + 0.8 * humo) * (1.0 - suelta));
	// el viento blanco: cortinas a tres alturas que pasan con las ráfagas; de a ratos deja ver, de a ratos no
	if (blanco > 0.001) {
		float d = length((UV - vec2(0.5, 0.52)) * vec2(pantalla.x / pantalla.y, 1.0)), den = 0.0; vec2 cru = vec2(-rumbo.y, rumbo.x);
		for (int i = 0; i < 3; i++) {
			float h = float(i); vec3 p = piso - mira * ((0.6 + 2.2 * h) / -mira.y); float a = dot(p.xz - llevado * (0.8 + 0.22 * h), rumbo), b = dot(p.xz, cru) + (texture(nube, p.xz * 0.0045 - llevado * 0.0015).r - 0.5) * 6.0;
			float n = texture(nube, vec2(a * 0.0085, b * 0.024 + h * 0.37)).r * 0.6 + texture(nube, vec2(a * 0.026, b * 0.085 + h * 0.61)).r * 0.4;
			den += smoothstep(0.40, 0.74, n) * (0.42 - 0.06 * h);
		}
		float frente = smoothstep(0.42, 0.68, texture(nube, vec2(dot(piso.xz - llevado * 0.7, rumbo) * 0.0050, dot(piso.xz, cru) * 0.0022)).r);
		float ve = smoothstep(0.08, mix(0.80, 0.50, racha), d);
		float tapa = blanco * (0.14 + ve * mix(0.52, 0.86, racha) + den * (0.30 + 0.45 * frente) * mix(0.40, 1.0, ve));
		c = mix(c, mix(vec3(0.235, 0.280, 0.400), vec3(0.560, 0.610, 0.730), clamp(den * 0.75 + frente * 0.35, 0.0, 1.0)), clamp(tapa, 0.0, 0.95));
	}
	for (int i = 0; i < 8; i++) {
		if (faros[i].w <= 0.001) continue;
		float r = length((px - faros[i].xy) / unidad) / faros[i].z;
		c += faroc[i] * faros[i].w * (0.26 * exp(-r * r * 3.0) * (0.5 + 0.8 * humo) + 0.5 * exp(-r * r * 60.0));
	}
	c = clamp(c, 0.0, 1.0);
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.40);
	c *= 1.0 - 0.42 * pow(length((UV - 0.5) * vec2(1.05, 1.15)), 2.4) * 2.2;
	c = mix(c, vec3(0.45, 0.02, 0.02), dolor * smoothstep(0.25, 0.75, length(UV - 0.5)));
	c += (azar(px + fract(TIME)) - 0.5) / 255.0;
	COLOR = vec4(c * (1.0 - negro), 1.0);
}
