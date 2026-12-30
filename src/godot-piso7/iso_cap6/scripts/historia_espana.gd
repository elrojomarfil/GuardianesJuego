class_name Iso6HistoriaEspana
extends Iso6Historia
## Avenida España, de Espejo a la basílica de San Francisco, mientras para de llover y amanece. Y a la vuelta de todo, la salida a Necochea por el costado de la iglesia.
## va: 10 viene, 11 sabe adónde ir, 13 escapó de la iglesia.

const HAY := [["mujer", -14, 3.0], ["poseido", -34, -2.5], ["marido", -58, 5.5], ["gordo", -82, 0.5], ["poseido", -101, 7.0]] ## entre Gutiérrez y Necochea: cuánto al norte de Gutiérrez (negativo) y cuánto corrido
const DE_DIA := {"sol": Color("ffc48c"), "sombra": Color("8a8ca8"), "aire": Color("e8b080"), "bruma": Color("6a6478")}
var grupo: Array[Iso6Companero] = []
var senora: Iso6Companero
var llegan: Array[Iso6Companero] = []
var obrero: Iso6Companero
var _alba := -1.0

func arma(juego: Node) -> void:
	super(juego); _espe(); obrero = _uno("obrero"); grupo = [obrero, _uno("oficinista"), _uno("joven"), _uno("viejo")]; senora = _uno("senora")
	for q in ["obrero", "senora", "joven", "muchacho"]: var c := _uno(q); c.apura = 1.15 + llegan.size() * 0.12; llegan.append(c)
func llueve() -> float: return 0.0 if va >= 13 else smoothstep(-30.0, 90.0, j.josefa.pos.y) * 0.9
func desde(cual: int) -> Dictionary:
	var M: Iso6Mundo = j.mundo; var p: Vector2 = [M.lugar2("espejo"), M.lugar2("acequia") + Vector2(0, 9.0), Vector2.ZERO, M.lugar2("costado") + Vector2(0, 2.0)][cual]
	var g := {"pos": M.saca(p, 0.35), "mira": Vector2(1, 0) if cual == 3 else Vector2(0, -1), "va": 10 + cual, "hechos": {}, "muertos": {}, "lleva": {"pistola": cual < 3, "con_revolver": cual == 3, "cargada": Iso6Ajustes.BALAS, "balas": Iso6Ajustes.SUELTAS + Iso6Ajustes.RUBIA, "tambor": Iso6Ajustes.TAMBOR, "balas38": Iso6Ajustes.SUELTAS38, "botiquin": 1}}
	if cual == 1: g.hechos.c6Grupo = true
	return g
func acomoda(donde: int) -> void:
	super(donde); var M: Iso6Mundo = j.mundo; var S: Vector2 = M.lugar2("super"); var antes := donde < 13; j.lluvia.cuanta = llueve(); _alba = -1.0; _luz_del_dia(1.0)
	for i in 4: grupo[i].visible = antes; grupo[i].planta(M.saca(S + [Vector2(0.2, -0.6), Vector2(-0.6, 0.7), Vector2(0.9, 1.0), Vector2(-0.9, 2.4)][i], 0.3), [Vector2(0.2, 1), Vector2(0.8, -0.2), Vector2(-0.4, -1), Vector2(1, 0.3)][i])
	senora.visible = antes; senora.planta(M.saca(S + Vector2(-1.3, -3.4), 0.3), Vector2(0.4, 1), "reza"); var a: Vector2 = M.lugar2("atrio")
	for i in 4: llegan[i].visible = antes; llegan[i].planta(M.saca([Vector2(-4.5, -96), Vector2(-3.0, -112), Vector2(-1.0, -128), Vector2(7.0, -150)][i], 0.3), Vector2(0, -1))
	if antes: for i in HAY.size(): var h: Array = HAY[i]; if not j._muertos.has(i): j.nuevo(h[0], M.alem(-h[1], h[2]), "calle", i)
	_con_espe(); a = Vector2.ZERO
	if donde == 10: j.despues(0.7, func(): if j.parte == "espana": j.hud.cartel("AVENIDA ESPAÑA"))
	elif donde == 13: j.despues(0.7, func(): if j.parte == "espana": j.hud.cartel("CALLE NECOCHEA"))
func sale() -> void: super(); j.son.para("lluvia")

