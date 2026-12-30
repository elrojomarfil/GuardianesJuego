// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode specular_disabled;
// El asfalto y las veredas. Las baldosas van con el mundo; el asfalto, alineado a la pantalla. Donde hay agua, las luces de la calle se reflejan.
uniform sampler2D dibujo : source_color, filter_nearest, repeat_enable;
uniform sampler2D mapa : filter_linear, repeat_disable; // tierra, pasto alto, humedad, rincones
uniform sampler2D ruido : filter_nearest, repeat_enable;
uniform vec4 marco = vec4(0.0, 0.0, 1.0, 1.0);
uniform float ppm = 26.0;
uniform float asfalto = 0.0;
uniform float agua = 0.0; // el canal: corre a lo largo, y brilla
uniform vec3 der = vec3(1, 0, 0);
uniform vec3 arr = vec3(0, 1, 0);
varying vec3 mundo;
varying float moja;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = floor(vec2(dot(mundo, der), -dot(mundo, arr)) * ppm + 0.01);
	vec4 m = texture(mapa, (mundo.xz - marco.xy) / marco.zw);
	float n = texture(ruido, p / 256.0).r - 0.5;
	float n2 = texture(ruido, floor(p / 3.0) / 256.0 + 0.37).r - 0.5;
	vec3 c = asfalto > 0.5 ? texture(dibujo, p / 256.0).rgb : texture(dibujo, UV).rgb;
	if (agua > 0.5) c = texture(dibujo, UV - vec2(floor(TIME * 26.0) / 208.0, 0.0)).rgb * 0.6 + texture(dibujo, UV * vec2(1.0, 1.5) - vec2(floor(TIME * 41.0) / 208.0, 0.31)).rgb * 0.4;
	float h = agua > 0.5 ? 0.7 + n * 0.5 : m.b + n * 0.16 + n2 * 0.22;
	float w = h > 0.58 ? 1.0 : h > 0.44 ? 0.45 : 0.0;
	c = mix(c, c * vec3(0.52, 0.56, 0.66), w);
	moja = w;
	ALBEDO = c * (agua > 0.5 ? 1.0 : mix(0.36, 1.0, smoothstep(0.10, 0.92, m.a)));
	EMISSION = vec3(0.012, 0.018, 0.034) * step(0.9, w); // el cielo, en el charco
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += LIGHT_COLOR / PI * clamp(l * 0.85 + 0.15, 0.0, 1.0) * ATTENUATION;
	else {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * clamp(l * 0.6 + 0.4, 0.0, 1.0) * ATTENUATION;
		float s = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), 60.0) * moja;
		DIFFUSE_LIGHT += LIGHT_COLOR * floor(s * 4.0 + 0.4) / 4.0 * 3.2 * ATTENUATION;
	}
}
