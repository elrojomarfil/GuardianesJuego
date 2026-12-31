class_name Iso8Camino
extends Iso5Historia
## Día 8, antes de que aclare: Garibaldi de San Martín a San Juan con Clara, camino al Gambarte. Contra tantos drones no se pelea: de sombra en sombra. La calle es la de la vuelta del Cap. 5 (iso_cap5, mapa garibaldi).
## va: 90 caminando; 91 ya pasaron.

const HAY_C := [["poseido", 54, 1.0], ["mujer", 28, -3.0], ["gordo", -14, 5.0], ["viejita", -42, 0.0], ["poseido", -68, 6.0], ["mujer", -84, -2.0]]
## Qué hace cada uno hasta que oye o ve algo (iso_sigilo/scripts/sigilo.gd, pone_a_hacer)
const TAREAS_C := {"c0": ["vaga", 6.0], "c1": ["vaga", -5.0], "c2": ["golpea"], "c3": ["come", -43.0, 1.0], "c4": ["vaga", 6.0], "c5": ["come", -85.0, -2.0]}
const RONDAS_C := [[[62, 2.0], [40, 7.0], [30, 0.0], [52, -4.0]], [[22, 0.0], [0, 6.0], [-12, 0.0], [10, -4.0]], [[-22, 5.0], [-46, 1.0], [-34, -4.0], [-18, 0.0]], [[-52, 0.0], [-78, 6.0], [-88, 0.0], [-64, -4.0]]]
var hora := "alba"
var _drones: Array[Iso8Dron] = []

func arma(juego: Node) -> void:
	j = juego; remate = "OCHO DÍAS"; clara = Iso8Cosas.persona(j, "clara_ropa", amigos); clara.lugar = Vector2(-1.1, 0.5); clara.tope = Iso5Ajustes.CLARA_CORRE + 0.6; clara.imita = true
	for i in RONDAS_C.size(): var d := Iso8Dron.new(); d.arma(j, j.mundo); _drones.append(d)
func entra() -> void: pass
func sale() -> void: super.sale(); for d in _drones: d.termina()
func drones() -> Array: return _drones
func quieta() -> bool: return _quieta
func desde(_cual: int) -> Dictionary: return {"pos": j.mundo.saca(j.mundo.alem(80.0, 8.5), 0.4), "va": 90, "hechos": {"perro": true, "confianza": 0.6}, "muertos": {}, "cartuchos": 18, "balas": 0}
func acomoda(donde: int) -> void:
	va = donde; mira_a = null; pasea = []; guia = null; _quieta = false; _t = 0.0; var M: Iso5Mundo = j.mundo; j.limpia(); j.tomero.botellas = int(j._hechos.get("botella", 0)); Iso8Ajustes.ilumina(M, "alba"); _con_clara(); if not j._hechos.has("nombre"): j._hechos.nombre = "Perro"
	j.perro.planta(M.saca(j.tomero.pos + Vector2(1.2, 1.0), 0.3), Vector2.LEFT, "sigue"); j.rumbo = Vector2.LEFT; j.tomero.mira = Vector2.LEFT
	var hay := {}; for i in HAY_C.size(): var k := "c%d" % i; var h: Array = HAY_C[i]; hay[k] = h; if not j._muertos.has(k): j.nuevo(h[0], M.alem(h[1], h[2]), "", k)
	j.pone_a_hacer(TAREAS_C, hay)
	for i in _drones.size():
		var l: Array[Vector2] = []; for q in RONDAS_C[i]: l.append(M.alem(q[0], q[1]))
		_drones[i].empieza(l)
	j.despues(0.9, func(): if va == 90 and j.parte == "garibaldi" and j.tomero.pos.x > 70.0 and j.titulo <= 0.0: j.hud.cartel("LLEGÁ CON CLARA A SAN JUAN"); j.dice("c8Camino"))
func lugares() -> Array:
	var l := []; for q in tesoros(): if j._hechos.has("cavo" + q.clave): l.append([j.mundo.lugar_en(q.p), 1.7, "REVISAR", _desentierra.bind(q)])
	return l
func tesoros() -> Array: return [] if j._hechos.has("c8Escarba1") else [{"clave": "c8Escarba1", "p": j.mundo.lugar2("escondido"), "como": "escarba", "da": "vida"}]
func avanza(dt: float) -> void:
	_t += dt; if j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso5Tomero = j.tomero; var H: Dictionary = j._hechos; var x := T.pos.x; j.son.musica("res://musica/miedo.mp3", 0.3); for d in _drones: d.avanza(dt)
	if _quieta: return
	var junto := _esperala(dt)
	for d in _drones:
		var l := d.foco.distance_to(T.pos); if l > Iso8Ajustes.DRON_AVISA or d.alerta > 0.0 or j.perro._voz > 0.0: continue
		j.perro._voz = 4.5; j.son.toca("perro-grune", 0.8, j.perro.pos); if not H.has("c8Avisa") and not j.hud.hablando(): j.dice("c8Avisa")
	for q in [44.0, 14.0, -16.0, -48.0]: if x < q and not H.has("k%d" % q) and _despiertos(12.0) == 0 and _drones.all(func(d): return d.alerta <= 0.0): H["k%d" % q] = true; j.guarda(90)
	if x < -8.0 and not H.has("c8Mitad") and Iso8Ajustes.a_cubierto(j.mundo, T.pos, T.agachado) and not j.hud.hablando(): j.dice("c8Mitad")
	if x < -94.0 and junto and T.estado == "libre": va = 91; _para(); j.dice("c8Sigue"); j.al_callar(func(): j.funde(func(): j.sigue_en("gambarte", 0)))
