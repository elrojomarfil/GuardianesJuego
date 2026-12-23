class_name Bajada
extends Escalera
## La bajada del 5 a la planta baja de un tirón: se abren puertas y salen vecinos corriendo, el cuadrúpedo baja por las paredes y dos veces la
## acorrala en un descanso, a la rubia del 2º hay que arrancársela a los poseídos, y en el 1º el cuadrúpedo sube por la escalera hasta que revienta.
## Acorralada, Josefa se frena y se juega de verdad: la palanca apunta (la linterna y la pistola van juntas) y ACCIÓN dispara. El cuadrúpedo corre
## por las paredes y el techo del descanso; antes de tirarse encima se agazapa y sisea: ahí hay que pegarle. Con la rubia, apretar rápido para tirar.

const CIUDAD := 100.0 ## alto de un piso
const ALTO_2 := ARRIBA + 300.0 ## el palier del 2º, donde está la rubia
const JO := 44.0 ## dónde se para Josefa en ese palier
const RINCON := [Vector2(-16, -58), Vector2(32, -86), Vector2(108, -88), Vector2(113, -80), Vector2(113, -22)] ## por dónde corre el cuadrúpedo en un descanso, desde el
## medio del hueco y el piso: la panza del tramo de arriba, el techo y la pared. En los descansos de la izquierda va espejado
const ANGULOS := [-0.45, -0.2, 0.0, 0.3, 0.6, 0.9, 1.2, 1.5] ## los de los dibujos de apuntar

var barra := {} ## lo que se está jugando: tipo ("caza", "forcejeo", "final"), t, fin...
var _vecinos := Dibujos.new()
var _zombis := Dibujos.new()
var _gotas := Manchas.new()
var _corren: Array[Dictionary] = []
var _eventos: Array = []
var _abiertas := {}
var _aprieta := false
var _tiro := 0.0 ## el fogonazo
var _luces: Array = [] ## [x, y, cuánto] de los celulares y los tiros
var _brillan: Array = []
var _blanco := Vector2.INF ## a qué le apunta, en el hueco
var _celular := Vector2.INF
var _celular_v := 0.0
var _jadea := 0.4
var _musica_t := -1.0
var _r := {} ## el cuadrúpedo
var _mira := 0.0 ## para dónde apunta, en radianes: 0 es derecho y para arriba es positivo
var _mira_cara := 1
var _palanca := Vector2.ZERO
var _bala: Array = [] ## el trazo del último tiro
var _tiro_ya := false ## ya disparó alguna vez: no hace falta decirle cómo
var _rubia := {}
var _rubia_t := 0.0
var _final_t := 0.0
var _acido: Array[Dictionary] = []
var _charcos: Array[Dictionary] = []

func armar(juego: Juego, malla: String) -> void:
	super(juego, malla)
	_vecinos.preparar("vecinos", preload("res://arte/vecinos.png"), preload("res://arte/vecinos-n.png"))
	_zombis.preparar("poseidos", preload("res://arte/poseidos.png"), preload("res://arte/poseidos-n.png"))
	_gotas.piso = 1e9
	for n: Node3D in [_zombis, _vecinos, _gotas]:
		add_child(n)
	materiales.append_array([_zombis.material_override, _vecinos.material_override, _gotas.material])

func empezar(cuales: Array, para_arriba: bool) -> void:
	super(cuales, para_arriba)
	barra = {}
	_corren.clear()
	_abiertas = {}
	_aprieta = false
	_tiro = 0.0
	_celular = Vector2.INF
	_jadea = 0.4
	_musica_t = -1.0
	_r = {}
	_palanca = Vector2.ZERO
	_bala = []
	_tiro_ya = false
	j.hud.apunta = true
	_rubia = {}
	_acido.clear()
	_charcos.clear()
	_gotas.limpiar_sangre()
	j.partida.hecho.ramirezMuerto = false
	_rubia_t = _cuando(ALTO_2)
	_final_t = _cuando(ARRIBA + 400.0)
	var s := j.sonido
	_eventos = [[2.7, _abre.bind(1)], [2.85, _sale.bind("padre", 1)], [3.2, _sale.bind("madre", 1)], [3.2, s.toca.bind("llanto-bebe")], [3.5, s.toca.bind("solloza")], [3.6, s.toca.bind("grito-mujer", 0.7)],
		[8.4, _abre.bind(2)], [8.55, _sale.bind("cuarenton", 2)], [8.55, s.toca.bind("grito-hombre")]]
	for q: float in [1.0, 5.0, 9.5, 16.5, 20.0]: # gritos de otros pisos
		_eventos.append([q, s.toca.bind("grito-lejos")])
	_eventos.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])

# ---------- el camino ----------

func _arma_camino() -> void:
	var a := j.ajustes
	_baja_por(_tramos, 84.0, 0, a.escalera_camina * a.b_rapido * a.b_corre, a.escalera_pasos * a.b_rapido, func(s: float) -> String: return _cuadro("corre", 16, 20.0, s), "josefal")
	_para(0.6, 84, palier(pisos.size() - 1), 1, 1)

## Un recorrido escaleras abajo desde el palier i hasta el fondo, corriendo en los palieres.
func _baja_por(l: Array[Dictionary], desde: float, i0: int, v: float, ritmo: float, llano: Callable, quien: String) -> void:
	var anda := func(a: float, b: float, y: float) -> void:
		var cara := 1 if b >= a else -1
		l.append({"dura": absf(b - a) / v, "y": y, "lugar": func(s: float) -> Dictionary: return {"x": a + cara * v * s, "y": y, "cara": cara, "clave": llano.call(s), "oy": 47}})
	var baja := func(x: float, y: float, cara: int) -> void:
		l.append({"dura": 10.0 / ritmo, "tramo": true, "lugar": func(s: float) -> Dictionary:
			var k := minf(10.0, s * ritmo)
			return {"x": x + cara * 8.0 * k, "y": y + 5.0 * k, "cara": cara, "clave": "%s_baja_%d" % [quien, int(k * 4.0) % 8], "oy": 46, "s": k}})
	for i in range(i0, pisos.size() - 1):
		var y := palier(i)
		anda.call(desde if i == i0 else 44.0, 36.0, y)
		baja.call(36.0, y, -1)
		anda.call(-44.0, -36.0, y + 50.0)
		baja.call(-36.0, y + 50.0, 1)
	anda.call(44.0, 84.0, palier(pisos.size() - 1))

## A los cuántos segundos de camino llega al palier que está a la altura y.
func _cuando(y: float) -> float:
	var a := 0.0
	for q in _tramos:
		if not q.has("tramo") and absf(float(q.get("y", -1.0)) - y) < 0.5:
			return a
		a += q.dura
	return INF

func _abierta(i: int) -> bool:
	if i == 0:
		return t < 0.9
	if i == pisos.size() - 1:
		return en(_tramos, va).i == _tramos.size() - 1
	return _abiertas.has(i)

