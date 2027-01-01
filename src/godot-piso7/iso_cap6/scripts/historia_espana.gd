class_name Iso6HistoriaEspana
extends Iso6Historia
## Josefa y Espe salen de su edificio, España 1224, de noche y lloviendo. Van primero a la plaza San Martín; ahí la gente les dice que en la basílica de San Francisco se están juntando, y siguen
## para allá mientras para de llover y amanece. Y a la vuelta de todo, la salida a Necochea por el costado de la iglesia.
## va: 0 sale del edificio, 10 va a la plaza, 11 sabe adónde ir, 13 escapó de la iglesia.

const HAY := [["mujer", Vector2(1.5, 14)], ["poseido", Vector2(19, -20)], ["marido", Vector2(-2, -44)], ["gordo", Vector2(25, -86)], ["poseido", Vector2(12, -103)], ["mujer", Vector2(-3, -126)]] ## uno antes de Gutiérrez, uno en el sendero, y los demás de la plaza a la iglesia
## En qué anda cada uno hasta que se da cuenta: da vueltas, mira algo, golpea un auto, come.
const HACEN := {0: ["vaga", [Vector2(1.5, 14), Vector2(-1.0, 8.5), Vector2(3.2, 10.0)]], 1: ["mira", Vector2(26.7, -21.1)], 2: ["golpea", Vector2(-2.5, -46.4), Vector2(-3.8, -46.5)], 3: ["vaga", [Vector2(25, -86), Vector2(28.5, -90), Vector2(21.5, -91)]], 4: ["come", Vector2(12.9, -103.7)], 5: ["mira", Vector2(-14, -140)]}
const VECINOS := Vector2(-8.4, 80.2)
const RUBIA := Vector2(-8.6, 74.0)
const FOGON := [Vector2(1.5, 0.5), Vector2(-1.4, 0.6), Vector2(0.9, -1.4), Vector2(-0.7, -1.6), Vector2(0.4, 1.8), Vector2(2.4, -0.6)] ## alrededor del fuego de la plaza
const DE_DIA := {"sol": Color("ffc48c"), "sombra": Color("8a8ca8"), "aire": Color("e8b080"), "bruma": Color("6a6478")}
var grupo: Array[Iso6Companero] = []
var senora: Iso6Companero
var obrero: Iso6Companero
var viejo: Iso6Companero
var vecino: Iso6Companero
var vecina: Iso6Companero
var rubia: Iso6Companero
var _alba := -1.0

func arma(juego: Node) -> void:
	super(juego); _espe(); obrero = _uno("obrero"); viejo = _uno("viejo"); senora = _uno("senora"); grupo = [obrero, _uno("oficinista"), _uno("joven"), viejo, senora, _uno("muchacho")]
	for i in grupo.size(): grupo[i].apura = 1.2 + i * 0.1
	vecino = _uno("padre"); vecina = _uno("madre"); rubia = _uno("rubia")
func llueve() -> float: return 0.0 if va >= 13 else smoothstep(-30.0, 90.0, j.josefa.pos.y) * 0.9
## cual: 0 la puerta del 1224, 10 lo mismo con lo que les dieron, 11 la plaza sabiendo adónde ir, 12 la llegada a la plaza, 13 la salida de la iglesia.
func desde(cual: int) -> Dictionary:
	var M: Iso6Mundo = j.mundo; var ya := cual >= 10; var p: Vector2 = {0: M.lugar2("servicio") + Vector2(0.9, 0), 10: M.lugar2("servicio") + Vector2(2.0, -3.0), 11: M.lugar2("fogon") + Vector2(-2.2, 2.4), 12: Vector2(8.0, -7.6), 13: M.lugar2("costado") + Vector2(0, 2.0)}[cual]
	var g := {"pos": M.saca(p, 0.35), "mira": Vector2(1, 0) if cual in [0, 13] else Vector2(0, -1), "va": 10 if cual == 12 else cual, "hechos": {}, "muertos": {}, "lleva": {"pistola": cual != 13, "con_revolver": cual == 13, "cargada": Iso6Ajustes.BALAS, "balas": Iso6Ajustes.SUELTAS + (Iso6Ajustes.RUBIA if ya else 0), "tambor": Iso6Ajustes.TAMBOR, "balas38": Iso6Ajustes.SUELTAS38, "botiquin": 1 if ya else 0}}
	if ya: g.hechos = {"c6Sale": true, "c6Vecinos": true, "c6Rubia": true, "c6APlaza": true}
	if cual == 12: g.muertos[0] = true; g.hechos.c6Acequia = true
	if cual == 11: g.muertos = {0: true, 1: true}; g.hechos.merge({"c6Acequia": true, "plaza": true, "c6Plaza": true, "van": true})
	return g
