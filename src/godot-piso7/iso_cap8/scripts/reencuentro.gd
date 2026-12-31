class_name Iso8Reencuentro
extends Iso5Historia
## El campamento, ocho días después: Clara y Espe, la linterna, y la mesa de Hernán. Es la cancha del Cap. 5 (iso_cap5, mapa gambarte), de día. Lugar seguro.
## va: 100 llegan; 101 ya se abrazaron; 102 hablaron con Hernán.

const RONDAS_ := [["enfermera", [Vector2(24.6, -21.2), Vector2(28, -10.6), Vector2(21.4, -16.)]], ["medico", [Vector2(27, -11), Vector2(12.6, -17.4), Vector2(-12.6, -11.2)]], ["pibe", [Vector2(-19.6, -20.4), Vector2(-6., -22.8), Vector2(-26.8, -21.6)]], ["vecina", [Vector2(-31, -23.4), Vector2(-22, -8.), Vector2(-14, -5.6)]], ["portero", [Vector2(-42, -21), Vector2(-34, -7)]], ["obrero", [Vector2(34, -22.6), Vector2(42, -8.), Vector2(30, -9.4)]]]
const QUIETOS_ := [["senior", Vector2(9.4, -8.86), Vector2(-1, 0.4), "sentado"], ["seniora", Vector2(6.6, -7.8), Vector2(1, 0.1), "sentado"], ["oficinista", Vector2(-9., -10.6), Vector2(-1, 0.6), "habla"], ["senora", Vector2(-10., -10.1), Vector2(1, -0.6), "quieto"]]
const MESA := Vector2(20.0, -9.0)
var espe: Iso5Companero
var hernan: Iso5Companero
var voluntaria: Iso5Companero
var chofer: Iso5Companero
var soldado: Iso5Companero
var gente: Array = []
var mesa: Node3D
var dibujo: Node3D
var linterna: Node3D

func arma(juego: Node) -> void:
	j = juego; remate = "OCHO DÍAS"; clara = Iso8Cosas.persona(j, "clara_ropa", amigos); clara.lugar = Vector2(-1.1, 0.5); espe = Iso8Cosas.persona(j, "espe", amigos); hernan = Iso8Cosas.persona(j, "hernan", amigos)
	voluntaria = Iso8Cosas.persona(j, "voluntaria", amigos); chofer = Iso8Cosas.persona(j, "chofer", amigos); soldado = Iso8Cosas.persona(j, "soldado", amigos)
	for q in RONDAS_: gente.append({"c": Iso8Cosas.persona(j, q[0], amigos), "l": q[1], "i": 0, "espera": randf() * 5.0})
	for q in QUIETOS_: var c := Iso8Cosas.persona(j, q[0], amigos); c.planta(q[1], q[2], q[3]); gente.append({"c": c, "l": []})
	var M: Iso5Mundo = j.mundo; mesa = Iso8Cosas.trae(M, "mapa"); dibujo = Iso8Cosas.trae(M, "dibujo"); for o in [mesa, dibujo]: o.position = Vector3(MESA.x, 0.17, MESA.y); o.rotation.y = 0.35
	linterna = Iso8Cosas.trae(M, "linterna"); M._suma({"c": MESA, "m": Vector2(1.25, 0.65), "r": 0.0, "x": Vector2(cos(0.35), -sin(0.35)), "y": Vector2(sin(0.35), cos(0.35)), "alto": 0.8, "tipo": ""}); M._suma({"c": MESA + _g(0, -1.3), "m": Vector2(1.25, 0.12), "r": 0.0, "x": Vector2(cos(0.35), -sin(0.35)), "y": Vector2(sin(0.35), cos(0.35)), "alto": 2.0, "tipo": ""}); M._caminos()
	for n in ["dormido", "armazon", "rollo", "camilla"]: M.objetos[n].visible = false
	for n in ["lona", "paciente"]: M.objetos[n].visible = true
