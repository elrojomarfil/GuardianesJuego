// El revelado, compartido: el tono de la imagen (de lo que ya pasó por 1 - exp) y el aire con el resplandor, que se suman a la escena.
vec3 tono(vec3 c) { float l = dot(c, vec3(.299, .587, .114)); c = mix(c, c * vec3(.86, .97, 1.12) + vec3(0., .006, .018), 1. - smoothstep(0., .5, l)); return mix(c, c * c * (3. - 2. * c), .35); }
vec3 saca(vec3 s) { return s * s * 4.; }
vec3 aire(sampler2D ta, sampler2D tb1, sampler2D tb2, vec2 v, vec2 r, float fl) { vec3 a = vec3(0.); vec2 ba = floor(v * r); for (int y = 0; y < 2; y++) for (int x = 0; x < 2; x++) a += saca(textureLod(ta, (ba + vec2(float(x), float(y)) * 2.) / r, 0.).rgb);
	return a * .25 + (saca(textureLod(tb1, v, 0.).rgb) * .6 + saca(textureLod(tb2, v, 0.).rgb) * .8) * .75 + vec3(.9, .7, .45) * fl * .05; }