func _abre(i: int) -> void:
	_abiertas[i] = true
	j.sonido.toca("puerta-abre")
	j.sonido.toca("portazo", 0.6)

func _sale(quien: String, i: int) -> void:
	_corre(quien, "corre", 82.0, i, 96.0)

func _corre(quien: String, como: String, desde: float, i: int, v: float) -> void:
	var l: Array[Dictionary] = []
	_baja_por(l, desde, i, v, 6.0, func(s: float) -> String: return "%s_%s_%d" % [quien, como, int(s * 20.0) % 16], quien)
	_corren.append({"tramos": l, "t": 0.0, "dura": dura(l), "paso": -1})

# ---------- un cuadro ----------

func toque(e: Dictionary) -> void:
	_palanca = e.palanca
	_aprieta = e.accion_toco
	if barra.get("tipo", "") == "forcejeo":
		_aprieta = _aprieta or e.salto or (e.toque as Vector2).x >= 0.0

func paso(dt: float, _saltea: bool) -> void: # no se saltea: se juega
	t += dt
	_tiro = maxf(0.0, _tiro - dt)
	j.hud.apunta = barra.get("tipo", "") != "forcejeo"
	j.hud.apuntando = _apunta()
	_blanco = Vector2.INF
	_luces = []
	_brillan = []
	if barra.is_empty():
		va += dt
	else:
		_juega(dt)
	while not _eventos.is_empty() and _eventos[0][0] <= va:
		(_eventos.pop_front()[1] as Callable).call()
	if t >= _jadea:
		_jadea = t + 1.7 * randf_range(0.9, 1.1)
		j.sonido.toca("respira", 1.0, randf_range(0.96, 1.04))
	if not _cerro and t > 0.9:
		_cerro = true
		j.sonido.toca("puerta-cierra")
	var p := en(_tramos, va)
	if barra.is_empty():
		_pisa(p, dt, 0.22)
	if not _abrio and p.i == _tramos.size() - 1:
		_abrio = true
		j.sonido.toca("puerta-abre")
	cam_y = clampf(p.y - (ARRIBA + 50.0), 0.0, CIUDAD * (pisos.size() - 2))
	position.y = cam_y
	_puertas(dt)
	_mutado.empezar()
	_vecinos.empezar()
	_zombis.empezar()
	_paso_bicho(dt, p)
	_paso_acido(dt)
	_paso_rubia(dt)
	_paso_vecinos(dt)
	_gotas.paso(dt)
	_mutado_tirado()
	_mutado.listo()
	_vecinos.listo()
	_zombis.listo()
	_pone_a_las_dos(p)
	j.hud.barra = _que_muestra()
	if va >= dura(_tramos):
		j.hud.barra = {}
		j.hud.apunta = false
		j.hud.apuntando = false
		terminar()

func _paso_vecinos(dt: float) -> void:
	for q in _corren:
		q.t += dt
		if q.t > q.dura:
			continue
		var p := en(q.tramos, q.t)
		if p.tramo and int(p.s) != q.paso and p.s < 10.0:
			q.paso = int(p.s)
			if q.paso % 2 == 0:
				j.sonido.toca("pasos-escalera", 0.45)
		_pone_vecino(p.clave, p.x - (23.0 if p.cara > 0 else 22.0), p.y - p.oy, p.cara < 0)
	if _celular != Vector2.INF: # el de la rubia, tirado y prendido
		if _celular.y < ALTO_2:
			_celular_v += 400.0 * dt
			_celular.y = minf(ALTO_2, _celular.y + _celular_v * dt)
		else:
			_luces.append([_celular.x, _celular.y - 3.0, 1.25])

func _pone_vecino(clave: String, x: float, y: float, vuelta: bool, se_ve := 1.0) -> void:
	_vecinos.pone(clave, x, y, 0.0, vuelta, 0.0, 0.0, se_ve)
	var l: Variant = Datos.cuadros.celular.get(clave)
	if l:
		_luces.append([x + (_vecinos.medida(clave).x - 1.0 - l[0] if vuelta else l[0]), y + l[1], 1.0])

## Josefa, corriendo, tirando de la rubia o apuntando; y Espe atrás.
func _pone_a_las_dos(p: Dictionary) -> void:
	var o := {"clave": p.clave, "x": p.x - (23.0 if p.cara > 0 else 22.0), "y": p.y - p.oy, "cara": p.cara}
	if not barra.is_empty():
		if barra.tipo == "forcejeo":
			o = _tironeando(p)
		else:
			o = _apuntando(p.x, p.y)
	j.josefa.visible = true
	j.josefa.poner_en(o.clave, LUGAR + o.x, o.y - cam_y, o.cara)
	var l := j.josefa.lampara
	if _apunta(): # la linterna va adonde apunta
		j.josefa.lampara.z = -_rumbo().angle()
	elif _blanco != Vector2.INF:
		j.josefa.lampara.z = -(Vector2(LUGAR + _blanco.x, _blanco.y - cam_y) - Vector2(l.x, l.y)).angle()
	if _tiro > 0.0:
		_luces.append([l.x - LUGAR + o.cara * 14.0, l.y + cam_y, 3.0])
		for i in 7: # el trazo de la bala
			if _bala:
				_brilla((_bala[0] as Vector2).lerp(_bala[1], (i + 0.5) / 7.0), 3.0, Color(0.7, 0.55, 0.3) * (_tiro / 0.07))
	if _apunta(): # Espe se arrima y se tapa la cara atrás de Josefa
		_espe_cerca = minf(1.0, _espe_cerca + get_process_delta_time() * 2.5)
		if j.partida.espe:
			var q := en(_tramos, maxf(0.0, va - j.ajustes.b_espe * (1.0 - _espe_cerca)))
			var k := ("espe_asustada_%d" % (int(t * 6.0) % 4)) if _espe_cerca >= 1.0 else "espe_corre_%d" % (int(t * 18.0) % 12)
			var m := j.espe.medida(k)
			j.espe.visible = true
			j.espe.poner(k, LUGAR + q.x + barra.get("s", 1) * 21.0 * _espe_cerca - m[2] / 2.0, q.y - cam_y - m[3] + 4.0, barra.get("s", 1) > 0)
			return
	_espe_cerca = 0.0
	_pone_a_espe(j.ajustes.b_espe, not barra.is_empty())

var _espe_cerca := 0.0

## Si se la maneja: apunta y dispara cuando quiere.
func _apunta() -> bool:
	return barra.get("tipo", "") in ["caza", "final"]

## Para dónde sale el tiro.
func _rumbo() -> Vector2:
	return Vector2(cos(_mira) * _mira_cara, -sin(_mira))

func _hombro() -> Vector2:
	var p := en(_tramos, va)
	return Vector2(p.x + _mira_cara * 4.0, p.y - 31.0)

