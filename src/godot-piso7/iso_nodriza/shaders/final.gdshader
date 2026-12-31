shader_type canvas_item;
render_mode unshaded;
// El dibujo de píxeles enteros, por la luz (que va suave), más el aire con el resplandor, y los bordes.
uniform sampler2D chico : filter_nearest, repeat_disable;
uniform sampler2D clara : filter_linear, repeat_disable; // la luz
uniform sampler2D aire : filter_linear, repeat_disable;
uniform vec2 pantalla = vec2(1280, 720);
uniform vec2 tam = vec2(642, 362);
uniform float escala = 2.0;
uniform vec2 corre = vec2(0.0);
uniform float negro = 0.0;
uniform float dolor = 0.0;
uniform float miedo = 0.0; // se cierran los bordes
uniform float blanco = 0.0; // la nieve: los bordes se pierden en blanco
uniform vec4 tinte = vec4(1.0, 1.0, 1.0, 0.0);
uniform float prueba = 0.0; // para mirar el lugar sin luz
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 px = UV * pantalla; vec2 q = (px - pantalla * 0.5) / escala + corre + tam * 0.5; vec2 u = (floor(q) + 0.5) / tam, w = q / tam;
	vec3 c = pow(texture(chico, u).rgb, vec3(2.2)); vec3 l = pow(texture(clara, w).rgb, vec3(2.2)) * 2.0;
	c *= mix(l, vec3(0.8), prueba); vec3 a = texture(aire, w).rgb; c += a * a * 1.15;
	c = 1.0 - exp(-c * 1.5); c = pow(c, vec3(1.0 / 2.2));
	c *= 1.0 - (0.35 + 0.45 * miedo) * pow(length((UV - 0.5) * vec2(1.05, 1.15)), 2.2) * 2.0;
	c = mix(c, vec3(0.70, 0.76, 0.86), blanco * smoothstep(0.34, 0.66, length((UV - 0.5) * vec2(1.15, 1.0)))); c = mix(c, tinte.rgb, tinte.a);
	c = mix(c, vec3(0.42, 0.02, 0.02), dolor * smoothstep(0.25, 0.75, length(UV - 0.5)));
	c += (azar(px + fract(TIME)) - 0.5) / 200.0;
	COLOR = vec4(max(c, 0.0) * (1.0 - negro), 1.0);
}
