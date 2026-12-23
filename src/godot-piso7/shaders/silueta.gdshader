shader_type canvas_item;
render_mode unshaded, blend_add;
uniform vec4 uTinta : source_color = vec4(0., 1., 0., 1.);
void fragment() { COLOR = vec4(uTinta.rgb, 1.) * step(.3, texture(TEXTURE, UV).a); }
