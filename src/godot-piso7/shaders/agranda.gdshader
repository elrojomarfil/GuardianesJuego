shader_type canvas_item;
// Lleva la imagen del juego a la pantalla: todos los píxeles iguales y con el borde neto, aunque la pantalla no sea un múltiplo justo.
render_mode unshaded;
uniform sampler2D uImagen : filter_linear, repeat_disable;
void fragment() { vec2 z = vec2(textureSize(uImagen, 0)), u = UV * z, f = floor(u + .5), w = max(fwidth(u), vec2(1e-4)); COLOR = vec4(texture(uImagen, (f + clamp((u - f) / w, -.5, .5)) / z).rgb, 1.); }