func _g(a: float, b: float) -> Vector2: return Vector2(cos(0.35), -sin(0.35)) * a + Vector2(sin(0.35), cos(0.35)) * b
func entra() -> void: for g in gente: g.c.visible = true
func segura() -> bool: return true
func sin_fal() -> bool: return true
func quieta() -> bool: return _quieta
func desde(_cual: int) -> Dictionary: return {"pos": Vector2(-39.0, -14.5), "va": 100, "hechos": {"perro": true, "confianza": 0.7}, "muertos": {}, "cartuchos": 14, "balas": 0}
func acomoda(donde: int) -> void:
	va = donde; mira_a = null; pasea = []; guia = null; _quieta = false; _t = 0.0; var M: Iso5Mundo = j.mundo; var T: Iso5Tomero = j.tomero; M.tarde = 0.6; Iso8Ajustes.ilumina(M, "dia"); if not j._hechos.has("nombre"): j._hechos.nombre = "Perro"
	for o in [espe, hernan, voluntaria, chofer, soldado]: o.visible = true
	_con_clara(); espe.planta(M.lugar2("fuego") + Vector2(-1.9, 1.5), Vector2(1, -0.8), "sentada"); hernan.planta(MESA + _g(0.3, -0.95), _g(0, 1)); voluntaria.planta(MESA + _g(1.7, -0.3), _g(-1, 0.2)); soldado.planta(MESA + _g(1.9, 1.1), _g(-1, -0.4)); chofer.planta(Vector2(-31.6, -16.4), Vector2(-1, 0.2))
	for g in gente: if g.l: g.c.planta(M.saca(g.l[0], 0.3), Vector2.RIGHT)
	linterna.visible = false; dibujo.visible = donde == 102; j.perro.planta(M.saca(T.pos + Vector2(-1.2, 1.0), 0.3), Vector2.RIGHT, "sigue")
	if donde >= 101: clara.sigue = false; clara.planta(M.lugar2("fuego") + Vector2(-2.9, 2.0), Vector2(1, -0.3), "sentado"); espe.planta(M.lugar2("fuego") + Vector2(-2.2, 2.5), Vector2(0.4, -1), "sentada")
	else: j.despues(0.8, func(): if va == 100 and j.parte == "gambarte" and j.titulo <= 0.0: j.hud.cartel("CAMPAMENTO GAMBARTE"))
func lugares() -> Array:
	var l := []; if _quieta or j.hud.hablando(): return l
	if va == 101: l.append([hernan.position + Vector3(0, 1.7, 0), 2.6, "HABLAR", _el_plan])
	if va >= 101 and not j._hechos.has("c8Voluntaria"): l.append([voluntaria.position + Vector3(0, 1.7, 0), 1.6, "HABLAR", func(): _mira(voluntaria); j.dice("c8Voluntaria")])
	if not j._hechos.has("c8Chofer") and j._hechos.has("c8Entran"): l.append([chofer.position + Vector3(0, 1.7, 0), 1.7, "HABLAR", func(): _mira(chofer); j.dice("c8Chofer")])
	return l
func tesoros() -> Array: return []
func _mira(c: Iso5Companero) -> void: c.mira = (j.tomero.pos - c.pos).normalized(); j.tomero.mira = -c.mira
func _rondan(dt: float) -> void:
	for g in gente:
		if g.l.is_empty() or g.c._va != null: continue
		g.espera -= dt; if g.espera <= 0.0: g.i = (g.i + 1) % g.l.size(); g.espera = randf_range(3.0, 8.0); g.c.apura = 1.15; g.c.anda(j.mundo.saca(g.l[g.i], 0.3))
func avanza(dt: float) -> void:
	_t += dt; _rondan(dt); j.son.musica("res://musica/encuentro.mp3" if _junto else "res://musica/gambarte.mp3", 0.32); if _junto and va == 100: _se_juntan(dt)
	if _quieta or j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso5Tomero = j.tomero; var H: Dictionary = j._hechos
	if va == 100 and not H.has("c8Entran") and T.pos.distance_to(chofer.pos) < 4.2: _para(); _mira(chofer); clara.mira = (chofer.pos - clara.pos).normalized(); j.dice("c8Entran"); j.al_callar(func(): _quieta = false; j.hud.cartel("BUSCÁ EL FOGÓN"))
	if va == 100 and T.pos.distance_to(espe.pos) < 11.0: _la_ve()