func acomoda(donde: int) -> void:
	super(donde); var M: Iso6Mundo = j.mundo; var antes := donde < 13; j.lluvia.cuanta = llueve(); _alba = -1.0; _luz_del_dia(1.0); var F: Vector2 = M.lugar2("fogon")
	for i in grupo.size(): var q: Vector2 = F + FOGON[i]; grupo[i].visible = antes; grupo[i].planta(M.saca(q, 0.3), (F - q).normalized(), "reza" if grupo[i] == senora else "quieto")
	if donde == 11 and _hecho("van"): for i in grupo.size(): if grupo[i] != viejo: grupo[i].visible = false # ya se fueron para la iglesia
	if _hecho("van"): viejo.planta(M.saca(_espera_viejo(), 0.3), Vector2(-0.4, 1))
	for o: Iso6Companero in [vecino, vecina, rubia]: o.visible = antes and (o != rubia or j.con_rubia)
	vecino.planta(M.saca(VECINOS, 0.3), Vector2(0.2, 1)); vecina.planta(M.saca(VECINOS + Vector2(1.1, -0.5), 0.3), Vector2(-0.2, 1)); rubia.planta(M.saca(RUBIA, 0.3), Vector2(0.3, 1))
	if antes: for i in HAY.size(): var h: Array = HAY[i]; if not j._muertos.has(i): _ocupa(j.nuevo(h[0], h[1], "calle", i), HACEN[i])
	_con_espe(); if donde != 0: _con_carteles(donde)
func _ocupa(z: Iso6Poseido, q: Array) -> void:
	match q[0]:
		"vaga":
			var r: Array[Vector2] = []; for p in q[1]: r.append(j.mundo.saca(p, 0.4))
			z.ocupa("vaga", z.pos, r)
		"golpea": z.pos = j.mundo.saca(q[1], 0.35); z.ocupa("golpea", q[2])
		"come": j.un_muerto(q[1]); z.pos = j.mundo.saca(q[1] + Vector2(-0.75, 0.35), 0.3); z.ocupa("come", q[1])
		_: z.ocupa(q[0], q[1])
func con_sigilo() -> bool: return va < 13
func de_dia() -> float: return maxf(0.0, _alba)
## La primera vez que aparece uno que no la vio, cómo se hace.
func _explica(T: Iso6Josefa) -> void:
	if _hecho("sigilo") or va < 10 or not j.poseidos.any(func(z): return z.vivo() and not z.sabe and z.pos.distance_to(T.pos) < 13.0): return
	j._hechos.sigilo = true; j.hud.ayuda(j.como_se_hace(), 10.0)
func _espera_viejo() -> Vector2: return j.mundo.lugar2("placas") + Vector2(-4.2, 1.6)
func _con_carteles(donde: int) -> void: var t: String = {10: "AVENIDA ESPAÑA", 11: "PLAZA SAN MARTÍN", 13: "CALLE NECOCHEA"}.get(donde, ""); if t: j.despues(0.7, func(): if j.parte == "espana": j.hud.cartel(t))
func sale() -> void: super(); j.son.para("lluvia")

func lugares() -> Array:
	var l := []; if va >= 13: return l
	l.append([j.mundo.lugar("servicio") + Vector3(0, 1.0, 0), 1.4, "ENTRAR", func(): j.son.toca("puerta-cerrada", 0.7)])
	if va >= 10: l.append([vecino.position + Vector3(0, 1.0, 0), 1.7, "HABLAR", func(): _habla(vecina, "c6VecinosOtra", Callable(), false)])
	if va == 11: l.append([viejo.position + Vector3(0, 1.0, 0), 1.9, "HABLAR", func(): _habla(viejo, "c6PlazaOtra")]); l.append([j.mundo.lugar("puerta") + Vector3(1.0, 1.0, 0), 3.0, "ENTRAR", _entra])
	if not _hecho("c6Monumento"): l.append([j.mundo.lugar("placas") + Vector3(0, 1.0, 0), 2.4, "MONUMENTO", _el_monumento])
	return l
