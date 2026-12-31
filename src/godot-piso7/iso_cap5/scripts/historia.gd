class_name Iso5Historia
extends Node
## Lo que pasa, de la camioneta chocada a la puerta del hospital. Los diálogos son los del capítulo (datos/dialogos.json).

var j: Node
var va := 0 ## 0 a 2: las cuadras; 3: el perro ya va con él; 4: pasó la esquina de Salta; 5: el portón; 6: adentro; 30: sale con Clara y se despide de los voluntarios (el final); 35: la vuelta a pie hasta Salta, guardada
var amigos: Array[Iso5Companero] = []
var portero: Iso5Companero
var mira_a: Variant = null
var guia: Variant = null ## camina solo hasta ahí
var _quieta := false
var _lo_ve := 0.0 ## la cámara está mirando al perro: Tomero espera, pero ellos se siguen moviendo
var _t := 0.0
var clara: Iso5Companero ## a la vuelta
var despedida: Iso5Despedida ## el final del capítulo
var remate := "HOSPITAL CENTRAL" ## lo que dice al final
var _llamo := 0.0

const QUIENES := [["chofer", Vector2(-1.5, -1.5)], ["voluntaria", Vector2(-1.7, 1.4)], ["pibe", Vector2(-2.9, 0.3)], ["soldado", Vector2(-3.2, -1.9)]]
## Los que ya están en la calle: tipo, x de Alem, cuánto corrido del medio (al norte, positivo), grupo.
const HAY := [["poseido", -126, 1.0, ""], ["viejita", -118, -3.0, ""],
	["mujer", -101, 9.5, ""], ["poseido", -84, 3.0, ""], ["poseido", -80, 11.0, ""],
	["poseido", -46, 9.0, ""], ["mujer", -42, 4.0, ""], ["gordo", -10, 8.5, ""], ["mujer", -5, 11.5, ""], ["poseido", -1, 5.0, ""],
	["viejita", 18, 4.0, ""], ["poseido", 23, 9.0, ""], ["mujer", 34, 11.0, ""], ["poseido", 38, 9.0, ""], ["poseido", 44, 3.5, ""], ["gordo", 47, 11.0, ""], ["viejita", 52, 9.5, ""], ["mujer", 56, 5.0, ""],
	["gordo", 108, 8.5, ""], ["poseido", 112, 3.0, ""], ["mujer", 118, 10.0, ""],
	["poseido", 172, 9.0, "reja"], ["mujer", 184, 4.0, "reja"], ["poseido", 204, 9.0, "reja"], ["gordo", 226, 6.0, "reja"], ["mujer", 246, 9.0, "reja"], ["viejita", 254, 2.0, "reja"]]
## Los que hay a la vuelta, del hospital a Salta.
const HAY_VUELTA := [["mujer", 262, 3.0], ["poseido", 244, 8.0], ["viejita", 226, 0.0], ["poseido", 208, 6.0], ["gordo", 196, 9.0], ["mujer", 176, 2.0], ["poseido", 168, 8.0]]
## Los que aparecen al pasar una x: de dónde salen. "galeria" es esa puerta; un número, tantos metros más adelante o más atrás.
const SALEN := [["galeria", -73, [["poseido", "galeria"], ["mujer", "galeria"], ["poseido", "galeria"], ["poseido", -17]]],
	["mercado", -8, [["poseido", -17], ["mujer", -18]]], ["plaza", 40, [["poseido", -17], ["poseido", 18]]], ["farmacia", 106, [["poseido", -17], ["mujer", 18]]]]

## Los que tienen rodeado al perro, dando toda la vuelta. La mitad larga al perro con el primer tiro; los otros, cuando Tomero se acerca o sigue tirando.
const RONDA := ["poseido", "mujer", "poseido", "viejita", "poseido", "mujer"]
## Lo que encuentra solo el perro: diálogo, x de Alem, cuánto corrido, qué da.
const ESCONDIDOS := [["c5Escarba", 105.5, 13.0, "cartuchos"], ["c5Chapita", 122.5, 9.8, ""], ["c5EscarbaVenda", 236.0, 11.0, "vida"]]

