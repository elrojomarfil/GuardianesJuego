class_name Iso7HistoriaGaribaldi
extends Iso7HistoriaTomero
## C7-06 y C7-07. Salieron del hospital a pie. Clara está herida: van a su paso. Pasando Reta tienen a un perro contra la pared; lo ayudan, le ponen un nombre y se va con ellos. Antes de llegar a San Martín, gruñe.
## Que vayan a pie, que rescaten al perro en ese camino y que el jugador le ponga el nombre es de Cris. Los diálogos y en qué cuadra pasa, propuesta.
## va: 0 caminan, 3 con el perro.

const HAY7 := [["mujer", -72, 3.0], ["poseido", -64, 8.5], ["viejita", -46, 2.0], ["poseido", -39, 8.0], ["gordo", 42, 8.0], ["mujer", 58, 4.0]]
## Qué hace cada uno de HAY7 hasta que oye o ve algo (iso_sigilo/scripts/sigilo.gd, pone_a_hacer).
const TAREAS7 := {0: ["vaga", 6.0], 1: ["golpea"], 2: ["come", -42.5, 5.0], 3: ["come", -42.5, 5.0], 4: ["vaga", -5.0], 5: ["golpea"]}
const PERRO := Vector2(-8.0, 9.4) ## la x por Garibaldi y cuánto corrido hacia la pared
const GRUNE := 24.0
const LLEGAN := 74.0

func desde(_cual: int) -> Dictionary: var g := a_quien_da(20, 24); g.pos = j.mundo.alem(-99.0, 2.0); return g
func acomoda(donde: int) -> void:
	_de_nuevo(donde, Vector2.RIGHT); var M: Iso5Mundo = j.mundo; for i in HAY7.size(): if not j._muertos.has(i): j.nuevo(HAY7[i][0], M.alem(HAY7[i][1], HAY7[i][2]), "", i)
	j.pone_a_hacer(TAREAS7, HAY7)
	if not j._hechos.has("perro"):
		var r: Vector2 = M.saca(M.alem(PERRO.x, PERRO.y), 0.4); j.perro.planta(r, Vector2(0, 1), "rincon"); j._hechos.erase("rodeado")
		for k in RONDA.size(): var a := k * TAU / RONDA.size() + 0.3; var z: Iso5Poseido = j.nuevo(RONDA[k], r + Vector2.from_angle(a) * 2.2, "perro"); z.estado = "acosa"; z.cerco = a; z.mira = -Vector2.from_angle(a); z.terco = 1.0 if k % 2 else 5.0
	if donde == 0: j.despues(0.8, func(): if va == 0 and j.parte == "calle": j.hud.cartel("GARIBALDI Y SAN JUAN"))
func lugares() -> Array:
	if j._hechos.has("diarios"): return []
	return [[j.mundo.lugar("diarios"), 1.8, "REVISAR", func(): j._hechos.diarios = true; _da(8); j.hud.cartel("8 CARTUCHOS")]]
func tesoros() -> Array: return [] if j._hechos.has("diarios") else [{"clave": "diarios", "p": j.mundo.lugar2("diarios"), "como": "mira"}]

func avanza(dt: float) -> void:
	_t += dt; if _lo_ve > 0.0: _lo_ve -= dt; if _lo_ve <= 0.0: mira_a = null
	if j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso5Tomero = j.tomero; var H: Dictionary = j._hechos; var x := T.pos.x; _musica("noche" if _despiertos(12.0) == 0 else "miedo"); if quieta(): return
	if not H.has("primera") and _t > 1.0: H.primera = true; j.hud.ayuda("Palanca izquierda: caminar. Sostené TIRAR para apuntar y soltá para disparar. Clara va herida: no la dejes atrás." if j.controles.dedos else "WASD: caminar. Clic derecho: apuntar. Clic: tirar. R: cambiar de arma. Clara va herida: no la dejes atrás.", 8.0)
	if not H.has("c7Lento") and x > -90.0 and not j.hud.hablando(): j.dice("c7Lento")
	if not H.has("sigilo") and H.has("c7Lento") and not j.hud.hablando() and _t > 9.0 and _despiertos(12.0) == 0: H.sigilo = true; j.hud.ayuda(j.como_se_hace(), 11.0)
	_esperala(dt); if x > -30.0 and not H.has("p1") and _despiertos(12.0) == 0: H.p1 = true; j.guarda(0)
	if not H.has("perro"): _con_el_perro(); if x > 14.0: _tope(); return
	if x > GRUNE and not H.has("grune") and j.perro.modo == "sigue" and _despiertos(10.0) == 0: H.grune = true; _avisa(j.mundo.alem(x + 20.0, 4.0), _salen4)
	if H.has("grune") and not H.has("p2") and x > 34.0 and _despiertos(14.0) == 0 and _t > 6.0: H.p2 = true; j.guarda(3)
	if x > LLEGAN and clara.pos.distance_to(T.pos) < 11.0 and _despiertos(9.0) == 0: _para(); j.funde(func(): j.a_otra_parte(10))
## Los que olió el perro. Si Tomero venía agachado, salen a ver qué hay, sin saber dónde está.
func _salen4() -> void:
	var l := []; for k in 4: var z: Iso5Poseido = j.nuevo(TIPOS[k], j.mundo.alem(j.tomero.pos.x + 17.0 + k * 1.6, k * 2.6 - 1.0), "sale"); z.viene(); l.append(z)
	if j.tomero.agachado: j.salen_a_buscar(l)
## Sin el perro no siguen: Clara no quiere dejarlo.
func _tope() -> void: j.tomero.pos.x = minf(j.tomero.pos.x, 15.0); if _llamo <= 0.0: _llamo = 7.0; j.hud.cartel("CLARA NO QUIERE DEJAR AL PERRO")
func _con_nombre(n: String) -> void:
	super(n); j._hechos.confianza = 0.3
