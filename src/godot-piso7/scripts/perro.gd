class_name Perro
extends SpriteMundo
## El perro que rescata Tomero en el Cap. 5. Lo sigue; le gruñe a lo que todavía no se levantó o no los vio, así se sabe de qué lado está
## el peligro; y pelea: se les tira, los agarra de una pierna o del brazo, tironea y gruñe hasta que los hace caer o los suelta. Entre una
## mordida y otra les ladra desde atrás de Tomero. No se puede morir.
##
## Cuando no pasa nada se porta como un perro (pedido de Cris): toma velocidad y frena de a poco, para dar la vuelta dobla en vez de
## espejarse, y cada tanto tiene un antojo (_plan): da vueltas alrededor de Tomero, se adelanta y lo espera, o se queda rastreando algo.
##
## Piensa por su cuenta (pedido de Cris): va primero por el que agarró a alguien, le cuida la espalda a Tomero, se echa atrás si está
## lastimado o si son muchos, avisa de los que todavía no se ven y muestra lo que hay para agarrar. También hace caso: orden() dice qué se le
## puede pedir ahora y manda() se lo pide. partida.confianza, de 0 a 1, crece si lo cuidan: obedece más rápido, ataca más seguido y se anima a más.

const HUELE := 270.0 ## desde qué distancia siente lo que Tomero no ve
const PIE := 29.0 ## a qué altura del dibujo están las patas
const ZANCADA := {"camina": 11.9, "rastrea": 11.9, "renguea": 11.0, "trota": 18.1, "corre": 46.0} ## cuánto avanza en una vuelta de patas: el cuadro sale de lo que caminó, así no patina
const DE := {"perropierna": ["muerde", 24.0], "perrobrazo": ["cuelga", 27.0]} ## de dónde agarra: su dibujo, y a cuánto queda del otro
const PIE_PARADO := 45.0 ## el pie del dibujo en que está parado en dos patas
const SALTO := 62.0 ## desde dónde se tira
const SACUDE := {"gordo": 0.5, "marido": 0.32} ## qué tan fácil se lo sacan de encima; los demás, 0.22
const AL_TROTE := 34.0 ## desde qué velocidad
const AL_GALOPE := 92.0
const ARRANCA := 230.0 ## cuánta velocidad toma por segundo
const AFLOJA := 105.0 ## y cuánta pierde al llegar: del galope pasa al trote, al paso y se para
const CLAVA := 430.0 ## y si tiene que volver de golpe
const DOBLA := 9.5 ## a cuánto dobla, en radianes por segundo
const CASA := 4.0 ## va un paso más atrás que la gente
const AGUANTA := 3 ## cuántas veces lo pueden voltear antes de quedar rengo
const RONDA := 8.0 ## cuánto se acerca y se aleja de la cámara cuando da vueltas: el círculo, visto casi de costado

var j: Juego
var x := 0.0
var cara := 1
var modo := "quieto"
var _t := 0.0
var _voz := 0.0
var presa: Poseido ## al que ataca
var _hace := "" ## cómo va el ataque: "va", "salta" o "tiene"
var _de := "perropierna"
var _falta := 0.0 ## cuánto lo va a tener todavía
var _salvo := false ## mordió al que tenía a Tomero
var _descansa := 1.0 ## hasta el próximo ataque
var _quieto := 0.0
var _anda := false
var _rumbo := 0.0 ## para dónde va: 0 a la derecha, PI a la izquierda, y en el medio viene hacia la cámara (+) o se va para el fondo (-)
var _h := CASA ## cuánto está corrido del camino
var _clavado := false
var _plan := "" ## lo que se le antojó: "vuelta", "adelante", "espera", "rastrea", "huele", "sacude", "juega" o "alerta"; vacío, sigue a Tomero
var _luego := "" ## lo que hace después
var _dura := 0.0
var _antojo := 3.0
var _meta := 0.0
var _peleo := false ## recién terminó una pelea
var _avisados := {} ## a los que ya les hizo la estatua
var aguante := AGUANTA
var _calma := 0.0
var _caido := 0.0 ## cuánto falta para que se pare, si lo voltearon
var _tira := 0 ## y para qué lado salió
var _pide := "" ## lo que le pidieron y todavía no hizo
var _pide_t := 0.0
var _mimo := 0.0 ## hasta que se lo puede acariciar otra vez
var _busca := {} ## lo que está mostrando (ver Planta.tesoros)
var _solo := false ## se le ocurrió a él: si Tomero no le lleva el apunte, lo deja enseguida
var _cavo := 0.0
var _mostrados := {}
var _fi := 0.0 ## la vuelta: por dónde va, para qué lado, a cuánto, cuánto le queda, a qué distancia y alrededor de dónde
var _giro := 1
var _w := 0.0
var _queda := 0.0
var _r := 32.0
var _centro := 0.0
var _v := 0.0 ## a cuánto va
var _vuelta := 0.0 ## por dónde van las patas, de 0 a 1

