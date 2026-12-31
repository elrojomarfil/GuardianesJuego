shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, fog_disabled;
// La cordillera de noche con el portal, atrás de la casa: el dibujo de siempre, un píxel por píxel, espejado a los costados.
uniform sampler2D dibujo : source_color, filter_nearest, repeat_disable;
uniform float ppm = 26.0;
uniform vec2 metros = vec2(40.0, 10.0);
uniform vec2 pie = vec2(270.0, 88.0); // qué píxel del dibujo cae en el medio de abajo
uniform float late = 0.0;
void fragment() {
	vec2 q = floor(vec2((UV.x - 0.5) * metros.x, (UV.y - 1.0) * metros.y) * ppm) + pie; float w = 540.0; bool otro = q.x >= w; q.x = mod(q.x, 2.0 * w); if (q.x >= w) q.x = 2.0 * w - 1.0 - q.x; float arriba = clamp((34.0 - q.y) / 34.0, 0.0, 1.0); vec2 z = q; q.y = max(q.y, 0.0);
	vec3 c = texture(dibujo, (q + 0.5) / vec2(540.0, 216.0)).rgb; if (otro) c = mix(vec3(0.012, 0.020, 0.045), vec3(min(c.r, c.b) * 0.7, min(c.g, c.b * 0.75), c.b * 0.7), smoothstep(54.0, 64.0, q.y)); c = mix(c, vec3(0.010, 0.014, 0.030), arriba); if (z.y < 0.0 && fract(sin(dot(z, vec2(12.9898, 78.233))) * 43758.5453) > 0.9985) c = vec3(0.35, 0.40, 0.55); float v = max(0.0, c.g - max(c.r, c.b) * 0.9); ALBEDO = c * (1.0 + v * 2.0 * late);
}