## La palanca manda. Si pasa cerca del cuadrúpedo, la mano se le va sola un poco para ese lado.
func _paso_mira(dt: float) -> void:
	var d := _palanca
	if d.length() > 0.35:
		if absf(d.x) > 0.12 * d.length():
			_mira_cara = 1 if d.x > 0.0 else -1
		if _blanco != Vector2.INF:
			var al := _blanco - _hombro()
			if absf(d.angle_to(al)) < j.ajustes.b_ayuda:
				d = Vector2.from_angle(d.angle() + d.angle_to(al) * 0.8)
				_mira_cara = 1 if d.x > 0.0 else -1
		_mira = lerpf(_mira, clampf(atan2(-d.y, absf(d.x)), -1.25, 1.55), minf(1.0, dt * j.ajustes.b_mira_vel))

## Si un tiro así le da a algo que está en c y mide r.
func _da_en(c: Vector2, r: float) -> bool:
	var al := c - _hombro()
	return absf(_rumbo().angle_to(al)) < atan2(r, maxf(12.0, al.length())) + 0.06

func _apuntando(x: float, y: float) -> Dictionary:
	var i := 0
	for k in ANGULOS.size():
		if absf(ANGULOS[k] - _mira) < absf(ANGULOS[i] - _mira):
			i = k
	var clave := "josefa_lapunta%d_%d" % [i, 1 if _tiro > 0.0 else 0]
	var m := j.josefa.medida(clave)
	return {"clave": clave, "cara": _mira_cara, "x": x - 23.0 if _mira_cara > 0 else x - (m[2] - 23.0), "y": y - (m[3] - 5.0)}

func luces(pone: Callable) -> void:
	for q: Array in _luces:
		var k: float = q[2]
		pone.call(Vector3(LUGAR + q[0], q[1] - cam_y, -8.0), 64.0 * minf(2.0, k), Vector3(0.8, 0.86, 0.95) * minf(k, 2.2), 0.4)
	super(pone)

## El tramo por donde bajó Josefa no le tapa la luz cuando le apunta al cuadrúpedo, que sube por el de abajo.
func losas(cam_x: float) -> PackedVector4Array:
	var r := super(cam_x)
	if _r.get("fase", "") == "final":
		var y := ARRIBA + CIUDAD * (pisos.size() - 3) + 59.0 - cam_y
		for i in r.size():
			if absf(r[i].y - y) < 1.0 and absf(r[i].x - (LUGAR - 32.0 - cam_x)) < 1.0:
				r[i] = Vector4.ZERO
	return r

## Lo que brilla solo, en la pantalla del mundo: [lugar, radio, color].
func brillos() -> Array:
	return _brillan.map(func(q: Array) -> Array: return [Vector2(LUGAR + q[0].x, q[0].y - cam_y), q[1], q[2]])

func _brilla(p: Vector2, r: float, c: Color) -> void:
	_brillan.append([p, r, c])

## De tan cerca, el haz a pleno lavaría a los que tiran de la rubia.
func cuanta_luz() -> float:
	return 0.5 if barra.get("tipo", "") == "forcejeo" else 1.0

# ---------- lo que se juega ----------

func _empieza_barra(tipo: String) -> void:
	barra = {"tipo": tipo, "t": 0.0, "fin": "", "ft": 0.0, "pausa": 0.25, "p": 0.0, "tiron": 0.0, "tiros": 0, "espera": 0.0}
	_aprieta = false

func _juega(dt: float) -> void:
	match barra.tipo:
		"caza": _juega_caza(dt)
		"forcejeo": _juega_forcejeo(dt)
		"final": _juega_final(dt)
	_aprieta = false

## Un tiro adonde apunta. Devuelve si le dio al que está en c.
func _tira(c: Vector2, r: float) -> bool:
	if not _aprieta or barra.pausa > 0.0:
		return false
	barra.pausa = j.ajustes.b_espera
	_tiro_ya = true
	_dispara()
	var o := _hombro()
	var da := c != Vector2.INF and _da_en(c, r)
	var hasta := o + _rumbo() * (o.distance_to(c) if da else 150.0)
	if not da: # pega en el revoque
		var k := 1.0
		for borde: Array in [[X0 + 6.0, o.x, hasta.x], [X1 - 6.0, o.x, hasta.x]]:
			if (borde[2] - borde[0]) * (borde[1] - borde[0]) < 0.0:
				k = minf(k, (borde[0] - borde[1]) / (borde[2] - borde[1]))
		hasta = o.lerp(hasta, k)
		for i in 7:
			_gotas.suelta(Vector3(hasta.x, hasta.y, 0), Vector3(randf_range(-30, 30), randf_range(-40, 10), randf_range(-20, 10)), randf_range(0.8, 1.6), Color(0.4, 0.4, 0.38), 0.5, 0.6)
	_bala = [o + _rumbo() * 18.0, hasta]
	return da

func _dispara() -> void:
	_tiro = 0.07
	j.sacudir(0.15)
	j.partida.balas = maxi(0, j.partida.balas - 1)
	j.sonido.toca("pistola", 0.9)

func _corre_barra(dt: float) -> void:
	barra.t += dt
	barra.pausa -= dt

func _la_alcanza() -> void:
	var p := j.partida
	p.vida = maxf(1.0, p.vida - 1.0) # la lastima, pero acá no la mata
	j.josefa.inmune = 1.1
	j.sacudir(0.5)
	j.sonido.toca("herida")

func _que_muestra() -> Dictionary:
	if barra.is_empty() or barra.espera > 0.0 or barra.fin == "muerto" or (barra.tipo == "forcejeo" and barra.fin == "bien"):
		return {}
	var a := j.ajustes
	if barra.tipo == "forcejeo":
		return {"texto": "SE LA LLEVAN" if barra.fin != "" else "¡TIRÁ!", "mal": barra.fin != "", "lleno": minf(1.0, barra.p), "tiempo": maxf(0.0, 1.0 - barra.t / a.f_dura)}
	return {} if _tiro_ya else {"ayuda": true}

# ---------- el cuadrúpedo por las paredes ----------

func _sangra(p: Vector2, n: int, verde := false) -> void:
	for i in n:
		var a := randf() * TAU
		var v := randf_range(30, 120)
		_gotas.suelta(Vector3(p.x, p.y, randf_range(-4, 4)), Vector3(cos(a) * v, sin(a) * v - 40.0, randf_range(-20, 40)), 1.2, Color(0.49, 1.0, 0.65) if verde and randf() < 0.3 else Color(randf_range(0.5, 0.72), 0.08, 0.13), 0.7, 0.7)