func esta() -> bool:
	return j.partida.perro and not j.planta is Hospital ## ahí no lo dejan entrar: espera en el portón

func _a(m: String) -> void:
	if modo != m:
		modo = m
		_t = 0.0

## Aparece al lado de Tomero: al entrar a un lugar o al volver a empezar.
func venir() -> void:
	visible = esta()
	_suelta()
	_v = 0.0
	x = j.josefa.centro() - j.josefa.mirando * _lejos()
	_mira(j.josefa.mirando)
	_h = CASA
	_anda = false
	_plan = ""
	_antojo = 3.0
	_peleo = false
	_pide = ""
	_caido = 0.0
	_busca = {}
	_a("quieto")

func _lejos() -> float:
	return 48.0 if j.espe.esta() else 32.0

func paso(dt: float, espera: bool) -> void:
	visible = esta()
	if not visible:
		return
	_t += dt
	_voz -= dt
	_descansa -= dt
	_mimo -= dt
	_calma = 0.0 if presa or _peleo or _caido > 0.0 else _calma + dt
	if _calma > j.ajustes.perro_cura and aguante < AGUANTA: # tranquilo, se repone solo
		aguante += 1
		_calma = 0.0
	if _caido > 0.0:
		_rueda(dt)
		dibuja()
		return
	if espera and presa: # se habla: lo suelta
		_suelta()
		_a("quieto")
	if not espera and _pide != "":
		_pide_t -= dt
		if _pide_t <= 0.0:
			_obedece()
	if not espera or modo in ZANCADA or modo == "frena":
		_actua(dt, espera)
	dibuja()

