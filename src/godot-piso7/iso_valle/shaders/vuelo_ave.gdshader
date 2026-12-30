shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled;
// Las torcazas: dos alas que aletean.
void vertex() { VERTEX.y += abs(VERTEX.x) * sin(TIME * 22.0 + INSTANCE_CUSTOM.x * 6.28) * 0.9; }
void fragment() { ALBEDO = vec3(0.30, 0.27, 0.27); }