# ---------- el abrazo ----------
var _junto := false
var _abrazo := 0.0
## Espe levanta la cabeza. No dice nada: corre.
func _la_ve() -> void:
	j._hechos.c8Entran = true; _para(); clara.sigue = false; mira_a = espe.position + Vector3(0, 0.7, 0); espe.planta(espe.pos, (clara.pos - espe.pos).normalized(), "quieto"); _abrazo = 0.0; set_meta("cerca", 1)
	j.despues(1.3, func(): _junto = true; espe.tope = 9.0; clara.tope = 9.0; espe.apura = 3.3; clara.apura = 2.7)
func _se_juntan(dt: float) -> void:
	if _abrazo > 0.0: _abrazo += dt; return
	mira_a = (espe.position + clara.position) / 2.0 + Vector3(0, 0.7, 0); var d := clara.pos - espe.pos
	if d.length() > 0.62: espe.anda(clara.pos); clara.anda(espe.pos); return
	_abrazo = 0.01; set_meta("cerca", 2); var n := d.normalized(); var c := (clara.pos + espe.pos) / 2.0
	espe.planta(c - n * 0.2, n, "abraza"); clara.planta(c + n * 0.24, -n, "abraza"); j.tomero.mira = (c - j.tomero.pos).normalized(); j.son.toca("solloza", 0.35)
	j.despues(3.4, func(): j.dice("c8Abrazo"); j.al_callar(func(): j.despues(1.2, func(): j.dice("c8Plato"); j.al_callar(_la_linterna))))
func _la_linterna() -> void:
	j.funde(func():
		var M: Iso5Mundo = j.mundo; clara.planta(M.lugar2("fuego") + Vector2(-2.9, 2.0), Vector2(1, -0.3), "sentado"); espe.planta(M.saca(M.lugar2("fuego") + Vector2(-3.2, 3.6), 0.3), Vector2(-0.6, 1), "quieto"); var T: Iso5Tomero = j.tomero; T.pos = M.saca(espe.pos + Vector2(-0.7, 1.1), 0.3); T.mira = (espe.pos - T.pos).normalized(); espe.mira = -T.mira
		mira_a = espe.position + Vector3(0, 0.6, 0); mira_a = Vector3(espe.pos.x, 0.8, espe.pos.y); linterna.visible = true; var p := espe.pos + espe.mira * 0.36; linterna.position = Vector3(p.x, 0.85, p.y); linterna.rotation.y = atan2(-espe.mira.y, espe.mira.x) + 1.2; linterna.scale = Vector3.ONE * 1.5; j.perro.planta(M.saca(T.pos + Vector2(-1.5, 0.4), 0.3), (espe.pos - T.pos).normalized(), "sentado"); j.perro.a("sentado", j.perro.pos)
		j.despues(1.0, func(): j.dice("c8Linterna"); j.al_callar(func(): j.despues(1.6, func(): va = 101; _junto = false; _quieta = false; mira_a = null; linterna.visible = false; j.perro.modo = "sigue"; espe.planta(M.lugar2("fuego") + Vector2(-2.2, 2.5), Vector2(0.4, -1), "sentada"); j.guarda(101); j.hud.cartel("HABLÁ CON EL DEL MAPA")))))

# ---------- el plan ----------
func _el_plan() -> void:
	_para(); set_meta("cerca", 1); _mira(hernan); mira_a = Vector3(MESA.x, 0.9, MESA.y); hernan.hace = "habla"; j.dice("c8Hernan")
	j.al_callar(func(): j.funde(func():
		hernan.hace = "quieto"; espe.planta(MESA + _g(1.0, 1.0), _g(-0.4, -1), "quieto"); j.tomero.pos = MESA + _g(-0.6, 1.6); j.tomero.mira = _g(0.2, -1); clara.planta(MESA + _g(2.0, 1.9), _g(-0.5, -1), "quieto"); hernan.mira = _g(0.4, 1).normalized(); soldado.visible = false
		j.despues(1.0, func(): j.dice("c8Sol"); j.al_callar(func():
			var p := MESA + _g(0.55, -1.0); hernan.planta(p, _g(0, -1), "da"); j.despues(1.4, func(): dibujo.visible = true; j.son.toca("papel", 0.8); hernan.hace = "quieto"; va = 102; j.guarda(102); mira_a = Vector3(MESA.x, 1.3, MESA.y) + Vector3(_g(0.5, -1.2).x, 0, _g(0.5, -1.2).y); j.despues(3.6, func(): j.fin()))))))