func _actua(dt: float, espera: bool) -> void:
	var el := j.josefa.centro()
	if presa:
		_h = move_toward(_h, CASA if _hace == "va" else -2.0, 60.0 * dt)
		_ataca(dt)
		return
	var oculto: Enemigo = null ## el que todavía no los vio
	var encima: Enemigo = null ## el que tiene más cerca, ya despierto
	var lejano: Enemigo = null ## uno que apenas huele, o que viene y todavía no se ve
	var cuantos := 0 ## los que tienen encima
	var salva := false ## alguien está agarrado
	for q in j.rivales():
		if not q.vivo():
			continue
		var d := absf(q.x - x)
		if not q is Poseido: # a las máquinas no se les tira: no huelen a nada
			continue
		if not (q as Poseido).vio:
			if d < HUELE and (oculto == null or d < absf(oculto.x - x)):
				oculto = q
			elif d >= HUELE and d < HUELE + 110.0 and not _avisados.has(q.get_instance_id()):
				lejano = q
		elif q.en_el_piso() and d < 220.0:
			cuantos += int(d < 130.0)
			salva = salva or _tiene_a_alguien(q)
			if encima == null or d - _de_atras(q) < absf(encima.x - x) - _de_atras(encima):
				encima = q
		elif q.en_el_piso() and d < 420.0 and not _avisados.has(q.get_instance_id()):
			lejano = q
	if _plan != "vuelta":
		_h = move_toward(_h, CASA, 14.0 * dt)
	if encima and not espera:
		_plan = ""
		_peleo = true
		_antojo = 1.2
		var miedo := rengo() or cuantos >= 3 and j.partida.confianza < 0.5
		if (_descansa <= lerpf(1.0, 2.8, j.partida.confianza) if salva else _descansa <= 0.0 and not miedo) and _elige():
			return
		var lado := 1.0 if encima.x > el else -1.0
		var cuida := not miedo and lado != j.josefa.mirando and j.partida.confianza > 0.35 # se pone entre Tomero y el que le viene de atrás
		var meta := el + lado * (26.0 if cuida else -30.0)
		if absf(meta - x) > (3.0 if modo in ZANCADA else 22.0):
			_va(dt, meta, 130.0)
			return
		_v = 0.0
		if _encara(dt, 1 if encima.x > x else -1):
			return
		_a("grune" if miedo else "ladra")
		if _voz <= 0.0:
			_voz = randf_range(1.9, 3.2)
			j.sonido.toca_en("perro-grune" if miedo else "perro-torea", x, 0.8)
		return
	if oculto and not espera:
		_plan = ""
		_antojo = maxf(_antojo, 2.0)
		if absf(el - x) < 100.0:
			_v = 0.0
			_anda = false
			if _encara(dt, 1 if oculto.x > x else -1):
				return
			_a("grune")
			if _voz <= 0.0:
				_voz = 2.1
				j.sonido.toca_en("perro-grune", x)
			return
	if lejano and not espera and absf(el - x) < 70.0 and _plan != "vuelta": # algo huele: se queda duro, mirando para ese lado
		_avisados[lejano.get_instance_id()] = true
		_meta = lejano.x
		if (lejano as Poseido).vio: # viene para acá: avisa
			j.sonido.toca_en("perro-grune", x)
		_empieza("alerta", 1.5)
	if espera:
		_plan = ""
	if _plan == "":
		_sigue(dt, el, espera or oculto != null)
	else:
		_se_le_antojo(dt, el)

## Va atrás de Tomero. Parado, se sienta, y si la espera es larga se echa.
func _sigue(dt: float, el: float, serio: bool) -> void:
	serio = serio or rengo()
	var meta := el - j.josefa.mirando * _lejos()
	var falta := absf(meta - x)
	if not _anda and falta > 26.0:
		_anda = true
		if modo == "echado" and not serio: # se levanta y se sacude antes de salir
			_empieza("sacude", 0.5)
			return
	elif falta < 1.5 and absf(j.josefa.centro() - _centro) < 0.1:
		_anda = false
	_centro = el
	_antojo -= dt
	if _peleo and not serio and _antojo <= 0.0: # se terminó: se sacude todo y festeja
		_peleo = false
		_empieza("sacude", 0.9, "vuelta")
		return
	if _antojo <= 0.0 and not serio and _descubre(100.0 + 110.0 * j.partida.confianza, true):
		return
	if _anda:
		_quieto = 0.0
		if _antojo <= 0.0 and not serio and j.josefa.estado == "camina":
			_elige_antojo(["vuelta", "vuelta", "adelante", "adelante", "rastrea"])
			if _plan != "":
				return
		_va(dt, meta, 135.0)
		return
	_v = 0.0
	_quieto += dt
	if _encara(dt, 1 if el > x else -1):
		return
	if _antojo <= 0.0 and not serio and _quieto > 1.5 and _quieto < 15.0:
		_elige_antojo(["vuelta", "juega", "huele", "huele", "sacude"])
		return
	_a("quieto" if _quieto < 3.0 else "sentado" if _quieto < 18.0 else "echado")

func _elige_antojo(cuales: Array) -> void:
	_antojo = randf_range(j.ajustes.perro_antojo.x, j.ajustes.perro_antojo.y)
	var cual: String = cuales[randi() % cuales.size()]
	match cual:
		"vuelta": _empieza("vuelta")
		"adelante":
			var r := j.planta.limites()
			_meta = clampf(j.josefa.centro() + j.josefa.mirando * randf_range(150.0, 215.0), r.x + 20.0, r.y - 20.0)
			if absf(_meta - j.josefa.centro()) > 90.0:
				_empieza("adelante", 3.5)
		"rastrea": _empieza("rastrea", randf_range(1.2, 2.2), "huele")
		"huele": _empieza("huele", 1.6)
		"sacude": _empieza("sacude", 0.9)
		"juega": _empieza("juega", 1.7, "vuelta")

