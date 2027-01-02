class_name IsoEHistoria
extends Node
## Lo que pasa en el piso 7 (lo del 6 está en seis.gd), en el mismo orden y con los mismos diálogos que el juego publicado: la pieza, el apagón, el departamento, el pasillo, el 7 A y Ramírez.

var j: Node
var paso := "pieza" ## pieza, apagon, depto, pasillo, toca, 7a, bano, pelea, muerto, seis, cinco, bajada, fin
var oscuro := false
var tiene := {}
var _lugares: Array = []
var _quieta := false
var _t := 0.0
var _golpe := 4.0
var _ruido := 9.0
var _verde := 0.0
var seis := IsoESeis.new()
var cinco := IsoECinco.new()
var cero := IsoECero.new()
var cine := IsoECinematica.new()
var _presentado := false ## la cinemática de Ramírez se pasa una vez por partida

func quieta() -> bool: return _quieta or cine.tapa() or j.bajada.auto() or j.hud.pizarra or j.hud.cuadro != "" or j.hud.titula()
func L(cuarto: String, x: float, y: float, z: float, r: float, texto: String, que: Callable, cuando := Callable()) -> void: _lugares.append({"c": cuarto, "p": Vector3(x, y, z), "r": r, "t": texto, "f": que, "si": cuando})
func dos(a: String, b: String) -> Callable: return func() -> void: j.dice(b if oscuro else a, false)
func arma(juego: Node) -> void:
	j = juego; seis.arma(self); cinco.arma(self); cero.arma(self); j.add_child(cine); cine.arma(j); var os := func() -> bool: return oscuro
	# la pieza de Josefa
	L("pieza", 2.0, 1.5, .1, 1.35, "VENTANA", _ventana); L("pieza", 3.4, .95, .5, 1.05, "TELE", dos("c3TelePre", "c3TelePost")); L("pieza", .2, 2.1, 2.6, .95, "LUCECITAS", dos("c3GuirPre", "c3GuirPost"))
	L("pieza", 1.5, .75, .45, .95, "MESA DE LUZ", _cajon); L("pieza", 1.75, .9, .3, .62, "VELADOR", func() -> void: j.son.toca("clic", .8); dos("c3VeladorPre", "c3VeladorPost").call()); L("pieza", 1.0, .6, 1.95, .8, "CELULAR", dos("c3CeluPre", "c3CeluPost")); L("pieza", .8, .6, 1.1, .85, "CAMA", _di("c3Cama"))
	L("pieza", .15, 1.55, 2.3, .75, "FOTO", _di("c3PzFoto")); L("pieza", 2.75, .6, .4, .75, "POTUS", _di("c3PzPlanta")); L("pieza", .4, 1.2, 3.45, .95, "BIBLIOTECA", _di("c3PzBiblio")); L("pieza", 4.2, 1.1, 3.52, .85, "PUERTA", _sale_pieza, func() -> bool: return not j.mundo.puertas.pieza.abierta)
	# el resto del 7 B
	L("hall", 4.2, 1.1, 3.52, .8, "PIEZA", _di("c3Pieza"), os); L("living", .1, 1.5, 7.1, 1.2, "VENTANA", _di("c3Ventana2d")); L("living", 2.2, .9, 4.8, 1.0, "TELE", _di("c3Tele2d")); L("living", .62, 1.2, 4.8, .85, "BIBLIOTECA", _di("c3Biblio2d")); L("hall", 5.4, 1.1, 2.6, .8, "BAÑO", func() -> void: abre("bano"), func() -> bool: return not j.mundo.puertas.bano.abierta)
	L("bano", 6.0, 1.2, .3, 1.3, "BOTIQUÍN", _junta.bind("bano", "c3Botiquin", "c3BanoVacio", func() -> void: j.josefa.botiquin += 1)); L("cocina", 7.3, 1.1, 1.55, .85, "HELADERA", _junta.bind("heladera", "c3Heladera", "c3HeladeraOtra", func() -> void: j.josefa.vida = mini(IsoEAjustes.VIDAS, j.josefa.vida + 1)))
	L("living", 8.6, .75, 6.85, .72, "CAJÓN", _junta.bind("cajon", "c3Pilas", "c3CajonVacio", func() -> void: j.josefa.pilas += 1)); L("living", 8.72, .95, 6.25, .72, "LLAVES", _llaves, func() -> bool: return not tiene.has("llaves")); L("living", 9.0, 1.1, 8.25, .85, "PUERTA", _puerta, func() -> bool: return not j.mundo.puertas["7b"].abierta)
	# el pasillo
	L("pasillo", 9.95, 1.2, 1.85, 1.0, "ASCENSOR", _di("c3Ascensor")); L("pasillo", 9.15, 1.1, 5.6, .85, "MATAFUEGOS", _di("c3Matafuegos")); L("pasillo", 9.1, 1.5, 3.2, .9, "CARTELERA", func() -> void: j.son.toca("papel", .7); j.dice("c3Cartelera", false)); L("pasillo", 11.3, 1.2, 1.85, 1.0, "ESCALERA", _escalera, func() -> bool: return paso != "pelea" and paso != "bano")
	L("pasillo", 12.0, 1.2, 5.45, .95, "TOCAR", _toca, func() -> bool: return paso == "pasillo")
	# el 7 A
	L("living7a", 18.35, 1.4, 3.75, .75, "UNIFORME", _di("c3A7Uniforme")); L("living7a", 15.05, 1.5, 3.7, .8, "DIPLOMA", _di("c3A7Diploma")); L("cocina7a", 13.35, 1.5, .1, 1.15, "VENTANA", _di("c3VgVentana")); L("cocina7a", 13.9, 1.1, 1.45, .85, "HELADERA", _di("c3A7Heladera"))
	L("living7a", 19.62, 1.1, 3.65, .85, "BAÑO", func() -> void: j.dice("c3A7Bano" if paso == "muerto" else "c3A7BanoCerrado", false), func() -> bool: return paso in ["7a", "muerto"]); L("living7a", 17.62, 1.1, 3.6, .8, "PIEZA", func() -> void: abre("cuarto7a"), func() -> bool: return not j.mundo.puertas.cuarto7a.abierta)
	L("cuarto7a", 16.25, .7, .45, .85, "MESA DE LUZ", _pistola, func() -> bool: return not tiene.has("pistola")); L("cuarto7a", 18.1, .85, 1.0, .72, "CARGADOR", _cargador, func() -> bool: return not tiene.has("cargador")); L("cuarto7a", 18.2, .85, 1.3, .7, "HANDY", _handy); L("cuarto7a", 15.05, .55, 3.1, .85, "LINTERNA", _pilas_vigi, func() -> bool: return not tiene.has("pilas_vigi"))
	L("cuarto7a", 15.5, 1.55, .1, .8, "FOTO", _di("c3VgFoto")); L("cuarto7a", 18.2, .85, 1.68, .7, "PLANILLA", func() -> void: j.son.toca("papel", .7); j.dice("c3VgPlanilla", false)); L("cuarto7a", 16.05, .7, .4, .6, "DESPERTADOR", _di("c3VgReloj")); L("cuarto7a", 17.0, 1.5, .1, 1.0, "VENTANA", _di("c3VgVentana")); L("cuarto7a", 15.4, .6, 1.4, .8, "CAMA", _di("c3VgCama"))
	L("*", 0, .8, 0, 1.5, "REMATAR", func() -> void: j.josefa.mira = (j.ramirez.pos - j.josefa.pos).normalized(); j.josefa._pone("golpe", "golpe"), func() -> bool: return j.mundo.ahora == "piso7" and j.ramirez.estado == "rendido")
