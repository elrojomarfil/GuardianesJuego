class_name Iso5HistoriaVuelta
extends Iso5Historia
## GUARDADA: ya no se juega en el capítulo, que termina al salir del hospital (Cris, 2026-12-31); queda para el Cap. 7. Se abre desde el menú de esta escena, sola.
## Las dos últimas cuadras de Garibaldi con Clara, de San Juan al edificio Gómez, y la horda. Lo mismo que calle.gd y asedio.gd del capítulo publicado: van llegando de todos lados,
## cada vez más, hasta que no se puede aguantar; recién ahí suenan las campanas de San Francisco y se van de a poco. Se maneja a Tomero todo el tiempo.
## va: 20 viene caminando, 21 la horda, 22 las campanas, 23 se fueron.

const HAY_G := [["mujer", -80, 3.0], ["poseido", -73, 8.5], ["poseido", -58, -3.0], ["gordo", -47, 7.5], ["viejita", -40, 2.0], ["mujer", -31, 9.0], ["poseido", 2, 5.0], ["mujer", 10, -3.0], ["poseido", 50, 3.0], ["gordo", 56, 10.0], ["mujer", 63, 5.0]]
const VECINO := Vector2(33, 9.5) ## la x por Garibaldi y cuánto corrido
## Adónde van cuando suena la campana: por San Martín hasta el Paseo Sarmiento y para el lado de la basílica.
const SE_VAN: Array[Vector2] = [Vector2(103, 27), Vector2(101, 40), Vector2(94, 72)]
var vecino: Iso5Companero
var vecina: Iso5Companero
var _crece := 0.0
var _falta := 0.0
var _ahogo := 0.0
var _dura := 0.0
var _llegaron := 0
var _tan := 0
var _tan_t := 0.0
var _eran := 1

func arma(juego: Node) -> void:
	j = juego; remate = "EDIFICIO GÓMEZ"; clara = _clara(); var uno := func(q: String) -> Iso5Companero: var c := Iso5Companero.new(); j.vp.add_child(c); c.pone(j, q, Vector2.ZERO, Vector2.RIGHT, Vector2(-1.6, -1.4)); amigos.append(c); return c
	vecino = uno.call("vecino"); vecina = uno.call("vecina"); vecina.pelea = false; vecina.apura = 3.9
func entra() -> void: for o in amigos: o.visible = false
func llueve() -> float: return 1.0 if va >= 21 else smoothstep(-20.0, 60.0, j.tomero.pos.x) * 0.8
func desde(cual: int) -> Dictionary:
	var g := {"pos": j.mundo.alem([-99.0, 72.0][cual], 1.0 if cual == 0 else 7.0), "va": 20 + cual, "hechos": {}, "muertos": {}, "cartuchos": 24, "balas": 24}; for q in ["c5Choque", "perro", "c5Perro", "c5Portero", "c5Quedate", "c5Volvio", "c5ClaraAnda"]: g.hechos[q] = true
	if cual == 1: for q in ["c5Vecina", "c5Vecino", "c5Casa", "sube"]: g.hechos[q] = true
	if cual == 1: for i in HAY_G.size(): g.muertos["g%d" % i] = true
	return g