func arma(juego: Node) -> void:
	j = juego
	for q in QUIENES: var c := Iso5Companero.new(); j.vp.add_child(c); c.pone(j, q[0], Vector2(-179, 40), Vector2.RIGHT, q[1]); amigos.append(c)
	portero = Iso5Companero.new(); j.vp.add_child(portero); var p: Vector2 = j.mundo.lugar2("porton"); portero.pone(j, "portero", j.mundo.saca(p + Vector2(1.3, -1.6), 0.3), Vector2(-0.4, 1)); amigos.append(portero)
	clara = _clara()
func _clara() -> Iso5Companero: var c := Iso5Companero.new(); j.vp.add_child(c); c.pone(j, "clara", j.tomero.pos, Vector2.RIGHT, Vector2(-1.3, 0.5)); c.tope = Iso5Ajustes.CLARA_CORRE; c.vida = Iso5Ajustes.CLARA_VIDAS; c.visible = false; amigos.append(c); return c
## A quién hay que cuidar: el dibujo muestra su vida.
func a_cuidar() -> Iso5Companero: return clara if clara and clara.sigue and clara.visible else null
func llueve() -> float: return 0.0
## Un lugar donde no hay ninguno: las armas no se usan y esos botones no están.
func segura() -> bool: return false
func sin_fal() -> bool: return false
## Una cámara propia, para una escena: dónde está y para dónde mira. Nada, si es la de siempre.
func vuelo() -> Variant: return null
func saltea() -> bool: return false
## Si maneja la camioneta: la palanca y TIRAR son de ella, la cámara se abre y no están ni los corazones ni los demás botones.
func maneja() -> bool: return false
func tira() -> void: pass
## Si la cámara va más abierta.
func ancha() -> bool: return asalto != null and _chocando and asalto.ancha()
var asalto: Iso5Asalto ## el choque con el que empieza
var _chocando := false
func _con_clara() -> void: clara.visible = true; clara.sigue = true; clara.minimo = 0; clara.vida = Iso5Ajustes.CLARA_VIDAS; clara.planta(j.mundo.saca(j.tomero.pos + Vector2(1.0, 0.7), 0.3))
## Si se adelanta mucho, ella lo llama.
func _esperala(dt: float) -> bool:
	_llamo -= dt; var lejos: bool = clara.pos.distance_to(j.tomero.pos) > 15.0; if lejos and _llamo <= 0.0: _llamo = 9.0; j.hud.cartel("ESPERÁ A CLARA")
	return not lejos
## Al llegar a este lugar y al irse: los suyos aparecen y desaparecen.
func entra() -> void: for o in amigos: o.visible = true
func sale() -> void: for o in amigos: o.visible = false
## Lo que adentro cambia la luz: luces propias, cuánto se ve sin ninguna, cuánto se cierran los bordes y quiénes hacen sombra.
func luces() -> Array: return []
func noche() -> float: return 0.6
func miedo() -> float: return 0.0
func sombras() -> Array: return []
func desde(cual: int) -> Dictionary:
	if cual == 6: return {"pos": Vector2(-177.0, 40.4), "va": 0, "hechos": {}, "muertos": {}, "cartuchos": Iso5Ajustes.CARTUCHOS, "balas": Iso5Ajustes.BALAS_FAL}
	var g := {"pos": [Vector2(-177.0, 40.4), Vector2(-109, 13.0), j.mundo.alem(65, 9.0), j.mundo.alem(131, 9.5), j.mundo.alem(280, 8.0), j.mundo.lugar2("puerta_hospital") + Vector2(0, 1.2)][mini(cual, 5)], "va": {5: 30, 7: 35}.get(cual, cual), "hechos": {"choque": true}, "muertos": {}, "cartuchos": Iso5Ajustes.CARTUCHOS, "balas": Iso5Ajustes.BALAS_FAL}; var x: float = g.pos.x - 6.0
	if cual > 0: g.hechos = {"choque": true, "c5Choque": true, "primera": true}; for i in HAY.size(): if HAY[i][1] < x + 14.0: g.muertos[i] = true
	if cual > 0: for s in SALEN: if s[1] < x + 6.0: g.hechos[s[0]] = true
	if cual >= 3: g.hechos.perro = true; for q in ["c5Perro", "rodeado", "vioc5Escarba"]: g.hechos[q] = true
	if cual >= 5: g.cartuchos = 20; g.balas = 24; for i in HAY.size(): g.muertos[i] = true
	return g