func _di(k: String) -> Callable: return func() -> void: j.dice(k, false)

## Lo más cercano que se pueda usar, mirando para ese lado.
func cerca() -> Dictionary:
	if j.bajada.suya(): return {}
	var J: IsoEJosefa = j.josefa; var m := {}; var d := 1e9; var c: String = j.mundo.cuarto(J.pos); var solo: bool = paso == "pelea" and j.ramirez.vivo(); if quieta() or paso == "seis" and seis.peligro() or paso == "cinco" and cinco.peligro() or paso == "cero" and cero.peligro() and not cero.en_pb(): return {}
	for q in _lugares:
		if q.c != "*" and q.c != c or q.si.is_valid() and not q.si.call(): continue
		if solo and not q.t in ["CARGADOR", "REMATAR"]: continue # con él encima no se pone a mirar cuadros
		if q.c == "*": q.p = j.ramirez.position + Vector3(0, .8, 0)
		var a := Vector2(q.p.x, q.p.z) - J.pos; var l := a.length(); if l > q.r + 0.15: continue
		l = l / q.r + 0.45 * absf(angle_difference(J.mira.angle(), a.angle())) / PI - (2.0 if q.c == "*" else 0.0); if l < d: d = l; m = q
	return m

# ---------- lo que hace cada cosa ----------
func abre(n: String, vol := .7) -> void: j.mundo.abre(n); var m: Vector2 = j.mundo.puertas[n].medio; j.son.toca("puerta-abre", vol, m)
func _guardar() -> void: j.guarda(paso)
func _ventana() -> void:
	if oscuro: j.dice("c3VentanaPost", false); return
	if paso == "pieza": j.dice("c3VentanaPre", false); j.al_callar(_apagon)