func _paso_bicho(dt: float, p: Dictionary) -> void:
	var a := j.ajustes
	if t < a.b_aparece:
		return
	if _r.is_empty():
		var n := randi_range(2, 4)
		var saltos := []
		var fin := dura(_tramos) - 3.0
		for i in n:
			saltos.append(a.b_aparece + 2.5 + (fin - a.b_aparece - 2.5) * (i + randf_range(0.2, 0.8)) / n)
		_r = {"y": cam_y - 58.0, "lado": 1, "fase": "pared", "ft": 0.0, "corre": true, "mt": 0.0, "md": 1.2, "k": 1.4, "saltos": saltos, "van": 0, "paso": 0.0, "retro": -99.0, "tiron": 0.0, "ph": 0.0, "escupe": t + randf_range(3.2, 5.5), "tiembla": 0.0}
		_musica_t = t + 5.5
		j.sonido.toca("miedo-fx")
		j.sonido.toca("mutado-ataca")
		j.sacudir(0.3)
	if _musica_t > 0.0 and t > _musica_t:
		_musica_t = -1.0
		j.sonido.musica("ramirez")
	_r.ft += dt
	_r.mt += dt
	if _r.fase == "final":
		_paso_final(dt)
		return
	if va >= _final_t and barra.is_empty() and _r.fase == "pared":
		_empieza_final()
		return
	if _r.fase == "pared" and barra.is_empty() and _r.van < a.b_rincones.size() and va >= _cuando(ARRIBA + a.b_rincones[_r.van]):
		_empieza_caza()
	if _r.fase == "caza":
		_paso_caza(dt)
		_dibuja_caza()
		return
	var atras := maxf(0.0, 1.0 - (t - _r.retro) / 2.2) * 70.0
	var meta: float = p.y - 58.0 - atras - 24.0 * (sin(t * 2.1) * 0.75 + sin(t * 5.3 + 1.0) * 0.35)
	if _r.mt > _r.md: # a los tirones: quieto, arranca, a veces retrocede
		_r.mt = 0.0
		_r.corre = not _r.corre
		_r.md = randf_range(0.25, 0.8) if _r.corre else randf_range(0.1, 0.45)
		_r.k = randf_range(0.9, 2.1)
		if randf() < 0.35:
			_r.tiron = 0.16
	_r.tiron = maxf(0.0, _r.tiron - dt)
	var lejos: float = meta - _r.y
	var v: float = -170.0 if _r.tiron > 0.0 else 0.0 if not _r.corre and lejos < 60.0 else clampf(lejos * 2.6 * _r.k, -160.0 if t - _r.retro < 0.6 else -20.0, 245.0 * _r.k)
	_r.y += v * dt
	var anda := absf(v) > 8.0
	_r.tiembla = randf_range(-1.5, 1.5) if anda or not _r.corre else 0.0
	if anda:
		_r.ph += dt * minf(2.6, absf(v) / 18.0)
		_r.paso -= dt
		if _r.fase == "pared" and _r.paso <= 0.0:
			_r.paso = 0.32
			j.sonido.toca("mutado-pasos", 0.8)
	if _r.fase == "pared" and barra.is_empty():
		if t >= _r.escupe:
			_r.escupe = t + randf_range(3.2, 5.5)
			_escupe()
		if not _r.saltos.is_empty() and t >= _r.saltos[0]:
			_r.saltos.pop_front()
			_r.fase = "salto"
			_r.ft = 0.0
			j.sonido.toca("mutado-sisea")
	elif _r.fase == "salto" and _r.ft > 0.38:
		_r.fase = "pared"
		_r.ft = 0.0
		_r.lado = -_r.lado
		j.sonido.toca("golpe")
		j.sacudir(0.15)
	_dibuja_pared()

func _dibuja_pared() -> void:
	var clave := "mutado_pared_%d" % (int(_r.ph * 32.0) % 32)
	var m := _mutado.medida(clave)
	var c: Vector2
	if _r.fase == "pared": # cabeza abajo, con las patas contra la pared
		c = Vector2((X1 - m.x / 2.0 + 3.0) if _r.lado > 0 else (X0 + m.x / 2.0 - 3.0), _r.y) + Vector2(_r.tiembla * 0.5, _r.tiembla)
		_mutado.pone_girado(clave, c, 0.0, _r.lado < 0, true, 0.35 if t - _r.retro < 0.2 else 0.0)
	else: # cruza el hueco de una pared a la otra
		var k := minf(1.0, _r.ft / 0.38)
		c = Vector2(lerpf(_r.lado * 92.0, -_r.lado * 92.0, k), _r.y - sin(PI * k) * 26.0)
		_mutado.pone_girado("mutado_salto_%d" % mini(4, 1 + int(k * 4.0)), c, 0.0, _r.lado > 0, false)
	for q: Vector2 in [Vector2(-6, 6), Vector2(-2, -4), Vector2(-9, -9)]:
		_brilla(c + Vector2(q.x * -_r.lado, q.y), 4.0, Color(0.2, 0.6, 0.34) * (0.7 + 0.3 * sin(t * 6.0 + q.x)))

# ---------- acorraladas en un descanso ----------

## El lugar del rincón a los u píxeles de recorrido: [punto, para dónde es "arriba" ahí].
func _en_el_rincon(u: float) -> Array:
	var y: float = _r.piso
	for i in RINCON.size() - 1:
		var a: Vector2 = RINCON[i]
		var b: Vector2 = RINCON[i + 1]
		var l := a.distance_to(b)
		if u <= l or i == RINCON.size() - 2:
			var p := a.lerp(b, clampf(u / l, 0.0, 1.0))
			var n := -(b - a).orthogonal().normalized() # hacia adentro; en las esquinas gira de a poco
			var otro := i + 1 if u > l - 12.0 else i - 1 if u < 12.0 else i
			if otro != i and otro >= 0 and otro < RINCON.size() - 1:
				var m: Vector2 = -((RINCON[otro + 1] as Vector2) - RINCON[otro]).orthogonal().normalized()
				n = n.lerp(m, 0.5 * (1.0 - minf(u, l - u) / 12.0)).normalized()
			return [Vector2(p.x * barra.s, y + p.y), Vector2(n.x * barra.s, n.y)]
		u -= l
	return []

static func _largo_del_rincon() -> float:
	var l := 0.0
	for i in RINCON.size() - 1:
		l += (RINCON[i] as Vector2).distance_to(RINCON[i + 1])
	return l

func _empieza_caza() -> void:
	var p := en(_tramos, va)
	_r.van += 1
	_r.fase = "caza"
	_r.piso = p.y
	_empieza_barra("caza")
	barra.merge({"s": 1 if p.x > 0.0 else -1, "aguanta": j.ajustes.b_aguanta[_r.van - 1], "zarpazos": 0, "golpe": -9.0}, true)
	_r.u = _largo_del_rincon() * (0.85 if _r.lado == barra.s else 0.1)
	var c := _cuerpo(_r.u)
	_r.de = Vector2(_r.lado * 102.0, _r.y)
	_r.a = c
	_r.sentido = 1.0
	_hace("entra", 0.45)
	_r.moves = 2
	_mira_cara = 1 if c.x > p.x else -1
	_mira = 0.3
	j.sonido.toca("mutado-ataca")
	j.sacudir(0.25)

func _hace(que: String, cuanto: float) -> void:
	_r.modo = que
	_r.mt = 0.0
	_r.md = cuanto

## Dónde queda el medio del cuerpo, prendido del rincón.
func _cuerpo(u: float) -> Vector2:
	var q := _en_el_rincon(u)
	return q[0] + q[1] * 18.0