func _empieza(que: String, cuanto := 0.0, luego := "") -> void:
	_plan = que
	_dura = cuanto
	_luego = luego
	if que != "vuelta":
		return
	var el := j.josefa.centro()
	var r := j.planta.limites()
	_queda = 0.0
	if absf(x - el) > 150.0 or el - r.x < 56.0 or r.y - el < 56.0: # no hay lugar
		_plan = ""

func _arranca_vuelta(el: float) -> void:
	_centro = el
	_r = clampf(absf(x - el), 1.0, 70.0) # si arranca pegado a Tomero, se va abriendo
	_fi = 0.0 if x > el else PI
	_giro = 1 if randf() < 0.5 else -1
	_queda = TAU * (1.0 if randf() < 0.55 else 2.0)
	_w = _v / 45.0

func _termina() -> void:
	var sigue := _luego
	_plan = ""
	_luego = ""
	if sigue != "":
		_empieza(sigue, 1.1 if sigue == "huele" else 0.0)

func _se_le_antojo(dt: float, el: float) -> void:
	_quieto = 0.0
	_dura -= dt
	if _plan == "muestra":
		_muestra(dt, el)
		return
	if absf(el - x) > (260.0 if _plan in ["adelante", "espera"] else 170.0) or j.josefa.estado in ["corre", "agarrada"] and _plan not in ["adelante", "espera"]: # se va: lo alcanza
		_luego = ""
		_termina()
		_anda = true
		return
	match _plan:
		"mimo": _se_deja(dt, el)
		"vuelta":
			if _queda <= 0.0 and absf(el - x) > _lejos() + 16.0: # primero lo alcanza
				_va(dt, el, 165.0, false)
				return
			if _queda <= 0.0:
				_arranca_vuelta(el)
			_ronda(dt, el)
		"adelante": # corre hasta allá, va frenando, se da vuelta y lo espera
			_va(dt, _meta, 175.0)
			if absf(_meta - x) < 1.5 or _dura <= 0.0:
				_empieza("espera", 3.5)
		"espera":
			_v = 0.0
			if _encara(dt, 1 if el > x else -1):
				return
			_a("quieto")
			if absf(el - x) < 30.0 or _dura <= 0.0:
				_luego = "vuelta" if randf() < 0.4 and _dura > 0.0 else ""
				_termina()
		"rastrea":
			_v = move_toward(_v, 21.0, AFLOJA * dt)
			x += cara * _v * dt
			_a("rastrea")
			_vuelta = fposmod(_vuelta + _v * dt / float(ZANCADA.rastrea), 1.0)
			if _dura <= 0.0:
				_termina()
		_: # se queda en el lugar haciendo eso
			_v = 0.0
			if _plan in ["juega", "alerta"] and _encara(dt, 1 if (el if _plan == "juega" else _meta) > x else -1):
				return
			_a(_plan)
			if _dura <= 0.0:
				_termina()

## Da vueltas alrededor de Tomero: por adelante y por atrás, tomando velocidad al salir y aflojando antes de terminar.
func _ronda(dt: float, el: float) -> void:
	var antes := Vector2(x, 0.0)
	_centro = lerpf(_centro, el, 1.0 - exp(-7.0 * dt))
	_r = move_toward(_r, 6.0 + _lejos(), 30.0 * dt)
	_w = move_toward(_w, minf(j.ajustes.perro_ronda / _r, sqrt(5.0 * _queda) + (1.3 if j.josefa.estado == "camina" else 0.4)), 5.5 * dt)
	_fi += _giro * _w * dt
	_queda -= _w * dt
	x = _centro + _r * cos(_fi)
	_h = move_toward(_h, 1.0 - RONDA * sin(_fi), 45.0 * dt)
	var va := Vector2((x - antes.x) / maxf(dt, 0.001), _r * cos(_fi) * _giro * _w) # x, y cuánto viene hacia la cámara
	_rumbo = rotate_toward(_rumbo, va.angle(), DOBLA * dt)
	_acomoda_cara()
	_v = va.length()
	_paso_de(_v * dt, _v)
	if _queda <= 0.0:
		_v = minf(_v, 40.0)
		_anda = true
		_termina()

