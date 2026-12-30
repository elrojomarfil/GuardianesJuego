// PROTOTYPE - NOT FOR PRODUCTION
// La luz de todo el nivel: el sol en pocos escalones, y la sombra teñida de azul (la pone el ambiente).
void light() {
	float l = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		l = clamp(l * 0.85 + 0.15, 0.0, 1.0);
		float e = floor(l * 4.0 + 0.5) / 4.0;
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(l, e, 0.7) * ATTENUATION;
	} else {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * clamp(l * 0.6 + 0.4, 0.0, 1.0) * ATTENUATION;
	}
}