## A otro lado del rincón, lejos de donde está.
func _se_muda() -> void:
	var l := _largo_del_rincon()
	_r.meta = randf_range(0.02, 0.98) * l
	if absf(_r.meta - _r.u) < l * 0.3:
		_r.meta = fposmod(_r.u + l * 0.5, l)
	_hace("anda", 9.0)

func _paso_caza(dt: float) -> void:
	var a := j.ajustes
	var ella := _hombro() + Vector2(0, 8)
	match _r.modo:
		"entra", "cae":
			var k := minf(1.0, _r.mt / _r.md)
			_r.c = (_r.de as Vector2).lerp(_r.a, k) - Vector2(0, sin(PI * k) * (18.0 if _r.modo == "entra" else 8.0))
			if k >= 1.0:
				j.sonido.toca("golpe")
				j.sacudir(0.12)
				if _r.modo == "cae":
					_se_muda()
				else:
					_hace("quieto", 0.4)
		"anda":
			var antes: float = _r.u
			_r.u = move_toward(_r.u, _r.meta, a.b_bicho_vel * (0.75 + 0.5 * absf(sin(t * 7.0))) * dt)
			_r.sentido = signf(_r.u - antes)
			_r.ph += absf(_r.u - antes) / 46.0
			_r.paso -= dt
			if _r.paso <= 0.0:
				_r.paso = 0.26
				j.sonido.toca("mutado-pasos", 0.9)
			if randf() < 6.0 * dt: # el revoque que se desprende
				_gotas.suelta(Vector3(_en_el_rincon(_r.u)[0].x, _en_el_rincon(_r.u)[0].y + 2.0, 0), Vector3(0, 10, 0), 1.2, Color(0.35, 0.35, 0.33), 0.8, 0.8)
			if _r.u == _r.meta:
				_r.moves -= 1
				_hace("tensa" if _r.moves <= 0 else "quieto", a.b_avisa if _r.moves <= 0 else randf_range(0.3, 0.65))
				if _r.modo == "tensa":
					j.sonido.toca("mutado-sisea")
		"quieto":
			if _r.mt > _r.md:
				_se_muda()
		"tensa":
			if _r.mt > _r.md:
				_r.de = _cuerpo(_r.u)
				_hace("salta", 0.34)
				j.sonido.toca("mutado-ataca")
		"salta":
			var k := minf(1.0, _r.mt / _r.md)
			_r.c = (_r.de as Vector2).lerp(ella, k * k)
			if k >= 1.0:
				barra.zarpazos += 1
				_la_alcanza()
				_rebota()
		"herido":
			if _r.mt > _r.md:
				_se_muda()
		"huye":
			_r.u = move_toward(_r.u, 0.0 if _r.sentido < 0.0 else _largo_del_rincon(), a.b_bicho_vel * 1.5 * dt)
			_r.ph += dt * 5.0
			if _r.mt > _r.md: # se va para arriba y sigue por la pared
				_r.fase = "pared"
				_r.lado = barra.s
				_r.y = _r.piso - 96.0
				_r.retro = t
				_r.corre = true
				_r.mt = 0.0
				_r.md = 1.0
				_r.escupe = maxf(_r.escupe, t + 1.6)
				_r.saltos = _r.saltos.filter(func(q: float) -> bool: return q > t)
				barra = {}
				return
	if _r.modo not in ["entra", "cae", "salta"]:
		_r.c = _cuerpo(_r.u)
	_blanco = _r.c

## Sale despedido hasta el rincón.
func _rebota() -> void:
	_r.de = _r.c
	_r.u = _largo_del_rincon() * randf_range(0.45, 0.95)
	_r.a = _cuerpo(_r.u)
	_r.moves = randi_range(1, 2)
	_hace("cae", 0.4)
	if barra.zarpazos >= 2:
		_escapa()

func _escapa() -> void:
	_r.sentido = 1.0
	_r.u = clampf(_r.u, 0.0, _largo_del_rincon())
	_hace("huye", 0.55)

func _juega_caza(dt: float) -> void:
	_corre_barra(dt)
	_blanco = _r.get("c", Vector2.INF)
	_paso_mira(dt)
	if not _tira(_blanco if _r.modo != "huye" else Vector2.INF, j.ajustes.b_bicho_radio):
		return
	_sangra(_r.c, 26, true)
	j.sonido.toca("impacto")
	barra.golpe = t
	if _r.modo == "herido": # con uno alcanza hasta que se mueva
		return
	barra.aguanta -= 1
	j.sonido.toca("mutado-chilla")
	if barra.aguanta <= 0:
		if _r.modo in ["salta", "entra", "cae"]:
			_r.u = _largo_del_rincon() * 0.7
		_escapa()
	elif _r.modo in ["salta", "entra", "cae"]:
		_rebota()
	else:
		_r.moves = randi_range(1, 2)
		_hace("herido", 0.32)

func _dibuja_caza() -> void:
	if _r.fase != "caza":
		return
	var golpe := 0.35 if t - barra.golpe < 0.12 else 0.0
	var c: Vector2 = _r.c
	var clave := ""
	if _r.modo in ["entra", "cae", "salta"]:
		var k := minf(1.0, _r.mt / _r.md)
		var va_a: float = (_hombro().x if _r.modo == "salta" else _r.a.x) - _r.de.x
		clave = "mutado_golpeado_%d" % mini(2, int(_r.mt * 12.0)) if _r.modo == "cae" else "mutado_salto_%d" % mini(5, 1 + int(k * 5.0))
		var ang := 0.0
		if _r.modo == "salta":
			ang = clampf(atan2((_hombro().y + 8.0 - _r.de.y), absf(va_a) + 1.0), -1.0, 1.0) * signf(va_a)
		_mutado.pone_girado(clave, c, ang, va_a < 0.0, false, golpe)
		_brilla(c + Vector2(20.0 * signf(va_a), 0).rotated(ang), 6.0, Color(0.2, 0.7, 0.36))
		return
	var n: Vector2 = _en_el_rincon(_r.u)[1]
	var ang := n.angle() + PI / 2.0
	var eje := Vector2.from_angle(ang)
	var va_a := eje.dot(_hombro() - c)
	if _r.modo in ["anda", "huye"]:
		va_a = eje.dot(_cuerpo(clampf(_r.u + _r.sentido * 6.0, 0.0, _largo_del_rincon())) - _cuerpo(_r.u))
		clave = "mutado_corre_%d" % (int(_r.ph * 16.0) % 16)
	elif _r.modo == "herido":
		clave = "mutado_golpeado_%d" % mini(2, int(_r.mt * 12.0))
	elif _r.modo == "tensa": # levanta las manos y tiembla
		clave = "mutado_ataca_%d" % mini(3, int(_r.mt * 8.0))
		c += Vector2(randf_range(-1.4, 1.4), randf_range(-1.4, 1.4))
	else:
		clave = "mutado_quieto_%d" % (int(t * 8.0) % 10)
	c += n * (_mutado.medida(clave).y / 2.0 - 22.0)
	var se_ve := 1.0 - clampf(_r.mt / _r.md * 1.4 - 0.4, 0.0, 1.0) if _r.modo == "huye" else 1.0
	_mutado.pone_girado(clave, c, ang, va_a < 0.0, false, golpe, se_ve)
	var k := 1.0 + (1.6 + sin(t * 40.0) * 0.5 if _r.modo == "tensa" else 0.0) # los ojos: es lo que se ve en lo oscuro
	_brilla(c + eje * 24.0 * signf(va_a) + n * 1.0, 5.0 + k, Color(0.2, 0.62, 0.34) * k * se_ve)
	_brilla(c + n * 12.0, 6.0, Color(0.1, 0.42, 0.22) * se_ve)