func lugares() -> Array:
	var l := []; if va == 11: l.append([obrero.position + Vector3(0, 1.0, 0), 1.9, "HABLAR", func(): _habla(obrero, "c6GrupoOtra")]); l.append([j.mundo.lugar("puerta") + Vector3(1.0, 1.0, 0), 3.0, "ENTRAR", _entra])
	return l
func _entra() -> void:
	if _despiertos(9.0) > 0: j.hud.cartel("TODAVÍA TE SIGUEN"); return
	_para(); guia = j.mundo.lugar2("puerta") + Vector2(0.9, 0); j.despues(0.9, func(): j.funde(func(): guia = null; j.a_otra_parte(20)))

## De la noche al amanecer, a medida que se camina. A la salida ya es casi de día.
func _luz_del_dia(dt: float) -> void:
	var a: float = 0.6 if va >= 13 else 0.9 * smoothstep(60.0, -145.0, j.josefa.pos.y) if va == 11 else 0.0; var n := a if _alba < 0.0 else move_toward(_alba, a, dt * 0.05); if n == _alba: return
	_alba = n; var h: Dictionary = Iso6Ajustes.NOCHE_LUZ; var M: Iso6Mundo = j.mundo; M.sol.light_color = h.sol.lerp(DE_DIA.sol, n); M.sol.light_energy = lerpf(h.fuerza, 0.82, n); M.ambiente.ambient_light_color = h.sombra.lerp(DE_DIA.sombra, n); M.ambiente.ambient_light_energy = lerpf(h.sombra_fuerza, 0.84, n)
	M.faroles = 1.0 - 0.75 * n; M.final.set_shader_parameter("color_sol", h.aire.lerp(DE_DIA.aire, n)); M.final.set_shader_parameter("color_bruma", h.bruma.lerp(DE_DIA.bruma, n))

func avanza(dt: float) -> void:
	super(dt); if j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso6Josefa = j.josefa; var M: Iso6Mundo = j.mundo; _luz_del_dia(dt); j.son.musica("" if va >= 13 else "res://musica/miedo.mp3", 0.3); if llueve() > 0.05: j.son.sigue("lluvia", 0.45 * j.lluvia.cuanta)
	if quieta(): return
	match va:
		10:
			_esperala(); if T.pos.distance_to(obrero.pos) < 5.2 or T.pos.y < 52.0: _escena = true; _se_miran(obrero); obrero.hace = "habla"; j.dice("c6Grupo"); j.al_callar(func(): obrero.hace = "quieto"; _escena = false; va = 11; j.guarda(11); j.hud.cartel("A LA BASÍLICA · DERECHO POR ESPAÑA"))
		11:
			_esperala(); if not _hecho("c6Acequia") and T.pos.y < 19.0: _no_la_pises()
			if T.pos.y < 6.0 and not _hecho("cruzo") and _despiertos(14.0) == 0: j._hechos.cruzo = true; j.guarda(11)
			for z in [-46.0, -112.0]: if T.pos.y < z and not _hecho("p%d" % z) and _despiertos(12.0) == 0: j._hechos["p%d" % z] = true; j.guarda(11)
			if T.pos.y < -70.0 and not _hecho("llegan"): j._hechos.llegan = true; for c in llegan: c.anda(M.lugar2("puerta") + Vector2(0.6, 0), func(): c.visible = false)
			elif _hecho("llegan"): for c in llegan: if c.visible and c.quieto(): c.anda(M.lugar2("puerta") + Vector2(0.6, 0), func(): c.visible = false)
		13:
			if T.pos.x > -23.5: _y_si_llega()
func _no_la_pises() -> void:
	_escena = true; var a: Vector2 = j.mundo.lugar2("acequia"); espe.sigue = false; espe.mira = (a - espe.pos).normalized(); j.josefa.mira = (espe.pos - j.josefa.pos).normalized(); j.dice("c6Acequia"); j.al_callar(func(): j.despues(0.9, func(): _escena = false; espe.sigue = true; j.guarda(11)))
## No le contesta: le da la mano, y siguen.
func _y_si_llega() -> void:
	_escena = true; espe.sigue = false; espe.mira = (j.josefa.pos - espe.pos).normalized(); j.josefa.mira = -espe.mira; j.dice("c6Afuera")
	j.al_callar(func(): j.despues(1.4, func(): var h := Vector2(1, 0); espe.apura = 1.3; espe.anda(j.mundo.saca(Vector2(12.0, espe.pos.y), 0.3)); guia = j.mundo.saca(Vector2(12.0, j.josefa.pos.y), 0.3); j.josefa.mira = h; j.despues(3.4, func(): j.fin())))
