class_name Monstruo
extends Node3D
## Lo que vive en el ascensor de la planta baja: un cuerpo metido en la cabina y tres tentáculos. Uno se lleva a Espe: primero hay que
## cortárselo a tiros y recién después se le puede hacer daño al cuerpo (solo con Espe libre).
## Los otros dos amagan y golpean donde está Josefa. Al morir tiembla todo y se viene abajo la columna de la entrada.

signal estado(que: String) ## "pelea", "libre", "muere", "cae_columna", "columna", "muerto"

const BOCA := Vector2(580, 150) ## de dónde salen, en x del piso
const PUNTOS := 18
const CUERPO := Rect2(550, 110, 60, 74)

var j: Juego
var modo := "nada" ## nada, espera, toma, pelea, muere, muerto
var t := 0.0
var vida := 26
var libre := false ## ya soltó a Espe
var columna := 0.0 ## cuánto cayó, de 0 a 1
var tentaculos: Array[Dictionary] = []
var _dib := Dibujos.new()
var _golpe := 0.0
var _grita := 0.0
var _dolor := 0.0
var _la_tiene := -1.0 ## hace cuánto la tiene en el aire
var _dreno := 0.0
var _rumor := 0.0
var _aviso := -9.0
var _cayo := false

func armar(juego: Juego) -> void:
	j = juego
	_dib.preparar("ascensor", preload("res://arte/ascensor.png"), preload("res://arte/ascensor-n.png"))
	add_child(_dib)

func material() -> ShaderMaterial:
	return _dib.material_override

func empezar() -> void:
	modo = "espera"
	t = 0.0
	vida = j.ajustes.m_vida
	libre = false
	columna = 0.0
	_cayo = false
	_la_tiene = -1.0
	_dreno = 0.0
	tentaculos = [
		{"rehen": true, "p": BOCA, "vida": j.ajustes.m_rehen, "modo": "guardado", "t": 0.0, "fase": 0.0, "golpe": 0.0, "lado": 0, "espera": 0.0, "a": 0.0, "muerto": false, "v": 0.0},
		{"rehen": false, "p": BOCA + Vector2(-30, 10), "vida": j.ajustes.m_tentaculo, "modo": "quieto", "t": 0.0, "fase": 1.7, "golpe": 0.0, "lado": -1, "espera": 1.6, "a": 0.0, "muerto": false, "v": 0.0},
		{"rehen": false, "p": BOCA + Vector2(30, 10), "vida": j.ajustes.m_tentaculo, "modo": "quieto", "t": 0.0, "fase": 3.1, "golpe": 0.0, "lado": 1, "espera": 2.8, "a": 0.0, "muerto": false, "v": 0.0}]

## Ya lo mataron en otra visita.
func dejar_muerto() -> void:
	empezar()
	modo = "muerto"
	vida = 0
	libre = true
	columna = 1.0
	_cayo = true
	for q in tentaculos:
		q.muerto = true
		q.modo = "agonia"
		q.p = _tirado(q)

func vivo() -> bool:
	return modo in ["espera", "toma", "pelea"]

func atacar() -> void:
	modo = "toma"
	t = 0.0
	tentaculos[0].modo = "agarra"

func _voz() -> void:
	j.sonido.toca_en("monstruo", BOCA.x)
	_grita = 1.2

## Por dónde pasa un tentáculo: [x, y, z, grosor], de la cabina a la punta. La onda viaja y en el medio se arquea.
func _curva(q: Dictionary) -> Array:
	var pts := []
	var d: Vector2 = q.p - BOCA
	var largo := maxf(1.0, d.length())
	var n := Vector2(-d.y, d.x) / largo
	var arco := minf(40.0, largo * 0.25)
	for i in PUNTOS + 1:
		var k := float(i) / PUNTOS
		var onda := 0.0 if q.muerto else sin(j.tiempo * 4.0 + q.fase - k * 5.0) * (2.0 + largo * 0.03) * k * (1.0 - k) * 4.0
		var p := BOCA + d * k + n * onda
		p.y = minf(Datos.PISO - 2.0, p.y + (12.0 if q.muerto else -arco * 0.6) * sin(k * PI))
		pts.append(Vector4(p.x, p.y, Datos.FONDO * (1.0 - k) * (1.0 - k), maxf(1.4, 5.0 * (1.0 - k * 0.8))))
	return pts

