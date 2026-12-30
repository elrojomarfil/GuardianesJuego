// PROTOTYPE - NOT FOR PRODUCTION
shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Una tira de 1024 píxeles: para cada lado, cuántos metros llega la vista de Josefa antes de una pared o una puerta.
uniform sampler2D planta : filter_linear, repeat_disable;
uniform vec2 ojo = vec2(2.0);
uniform vec4 hojas[8]; // las puertas: de la bisagra a la punta
const vec2 TAMANIO = vec2(68.0, 32.0);
float seg(vec2 p, vec4 s) { vec2 a = p - s.xy, b = s.zw - s.xy; return length(a - b * clamp(dot(a, b) / max(dot(b, b), 0.0001), 0.0, 1.0)) - 0.03; }
void fragment() {
	float a = (UV.x - 0.5) * TAU; vec2 d = vec2(cos(a), sin(a)); float t = 0.0;
	for (int i = 0; i < 120; i++) {
		vec2 p = ojo + d * t; if (any(lessThan(p, vec2(0.0))) || any(greaterThan(p, TAMANIO))) break;
		float h = texture(planta, p / TAMANIO).r * 2.0; if (h < 1.5) { for (int k = 0; k < 8; k++) h = min(h, seg(p, hojas[k])); } else h = 1.0;
		if (h < 0.012) break; t += max(h * 0.95, 0.012); if (t > 47.0) break;
	}
	float q = clamp(t / 48.0, 0.0, 1.0) * 65535.0; float r = floor(q / 256.0); COLOR = vec4(r / 255.0, floor(q - r * 256.0) / 255.0, 0.0, 1.0);
}
