// El viento: ráfagas que cruzan el campo, todas para el mismo lado. El pasto, las hojas y lo que vuela leen la misma cuenta (mundo.gd, racha()).
const vec2 VIENTO = vec2(0.93, -0.37);
float racha(vec2 p, float t) {
	float s = dot(p, VIENTO), l = dot(p, vec2(0.37, 0.93));
	float frente = 0.5 + 0.5 * sin(s * 0.26 - t * 1.75 + 1.5 * sin(l * 0.13 + t * 0.11));
	float cuanto = 0.62 + 0.38 * sin(l * 0.21 - s * 0.05 + t * 0.31);
	return smoothstep(0.30, 0.95, frente) * cuanto;
}
