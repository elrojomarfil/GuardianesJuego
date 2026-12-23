shader_type spatial;
// Una sombra apoyada en el piso, dibujada de antemano desde arriba.
render_mode unshaded, blend_mul, depth_draw_never, cull_disabled;
uniform sampler2D uDibujo : filter_linear, repeat_disable; uniform float uCuanta = .5;
void fragment() { ALBEDO = vec3(1. - texture(uDibujo, UV).r * uCuanta); }