# ---------- el ácido: siempre cae por donde ya pasaron ----------

func _escupe() -> void:
	var q := en(_tramos, maxf(0.0, va - j.ajustes.b_espe - randf_range(0.25, 0.8)))
	var a := Vector2(q.x, q.y)
	if q.has("s"): # sobre la pisada del escalón
		var k := clampf(roundf(q.s), 1.0, 9.0)
		a -= Vector2(q.cara * 8.0, 5.0) * (q.s - k)
	a.x += randf_range(-3, 3)
	var de := Vector2(_r.lado * 108.0, _r.y + 12.0)
	var dur := randf_range(0.5, 0.75)
	_acido.append({"p": de, "v": Vector2((a.x - de.x) / dur, (a.y - de.y - 130.0 * dur * dur) / dur), "t": 0.0, "dura": dur, "a": a})
	j.sonido.toca("mutado-sisea", 0.8)

func _humo(p: Vector2, vy: float, vida: float, s := 2.0) -> void:
	_gotas.suelta(Vector3(p.x, p.y, randf_range(-4, 4)), Vector3(randf_range(-4, 4), vy, 0), s, Color(0.2, 0.42, 0.18), vida, -0.02)

func _paso_acido(dt: float) -> void:
	for q: Dictionary in _acido.duplicate():
		q.t += dt
		q.v.y += 260.0 * dt
		q.p += q.v * dt
		_gotas.suelta(Vector3(q.p.x, q.p.y, 0), Vector3.ZERO, 3.0, Color(0.55, 1.0, 0.4), 0.05, 0.0, 0.8)
		_brilla(q.p, 9.0, Color(0.3, 0.7, 0.22))
		if randf() < 0.5:
			_humo(q.p, -6.0, 0.4, 1.2)
		if q.t >= q.dura:
			_acido.erase(q)
			_charcos.append({"p": q.a, "t": 0.0, "humo": 0.0, "gota": 0.3, "r": randf_range(4, 7), "come": 0})
			j.sonido.toca("acido")
			for i in 16:
				var an := -PI * randf()
				var v := randf_range(25, 80)
				_gotas.suelta(Vector3(q.a.x, q.a.y - 1.0, 0), Vector3(cos(an) * v, sin(an) * v, randf_range(-20, 20)), 1.0, Color(0.55, 1.0, 0.43), 0.6, 0.7, 0.7)
	for c in _charcos:
		c.t += dt
		if c.come < 5 and c.t > c.come * 0.32: # se come el concreto: queda el agujero
			c.come += 1
			_gotas.hueco(c.p, 2.0 + c.come, 2.0 + c.come)
		if c.t < 5.0:
			var k := minf(1.0, c.t * 6.0) * minf(1.0, (5.0 - c.t) / 1.2)
			_brilla(c.p + Vector2(0, -1), c.r + 5.0, Color(0.24, 0.6, 0.18) * k)
			c.humo -= dt
			if c.humo <= 0.0:
				c.humo = 0.07 / maxf(0.3, 1.0 - c.t / 5.0)
				_humo(c.p + Vector2(randf_range(-c.r, c.r), -2), -randf_range(14, 30), randf_range(1.0, 1.8), randf_range(1.5, 3.0))
				_gotas.suelta(Vector3(c.p.x + randf_range(-c.r, c.r), c.p.y - 1.0, randf_range(-6, 6)), Vector3.ZERO, 1.4, Color(0.55, 1.0, 0.36), 0.15, 0.0, 0.8 * k)
		if c.t > 0.8 and c.t < 6.0: # y gotea por abajo de la losa
			c.gota -= dt
			if c.gota <= 0.0:
				c.gota = randf_range(0.25, 0.7)
				_gotas.suelta(Vector3(c.p.x + randf_range(-3, 3), c.p.y + 7.0, 0), Vector3.ZERO, 1.2, Color(0.55, 1.0, 0.36), 0.45, 1.0, 0.8)

# ---------- la rubia del 2º ----------

func _paso_rubia(dt: float) -> void:
	var a := j.ajustes
	if _rubia.is_empty():
		if va >= _rubia_t - a.f_antes:
			_abre(3)
			_rubia = {"t": 0.0, "x": 0.0, "x0": 0.0, "cayo": false, "fin": "", "mal": 0.0, "lejos": false, "grune": 0.3, "libre": false, "z": [{"x": 0.0, "muere": -1.0}, {"x": 0.0, "muere": -1.0}]}
		return
	if _rubia.libre:
		return
	_rubia.t += dt
	if _rubia.fin == "" and barra.is_empty() and va >= _rubia_t:
		_rubia.x0 = _rubia.x if _rubia.x != 0.0 else 59.0
		_empieza_barra("forcejeo")
	if not _rubia.cayo and _rubia.t >= a.f_sale: # la agarran: suelta el celular y grita
		_rubia.cayo = true
		_celular = Vector2(_rubia.x + 14.0, ALTO_2 - 30.0)
		_celular_v = -40.0
		j.sonido.toca("rubia")
		j.sonido.toca("grune")
		j.luego(0.18, j.sonido.toca.bind("gordo", 1.0, 1.15))
	if _rubia.fin == "" and _rubia.cayo:
		_rubia.grune -= dt
		if _rubia.grune <= 0.0:
			_rubia.grune = randf_range(0.55, 1.05)
			j.sonido.toca("grune" if randf() < 0.5 else "gordo", 0.9, randf_range(0.95, 1.15))
	if _rubia.fin == "mal":
		_rubia.mal += dt
		if not _rubia.lejos and _rubia.mal > 1.2:
			_rubia.lejos = true
			j.sonido.toca("rubia", 0.45, 0.94)
		if _rubia.mal >= a.f_llevan + 0.3 and _rubia.lejos:
			_rubia.libre = true
			return
	_dibuja_rubia()