func acomoda(donde: int) -> void:
	va = donde; mira_a = null; pasea = []; guia = null; _quieta = false; _lo_ve = 0.0; _t = 0.0
	clara.sigue = false; clara.visible = false; for i in 4: amigos[i].visible = donde < 30
	if despedida: despedida.guarda()
	if donde >= 30: _sale_con_clara(); return
	for i in HAY.size(): if not j._muertos.has(i): var h: Array = HAY[i]; j.nuevo(h[0], j.mundo.alem(h[1], h[2]), h[3], i)
	var r: Vector2 = j.mundo.lugar2("rincon")
	if j._hechos.has("perro"): j.perro.planta(j.mundo.saca(j.tomero.pos + Vector2(-1.2, 1.0), 0.3), Vector2.RIGHT, "sigue")
	else:
		j.perro.planta(r, Vector2(0, 1), "rincon")
		for k in RONDA.size(): var a_ := k * TAU / RONDA.size() + 0.3; var z: Iso5Poseido = j.nuevo(RONDA[k], r + Vector2.from_angle(a_) * 2.2, "perro"); z.estado = "acosa"; z.cerco = a_; z.mira = -Vector2.from_angle(a_); z.terco = 1.0 if k % 2 else 5.0
	for i in 4: var c := amigos[i]; c.sigue = true; c.planta(j.mundo.saca(j.tomero.pos + Vector2(c.lugar.x, c.lugar.y), 0.35), Vector2.RIGHT)
	if donde == 4: for i in 4: amigos[i].planta(j.mundo.alem(135.0 - i * 1.3, 4.0 + i)); amigos[i].hasta = j.mundo.alem(134, 6.0)
	portero.planta(j.mundo.saca(j.mundo.lugar2("porton") + Vector2(0.7, 1.9), 0.3), Vector2(-0.4, 1))
	if not asalto: asalto = Iso5Asalto.new(self)
	_chocando = donde == 0 and not j._hechos.has("choque"); if _chocando: _quieta = true; asalto.arranca(); mira_a = asalto.mira(); j._mide_pantalla()
	else: asalto.ya_paso()
## Mientras vienen en la camioneta: después, a pie y como siempre.
func _chocan(dt: float) -> void:
	j.son.musica("", 0.0); asalto.paso(dt); mira_a = asalto.mira(); if not asalto.termino(): return
	_chocando = false; _quieta = false; guia = null; mira_a = null; _t = 0.0; j._hechos.choque = true; j.guarda(0); j._mide_pantalla(); for i in 4: amigos[i].sigue = true; amigos[i].apura = 1.1
func quieta() -> bool: return _quieta or _lo_ve > 0.0 or j.hud.nombra.is_valid()
func _despiertos(r: float) -> int: return j.poseidos.filter(func(z): return z.vivo() and not z.manso() and z.pos.distance_to(j.tomero.pos) < r).size()

func lugares() -> Array:
	var l := []; var M: Iso5Mundo = j.mundo; var H: Dictionary = j._hechos
	if not H.has("c5RelojCartuchos"): l.append([M.lugar("mostrador"), 1.7, "REVISAR", func(): j.dice("c5RelojCartuchos"); _da(8)])
	if not H.has("c5RelojAnda"): l.append([M.lugar("reloj"), 1.9, "MIRAR", func(): j.son.toca("tictac", 0.8); j.dice("c5RelojAnda")])
	if not H.has("c5Alfajores"): l.append([M.lugar("kiosco"), 1.9, "REVISAR", func(): j.dice("c5Alfajores"); j.son.toca("papel", 0.7); j.tomero.vida = mini(Iso5Ajustes.VIDAS, j.tomero.vida + 2)])
	if not H.has("c5Diario"): l.append([M.lugar("diario"), 1.5, "MIRAR", func(): j.son.toca("papel", 0.7); j.dice("c5Diario")])
	for q in tesoros(): if q.como == "escarba" and H.has("cavo" + q.clave): l.append([M.lugar_en(q.p), 1.7, "REVISAR", _desentierra.bind(q)])
	return l
## Lo que el perro puede mostrar: lo que hay a la vista y todavía no se agarró, y lo escondido.
func tesoros() -> Array:
	var l := []; var H: Dictionary = j._hechos
	for q in [["c5RelojCartuchos", "mostrador"], ["c5Alfajores", "kiosco"], ["c5Diario", "diario"]]: if not H.has(q[0]): l.append({"clave": q[0], "p": j.mundo.lugar2(q[1]), "como": "mira"})
	for q in ESCONDIDOS: if not H.has(q[0]): l.append({"clave": q[0], "p": j.mundo.alem(q[1], q[2]), "como": "escarba", "da": q[3]})
	return l
