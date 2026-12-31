class_name Iso8Ajustes
## Los números propios del Cap. 8. Los de Tomero, las armas y los poseídos son los de iso_cap5/scripts/ajustes.gd.

const MOCHILA := 6 ## cuántas cosas puede traer en una salida
const META := {21: {"agua": 1, "comida": 2}, 51: {"remedios": 1}, 71: {"pilas": 1}} ## lo menos que hace falta para poder volver, en cada salida
const GASTAN := {20: {"agua": 1, "comida": 1}, 50: {"agua": 2, "comida": 3, "remedios": 1}, 70: {"agua": 1, "comida": 2}} ## lo que se gastó cuando llega ese día
const ESTANTE := {"agua": 6, "comida": 8, "remedios": 5} ## cuánto entra en la despensa
const COMIERON := 2 ## con esta comida en la despensa duermen bien y Tomero se levanta entero
const VIDA_MAL := 4 ## corazones con los que se levanta si comieron poco

# Los drones: la luz barre la calle y no se los puede bajar. No es una pelea, es una cuestión de sombras
const DRON_ALTO := 7.6
const DRON_RADIO := 2.5 ## el redondel de luz
const DRON_VEL := 2.7
const DRON_TARDA := 0.85 ## segundos en la luz hasta que te descubre
const DRON_CADA := 2.6 ## entre descarga y descarga
const DRON_OLVIDA := 4.5 ## escondido, lo que tarda en volver a lo suyo
const DRON_AVISA := 13.0 ## a qué distancia gruñe el perro
const DRON_LEVANTA := 5.5 ## segundos que tarda en levantar un cuerpo

## Cuánto lo ven los zombies por la hora, sin contar los faroles, y qué parte queda abajo de un árbol
const SE_VE := {"manana": 0.85, "humo": 0.5, "noche": 0.05, "alba": 0.15}
const A_LA_SOMBRA := 0.5

## La luz de cada momento. asol: de dónde viene; los rayos entre los árboles solo van con la dirección de siempre (Iso5Ajustes.ASOL), que es la que está calculada.
## faroles: cuánto prenden los de la calle; adentro: los faroles a kerosén y las velas.
const LUZ := {
	"tarde": {"sol": Color("ffc08c"), "fuerza": 0.95, "sombra": Color("8f8ab4"), "sombra_fuerza": 0.74, "aire": Color("f09870"), "bruma": Color("4a3458"), "rayos": 0.0, "niebla": 0.14, "asol": Vector3(-0.80, 0.42, 0.30), "faroles": 0.0, "adentro": 0.75},
	"manana": {"sol": Color("ffdcae"), "fuerza": 0.98, "sombra": Color("8490b4"), "sombra_fuerza": 0.78, "aire": Color("ffd090"), "bruma": Color("8a8aa0"), "rayos": 0.34, "niebla": 0.08, "faroles": 0.0, "adentro": 0.25},
	"humo": {"sol": Color("e8a468"), "fuerza": 0.62, "sombra": Color("948478"), "sombra_fuerza": 0.80, "aire": Color("d08850"), "bruma": Color("7c6048"), "rayos": 0.22, "niebla": 0.42, "faroles": 0.0, "adentro": 0.45},
	"noche": {"sol": Color("a4b8ec"), "fuerza": 0.62, "sombra": Color("4e5a8c"), "sombra_fuerza": 0.62, "aire": Color("5c7ccc"), "bruma": Color("18223e"), "rayos": 0.12, "niebla": 0.24, "faroles": 0.0, "adentro": 1.0},
	"alba": {"sol": Color("c8b0d8"), "fuerza": 0.55, "sombra": Color("66709c"), "sombra_fuerza": 0.74, "aire": Color("a08cc8"), "bruma": Color("3a3a60"), "rayos": 0.10, "niebla": 0.26, "faroles": 0.0, "adentro": 0.9},
	"dia": {"sol": Color("ffdcae"), "fuerza": 0.98, "sombra": Color("8890b2"), "sombra_fuerza": 0.80, "aire": Color("ffcc90"), "bruma": Color("7c7e98"), "rayos": 0.0, "niebla": 0.10, "faroles": 0.0, "adentro": 0.3},
}
## Le pone esa luz a cualquiera de las calles.
static func ilumina(m: Iso5Mundo, cual: String) -> void:
	var h: Dictionary = LUZ[cual]; m.sol.light_color = h.sol; m.sol.light_energy = h.fuerza; m.sol.basis = Basis.looking_at(-(h.get("asol", Iso5Ajustes.ASOL) as Vector3).normalized()); m.ambiente.ambient_light_color = h.sombra; m.ambiente.ambient_light_energy = h.sombra_fuerza
	m.final.set_shader_parameter("color_sol", h.aire); m.final.set_shader_parameter("color_bruma", h.bruma); m.final.set_shader_parameter("rayos", h.rayos); m.final.set_shader_parameter("bruma", h.niebla); m.set_meta("luz", h)
	if m.suf == "-gambarte": return # el generador del campamento anda
	for q in m.luces:
		var k: float = h.adentro if q.tipo == "fuego" else 1.0 if q.halo < 1.0 else (0.8 if cual in ["noche", "alba"] else 0.0) if q.tipo == "titila" else h.faroles # no hay corriente: alguno titila todavía
		q.base = float(q.get_or_add("era", q.base)) * k
## Desde arriba, si algo lo tapa: la copa de un árbol, un techo, o estar agachado en la acequia.
static func a_cubierto(m: Iso5Mundo, p: Vector2, agachado: bool) -> bool:
	if m.adentro(p.x, p.y) > 0 or agachado and m.alto(p.x, p.y) < -0.12: return true
	return m.mapa.arboles.any(func(a): return Vector2(a[0], a[2]).distance_to(p) < a[3] * 0.86)
