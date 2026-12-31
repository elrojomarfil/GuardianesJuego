shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// El tubo lleno de líquido azul pálido.
void fragment() { float b = 1.0 - abs(dot(normalize(NORMAL), VIEW)); vec2 q = floor(FRAGCOORD.xy); float o = sin(q.y * 0.21 + TIME * 1.7 + sin(q.x * 0.17)) * 0.5 + 0.5; ALBEDO = mix(vec3(0.20, 0.52, 0.72), vec3(0.62, 0.90, 1.0), smoothstep(0.45, 0.95, b)); ALPHA = 0.13 + 0.42 * smoothstep(0.5, 1.0, b) + 0.05 * step(0.8, o); }