# ---------- lo que piensa ----------

func rengo() -> bool:
	return aguante <= 0

func _tiene_a_alguien(q: Enemigo) -> bool:
	return q.modo == "tiene" or q.modo == "tieneE" and j.espe.esta() and j.espe.quien == q

## Si le viene a Tomero por la espalda, apura más.
func _de_atras(q: Enemigo) -> float:
	return 70.0 if (q.x > j.josefa.centro()) != (j.josefa.mirando > 0) else 0.0

func _sirve(z: Poseido) -> bool:
	return z != null and z.vivo() and z.vio and z.piernas == 2 and not z.ficha.has("duro") and z.hondo <= 6.0 and z.modo not in ["levanta", "empujado"]

## A quién se le tira. Primero al que agarró a Tomero o a Clara; después pesa quién va por Clara, quién viene por la espalda, a quién le falta
## poco, y a cuál ya le está apuntando Tomero, que ese es de él. Devuelve si hay uno.
func _elige() -> bool:
	var el := j.josefa.centro()
	var mejor := 190.0
	for q in j.rivales():
		var z := q as Poseido
		if not _sirve(z):
			continue
		var d := absf(z.x - el) - _de_atras(z) - 20.0 * float(z.vida <= 1)
		if _tiene_a_alguien(z):
			d -= 400.0
		elif z.presa:
			d -= 120.0
		elif j.josefa.apunta and _de_atras(z) == 0.0:
			d += 80.0
		if d < mejor and absf(z.x - x) < 230.0:
			mejor = d
			presa = z
	if presa:
		_hace = "va"
		_falta = 2.5 # si no llega, lo deja
		j.sonido.toca_en("perro-torea", x)
	return presa != null

func _suelta() -> void:
	if presa and presa.modo == "mordido":
		presa.modo = "camina"
	presa = null
	_hace = ""
	_descansa = randf_range(j.ajustes.perro_descansa.x, j.ajustes.perro_descansa.y) * lerpf(1.2, 0.65, j.partida.confianza) if j else 1.0

func _ataca(dt: float) -> void:
	if _salvo and presa.modo != "tiene": # Tomero se zafó: lo hicieron entre los dos
		_salvo = false
		confia(0.04)
	if not presa.vivo() or presa.piernas < 2 or not presa.visible or _hace == "tiene" and presa.modo not in ["mordido", "tiene"]:
		_suelta()
		return
	var lado := 1 if x > presa.x else -1 # de qué lado de él está
	var d := absf(presa.x - x)
	_falta -= dt
	match _hace:
		"va":
			if _falta <= 0.0:
				_suelta()
			elif d > SALTO:
				_va(dt, presa.x, 165.0, false)
			else:
				_mira(-lado)
				_hace = "salta"
				_de = "perropierna" if presa.modo == "tiene" or randf() < 0.55 else "perrobrazo"
				_a("salta")
		"salta":
			x = move_toward(x, presa.x + lado * float(DE[_de][1]), 210.0 * dt)
			if absf(x - presa.x) <= float(DE[_de][1]) + 1.0 and _t > 0.12:
				_muerde(lado)
		"tiene":
			_tironea(dt, lado)

func _muerde(lado: int) -> void:
	_hace = "tiene"
	_falta = randf_range(j.ajustes.perro_tiene.x, j.ajustes.perro_tiene.y)
	_a(DE[_de][0])
	if presa.modo != "tiene": # al que tiene a Tomero no lo suelta: lo afloja
		presa.lo_muerde(_de, lado)
	j.manchas.salpica(presa.x + lado * 8.0, Datos.PISO - (9.0 if _de == "perropierna" else 26.0), 6, 0.6, "poseido")
	_salvo = presa.modo == "tiene"
	j.sonido.toca_en("muerde", x, 0.7)
	j.sonido.toca_en("perro-grune", x)