func acomoda(donde: int) -> void:
	va = donde; mira_a = null; pasea = []; guia = null; _quieta = false; _lo_ve = 0.0; _t = 0.0; _crece = 0.0; _falta = 0.0; _ahogo = 0.0; _dura = 0.0; _tan = 0; var H: Dictionary = j._hechos; j.lluvia.cuanta = llueve()
	for i in HAY_G.size(): var k := "g%d" % i; var h: Array = HAY_G[i]; if not j._muertos.has(k): j.nuevo(h[0], j.mundo.alem(h[1], h[2]), "", k)
	_con_clara(); j.perro.planta(j.mundo.saca(j.tomero.pos + Vector2(-1.2, 1.0), 0.3), Vector2.RIGHT, "sigue"); vecina.visible = false; vecina.sigue = false; vecina.planta(j.mundo.alem(-4, 9.0)); vecino.visible = true
	vecino.sigue = H.has("c5Vecino"); vecino.planta(j.mundo.saca(j.tomero.pos + Vector2(1.8, 0.4), 0.3) if vecino.sigue else j.mundo.alem(VECINO.x, VECINO.y)); if not vecino.sigue: vecino.hace = "guardia"
	if donde == 20: j.tomero.cartuchos = maxi(j.tomero.cartuchos, 16); j.tomero.balas = maxi(j.tomero.balas, 18)
	_cuida(donde >= 21); if donde == 20 and j.tomero.pos.x < -90.0: j.despues(0.7, func(): if j.parte == "garibaldi": j.hud.cartel("GARIBALDI Y SAN JUAN"))
	elif donde == 21: j.tomero.cartuchos = maxi(j.tomero.cartuchos, 20); j.tomero.balas = maxi(j.tomero.balas, 18)
func _cuida(si: bool) -> void: j.tomero.minimo = 1 if si else 0; clara.minimo = 1 if si else 0
func sale() -> void: super.sale(); j.tomero.minimo = 0; j.son.para("lluvia")

func lugares() -> Array:
	var l := []; var M: Iso5Mundo = j.mundo; var H: Dictionary = j._hechos
	if not H.has("diarios"): l.append([M.lugar("diarios"), 1.8, "REVISAR", func(): H.diarios = true; _da(8); j.hud.cartel("8 CARTUCHOS")])
	if va != 21: for q in ["servicio", "gomez"]: l.append([M.lugar(q), 1.6, "ENTRAR", func(): j.son.toca("puerta-cerrada", 0.7)])
	for q in tesoros(): if q.como == "escarba" and H.has("cavo" + q.clave): l.append([M.lugar_en(q.p), 1.7, "REVISAR", _desentierra.bind(q)])
	return l
func tesoros() -> Array:
	var l := []; var H: Dictionary = j._hechos; if not H.has("diarios"): l.append({"clave": "diarios", "p": j.mundo.lugar2("diarios"), "como": "mira"})
	if not H.has("c5EscarbaVenda"): l.append({"clave": "c5EscarbaVenda", "p": j.mundo.lugar2("escondido"), "como": "escarba", "da": "vida"})
	return l

func avanza(dt: float) -> void:
	_t += dt; _pasea(dt); if j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso5Tomero = j.tomero; var H: Dictionary = j._hechos; var x := T.pos.x
	j.son.musica("res://musica/horda.mp3" if va in [21, 22] else "res://musica/miedo.mp3", 0.34); if va == 22: j.son.baja_musica(0.13)
	if llueve() > 0.05: j.son.sigue("lluvia", 0.4 * j.lluvia.cuanta)
	if _quieta: return
	match va:
		20:
			_esperala(dt); if j.perro.modo == "sigue" and _despiertos(9.0) == 0: j.perro.descubre(12.0, true)
			for q in [-52.0, -8.0, 44.0]: if x > q and not H.has("p%d" % q) and _despiertos(12.0) == 0: H["p%d" % q] = true; j.guarda(20)
			_los_vecinos(x, H)
			if x > 76.0 and clara.pos.distance_to(T.pos) < 11.0 and _despiertos(8.0) == 0 and not H.has("c5Casa"): _es_aca()
		21: if _horda(dt): _la_campana()
		22: _campanadas(dt)
		23: _campanadas(dt)

