shader_type canvas_item;
// El resplandor: lo que pasa de cierta luz, desenfocado. Va en dos tamaños.
render_mode unshaded, blend_disabled;
uniform sampler2D uA : filter_linear, repeat_disable; uniform vec2 uPaso; uniform float uCorte; uniform float uHdr;
void fragment() { vec3 c = vec3(0.); float n = 0.; for (int y = -3; y <= 3; y++) for (int x = -3; x <= 3; x++) { float w = exp(-float(x * x + y * y) / 5.); vec3 s = textureLod(uA, UV + vec2(float(x), float(y)) * uPaso, 0.).rgb; c += max(vec3(0.), min(uHdr > .5 ? s : s * s * 4., vec3(3.)) - uCorte) * w; n += w; } COLOR = vec4(sqrt(clamp(c / n * .25, 0., 1.)), 1.); }