func _apagon() -> void:
	if paso != "pieza": return
	paso = "apagon"; _t = 0.0; _quieta = true; j.son.toca("apagon", .9); j.mundo.luces(false); oscuro = true; j.mundo.ventanas(0.0); j.sacude(1.0); j.despues(.25, func() -> void: j.josefa.susto()); j.despues(1.7, func() -> void: _quieta = false; j.dice("c3Apagon"); j.son.musica("res://musica/miedo.mp3", .5)); _verde = 0.0
func _cajon() -> void:
	if not oscuro: j.dice("c3CajonPre", false)
	elif not tiene.has("linterna"): _agarra("linterna"); j.josefa.toma(func() -> void: j.josefa.linterna = true; j.josefa.bateria = 1.0; j.son.toca("clic", .9); j.dice("c3Linterna"); j.al_callar(func() -> void: j.hud.ayuda("SOSTENÉ ALUMBRAR: LA PALANCA LLEVA LA LUZ" if j.controles.dedos else "CLIC DERECHO: LA LUZ VA DONDE APUNTA EL MOUSE", 6.0)))
	else: j.dice("c3CajonVacioP", false)
func _agarra(n: String) -> void: tiene[n] = true; j.son.toca("agarra", .7); j.despues(.24, _saca.bind(n))
func _saca(n: String) -> void: if j.mundo.piezas.has("c_" + n): j.mundo.piezas["c_" + n].visible = not tiene.has(n)
func _sale_pieza() -> void:
	if paso == "pieza": j.dice("c3NoSalir", false)
	elif not tiene.has("linterna"): j.dice("c3Espera" if _t < 5.0 else "c3SinLinterna", false)
	else: abre("pieza"); paso = "depto"; _guardar(); j.despues(.7, func() -> void: j.dice("c3Living"))
func _junta(n: String, si: String, no: String, que: Callable) -> void:
	if tiene.has(n): j.dice(no, false); return
	_agarra(n); j.josefa.toma(); que.call(); j.dice(si, false)
func _llaves() -> void: _agarra("llaves"); j.josefa.toma(); j.dice("c3Llaves", false)
func _puerta() -> void:
	if not tiene.has("llaves"): j.son.toca("puerta-cerrada", .8); j.mundo.puertas["7b"]["tiembla"] = 1.0; j.dice("c3PuertaLlave", false); return
	abre("7b"); paso = "pasillo"; _guardar(); j.despues(.5, func() -> void: j.dice("c3Pasillo"))
func _toca() -> void: paso = "toca"; _quieta = true; j.son.toca("toca", .9); j.despues(.9, _toca1)
func _toca1() -> void: _quieta = false; j.dice("c3Toca"); j.al_callar(j.despues.bind(1.8, _toca2))
func _toca2() -> void: j.dice("c3Toca2"); j.al_callar(j.despues.bind(.6, _toca3))
func _toca3() -> void: abre("7a"); paso = "7a"; _guardar(); j.dice("c3Abierta")
func _pistola() -> void:
	_agarra("pistola"); j.josefa.toma(func() -> void: j.josefa.pistola = true; j.josefa.cargada = IsoEAjustes.BALAS; j.son.toca("amartilla", .7); j.dice("c3Pistola"); _guardar(); j.al_callar(func() -> void: j.hud.ayuda("SOSTENÉ TIRAR, APUNTÁ CON LA PALANCA Y SOLTÁ" if j.controles.dedos else "CLIC DERECHO APUNTA, CLIC IZQUIERDO TIRA. ESPACIO EMPUJA, R CARGA", 7.0)))
