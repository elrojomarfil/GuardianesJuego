// La luz de la cordillera. escalones: 1, en pocos tonos y tramada (con píxeles); 0, lisa.
uniform float escalones = 1.0;
float trama(vec2 q) { q = floor(q); return fract((mod(q.x, 2.0) * 2.0 + mod(q.y, 2.0) * 3.0 + mod(floor(q.x / 2.0), 2.0) * 0.5 + mod(floor(q.y / 2.0), 2.0) * 0.75) / 4.0); }
void light() {
	float l = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		l = clamp(l * 0.92 + 0.08, 0.0, 1.0);
		float e = floor(l * 9.0 + trama(FRAGCOORD.xy)) / 9.0;
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(l, e, 0.65 * escalones) * ATTENUATION;
	} else DIFFUSE_LIGHT += LIGHT_COLOR / PI * clamp(l * 0.72 + 0.28, 0.0, 1.0) * ATTENUATION;
}