func _tironea(dt: float, lado: int) -> void:
	var tiron := maxf(0.0, sin(_t * TAU * 13.0 / 8.0)) * 13.0 * dt * lado # para atrás, con el tirón del dibujo
	if presa.modo == "tiene":
		x = presa.x + lado * float(DE[_de][1])
		if j.josefa.agarre:
			var f: Dictionary = j.josefa.agarre.ficha
			j.josefa.agarre.lleva += (float(f.afloja) + float(f.cuanto) / lerpf(j.ajustes.perro_ayuda.x, j.ajustes.perro_ayuda.y, j.partida.confianza)) * dt
	else:
		var r := j.planta.limites()
		presa.x = clampf(presa.x + tiron, r.x, r.y)
		x = presa.x + lado * float(DE[_de][1])
	if _falta > 0.0 or presa.modo == "tiene": # al que agarró a Tomero no lo larga hasta que él se zafa
		return
	var z := presa
	if z.modo == "mordido":
		z.modo = "camina"
		z.herir(j.ajustes.perro_saca, Vector2(z.x + lado * 6.0, Datos.PISO - 24.0), lado)
		if not z.vivo():
			confia(0.02)
		elif randf() < float(SACUDE.get(z.tipo, 0.22)) * lerpf(1.1, 0.6, j.partida.confianza): # se lo saca de encima
			_suelta()
			_lo_voltean(lado)
			return
		else:
			z.empujar(lado, 16.0) # trastabilla para el lado del que lo tiraban
	_suelta()

func _lo_voltean(lado: int) -> void:
	aguante = maxi(0, aguante - 1)
	_calma = 0.0
	_caido = 0.75
	_tira = lado
	_mira(-lado)
	_plan = ""
	_v = 0.0
	_a("cae")
	j.sonido.toca_en("golpe", x, 0.6)
	j.sonido.toca_en("perro-ladra", x, 0.8, 1.75) # el quejido, hasta que haya uno de verdad

func _rueda(dt: float) -> void:
	_caido -= dt
	var r := j.planta.limites()
	x = clampf(x + _tira * 210.0 * maxf(0.0, _caido - 0.35) / 0.4 * dt, r.x, r.y + 44.0)
	if _caido <= 0.0:
		_a("quieto")

func confia(cuanto: float) -> void:
	j.partida.confianza = clampf(j.partida.confianza + cuanto, 0.0, 1.0)

# ---------- lo que muestra ----------

## Va a mostrar lo más cercano que haya para agarrar. solo: se le ocurrió a él, y cada cosa la muestra una vez.
func _descubre(hasta: float, solo: bool) -> bool:
	var mejor := {}
	for q: Dictionary in j.planta.tesoros():
		var d := absf(float(q.x) - j.josefa.centro()) - (70.0 if q.has("aparece") else 0.0) # lo escondido, primero
		if d < hasta and not (solo and _mostrados.has(q.clave)):
			hasta = d
			mejor = q
	if mejor.is_empty():
		return false
	_mostrados[mejor.clave] = true
	_solo = solo
	_busca = mejor
	_cavo = 0.0
	_empieza("muestra", 12.0)
	return true

func _muestra(dt: float, el: float) -> void:
	_quieto = 0.0
	var donde: float = _busca.x
	var sigue := j.planta.tesoros().any(func(q: Dictionary) -> bool: return q.clave == _busca.clave)
	if not sigue or absf(el - donde) > (240.0 if _solo else 500.0) or _dura <= 0.0: # ya lo agarró, o se fue
		if not sigue:
			confia(0.05)
		_termina()
		_antojo = randf_range(j.ajustes.perro_antojo.x, j.ajustes.perro_antojo.y)
		_anda = true
		return
	if _cavo <= 0.0:
		_dura = 6.0 if _solo else 12.0
		var lado := 1.0 if donde > x else -1.0
		if absf(donde - x) > 19.0:
			_va(dt, donde - lado * (6.0 if _busca.como == "mira" else 17.0), 150.0)
			return
	_v = 0.0
	_cavo += dt
	if _busca.como == "mira" and fmod(_cavo, 3.2) < 1.7: # está al fondo: la mira de espaldas, y cada tanto se da vuelta y le ladra a Tomero
		_rumbo = rotate_toward(_rumbo, -1.35 if cara > 0 else -PI + 1.35, DOBLA * dt)
		_a("camina")
		_voz = maxf(_voz, 0.25)
		return
	if _encara(dt, 1 if (el if _busca.como == "mira" else donde) > x else -1):
		return
	_a("ladra" if _busca.como == "mira" else _busca.como)
	if _cavo > 1.3 and _busca.has("aparece"):
		(_busca.aparece as Callable).call()
	if _voz <= 0.0:
		_voz = 2.4
		j.sonido.toca_en("perro-ladra", x, 0.8)