func _juega_forcejeo(dt: float) -> void:
	var a := j.ajustes
	if barra.fin == "bien":
		barra.ft += dt
		if barra.tiros < a.f_tiros.size() and barra.ft >= a.f_tiros[barra.tiros]: # a quemarropa, uno a cada uno
			var z: Dictionary = _rubia.z[barra.tiros]
			z.muere = 0.0
			_dispara()
			j.sacudir(0.35)
			_sangra(Vector2(z.x - 5.0, ALTO_2 - 36.0), 40, true)
			j.sonido.toca("muere", 1.0, 1.15 if barra.tiros else 0.95)
			barra.tiros += 1
		if not _rubia.libre and barra.ft >= a.f_levanta + 0.43:
			_rubia.escapa = true
			_corre("rubia", "huye", 31.0, 3, 106.0)
		if barra.ft >= a.f_sigue:
			_rubia.libre = true
			barra = {}
		return
	if barra.fin == "mal":
		barra.ft += dt
		if barra.ft >= a.f_pierde:
			barra = {}
		return
	barra.t += dt
	barra.p = maxf(0.0, barra.p - a.f_cae * dt)
	barra.tiron = maxf(0.0, barra.tiron - dt)
	if _aprieta:
		barra.p += a.f_golpe
		barra.tiron = 0.15
		j.sacudir(0.05)
	if barra.p >= 1.0:
		barra.fin = "bien"
		_rubia.fin = "bien"
		j.partida.hecho.rubiaSalvada = true
		j.sacudir(0.25)
		j.sonido.toca("impacto")
		j.sonido.toca("grune", 1.2, 1.1)
	elif barra.t >= a.f_dura:
		barra.fin = "mal"
		_rubia.fin = "mal"
		j.sonido.toca("gordo")
		j.sonido.toca("rubia")

func _anim(clave: String, s: float, repite := true) -> String:
	var a: Array = Datos.cuadros.anims[clave]
	var i := int(s * a[1])
	return "%s_%d" % [clave, i % int(a[0]) if repite else mini(int(a[0]) - 1, i)]

func _dibuja_rubia() -> void:
	var a := j.ajustes
	var y := ALTO_2 - 47.0
	var base := JO + 15.0
	var puerta := 82.0
	var ft: float = barra.get("ft", 0.0)
	var clave := ""
	var x := 0.0
	var zs := []
	var jugando: bool = barra.get("tipo", "") == "forcejeo"
	if _rubia.fin == "bien":
		x = lerpf(base, 31.0, smoothstep(0.0, 0.6, ft))
		clave = "rubia_suelta_%d" % mini(11, int(ft * 14.0)) if ft < 0.86 else "rubia_tapa_%d" % (int(t * 12.0) % 4) if ft < a.f_levanta else "rubia_levanta_%d" % mini(5, int((ft - a.f_levanta) * 14.0))
		if _rubia.has("escapa"):
			clave = ""
		for i in 2: # se les escapa y se le van encima a Josefa
			var z: Dictionary = _rubia.z[i]
			var tipo: String = ["poseido", "mujer"][i]
			if z.muere < 0.0:
				z.x = lerpf(base + 19.0 + 6.0 * i, JO + 23.0 + 9.0 * i, smoothstep(0.0, 0.45, ft))
				zs.append([z.x, _anim(tipo + "_ataca", ft * 0.8, false), 1.0, true])
			else:
				z.muere += get_process_delta_time()
				zs.append([z.x, _anim(tipo + "_sincabeza", z.muere, false), 1.0, false])
	elif _rubia.fin == "mal": # la arrastran puerta adentro hasta que se los traga la oscuridad
		x = base + 63.0 * smoothstep(0.0, 1.0, _rubia.mal / a.f_llevan)
		clave = "rubia_arrastrada_%d" % (int(_rubia.mal * 10.0) % 6)
		zs = [[x + 19.0, _anim("poseido_tira", t), 1.0, true], [x + 25.0, _anim("mujer_tira", t + 0.35), 1.0, true]]
	elif jugando:
		x = lerpf(_rubia.x0, base - barra.p * 4.0 - barra.tiron * 14.0, smoothstep(0.0, 0.2, barra.t))
		clave = "rubia_forcejea_%d" % (int(t * 12.0) % 12)
		zs = [[x + 19.0 + (1.0 if barra.tiron > 0.1 else 0.0), _anim("poseido_tira", t), 1.0, true], [x + 25.0, _anim("mujer_tira", t + 0.35), 1.0, true]]
	else: # sale corriendo, y los dos atrás la agarran en el palier, a la vista
		var s: float = _rubia.t
		if s < a.f_sale:
			x = lerpf(puerta, base + 3.0, s / a.f_sale)
			clave = "rubia_corre_%d" % (int(s * 20.0) % 16)
		else:
			var g := s - a.f_sale
			x = base + 3.0 + minf(1.0, g / 0.25) * 2.0
			clave = "rubia_agarrada_%d" % mini(5, int(g * 12.0)) if g < 0.5 else "rubia_forcejea_%d" % (int(t * 12.0) % 12)
		for i in 2:
			var desde: float = [0.08, 0.18][i]
			if s < desde:
				continue
			var tipo: String = ["poseido", "mujer"][i]
			var u := minf(1.0, (s - desde) / (a.f_sale + 0.16 * i - desde))
			zs.append([lerpf(puerta + 4.0 + 4.0 * i, x + 19.0 + 6.0 * i, u * u), _anim(tipo + "_ataca", (s - desde) * 1.3, false) if u < 1.0 else _anim(tipo + "_tira", t + i * 0.35), minf(1.0, (s - desde) / 0.12), true])
	_rubia.x = x
	var oscuro := func(fx: float) -> float: return 1.0 - clampf((fx - 80.0) / 12.0, 0.0, 1.0) if _rubia.fin == "mal" else 1.0
	for i in range(zs.size() - 1, -1, -1):
		var z: Array = zs[i]
		var se_ve: float = z[2] * oscuro.call(z[0])
		_rubia.z[i].x = z[0]
		_zombis.pone(z[1], z[0] - 22.0 - (_zombis.medida(z[1]).x - 46.0), y - i, 0.3 + i * 0.3, true, 0.0, 0.0, se_ve)
		if z[3]:
			_brilla(Vector2(z[0] + 1.0 + i, y + 15.5 + i * 1.5), 5.0, Color(0.05, 0.3, 0.13) * se_ve)
	if clave != "":
		_pone_vecino(clave, x - 22.0, y, true, oscuro.call(x - 6.0))
	if jugando:
		var quien: Dictionary = _rubia.z[mini(1, barra.tiros)]
		_blanco = Vector2(JO + 70.0, y + 20.0) if barra.fin == "bien" else Vector2(x + 24.0, y + 24.0)
		if quien.muere >= 0.0 and barra.tiros > 1 and ft > a.f_tiros[1] + 0.5:
			_blanco = Vector2.INF

## Josefa tira de la muñeca de la rubia; si se la arranca, apunta a quemarropa.
func _tironeando(p: Dictionary) -> Dictionary:
	var y := ALTO_2 - 47.0
	var o := {"clave": _cuadro("quieto", 6, 5.0, t), "cara": 1, "x": JO - 23.0, "y": y}
	if barra.fin == "":
		o.clave = _cuadro("tira", 8, 10.0, t)
		o.x += roundf(barra.p * 2.0) - (1.0 if barra.tiron > 0.1 else 0.0)
	elif barra.fin == "bien":
		if barra.ft < 0.5:
			o.clave = "josefal_arranca_%d" % mini(6, int(barra.ft * 14.0))
		elif _blanco != Vector2.INF:
			_mira_cara = 1
			_mira = atan2(p.y - 30.0 - _blanco.y, _blanco.x - JO)
			return _apuntando(JO, p.y)
	elif barra.ft < 0.3:
		o.clave = "josefal_tira_2"
		o.x += 2.0
	return o