func _entra() -> void:
	if _despiertos(9.0) > 0: j.hud.cartel("TODAVÍA TE SIGUEN"); return
	_para(); guia = j.mundo.lugar2("puerta") + Vector2(0.9, 0); j.despues(0.9, func(): j.funde(func(): guia = null; j.a_otra_parte(20)))

## De la noche al amanecer, a medida que se camina. A la salida ya es casi de día.
func _luz_del_dia(dt: float) -> void:
	var a: float = 0.6 if va >= 13 else 0.9 * smoothstep(40.0, -145.0, j.josefa.pos.y); var n := a if _alba < 0.0 else move_toward(_alba, a, dt * 0.05); if n == _alba: return
	_alba = n; var h: Dictionary = Iso6Ajustes.NOCHE_LUZ; var M: Iso6Mundo = j.mundo; M.sol.light_color = h.sol.lerp(DE_DIA.sol, n); M.sol.light_energy = lerpf(h.fuerza, 0.82, n); M.ambiente.ambient_light_color = h.sombra.lerp(DE_DIA.sombra, n); M.ambiente.ambient_light_energy = lerpf(h.sombra_fuerza, 0.84, n)
	M.faroles = 1.0 - 0.75 * n; M.final.set_shader_parameter("color_sol", h.aire.lerp(DE_DIA.aire, n)); M.final.set_shader_parameter("color_bruma", h.bruma.lerp(DE_DIA.bruma, n))

func avanza(dt: float) -> void:
	super(dt); if j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso6Josefa = j.josefa; _luz_del_dia(dt); if not quieta() and not j.hud.hablando(): _explica(T)
	j.son.musica("" if va >= 13 else "res://musica/miedo.mp3", 0.3); if llueve() > 0.05: j.son.sigue("lluvia", 0.45 * j.lluvia.cuanta)
	if quieta(): return
	match va:
		0: _en_la_puerta(T, dt)
		10:
			_esperala(); _camino(T)
			if rubia.visible and not _hecho("c6Rubia") and T.pos.distance_to(rubia.pos) < 2.2: _habla(rubia, "c6Rubia", func(): rubia.hace = "quieto"; _da("balas", Iso6Ajustes.RUBIA, "%d BALAS" % Iso6Ajustes.RUBIA); j.guarda(10), true); rubia.hace = "da"; return
			if not _hecho("plaza") and T.pos.x > 9.0 and T.pos.distance_to(j.mundo.lugar2("monumento")) < 47.0 and _despiertos(12.0) == 0: _la_plaza()
			elif T.pos.distance_to(obrero.pos) < 7.0 and _despiertos(9.0) == 0: _el_grupo()
			elif T.pos.y < -114.0 and not _hecho("primero"): j._hechos.primero = true; j.hud.cartel("PRIMERO, LA PLAZA")
		11: _esperala(); _camino(T)
		13:
			if T.pos.x > -23.5: _y_si_llega()
## Al salir del 1224: las palabras de siempre, y los vecinos de la escalera, que les dan lo que tienen.
func _en_la_puerta(T: Iso6Josefa, dt: float) -> void:
	for o: Iso6Companero in [vecino, vecina, rubia]: o.mira = o.mira.slerp((T.pos - o.pos).normalized(), dt * 2.0)
	if not _hecho("c6Sale"):
		if _t > 0.9: j.dice("c6Sale"); j.al_callar(func(): j.hud.ayuda("Palanca izquierda: caminar. Sostené TIRAR: la palanca lleva la mira, y al soltar dispara. Tocá el arma, arriba a la izquierda, para recargar o cambiarla. La lupa acerca la cámara." if j.controles.dedos else "WASD: caminar. SHIFT: correr. Clic derecho: apuntar. Clic: tirar, o golpear si no apunta. ESPACIO: empujar. R: recargar. TAB: cambiar de arma. H: curarse. V o la rueda: acercar la cámara.", 11.0))
		return
	if j.hud.hablando(): return
	if T.pos.distance_to(vecino.pos) < 2.6: _habla(vecino, "c6Vecinos", _les_dieron, true); vecino.hace = "da"
	elif T.pos.y < 70.0 or T.pos.y > 101.0: _les_dieron() # pasó de largo: se lo alcanzan igual