func _desentierra(q: Dictionary) -> void:
	j.dice(q.clave); j.perro.confia(0.05); j.perro.modo = "sigue"
	match q.da:
		"cartuchos": _da(6)
		"vida": j.tomero.vida = mini(Iso5Ajustes.VIDAS, j.tomero.vida + 3); j.son.toca("papel", 0.7)
		_: j.son.toca("casquillo", 0.4)
func _da(n: int) -> void: j.tomero.cartuchos += n; j.son.toca("casquillo", 0.7)

func _salen(s: Array) -> void:
	for q in s[2]:
		var p: Vector2 = j.mundo.lugar2("galeria") + Vector2(randf_range(-1.2, 1.2), randf_range(0.2, 1.4)) if q[1] is String else j.mundo.alem(j.tomero.pos.x + q[1], randf_range(0, 9))
		j.nuevo(q[0], p, "sale").viene()

func avanza(dt: float) -> void:
	_t += dt; _pasea(dt); if _lo_ve > 0.0: _lo_ve -= dt; if _lo_ve <= 0.0: mira_a = null
	if _chocando: _chocan(dt); return
	var T: Iso5Tomero = j.tomero; var H: Dictionary = j._hechos; if j._muerto > 0.0 or j.acaba > 0.0: return
	if va == 0 and asalto: asalto.humea(dt)
	j.son.musica("res://musica/horda.mp3" if va == 4 else "res://musica/miedo.mp3", 0.32) # una sola por cuadro: pedir las dos las arrancaba de nuevo todo el tiempo
	if va >= 30: _la_vuelta(dt, T, H); return
	if va == 0 and not H.has("c5Choque") and _t > 0.9: j.dice("c5Choque"); j.al_callar(func(): j.hud.ayuda("Palanca izquierda: caminar. Sostené TIRAR: la palanca lleva la mira, y al soltar dispara. Tocá el arma, arriba a la izquierda, para cambiarla. La lupa acerca la cámara. El hospital queda por Alem, para la derecha." if j.controles.dedos else "WASD: caminar. SHIFT: correr. Clic derecho: apuntar. Clic: tirar, o golpear si no apunta. ESPACIO: empujar. R: cambiar de arma. V o la rueda: acercar la cámara. El hospital queda por Alem, para la derecha.", 12.0))
	if va == 0 and T.pos.x > -110.0: va = 1; j.guarda(1)
	for s in SALEN:
		if H.has(s[0]) or T.pos.x < s[1] or T.pos.x > s[1] + 25.0: continue
		H[s[0]] = true; _salen(s); if s[0] == "galeria": j.son.toca("vidrio", 0.9, j.mundo.lugar2("galeria"))
	for x in [-30.0, 24.0]: if va == 1 and T.pos.x > x and not H.has("g%d" % x) and _despiertos(12.0) == 0: H["g%d" % x] = true; j.guarda(1)
	if va < 2 and T.pos.x > 60.0: va = 2; j.guarda(2)
	if va == 2 and not H.has("perro"): _con_el_perro()
	if H.has("perro") and va in [3, 4] and j.perro.modo == "sigue" and not quieta() and _despiertos(9.0) == 0: j.perro.descubre(12.0, true) # lo escondido lo encuentra solo, una vez
	if va in [2, 3] and H.has("perro") and T.pos.x > 139.0 and not _quieta: _esquina()
	if va == 4 and not _quieta: # llega a la reja, solo o con zombies atrás; o ya se metió corriendo
		var p: Vector2 = j.mundo.lugar2("porton"); if T.pos.distance_to(p) < 5.0 or (T.pos.y < p.y and absf(T.pos.x - p.x) < 34.0 and not j.mundo.corta(T.pos, p, 1.0) < 0.9): _porton()

	if va == 6 and not _quieta and T.pos.distance_to(j.mundo.lugar2("puerta_hospital")) < 2.0: _entra()