## No están solos: una mujer escapa de uno, y pasando Reta un vecino pelea con lo que tiene, y sigue con ellos.
func _los_vecinos(x: float, H: Dictionary) -> void:
	if x > -24.0 and not H.has("c5Vecina"):
		H.c5Vecina = true; vecina.visible = true; vecina.planta(j.mundo.alem(-1.0, 8.0), Vector2.LEFT); vecina.anda(j.mundo.alem(-96.0, 5.0)); j.son.toca("grito-lejos", 0.9, vecina.pos); j.nuevo("poseido", j.mundo.alem(6.0, 8.5), "corre").viene()
	if vecina.visible and vecina._va == null: vecina.visible = false
	if x > 12.0 and not H.has("pelea"):
		H.pelea = true; vecino.sigue = true; vecino.hasta = j.mundo.alem(VECINO.x, VECINO.y); for q in [["poseido", 3.5, 0.5], ["mujer", 4.5, -2.0]]: var z: Iso5Poseido = j.nuevo(q[0], j.mundo.alem(VECINO.x + q[1], VECINO.y + q[2]), "vecino"); z.viene(); z.blanco = vecino
	if H.has("pelea") and not H.has("c5Vecino") and x > 22.0 and j.tomero.pos.distance_to(vecino.pos) < 5.0 and _despiertos(9.0) == 0: vecino.mira = (j.tomero.pos - vecino.pos).normalized(); j.dice("c5Vecino"); vecino.hasta = null; j.guarda(20)

## Llegaron: la cámara sube por la torre, y cuando baja ya los rodearon.
func _es_aca() -> void:
	_para(); vecino.hasta = null; if not j._hechos.has("c5Vecino"): vecino.sigue = true; j._hechos.c5Vecino = true
	j.dice("c5Casa"); clara.mira = (j.mundo.lugar2("gomez") - clara.pos).normalized()
	j.al_callar(func(): j.funde(func():
		var g: Vector2 = j.mundo.lugar2("gomez_alto"); _lejos(Vector3(g.x + 6, 5, g.y + 13), Vector3(g.x + 1, 63, g.y + 1), 5.5); j.despues(6.6, func(): j.funde(func(): _cerca(); _quieta = false; va = 21; _cuida(true); j._hechos.sube = true; j.guarda(21); j.hud.cartel("LOS RODEAN")))))

# ---------- la horda ----------
func _quedan() -> Array: return j.poseidos.filter(func(z): return z.vivo() and not z.sale and z.estado != "quieto" and z.pos.distance_to(j.tomero.pos) < 32.0)
func _horda(dt: float) -> bool:
	_dura += dt; var T: Iso5Tomero = j.tomero; var l := _quedan(); var encima := l.filter(func(z): return z.pos.distance_to(T.pos) < Iso5Ajustes.ASEDIO_CERCA).size(); var mal: bool = T.vida <= 2 or clara.vida <= 1 or encima >= Iso5Ajustes.ASEDIO_RODEADO or T.balas + T.cartuchos + T.cargada <= 0 and encima >= Iso5Ajustes.ASEDIO_ENCIMA
	_crece = minf(1.0, _crece + dt / Iso5Ajustes.ASEDIO_CRECE * (2.0 if mal else 1.0)); _ahogo = _ahogo + dt if mal and encima >= 3 else maxf(0.0, _ahogo - dt * 0.4); _falta -= dt
	if _falta <= 0.0 and l.size() < roundi(lerpf(Iso5Ajustes.ASEDIO_HAY.x, Iso5Ajustes.ASEDIO_HAY.y, _crece)): _falta = lerpf(Iso5Ajustes.ASEDIO_CADA.x, Iso5Ajustes.ASEDIO_CADA.y, _crece) * randf_range(0.8, 1.2); _llega()
	return _dura > Iso5Ajustes.ASEDIO_MINIMO and _ahogo > Iso5Ajustes.ASEDIO_AHOGO or _dura > Iso5Ajustes.ASEDIO_MAXIMO
