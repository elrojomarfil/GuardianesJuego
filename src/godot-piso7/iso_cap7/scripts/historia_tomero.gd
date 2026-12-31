class_name Iso7HistoriaTomero
extends Iso5Historia
## Lo que comparten las tres partes de Tomero: Clara al lado, el perro que avisa gruñendo, y los que llegan de todos lados.

const TIPOS := ["poseido", "mujer", "poseido", "gordo", "mujer", "poseido", "viejita"]
const DIA := {"sol": Color("ffd0a0"), "sombra": Color("a8a0b8"), "aire": Color("f0b088"), "bruma": Color("6a5468")} ## al amanecer
var _llegaron := 0
var _falta := 0.0
var _luego := Callable()

func arma(juego: Node) -> void: j = juego; remate = ""; clara = _clara(); clara.imita = true # se agacha cuando él se agacha, y no lo delata
func entra() -> void: for o in amigos: o.visible = o == clara
func sale() -> void: super(); j.son.para("lluvia")
func a_quien_da(cartuchos: int, balas: int) -> Dictionary: return {"pos": Vector2.ZERO, "va": 0, "hechos": {}, "muertos": {}, "cartuchos": cartuchos, "balas": balas}
## Con Clara y, si ya va con ellos, el perro.
func _de_nuevo(donde: int, m: Vector2) -> void:
	va = donde; mira_a = null; pasea = []; guia = null; _quieta = false; _lo_ve = 0.0; _t = 0.0; _llamo = 3.0; _falta = 0.0; j.lejos = false; j.tomero.mira = m; j.rumbo = m; j.tomero.minimo = 0; clara.minimo = 0; _con_clara(); clara.tope = Iso7Ajustes.CLARA_PASO; clara.planta(j.mundo.saca(j.tomero.pos - m * 1.1 + m.orthogonal() * 0.5, 0.3), m)
	if j._hechos.has("perro"): j.perro.planta(j.mundo.saca(j.tomero.pos + m.orthogonal() * -1.3, 0.3), m, "sigue")
func perro_se_llama() -> String: return str(j._hechos.get("nombre", "Perro"))
## Se para y gruñe para ese lado, antes de que se vea nada.
func _avisa(p: Vector2, que := Callable(), tarda := 1.7) -> void:
	var P: Iso5Perro = j.perro; P.modo = "avisa"; P.v = 0.0; P.t = 0.0; P._manda = null; P._tiene = false; P._muerde = -1.0; P.mira = (p - P.pos).normalized(); P.anima("grune", 1.0, 0.15); j.son.toca("perro-grune", 1.0, P.pos); j.hud.cartel("%s GRUÑE" % ("EL PERRO" if perro_se_llama() == "Perro" else perro_se_llama().to_upper()))
	j.despues(0.9, func(): if P.modo == "avisa": j.son.toca("perro-grune", 0.8, P.pos)); j.despues(tarda, func(): if P.modo == "avisa": P.modo = "sigue"; if que.is_valid(): que.call())
func _vivos(r: float) -> Array: return j.poseidos.filter(func(z): return z.vivo() and not z.sale and z.estado != "quieto" and z.pos.distance_to(j.tomero.pos) < r)
## Uno más, desde alguno de esos lugares: fuera de la pantalla y del lado donde hay menos. Devuelve quién.
func _llega_de(l: Array, mas := 0.0) -> Iso5Poseido:
	var T: Iso5Tomero = j.tomero; var mejor: Variant = null; var m := 1e9; var pantalla := Rect2(Vector2.ZERO, j._medida).grow(30.0)
	for q: Vector2 in l:
		var p: Vector2 = j.mundo.saca(q + Vector2(randf_range(-2, 2), randf_range(-2, 2)), 0.35); var d := p.distance_to(T.pos); if d < 9.0 or d > 30.0 or pantalla.has_point(j.en_pantalla(Vector3(p.x, 1.0, p.y))): continue
		var c := d * 0.12 + randf() * 2.0; for z in _vivos(32.0): if absf(angle_difference((z.pos - T.pos).angle(), (p - T.pos).angle())) < 0.8: c += 1.0
		if c < m: m = c; mejor = p
	if mejor == null: return null
	_llegaron += 1; var z: Iso5Poseido = j.nuevo(TIPOS[_llegaron % 7], mejor, "horda"); z.viene(); z._olvida = 90.0; z._corre = randf() < mas; return z
## El cielo: 0, la noche; 1, el sol ya salió.
func _amanece(n: float) -> void:
	var h: Dictionary = Iso5Ajustes.NOCHE_LUZ; var M: Iso5Mundo = j.mundo; M.sol.light_color = h.sol.lerp(DIA.sol, n); M.sol.light_energy = lerpf(h.fuerza, 0.74, n); M.ambiente.ambient_light_color = h.sombra.lerp(DIA.sombra, n); M.ambiente.ambient_light_energy = lerpf(h.sombra_fuerza, 0.74, n); M.final.set_shader_parameter("color_sol", h.aire.lerp(DIA.aire, n)); M.final.set_shader_parameter("color_bruma", h.bruma.lerp(DIA.bruma, n)); if M is Iso7Mundo: M.faroles = 1.0 - 0.75 * n
func _musica(cual: String, vol := 0.32) -> void: j.son.musica("res://musica/%s.mp3" % cual if cual else "", vol)
## Cuánta luz hay adentro sin contar las velas.
func claridad() -> float: return 0.3
func hora() -> Dictionary: return {}
func lugares() -> Array: return []
func tesoros() -> Array: return []