func _les_dieron() -> void:
	va = 10; vecino.hace = "quieto"; j.josefa.botiquin += 1; j.son.toca("agarra", 0.7); j.hud.cartel("BOTIQUÍN Y PILAS · A LA BANDOLERA"); j.guarda(10)
	j.despues(3.0, func(): if va == 10 and not _hecho("c6APlaza"): j.dice("c6APlaza"); j.al_callar(func(): j.hud.cartel("A LA PLAZA SAN MARTÍN · POR ESPAÑA")))
## Lo que pasa por el camino, antes y después de la plaza: el agua, y dónde se guarda.
func _camino(T: Iso6Josefa) -> void:
	if not _hecho("c6Acequia") and T.pos.y < 19.0 and T.pos.y > 4.0 and T.pos.x < 0.0: _no_la_pises(); return
	if T.pos.y < 6.0 and not _hecho("cruzo") and _despiertos(14.0) == 0: j._hechos.cruzo = true; j.guarda(va)
	if va == 11 and T.pos.y < -108.0 and not _hecho("necochea") and _despiertos(12.0) == 0: j._hechos.necochea = true; j.guarda(11)
	elif T.pos.x < -4.0 and T.pos.y < -46.0 and not _hecho("costeo") and _despiertos(12.0) == 0: j._hechos.costeo = true; j.guarda(va)
## La primera vez que entran a la plaza: la cámara va hasta el monumento y vuelve.
func _la_plaza() -> void:
	j._hechos.plaza = true; j.guarda(10); _para(); var m: Vector2 = j.mundo.lugar2("monumento"); var a := Vector3(j.josefa.pos.x, 0.8, j.josefa.pos.y); pasea = [a, Vector3(m.x, 5.2, m.y), 3.4, 0.0]; j.hud.cartel("PLAZA SAN MARTÍN")
	j.despues(6.2, func(): _quieta = false; mira_a = null)
## Los que se juntaron alrededor del fuego: en la basílica están armando un refugio. Se van para allá; el viejo se queda, a esperar al hermano.
func _el_grupo() -> void:
	_escena = true; j._hechos.plaza = true; _se_miran(obrero); obrero.hace = "habla"; j.dice("c6Plaza")
	j.al_callar(func(): obrero.hace = "quieto"; _escena = false; va = 11; j._hechos.van = true; j.guarda(11); j.hud.cartel("A LA BASÍLICA · CRUZANDO NECOCHEA"); _se_van_yendo())
func _se_van_yendo() -> void:
	viejo.anda(j.mundo.saca(_espera_viejo(), 0.3), func(): viejo.mira = Vector2(-0.4, 1).normalized())
	for i in grupo.size(): var c := grupo[i]; if c != viejo: c.hace = "quieto"; j.despues(0.6 + i * 0.7, func(): if va == 11 and c.visible: c.anda(j.mundo.lugar2("puerta") + Vector2(0.6, 0), func(): c.visible = false))
func _el_monumento() -> void:
	_escena = true; var m: Vector2 = j.mundo.lugar2("monumento"); j.josefa.mira = (m - j.josefa.pos).normalized(); espe.mira = (m - espe.pos).normalized(); mira_a = Vector3(m.x, 5.2, m.y); j.dice("c6Monumento"); j.al_callar(func(): _escena = false; mira_a = null)
func _no_la_pises() -> void:
	_escena = true; var a: Vector2 = j.mundo.lugar2("acequia"); espe.sigue = false; espe.mira = (a - espe.pos).normalized(); j.josefa.mira = (espe.pos - j.josefa.pos).normalized(); j.dice("c6Acequia"); j.al_callar(func(): j.despues(0.9, func(): _escena = false; espe.sigue = true; j.guarda(va)))
## No le contesta: le da la mano, y siguen.
func _y_si_llega() -> void:
	_escena = true; espe.sigue = false; espe.mira = (j.josefa.pos - espe.pos).normalized(); j.josefa.mira = -espe.mira; j.dice("c6Afuera")
	j.al_callar(func(): j.despues(1.4, func(): var h := Vector2(1, 0); espe.apura = 1.3; espe.anda(j.mundo.saca(Vector2(12.0, espe.pos.y), 0.3)); guia = j.mundo.saca(Vector2(12.0, j.josefa.pos.y), 0.3); j.josefa.mira = h; j.despues(3.4, func(): j.fin())))