func _tirado(q: Dictionary) -> Vector2:
	return Vector2(BOCA.x + [-150, -95, 120][tentaculos.find(q)], Datos.PISO - 3.0)

# ---------- los tiros ----------

## Un tiro pasa por p. Devuelve si le dio a algo.
func tiro(p: Vector2, danio: int) -> bool:
	if not vivo():
		return false
	var tapa := libre and p.x > 556.0 and p.x < 604.0 and p.y > 112.0 # adelante de la cabina manda el cuerpo
	if not tapa:
		for q in tentaculos:
			if q.modo in ["cortado", "guardado"]:
				continue
			var c := _curva(q)
			for i in range(5, c.size()):
				if j.al_plano(c[i]).distance_to(p) < c[i].w + 3.0:
					_le_dan(q, danio, p)
					return true
	if not CUERPO.has_point(p):
		return false
	j.manchas.salpica(p.x, p.y, 6, 0.6, "poseido")
	if not libre:
		if j.tiempo - _aviso > 2.5:
			_aviso = j.tiempo
			j.hud.avisar("¡PRIMERO SOLTÁ A ESPE!")
		j.sonido.toca("vacia")
		return true
	vida -= danio
	_golpe = 0.2
	_dolor = 0.4
	if randf() < 0.3:
		_voz()
	if vida <= 0:
		_muere()
	return true

func _le_dan(q: Dictionary, danio: int, p: Vector2) -> void:
	q.vida -= danio * (2 if q.modo == "clavado" else 1)
	q.golpe = 0.2
	j.manchas.salpica(p.x, p.y, 6, 0.6)
	if q.vida > 0:
		return
	q.modo = "cortado"
	q.t = 0.0
	j.sonido.toca_en("salpica", p.x)
	j.sacudir(0.3)
	_golpe = 0.3
	_voz()
	j.manchas.salpica(p.x, p.y, 24, 1.0)
	if q.rehen:
		libre = true
		_la_tiene = -1.0
		j.espe.x = q.p.x
		j.espe.alto = maxf(1.0, Datos.PISO - q.p.y - 14.0)
		j.espe.cae()
		estado.emit("libre")

func _muere() -> void:
	modo = "muere"
	t = 0.0
	_rumor = 0.0
	j.sacudir(0.8)
	j.sonido.toca_en("revienta", BOCA.x)
	_voz()
	for q in tentaculos: # hasta los cortados: vuelven a salir para morir
		q.modo = "agonia"
		q.t = 0.0
	estado.emit("muere")

# ---------- un cuadro ----------

func _ir(q: Dictionary, meta: Vector2, k: float, dt: float) -> void:
	q.p = (q.p as Vector2).lerp(meta, minf(1.0, dt * k))

## activo: el juego no está esperando un diálogo.
func paso(dt: float, activo: bool) -> void:
	if modo == "nada":
		return
	_golpe = maxf(0.0, _golpe - dt)
	_grita = maxf(0.0, _grita - dt)
	_dolor = maxf(0.0, _dolor - dt)
	if _la_tiene >= 0.0:
		_la_tiene += dt
	for q in tentaculos:
		q.golpe = maxf(0.0, q.golpe - dt)
	match modo:
		"toma": _toma(dt)
		"pelea":
			if activo:
				t += dt
				_pelea(dt)
		"muere": _agoniza(dt)
	_dibuja()

func _toma(dt: float) -> void:
	t += dt
	var q := tentaculos[0]
	var a := j.ajustes
	if t < 0.45:
		_ir(q, Vector2(j.espe.x, Datos.PISO - 22.0), 9.0, dt)
	else:
		if _la_tiene < 0.0:
			_la_tiene = 0.0
			j.espe.en_el_aire = true
			j.sonido.toca_en("aire", j.espe.x)
			_voz()
			j.sacudir(0.3)
		_ir(q, a.m_alto, 2.5, dt)
	if t > 2.0:
		modo = "pelea"
		t = 0.0
		estado.emit("pelea")