# ---------- lo que le piden ----------

## Lo que se le puede pedir en este momento, según lo que pasa.
func orden() -> String:
	if not esta() or _caido > 0.0 or j.josefa.estado in ["agarrada", "acaricia"]:
		return ""
	if _a_quien():
		return "ATACÁ"
	var lejos := absf(j.josefa.centro() - x)
	if lejos > 110.0 or _plan == "muestra":
		return "VENÍ"
	if _mimo <= 0.0 and j.josefa.estado == "quieto" and lejos < 70.0 and not _peleo:
		return "MIMO"
	return "BUSCÁ"

## Al que le señala Tomero: el primero para el lado que mira, y si no hay, el que sea.
func _a_quien() -> Poseido:
	var mejor: Poseido = null
	var cerca := 260.0
	for q in j.rivales():
		var z := q as Poseido
		if _sirve(z):
			var d := absf(z.x - j.josefa.centro()) + _de_atras(z) * 1.5
			if d < cerca:
				cerca = d
				mejor = z
	return mejor

func manda() -> void:
	var que := orden()
	if que == "" or _pide != "" or _hace in ["salta", "tiene"]:
		return
	_pide = que
	_pide_t = lerpf(0.75, 0.06, j.partida.confianza) # si todavía no confía, lo piensa
	j.sonido.toca("silbido", 0.7)

func _obedece() -> void:
	var que := _pide
	_pide = ""
	_luego = ""
	match que:
		"ATACÁ":
			var z := _a_quien()
			if z == null:
				return
			if rengo() and j.partida.confianza < 0.6: # no se anima
				_plan = ""
				j.sonido.toca_en("perro-grune", x, 0.6)
				return
			_plan = ""
			presa = z
			_hace = "va"
			_falta = 3.5
			j.sonido.toca_en("perro-torea", x)
		"VENÍ":
			_suelta()
			_plan = ""
			_anda = true
			_antojo = maxf(_antojo, 3.0)
		"BUSCÁ":
			if not _descubre(480.0, false): # no hay nada: rastrea un poco y lo mira
				_empieza("rastrea", 1.0, "huele")
		"MIMO":
			_mimo = j.ajustes.perro_mimo
			j.josefa.mirando = 1 if x > j.josefa.centro() else -1
			j.tomero.acaricia()
			_empieza("mimo", 2.6)

func _se_deja(dt: float, el: float) -> void:
	if j.josefa.estado != "acaricia":
		_termina()
		return
	var meta := el + j.josefa.mirando * 27.0
	if absf(meta - x) > 2.0 and modo != "mimo":
		_dura = 2.0
		_va(dt, meta, 60.0)
		return
	_v = 0.0
	if _encara(dt, -j.josefa.mirando):
		return
	_a("mimo")
	if _dura <= 0.9 and _dura + dt > 0.9:
		confia(0.14)
		aguante = AGUANTA