# ---------- el final del cuadrúpedo ----------

## Dónde está cuando sube por el último tramo: u va de 0 (el descanso de abajo) a 1 (al lado de Josefa). [x, y, ángulo].
func _sube(u: float) -> Array:
	var y := ARRIBA + CIUDAD * (pisos.size() - 2)
	var a := Vector2(-74, y + 50.0)
	var b := Vector2(-44, y + 50.0)
	var c := Vector2(20, y + 10.0)
	var d := clampf(u, 0.0, 1.0) * (30.0 + b.distance_to(c))
	if d < 30.0:
		return [a + Vector2(d, 0), 0.0]
	return [b.lerp(c, (d - 30.0) / b.distance_to(c)), (c - b).angle()]

func _empieza_final() -> void:
	_r.fase = "final"
	_r.ft = 0.0
	_r.de = Vector2(_r.lado * 102.0, _r.y)
	_r.salta = true
	_r.u = 0.5
	_r.uv = 0.5
	_r.u0 = 0.5
	_r.vida = j.ajustes.b_final_vida
	_r.golpe = -9.0
	_r.zarpa = -9.0
	_r.muere = -1.0
	_empieza_barra("final")
	barra.espera = 1.0
	_mira_cara = -1
	_mira = -0.3
	j.sonido.toca("mutado-ataca")
	j.sonido.toca("mutado-chilla")
	j.sacudir(0.3)

func _paso_final(dt: float) -> void:
	var a := j.ajustes
	if _r.salta and _r.ft >= 0.7:
		_r.salta = false
		j.sonido.toca("golpe")
		j.sacudir(0.3)
	if not _r.salta and _r.muere < 0.0:
		if not barra.is_empty() and barra.fin == "" and barra.espera <= 0.0:
			_r.u += (1.0 - _r.u0) / a.b_final_dura * dt
		var antes: float = _r.uv
		_r.uv += (_r.u - _r.uv) * minf(1.0, dt * (9.0 if _r.u < _r.uv else 14.0))
		_r.paso -= dt
		if absf(_r.uv - antes) > 0.001 and _r.paso <= 0.0:
			_r.paso = 0.22
			j.sonido.toca("mutado-pasos")
	if _r.muere >= 0.0:
		_r.muere += dt
	_dibuja_final()

func _dibuja_final() -> void:
	var donde: Vector2
	var ang := 0.0
	var clave := ""
	var vuelta := false
	if _r.salta: # de la pared a la escalera
		var k := minf(1.0, _r.ft / 0.7)
		var a: Vector2 = _sube(0.5)[0]
		donde = Vector2(lerpf(_r.de.x, a.x, k), _r.de.y + (a.y - _r.de.y) * k * k - sin(PI * k) * 40.0)
		vuelta = a.x < _r.de.x
		clave = "mutado_salto_%d" % mini(5, int(k * 6.0))
	else:
		var q := _sube(_r.uv)
		donde = q[0]
		ang = q[1]
		if _r.muere >= 1.65:
			return
		clave = "mutado_muere_%d" % mini(19, int(_r.muere * 12.0)) if _r.muere >= 0.0 else "mutado_ataca_%d" % mini(8, int((t - _r.zarpa) * 16.0)) if t - _r.zarpa < 0.56 else "mutado_golpeado_%d" % mini(2, int((t - _r.golpe) * 12.0)) if t - _r.golpe < 0.3 else "mutado_corre_%d" % (int(_r.uv * 60.0) % 16)
	var m := _mutado.medida(clave)
	var se_ve := 1.0 if _r.muere < 0.0 else 1.0 - clampf((_r.muere - 1.25) / 0.4, 0.0, 1.0)
	var medio := donde + Vector2(0, 4.0 - m.y / 2.0).rotated(ang)
	_mutado.pone_girado(clave, medio, ang, vuelta, false, 0.3 if t - _r.golpe < 0.12 else 0.0, se_ve)
	if _r.muere < 0.0:
		_brilla(medio + Vector2(-19.0 if vuelta else 19.0, -4).rotated(ang), 5.0, Color(0.1, 0.5, 0.25))
		_brilla(medio + Vector2(0, -12).rotated(ang), 6.0, Color(0.1, 0.45, 0.22))
	elif _r.muere < 0.8:
		_brilla(donde + Vector2(0, -18), 42.0, Color(0.59, 1.0, 0.63) * (0.85 * (1.0 - _r.muere / 0.8)))
	if not barra.is_empty() and _r.muere < 0.0:
		_blanco = medio
	_r.c = medio

func _juega_final(dt: float) -> void:
	var a := j.ajustes
	_paso_mira(dt)
	if barra.espera > 0.0:
		barra.espera -= dt
		if barra.espera <= 0.0:
			_empieza_barra("final")
			_r.u0 = _r.u
		return
	if barra.fin != "":
		barra.ft += dt
		if barra.fin == "muerto":
			if barra.ft >= a.b_final_sigue:
				barra = {}
		elif barra.ft > (0.55 if barra.fin == "mal" or _r.vida <= 0 else 0.3):
			if _r.vida <= 0:
				barra.fin = "muerto"
			else:
				barra.espera = 0.2
		return
	_corre_barra(dt)
	_blanco = _r.get("c", Vector2.INF)
	if _tira(_r.get("c", Vector2.INF), a.b_bicho_radio + 3.0):
		barra.fin = "bien"
		_le_da_final()
	elif barra.t >= a.b_final_dura: # la alcanza: un zarpazo, y lo empuja
		barra.fin = "mal"
		_r.zarpa = t
		_r.u = 0.45
		_la_alcanza()
		j.sonido.toca("mutado-ataca", 0.8)

func _le_da_final() -> void:
	var donde: Vector2 = _sube(_r.uv)[0] + Vector2(4, -14)
	_r.vida -= 1
	_r.golpe = t
	_r.u = maxf(0.46, _r.u - 0.2)
	_sangra(donde, 30, true)
	j.sonido.toca("impacto")
	if _r.vida > 0:
		j.sonido.toca("mutado-chilla")
		return
	_r.muere = 0.0
	_r.uv = 0.74
	j.partida.hecho.ramirezMuerto = true
	j.sonido.musica("miedo")
	j.sacudir(0.9)
	for q: String in ["revienta", "salpica", "mutado-muere"]:
		j.sonido.toca(q)
	_sangra(donde, 160, true)

## El cuerpo aparece cuando termina de reventar.
func _desde_que_murio() -> float:
	return _r.muere - 1.25 if _r.has("muere") else 99.0