func _pelea(dt: float) -> void:
	var a := j.ajustes
	if not libre: # la sacude en el aire; de a poco la lastima
		_ir(tentaculos[0], a.m_alto + Vector2(sin(t * 0.9) * 26.0, sin(t * 1.7) * 8.0), 3.0, dt)
		_dreno += dt
		if _dreno > a.m_dreno:
			_dreno = 0.0
			j.espe.herir(1)
	for q in tentaculos:
		if q.rehen:
			continue
		q.t += dt
		match q.modo:
			"cortado":
				_ir(q, BOCA, 4.0, dt)
				if q.t > a.m_vuelve:
					q.modo = "quieto"
					q.t = 0.0
					q.vida = a.m_tentaculo
					q.espera = 1.5
			"quieto":
				_ir(q, BOCA + Vector2(q.lado * (34.0 + 10.0 * sin(t + q.fase)), 4.0 + 8.0 * sin(t * 1.3 + q.fase)), 3.0, dt)
				q.espera -= dt
				if q.espera <= 0.0 and j.josefa.estado != "agarrada":
					q.modo = "amaga"
					q.t = 0.0
					q.a = j.josefa.centro() + randf_range(-8, 8)
			"amaga":
				_ir(q, Vector2(q.a + (BOCA.x - q.a) * 0.35, BOCA.y - 40.0), 4.0, dt)
				if q.t > a.m_amaga * (0.75 if libre else 1.0):
					q.modo = "golpe"
					q.t = 0.0
					j.sonido.toca_en("aire", q.a)
			"golpe":
				_ir(q, Vector2(q.a, Datos.PISO - 2.0), 22.0, dt)
				if q.t > 0.16:
					_clava(q)
			"clavado":
				if q.t > a.m_clavado:
					q.modo = "quieto"
					q.t = 0.0
					q.espera = (0.7 if libre else 1.1) + randf() * 1.2

func _clava(q: Dictionary) -> void:
	q.modo = "clavado"
	q.t = 0.0
	j.sacudir(0.25)
	j.sonido.toca_en("golpe", q.a)
	for i in 8:
		j.manchas.suelta(Vector3(q.a, Datos.PISO - 1.0, 0), Vector3(randf_range(-40, 40), randf_range(-80, -30), randf_range(-20, 20)), 1.4, Color8(120, 116, 110), 0.6)
	if absf(j.josefa.centro() - q.a) < j.ajustes.m_radio and j.josefa.alto < 10.0 and j.josefa.viva():
		j.josefa.herir(1, BOCA.x)

func _agoniza(dt: float) -> void:
	var a := j.ajustes
	t += dt
	if t < a.m_tiembla:
		_tiembla(dt)
	if columna < 1.0:
		for q in tentaculos:
			_ir(q, BOCA + Vector2(sin(t * 9.0 + q.fase) * 50.0, cos(t * 7.0 + q.fase) * 30.0), 5.0, dt)
		if t > 1.1:
			_ir(tentaculos[1], Vector2(178, 96), 7.0, dt)
		if t > 1.6:
			if columna == 0.0:
				j.sonido.toca_en("portazo", 178.0)
				j.sacudir(0.5)
				estado.emit("cae_columna")
			columna = minf(1.0, columna + dt / a.m_cae)
	elif not _cayo:
		_cayo = true
		j.sacudir(1.0)
		j.sonido.toca_en("revienta", 110.0)
		j.sonido.toca_en("golpe", 110.0)
		for i in 60:
			j.manchas.suelta(Vector3(randf_range(30, 180), Datos.PISO - randf() * 20.0, randf_range(-10, 40)), Vector3(randf_range(-60, 60), randf_range(-90, -20), randf_range(-30, 30)), randf_range(1.0, 3.0), Color8(150, 146, 136), randf_range(0.8, 1.8), 0.7)
		estado.emit("columna")
	else:
		for q in tentaculos: # caen y quedan tirados
			q.muerto = true
			q.v += 500.0 * dt
			var m := _tirado(q)
			q.p = Vector2(lerpf(q.p.x, m.x, minf(1.0, dt * 3.0)), minf(m.y, q.p.y + q.v * dt))
	if t > 3.6 and _cayo:
		modo = "muerto"
		for q in tentaculos:
			q.muerto = true
			q.p = _tirado(q)
		estado.emit("muerto")