func _cargador() -> void:
	if not tiene.has("pistola"): j.dice("c3CargadorSin", false); return
	_agarra("cargador"); j.josefa.toma(); j.josefa.balas += IsoEAjustes.CARGADOR; j.dice("c3Cargador", false)
func _handy() -> void: j.son.toca("estatica", .5); j.dice("c3Handy", false)
func _pilas_vigi() -> void: _agarra("pilas_vigi"); _agarra("pilas"); j.josefa.toma(); j.josefa.pilas += 1; j.dice("c3PilasVigi", false)
func _escalera() -> void:
	if not tiene.has("pistola"): j.dice("c3EscaleraNo", false); return
	j.dice("c3Escalera"); j.al_callar(func() -> void: abre("escalera"); _quieta = true; j.escalera.cruza(7, 6, seis.llega))
func vuelve_al_7() -> void: j.mundo.pone("piso7"); j.quienes(); j.mundo.abre("escalera", true, true); j.despues(.5, func() -> void: j.mundo.abre("escalera", false); j.son.toca("puerta-cierra", .6)); paso = "muerto"; _quieta = false; _guardar()
## Lo que se puede agarrar se ve hasta que lo agarra.
func piezas() -> void: for n: String in j.mundo.piezas: if n.begins_with("c_"): j.mundo.piezas[n].visible = not tiene.has(n.trim_prefix("c_"))
func _sale() -> void: paso = "pelea"; j.nervios = 1.0; j.son.toca("portazo", 1.0); j.son.toca("golpe-musica", .8); j.son.musica("res://musica/ramirez.mp3", .55); j.ramirez.sale(); j.sacude(4.0); j.hud.cartel("¡RAMÍREZ!")
## La cinemática: sale de la pieza con la pistola, el baño ya está abierto y él está en el techo. Devuelve si la pasa; si no, sale del baño como siempre.
func _presenta() -> bool:
	if _presentado or not cine.hay(): return false
	_presentado = true; paso = "bano"; abre("bano7a", 1.0); j._hechos["c3BanoAbierto"] = true; cine.empieza(_cae); return true
func _cae() -> void:
	paso = "pelea"; j.nervios = 1.0; j.son.toca("golpe-musica", .8); j.son.musica("res://musica/ramirez.mp3", .55); j.josefa.pos = Vector2(17.62, 4.1); j.josefa.mira = Vector2(0.05, 1.0).normalized(); j.josefa.v = Vector2.ZERO; j.ramirez.se_tira(Vector2(17.66, 5.55)); j.sacude(4.0); j.hud.cartel("¡RAMÍREZ!")
func murio() -> void: paso = "muerto"; j.son.musica("res://musica/miedo.mp3", .5); j.despues(1.6, func() -> void: j.dice("c3VigiMuerto"); _guardar())

func avanza(dt: float) -> void:
	_t += dt; var J: IsoEJosefa = j.josefa; var c: String = j.mundo.cuarto(J.pos)
	match paso:
		"pieza": if _t > 30.0 and not j.hud.hablando(): _apagon()
		"apagon": j.mundo.ventanas(clampf((_t - 3.5) / 5.0, 0.0, 1.0)) # de a poco se acostumbra la vista
		"depto", "pasillo":
			_ruido -= dt; if _ruido < 0.0: _ruido = randf_range(11.0, 19.0); j.son.toca("hueco", .22 if c == "pasillo" else .12)
		"7a":
			if c == "living7a" and J.pos.x > 12.5: j.dice("c3Entra7A")
			if c == "cuarto7a": j.dice("c3DeptoVigi")
			_golpe -= dt; if _golpe < 0.0: _golpe = randf_range(3.0, 6.0); var m: Vector2 = j.mundo.puertas.bano7a.medio; j.son.toca("golpe", .95, m); j.mundo.puertas.bano7a["tiembla"] = 2.4; if J.pos.distance_to(m) < 4.0: j.sacude(.7); j.chispas.salta(Vector3(m.x, 2.0, m.y + .12), 3, Color(.8, .76, .66, .02), .5, Vector3.DOWN, 1.0, 1.2, 5.0)
			if tiene.has("pistola") and c == "living7a" and not j.hud.hablando() and J.estado == "libre" and not _presenta():
				paso = "bano"; abre("bano7a", 1.0); j.despues(.5, func() -> void: j.dice("c3BanoAbierto"); j.al_callar(j.despues.bind(.5, _sale)))
	if paso == "seis": seis.avanza(dt, c)
	elif paso == "cinco":
		cinco.avanza(dt, c); if cinco.ramirez.vivo(): j.nervios = maxf(j.nervios, .25 if J.pos.distance_to(cinco.ramirez.pos) < 3.0 else 0.0)
	elif paso == "cero": cero.avanza(dt, c)
	if paso != "pelea": j.nervios = move_toward(j.nervios, 0.0, dt * .5)
	else: j.nervios = move_toward(j.nervios, .25 if J.pos.distance_to(j.ramirez.pos) < 3.0 else 0.0, dt * .6)