## Va hasta meta tomando velocidad, y afloja antes de llegar (menos cuando se tira). Si iba para el otro lado, frena y dobla.
func _va(dt: float, meta: float, tope: float, afloja := true) -> void:
	var d := meta - x
	var hacia := 1 if d > 0.0 else -1
	if hacia != cara and _v > 10.0:
		_clavado = _clavado or _v > 70.0
		_v = move_toward(_v, 0.0, CLAVA * dt)
		x += cara * _v * dt
		if _clavado:
			_a("frena")
		else:
			_paso_de(_v * dt, _v)
		return
	_clavado = false
	if _encara(dt, hacia):
		return
	if rengo():
		tope = minf(tope, 100.0 if absf(d) > 150.0 else 62.0)
	var v := minf(tope, sqrt(2.0 * AFLOJA * absf(d)) + 2.0) if afloja else tope
	_v = move_toward(_v, v, (ARRANCA if v > _v else AFLOJA * 1.8) * dt)
	var cuanto := minf(_v * dt, absf(d))
	x += cara * cuanto
	_paso_de(cuanto, _v)

## Dobla hasta quedar mirando para ese lado. Devuelve si todavía está doblando.
func _encara(dt: float, hacia: int) -> bool:
	var a := 0.0 if hacia > 0 else PI
	var falta := angle_difference(_rumbo, a)
	if absf(falta) < DOBLA * dt + 0.01:
		_rumbo = a
		cara = hacia
		return false
	if absf(falta) > PI - 0.05: # justo para atrás: viene hacia la cámara, o se va para el fondo si ya está adelante
		_rumbo += (0.1 if _h > 0.0 else -0.1) * (1.0 if cos(_rumbo) > 0.0 else -1.0)
	_rumbo = rotate_toward(_rumbo, a, DOBLA * dt)
	_acomoda_cara()
	_v = move_toward(_v, 30.0, CLAVA * dt)
	x += cos(_rumbo) * _v * dt
	_h = clampf(_h - sin(_rumbo) * _v * 0.4 * dt, -6.0, 9.0)
	_a("trota")
	_vuelta = fposmod(_vuelta + _v * dt / float(ZANCADA.trota), 1.0)
	return true

func _acomoda_cara() -> void:
	if absf(cos(_rumbo)) > 0.05:
		cara = 1 if cos(_rumbo) > 0.0 else -1

func _mira(hacia: int) -> void:
	cara = hacia
	_rumbo = 0.0 if hacia > 0 else PI

## Cómo se lo ve según para dónde va: "" de costado, "tf" y "tb" medio de costado, "f" de frente y "b" de atrás.
func _vista() -> String:
	var c := absf(cos(_rumbo))
	if c > 0.84:
		return ""
	return ("t" if c > 0.42 else "") + ("f" if sin(_rumbo) > 0.0 else "b")

## Al paso, al trote o al galope, según a cuánto va. Para cambiar tiene que pasarse un poco, así no duda entre dos.
func _paso_de(cuanto: float, v: float) -> void:
	var de := modo
	if rengo():
		de = "renguea"
	elif v > AL_GALOPE or modo == "corre" and v > AL_GALOPE * 0.8:
		de = "corre"
	elif v > AL_TROTE or modo == "trota" and v > AL_TROTE * 0.75:
		de = "trota"
	else:
		de = "camina"
	_a(de)
	_vuelta = fposmod(_vuelta + cuanto / float(ZANCADA[de]), 1.0)

## Lo muestra haciendo algo, sin que decida nada: en las escenas.
func muestra(que: String, donde: float, mira: int, dt: float) -> void:
	visible = true
	if que in ZANCADA:
		_paso_de(absf(donde - x), absf(donde - x) / maxf(dt, 0.001))
		que = modo
	x = donde
	_mira(mira)
	_h = CASA
	_t += dt
	_a(que)
	dibuja()

func dibuja() -> void:
	if not visible:
		return
	var vista := _vista() if modo in ["camina", "trota", "corre"] else ""
	var a: Array = Datos.cuadros.anims["perro_" + (vista if vista != "" else modo)]
	var k := "perro_%s_%d" % [vista if vista != "" else modo, int((_vuelta * a[0]) if modo in ZANCADA else minf(_t * a[1], 2.0) if modo in ["salta", "frena"] else minf(_t * a[1], a[0] - 1.0) if modo == "cae" else _t * a[1]) % int(a[0])]
	var c := medida(k)
	hondo = _h
	poner(k, x - c[2] / 2.0, Datos.PISO - (PIE_PARADO if modo == "cuelga" else PIE), cara < 0)