## Por dónde pueden aparecer: por Garibaldi, por San Martín para los dos lados, por el paseo y por la playa. Siempre fuera de la pantalla, y del lado donde hay menos.
func _llega() -> void:
	var T: Iso5Tomero = j.tomero; var M: Iso5Mundo = j.mundo; var mejor := Vector2.ZERO; var m := 1e9; var pantalla := Rect2(Vector2.ZERO, j._medida).grow(30.0)
	for i in 26:
		var p: Vector2 = [M.alem(T.pos.x - randf_range(14, 24), randf_range(-5, 10)), M.alem(T.pos.x + randf_range(14, 24), randf_range(-5, 10)), Vector2(randf_range(104, 113), randf_range(28, 42)), Vector2(randf_range(108, 122), randf_range(-32, -10)), M.lugar2("playa") + Vector2(randf_range(-3, 3), randf_range(-3, 2)), Vector2(randf_range(118, 126), randf_range(20, 28))][i % 6]
		p = M.saca(p, 0.35); var l := p.distance_to(T.pos); if l < 9.0 or l > 27.0 or p.x < -100.0 or p.x > 127.0 or pantalla.has_point(j.en_pantalla(Vector3(p.x, 1.0, p.y))): continue
		var c := l * 0.12 + randf() * 2.0; for z in _quedan(): if absf(angle_difference((z.pos - T.pos).angle(), (p - T.pos).angle())) < 0.8: c += 1.0
		if c < m: m = c; mejor = p
	if m > 1e8: return
	_llegaron += 1; var z: Iso5Poseido = j.nuevo(["poseido", "mujer", "poseido", "gordo", "mujer", "poseido", "viejita"][_llegaron % 7], mejor, "horda"); z.vida += Iso5Ajustes.ASEDIO_VIDA; z.viene(); z._olvida = 90.0; if randf() < _crece * 0.6: z._corre = true

# ---------- las campanas ----------
func _la_campana() -> void: va = 22; _tan = 0; _tan_t = 0.6; _eran = maxi(1, _quedan().size())
## Las primeras son de alguien que tira de la soga, cada una un poco más fuerte; después sigue sola.
func _campanadas(dt: float) -> void:
	if va == 22 and _tan >= Iso5Ajustes.CAMPANADAS and _quedan().is_empty() and j.tomero.estado == "libre": _se_fueron()
	_tan_t -= dt; if _tan_t > 0.0: return
	_tan += 1; _tan_t = 2.6 if _tan < Iso5Ajustes.CAMPANADAS else 3.0; j.son.toca("campana", minf(0.9, 0.42 + 0.07 * minf(_tan, 8.0))); if va == 22: _toque()
## Con la primera levantan la cabeza; con las otras se van yendo, del más lejano al que lo tiene agarrado.
func _toque() -> void:
	var l := _quedan(); var norte := Vector2(150, 260)
	if _tan == 1:
		for z in l: if z.estado != "agarra": z.escucha(norte)
		return
	var se: Array = Iso5Ajustes.ASEDIO_SE_VAN; var pueden := roundi(_eran * (1.0 - float(se[mini(_tan, se.size()) - 1]))); var apego := func(z: Iso5Poseido) -> float: return z.pos.distance_to(j.tomero.pos) - (100.0 if z.estado == "agarra" else 0.0)
	l.sort_custom(func(a, b): return apego.call(a) > apego.call(b)); for i in maxi(0, l.size() - pueden): l[i].escucha(norte, SE_VAN, randf_range(0.2, 1.0))
	for z in l: if not z.sale and z.estado == "busca" and _tan > 2 and randf() < 0.5: z.escucha(norte)
func _se_fueron() -> void:
	va = 23; j.dice("c5Campanas"); _cuida(false); j.al_callar(func(): j.despues(3.0, func(): j.fin()))
func _process(_dt: float) -> void:
	if j == null or j.pausado or j.parte != "garibaldi": return
	for z in j.poseidos.duplicate(): if z.sale and z.vivo() and z.sale.size() == 1 and (z.pos.y > 60.0 or z.pos.distance_to(j.tomero.pos) > 24.0): j.poseidos.erase(z); z.queue_free()
func quieta() -> bool: return _quieta
