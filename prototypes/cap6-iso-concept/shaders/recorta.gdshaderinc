// PROTOTYPE - NOT FOR PRODUCTION
// Lo que tapa a Josefa se abre en un redondel alrededor de él, a cuadritos. jugador: su pecho, en el mundo.
uniform vec3 jugador = vec3(0.0);
uniform float abre = 1.55; // metros
bool tapa(vec3 v, mat4 vista, vec2 px) {
	vec3 j = (vista * vec4(jugador, 1.0)).xyz;
	if (v.z < j.z + 0.55) return false;
	float d = length(v.xy - j.xy) / abre;
	vec2 q = floor(px);
	float t = mod(q.x + q.y, 2.0) < 0.5 ? 1.0 - 0.22 / abre : 1.0;
	return d < t;
}