func _con_el_perro() -> void:
	var paso: bool = j.tomero.pos.x > 104.0 # siguió de largo: lo corren a él, y el perro se suelta
	var d: float = j.tomero.pos.distance_to(j.perro.pos)
	if not j._hechos.has("rodeado") and d < 15.0 and not j.hud.hablando() and not j.tomero.estado in ["agarrado", "muerto"] and j.mundo.corta(j.tomero.pos, j.perro.pos, 2.0) > 0.9 and not j.poseidos.any(func(z): return z.vivo() and not z.estado in ["quieto", "acosa"] and z.pos.distance_to(j.tomero.pos) < 10.0):
		j._hechos.rodeado = true; _lo_ve = 2.4; mira_a = j.perro.position + Vector3(0, 0.6, 0); j.son.toca("perro-torea", 1.0, j.perro.pos); j.hud.cartel("LO TIENEN RODEADO")
	if j.poseidos.any(func(z): return z.grupo == "perro" and z.vivo()):
		if paso: for z in j.poseidos: if z.grupo == "perro" and z.estado == "acosa": z.viene()
		return
	if j.perro.modo in ["rincon", "defiende"] and _despiertos(8.0) == 0 and (paso or j.tomero.pos.distance_to(j.perro.pos) < 13.0): j.perro.a("viene", Vector2.ZERO); _t = 0.0
	elif j.perro.modo == "viene" and not _quieta and (j.perro.pos.distance_to(j.tomero.pos) < 1.7 or _t > 7.0):
		_para(); if j.perro.pos.distance_to(j.tomero.pos) > 4.0: j.perro.planta(j.mundo.saca(j.tomero.pos + Vector2(1.4, 0.6), 0.3), Vector2.LEFT, "sentado")
		j.perro.a("sentado", j.perro.pos); j.tomero.mira = (j.perro.pos - j.tomero.pos).normalized(); j.dice("c5Perro")
		j.al_callar(func(): j.perro.acaricia(func(): j.perro.a("sentado", j.perro.pos); j.hud.nombrar(_con_nombre)))
func _con_nombre(n: String) -> void:
	j._hechos.nombre = n; _quieta = false; va = 3; j._hechos.perro = true; j.perro.modo = "sigue"; j.son.toca("perro-ladra", 0.9); j.hud.cartel("%s VA CON VOS" % n.to_upper()); j.guarda(3)
	j.hud.ayuda("%s: pedile que ataque, que busque, o hacele un mimo. Cambia según lo que pase." % ("El botón nuevo es para " + n if j.controles.dedos else "LB es para " + n if j.controles.palanca else "La F es para " + n), 9.0)

## La cámara se aleja y recorre el hospital, de un punto a otro.
var pasea: Array = [] ## desde, hasta, cuánto tarda, cuánto lleva
func _lejos(p: Vector3, q: Vector3, dura: float) -> void: j.lejos = true; mira_a = p; pasea = [p, q, dura, 0.0]
func _cerca() -> void: j.lejos = false; mira_a = null; pasea = []
func _pasea(dt: float) -> void: if pasea: pasea[3] += dt; mira_a = pasea[0].lerp(pasea[1], smoothstep(0.0, 1.0, pasea[3] / pasea[2])); if pasea[3] > pasea[2] + 0.6: pasea = []
func _esquina() -> void:
	_para()
	j.funde(func():
		_lejos(Vector3(290, 2, -22), Vector3(299, 11, -57), 4.6); j.despues(5.6, func(): j.funde(func():
			_cerca(); _quieta = false; va = 4; var T: Iso5Tomero = j.tomero
			for i in 4: var c := amigos[i]; c.planta(j.mundo.saca(T.pos + [Vector2(-3, -1.5), Vector2(-3, 1.5), Vector2(-4.4, 0), Vector2(-2, 3.2)][i], 0.35), Vector2(-1, 0.1)); c.hasta = j.mundo.alem(T.pos.x - 5.0, 6.0)
			j.guarda(3); j.dice("c5Sigan"); for k in 6: j.nuevo(["poseido", "mujer", "gordo", "poseido", "viejita", "poseido"][k], j.mundo.alem(T.pos.x - 17.0 - k * 1.3, 2.0 + (k * 37 % 9)), "horda").viene())))