## Las luces chicas de este momento.
func luces() -> Array:
	if j.mundo.ahora == "bajada": return j.bajada.luces()
	if j.mundo.ahora == "escalera": return j.escalera.luces()
	if j.mundo.ahora == "piso6": return seis.luces()
	if j.mundo.ahora == "piso5": return cinco.luces()
	if j.mundo.ahora in ["piso0", "piso1"]: return cero.luces()
	var l := []; var t := Time.get_ticks_msec() * .001
	var r := func(n: String) -> Rect2: return j.mundo.cuartos[n]
	if not oscuro:
		l.append([Vector3(1.48, 1.0, .5), 6.6, Color(1.0, .72, .42) * 2.0, r.call("pieza")]); l.append([Vector3(2.6, 2.2, .3), 5.4, Color(1.0, .66, .40) * 1.0, r.call("pieza")]); l.append([Vector3(.3, 2.2, 2.6), 5.6, Color(1.0, .60, .42) * 1.1, r.call("pieza")]); l.append([Vector3(3.4, .8, .9), 2.6, Color(.45, .62, 1.0) * (.9 + .25 * sin(t * 9.0) * sin(t * 3.7)), r.call("pieza")])
	else:
		l.append([Vector3(11.3, 2.15, 2.25), 4.2, Color(.10, .85, .40) * (.75 + .1 * sin(t * 2.0)), r.call("pasillo")])
		if paso in ["7a", "bano", "pelea", "muerto", "fin"]: l.append([Vector3(19.7, .5, 1.6), 3.2, Color(.18, .9, .34) * (.55 + .2 * sin(t * 1.7)), r.call("bano7a")]) # la baba del baño
	return l

## Deja todo como tiene que estar para empezar desde un momento.
func acomoda(p: String, con: Dictionary, los_del_6: Array, los_del_5: Array, los_del_1 := [], donde := "") -> void:
	cine.corta(); j.bajada.corta(); var va := p; if p in ["seis", "cinco", "bajada", "cero"]: p = "muerto"
	j.mundo.pone("piso7"); paso = p; tiene = con.duplicate(); _t = 0.0; _quieta = false; _golpe = 3.0; oscuro = p != "pieza"; j.mundo.luces(not oscuro); j.mundo.ventanas(1.0 if p != "apagon" else 0.0); var a := {"pieza": [], "apagon": [], "depto": ["pieza"], "pasillo": ["pieza", "7b"], "7a": ["pieza", "7b", "7a"], "muerto": ["pieza", "7b", "7a", "cuarto7a", "bano7a"]}
	for n in j.mundo.puertas: j.mundo.abre(n, n in a.get(p, []) or n == "cuarto7a" and tiene.has("pistola"), true)
	piezas(); seis.puebla(los_del_6); cinco.puebla(los_del_5); cero.puebla(los_del_1)
	if p == "muerto": j.ramirez.deja_muerto(j.murio_en)
	else: j.ramirez.fuera()
	j.son.musica("res://musica/miedo.mp3" if oscuro else "", .5)
	for q in ["piso6", "piso5"]: if j.mundo._pisos.has(q): j.mundo.pone(q); for n in j.mundo.puertas: j.mundo.abre(n, false, true)
	if va == "seis": paso = va; j.mundo.pone("piso6"); seis.acomoda()
	elif va in ["cinco", "bajada"]: paso = va; j.mundo.pone("piso5"); cinco.acomoda() # la bajada la arma bajada.gd
	elif va == "cero": paso = va; j.mundo.pone(donde if donde else "piso0"); cero.acomoda()
	else: j.mundo.pone("piso7")
	cero.muestra()