## Tiembla el edificio: del techo caen polvo y pedazos, sobre todo arriba de la columna.
func _tiembla(dt: float) -> void:
	var k := 1.0 - t / j.ajustes.m_tiembla
	j.sacudir(0.18 + 0.3 * k)
	_rumor -= dt
	if _rumor <= 0.0:
		_rumor = randf_range(0.32, 0.52)
		j.sonido.toca_en("golpe", randf_range(200, 700))
	for i in 5:
		if randf() < 40.0 * dt * k + 0.25:
			j.manchas.suelta(Vector3(randf_range(10, 910), Datos.TECHO + 2.0, randf_range(-20, 70)), Vector3(randf_range(-4, 4), randf_range(10, 30), 0), 1.0, Color8(176, 170, 156), randf_range(1.6, 2.6), randf_range(0.1, 0.4))
	if randf() < 5.0 * dt * k + 0.02:
		var g := randi_range(110, 150)
		j.manchas.suelta(Vector3(randf_range(150, 210) if randf() < 0.55 else randf_range(10, 910), Datos.TECHO + 2.0, randf_range(-10, 60)), Vector3(randf_range(-15, 15), 10, 0), randf_range(2, 5), Color8(g, g - 4, g - 14), 2.2)

# ---------- el dibujo ----------

func _cuadro(n: String, cuantos: int, fps: float, s: float, repite := true) -> String:
	var i := int(s * fps)
	return "%s_%d" % [n, i % cuantos if repite else mini(cuantos - 1, i)]

func _dibuja() -> void:
	_dib.empezar()
	var k := "asc_muere_27"
	if modo == "muere":
		k = _cuadro("asc_muere", 28, 12.0, t, false)
	elif modo != "muerto":
		k = _cuadro("asc_grita", 12, 14.0, 1.2 - _grita, false) if _grita > 0.0 else _cuadro("asc_herido", 6, 16.0, 0.4 - _dolor, false) if _dolor > 0.0 else _cuadro("asc_cuerpo", 24, 10.0, j.tiempo)
	_dib.pone(k, 557, 111, Datos.FONDO + 8.0, false, _golpe)
	for q in tentaculos:
		if q.modo == "guardado" or (q.modo == "cortado" and modo == "muerto"):
			continue
		var c := _curva(q)
		var hasta := c.size()
		if q.modo == "cortado": # el que se cortó se retrae
			hasta = maxi(4, c.size() - 1 - int(q.t * 30.0))
		_dib.tentaculo(c, hasta, q.golpe)
		if q.modo == "cortado":
			continue
		var fin: Vector4 = c[hasta - 1]
		var antes: Vector4 = c[hasta - 3]
		if q.rehen and _la_tiene >= 0.0: # la punta es Espe, enroscada
			var e := _cuadro("espe_atrapa", 8, 14.0, _la_tiene, false) if _la_tiene < 0.57 else _cuadro("espe_atrapada", 16, 12.0, _la_tiene)
			_dib.pone(e, fin.x - 1.0, fin.y - 23.0, 0.0, false, j.espe.golpe)
			continue
		var d := posmod(roundi(Vector2(fin.x - antes.x, fin.y - antes.y).angle() / (PI / 8.0)), 16)
		var amaga: bool = q.modo == "amaga"
		var n := 0 if q.muerto else int(j.tiempo * (14.0 if amaga else 10.0) + q.fase * 3.0) % (6 if amaga else 8)
		_dib.pone("%s%d_%d" % ["asc_amaga" if amaga else "asc_punta", d, n], fin.x - 16.0, fin.y - 16.0, fin.z - 0.5, false, q.golpe)
	_dib.listo()

## Lo que brilla solo: los ojos y la punta que está por golpear. [lugar en el plano, radio, color].
func brillos() -> Array:
	var l := []
	if modo in ["nada", "muerto"]:
		return l
	for e: Array in [[10, 12], [33, 9], [26, 20], [8, 31], [37, 34], [12, 50], [35, 55]]:
		l.append([j.al_plano(Vector4(558 + e[0], 112 + e[1], Datos.FONDO + 6.0, 0)), 5.0, Color(0.31, 1.0, 0.55) * (0.1 if modo == "muere" else 0.2)])
	for q in tentaculos:
		if q.modo == "amaga":
			l.append([q.p, 10.0, Color(1.0, 0.47, 0.35) * (0.5 + 0.3 * sin(j.tiempo * 20.0))])
	return l