func _porton() -> void:
	va = 5; _para(); var lio: bool = _despiertos(14.0) > 0 or j.tomero.pos.y < j.mundo.lugar2("porton").y
	if not lio: _portero(); return
	j.funde(func(): # los que lo corrían quedan atrás
		for z in j.poseidos.duplicate(): if z.vivo() and z.pos.distance_to(j.tomero.pos) < 30.0: j.poseidos.erase(z); z.queue_free()
		var q: Vector2 = j.mundo.lugar2("porton"); j.tomero.pos = j.mundo.saca(q + Vector2(-1.6, 3.0), 0.3); j.perro.planta(j.mundo.saca(q + Vector2(-2.6, 2.2), 0.3), Vector2.RIGHT, "sigue"); _portero())
## Una escena: nadie lo tiene agarrado ni lo corre mientras hablan.
func _para() -> void: _quieta = true; j.tomero.suelto()
func _portero() -> void:
	j.tomero.mira = (portero.pos - j.tomero.pos).normalized(); portero.mira = -j.tomero.mira; j.dice("c5Portero"); var p: Vector2 = j.mundo.lugar2("porton")
	j.al_callar(func():
		j.perro.a("sentado", p + Vector2(-2.6, 1.6)); j.dice("c5Quedate")
		j.al_callar(func():
				for z in j.poseidos: z.queue_free()
				j.poseidos.clear(); va = 6; _quieta = false; j.guarda(4); j.hud.ayuda("Subí por la rampa hasta la puerta.", 7.0)))
## Sale con Clara y el perro lo está esperando donde lo dejó. Ahí se despide de los voluntarios (despedida.gd). La vuelta de antes (35) va por Alem hasta Salta.
func _sale_con_clara() -> void:
	var p: Vector2 = j.mundo.lugar2("porton"); for i in 4: amigos[i].sigue = false
	portero.planta(j.mundo.saca(p + Vector2(0.7, 1.9), 0.3), Vector2(-0.4, 1)); j.perro.planta(j.mundo.saca(p + Vector2(-2.6, 1.6), 0.3), Vector2(0, -1), "sentado"); j.perro.a("sentado", j.perro.pos); _con_clara()
	if va == 35: for i in HAY_VUELTA.size(): var k := "v%d" % i; var h: Array = HAY_VUELTA[i]; if not j._muertos.has(k): j.nuevo(h[0], j.mundo.alem(h[1], h[2]), "vuelta", k)
	if j._hechos.has("c5Volvio"): j.perro.planta(j.mundo.saca(j.tomero.pos + Vector2(-1.2, 1.0), 0.3), Vector2.LEFT, "sigue")
	if va == 35: j.despues(0.8, func(): if va == 35: j.hud.cartel("LLEVÁ A CLARA HASTA SU CASA")); return
	if not despedida: despedida = Iso5Despedida.new(self)
	despedida.arranca(); j.despues(0.8, func(): if va == 30: j.hud.cartel("SALÍ CON CLARA POR EL PORTÓN"))
func _la_vuelta(dt: float, T: Iso5Tomero, H: Dictionary) -> void:
	if va == 30: despedida.avanza(dt)
	if _quieta: return
	if not H.has("c5Volvio") and T.pos.distance_to(j.perro.pos) < 5.0:
		H.c5Volvio = true; j.son.toca("perro-ladra", 0.9, j.perro.pos); portero.mira = (T.pos - portero.pos).normalized(); j.dice("c5Volvio", false); j.perro.a("viene", Vector2.ZERO); j.despues(2.2, func(): if va >= 30: j.perro.modo = "sigue"; j.perro.confia(0.1); j.guarda(va))
	if va == 35 and H.has("c5Volvio") and not H.has("c5ClaraAnda") and T.pos.x < 268.0 and _despiertos(9.0) == 0 and not j.hud.hablando(): j.dice("c5ClaraAnda"); j.guarda(35)
	if H.has("c5Volvio") and j.perro.modo == "sentado": j.perro.modo = "sigue"
	var junto := _esperala(dt); if va == 35 and T.pos.x < 150.0 and junto and T.estado != "agarrado": _quieta = true; T.suelto(); j.funde(func(): j.a_otra_parte(20))
## Llegó arriba: pasa la puerta, y sigue adentro.
func _entra() -> void:
	va = 7; _para(); guia = j.mundo.lugar2("puerta_hospital") + Vector2(0, -0.6)
	j.despues(1.1, func(): j.son.toca("puerta-abre", 0.7); j.funde(func(): guia = null; j.a_otra_parte(10)))