## Desde el menú.
func desde(k: int) -> Dictionary:
	var g := {"paso": "pieza", "pos": Vector2(2.3, 2.7), "mira": Vector2(0.3, 1), "tiene": {}, "dichos": {}, "vida": IsoEAjustes.VIDAS, "linterna": false, "bateria": 1.0, "pilas": 0, "pistola": false, "cargada": 0, "balas": 0, "botiquin": 0}
	if k >= 1: g.paso = "depto"; g.pos = Vector2(4.75, 3.5); g.mira = Vector2(0.5, 1); g.linterna = true; g.tiene = {"linterna": true}
	if k >= 2: g.paso = "pasillo"; g.pos = Vector2(10.2, 8.25); g.mira = Vector2(0.4, -1); g.pilas = 1; g.botiquin = 1; g.tiene.merge({"llaves": true, "cajon": true, "bano": true, "heladera": true}); g.dichos["c3Living"] = true
	if k >= 3: g.paso = "7a"; g.pos = Vector2(11.4, 5.45); g.mira = Vector2(1, 0); g.dichos.merge({"c3Pasillo": true, "c3Toca": true, "c3Toca2": true, "c3Abierta": true})
	if k >= 4: g.pos = Vector2(16.9, 2.3); g.mira = Vector2(0.6, 1); g.pistola = true; g.cargada = IsoEAjustes.BALAS; g.balas = IsoEAjustes.CARGADOR; g.tiene.merge({"pistola": true, "cargador": true, "pilas_vigi": true, "pilas": true}); g.pilas = 2; g.dichos.merge({"c3Entra7A": true, "c3DeptoVigi": true, "c3Pistola": true})
	if k >= 5: g.paso = "seis"; g.pos = Vector2(11.25, 2.4); g.mira = Vector2(-0.3, 1); g.cargada = 9; g.dichos.merge({"c3BanoAbierto": true, "c3VigiMuerto": true, "c3Escalera": true})
	if k >= 6: g.pos = Vector2(11.4, 5.45); g.mira = Vector2(1, 0); g.cargada = 12; g.tiene.merge({"barreta": true, "puerta6a": true}); g.dichos.merge({"c3Piso6": true, "c3Hernan": true}); g.seis = IsoESeis.GENTE.map(func(q): return {"tipo": q[0], "pos": q[1], "mira": q[2], "vida": 0.0, "estado": "muerto", "como": "cae"}).slice(0, 2)
	if k >= 7: g.paso = "cinco"; g.pos = Vector2(11.25, 2.4); g.mira = Vector2(-0.3, 1); g.cargada = 13; g.balas = 6; g.botiquin = 2; g.pilas = 3; g.dichos.merge({"c3Entra6A": true, "c3ViejaMuerta": true}); g.seis = IsoESeis.GENTE.map(func(q): return {"tipo": q[0], "pos": q[1], "mira": q[2], "vida": 0.0, "estado": "muerto", "como": "cae"})
	if k >= 8: g.pos = Vector2(16.0, 1.5); g.mira = Vector2(0.5, 1); g.cargada = 15; g.balas = 20; g.tiene.merge({"espe": true, "puerta5a": true, "puerta5b": true, "pilas5": true, "balas5": true, "alfajor": true}); g.dichos.merge({"c4Llega": true, "c4Entra5A": true, "c4PiezaEspe": true, "c4Espe": true}); g.cinco = IsoECinco.GENTE.map(func(q): return {"tipo": q[0], "pos": q[1], "mira": q[2], "vida": 0.0, "estado": "muerto", "como": "cae"})
	if k >= 9: g.paso = "bajada"; g.tiene["huyo5"] = true; g.bajada = {}; g.dichos.merge({"c4MutHuyo": true, "c4Bajar": true})
	if k >= 10: g.paso = "cero"; g.pos = Vector2(11.25, 2.4); g.mira = Vector2(-0.5, 1); g.cargada = 15; g.balas = 14; g.donde = "piso0"
	if k >= 11: g.tiene["asc_muerto"] = true; g.dichos.merge({"c4Lobby": true, "c4Tentaculo": true, "c4Libre": true}); g.donde = "piso1"; g.balas = 5
	return g
