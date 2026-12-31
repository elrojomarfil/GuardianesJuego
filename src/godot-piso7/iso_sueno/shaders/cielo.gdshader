shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, fog_disabled;
// El cielo pintado de las ruinas: el dorado del cuadro de la sacristía y el sol verde. Va pegado a la cámara, atrás de todo.
uniform vec2 metros = vec2(30.0, 20.0);
uniform vec2 sol = vec2(0.0, 2.0); // en metros, desde el medio
uniform float radio = 2.0;
uniform float corre = 0.0;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = floor((UV - 0.5) * vec2(1.0, -1.0) * metros * 26.0) / 26.0; vec2 w = p + vec2(corre, 0.0);
	float n = suave(w * vec2(0.16, 0.55) + 3.0) * 0.55 + suave(w * vec2(0.5, 1.6)) * 0.3 + suave(w * vec2(1.8, 5.0)) * 0.15;
	float h = clamp(p.y / metros.y + 0.5 + (n - 0.5) * 0.42, 0.0, 1.0); h = floor(h * 9.0 + azar(p * 26.0) * 0.5) / 9.0;
	vec3 c = mix(vec3(0.30, 0.17, 0.10), vec3(0.72, 0.47, 0.20), smoothstep(0.0, 0.45, h)); c = mix(c, vec3(0.93, 0.76, 0.42), smoothstep(0.35, 0.75, h)); c = mix(c, vec3(0.62, 0.56, 0.42), smoothstep(0.8, 1.0, h));
	float d = length(p - sol) + (suave(p * 3.0) - 0.5) * 0.14; float b = exp(-max(0.0, d - radio) / (radio * 0.9 + 0.8));
	c = mix(c, vec3(0.56, 0.80, 0.46), floor(b * 7.0) / 7.0 * 0.75); if (d < radio) c = mix(vec3(0.80, 0.97, 0.66), vec3(0.62, 0.90, 0.52), smoothstep(0.55, 1.0, d / radio) * 0.8);
	ALBEDO = c;
}
