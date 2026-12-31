shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Los copos: cada uno tiene su lugar en el aire. Cae hasta la nieve, lo lleva el viento, lo tapan la camioneta y las piedras, y lo prenden los faros, el freno y el farol.
uniform sampler2D alturas : filter_nearest, repeat_disable;
uniform vec3 caja = vec3(48.0, 12.0, 42.0); // el pedazo de aire que se dibuja: a lo ancho de la pantalla, alto, para el fondo
uniform vec2 ex = vec2(1.0, 0.0);
uniform vec2 ez = vec2(0.0, 1.0);
uniform vec3 foco = vec3(0.0);
uniform vec2 llevado = vec2(0.0); // cuánto corrió el viento hasta ahora, en metros
uniform vec2 sopla = vec2(0.5, 0.2); // el viento de este momento, en metros por segundo
uniform float cayo = 0.0;
uniform float cuanto = 0.1; // qué parte de los copos hay
uniform float reloj = 0.0;
uniform float blanco = 0.0;
uniform float redondo = 0.0; // sin píxeles, el borde suave
uniform vec3 color = vec3(0.9);
uniform vec4 cono[3];
uniform vec4 conod[3];
uniform vec3 conoc[3];
uniform vec4 lampara[3]; // el farol, el freno y la ventana: dónde y hasta dónde
uniform vec3 lamparac[3];
varying vec4 tono;
varying float suave;
float suelo(vec2 p) {
	vec2 q = p * 2.0; ivec2 i = ivec2(floor(q)), m = textureSize(alturas, 0) - 1; vec2 f = fract(q);
	float a = texelFetch(alturas, clamp(i, ivec2(0), m), 0).r, b = texelFetch(alturas, clamp(i + ivec2(1, 0), ivec2(0), m), 0).r, c = texelFetch(alturas, clamp(i + ivec2(0, 1), ivec2(0), m), 0).r, d = texelFetch(alturas, clamp(i + 1, ivec2(0), m), 0).r;
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void vertex() {
	vec3 b = MODEL_MATRIX[3].xyz; vec4 r = INSTANCE_CUSTOM; // al azar: tamaño, apuro, vaivén y turno
	float hay = smoothstep(0.0, 0.05, cuanto - r.w);
	float gordo = r.x > 0.94 ? 3.0 : r.x > 0.62 ? 2.0 : 1.0;
	float cerca = gordo > 2.5 ? 1.0 : 0.0; // pocos, grandes y desenfocados: los que pasan pegados a la cámara
	float peso = 0.75 + 0.5 * r.y + 0.16 * gordo;
	float alto = mix(caja.y, caja.y * 0.65, cerca);
	float y = alto * fract(b.y - cayo * peso / alto) + cerca * caja.y * 0.4;
	// el vaivén de cada uno y los remolinos que comparten
	float libre = 1.0 - 0.7 * blanco, fa = r.z * 6.283;
	vec2 va = vec2(sin(reloj * (0.7 + r.y) + fa), cos(reloj * (0.5 + 0.8 * r.x) + fa * 1.7)) * (0.12 + 0.30 * r.z) * libre;
	va += vec2(sin(y * 0.55 + reloj * 0.8 + b.x * 9.0), cos(y * 0.45 - reloj * 0.7 + b.z * 9.0)) * (0.30 + 0.7 * blanco);
	float roce = mix(0.45, 1.0, smoothstep(0.0, 3.0, y)) ; // pegado al suelo sopla menos
	vec2 corrido = llevado * (0.72 + 0.56 * r.y); float par = 1.0 + 0.45 * cerca;
	vec2 c = vec2(dot(foco.xz, ex), dot(foco.xz, ez));
	vec2 u = (fract(b.xz + (vec2(dot(corrido, ex), dot(corrido, ez)) - c * par) / caja.xz) - 0.5) * caja.xz;
	vec2 p = foco.xz + ex * u.x + ez * (u.y - y * 0.0) + va;
	vec3 w = vec3(p.x, suelo(p) + y, p.y);
	// la cola: lo que se corre mientras se lo mira
	vec3 v = vec3(sopla.x, 0.0, sopla.y) * (0.72 + 0.56 * r.y) * roce - vec3(0.0, peso, 0.0);
	vec2 s = (VIEW_MATRIX * vec4(v, 0.0)).xy; float vel = length(s); s = vel > 0.01 ? s / vel : vec2(0.0, -1.0);
	float lado = gordo / 26.0, cola = max(0.0, vel - 2.5) * 0.036 * (0.7 + 0.6 * r.z);
	float gira = smoothstep(0.02, 0.10, cola); vec2 dir = normalize(mix(vec2(1.0, 0.0), s, gira));
	vec2 e = VERTEX.xy * hay; vec4 vista = VIEW_MATRIX * vec4(w, 1.0);
	vista.xy += dir * e.x * (lado + cola) + vec2(-dir.y, dir.x) * e.y * mix(lado, lado * 0.8 + 0.008, gira);
	POSITION = PROJECTION_MATRIX * vista;
	// la luz que le toca
	vec3 l = color;
	for (int i = 0; i < 3; i++) if (cono[i].w > 0.001) { vec3 d = w - cono[i].xyz; float k = length(d) + 0.01; l += conoc[i] * cono[i].w * smoothstep(conod[i].w, mix(conod[i].w, 1.0, 0.6), dot(d / k, conod[i].xyz)) * 3.4 / (1.0 + k * 0.10); }
	for (int i = 0; i < 3; i++) if (lampara[i].w > 0.01) { float k = distance(w, lampara[i].xyz) / lampara[i].w; l += lamparac[i] * pow(max(0.0, 1.0 - k), 1.6); }
	float a = smoothstep(alto, alto - 1.5, y - cerca * caja.y * 0.4) * smoothstep(0.0, 0.12, y) * (cerca > 0.5 ? 0.30 : 0.65 + 0.35 * r.z);
	a *= mix(1.0, 0.72, gira);
	tono = vec4(l, a * hay); suave = max(redondo, cerca * 0.6);
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	ALBEDO = tono.rgb; ALPHA = tono.a * mix(step(r, 1.45), 1.0 - smoothstep(0.35, 1.05, r), suave);
}
