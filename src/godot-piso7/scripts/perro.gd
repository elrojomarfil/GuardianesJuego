class_name Perro
extends SpriteMundo
## El perro que rescata Tomero en el Cap. 5. Lo sigue; le gruñe a lo que todavía no se levantó o no los vio, así se sabe de qué lado está
## el peligro; y pelea: se les tira, los agarra de una pierna o del brazo, tironea y gruñe hasta que los hace caer o los suelta. Entre una
## mordida y otra les ladra desde atrás de Tomero. No se puede morir.

const HUELE := 270.0 ## desde qué distancia siente lo que Tomero no ve
const PIE := 29.0 ## a qué altura del dibujo están las patas
const ZANCADA := {"camina": 11.9, "trota": 18.1, "corre": 46.0} ## cuánto avanza en una vuelta de patas: el cuadro sale de lo que caminó, así no patina
const DE := {"perropierna": ["muerde", 24.0], "perrobrazo": ["cuelga", 27.0]} ## de dónde agarra: su dibujo, y a cuánto queda del otro
const PIE_PARADO := 45.0 ## el pie del dibujo en que está parado en dos patas
const SALTO := 62.0 ## desde dónde se tira
const AL_TROTE := 34.0 ## desde qué velocidad
const AL_GALOPE := 92.0
const ARRANCA := 260.0 ## cuánto tarda en tomar velocidad y en frenar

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
var _descansa := 1.0 ## hasta el próximo ataque
var _quieto := 0.0
var _anda := false
var _v := 0.0 ## a cuánto va
var _vuelta := 0.0 ## por dónde van las patas, de 0 a 1

func esta() -> bool:
	return j.partida.perro

func _a(m: String) -> void:
	if modo != m:
		modo = m
		_t = 0.0

## Aparece al lado de Tomero: al entrar a un lugar o al volver a empezar.
func venir() -> void:
	_suelta()
	_v = 0.0
	x = j.josefa.centro() - j.josefa.mirando * _lejos()
	cara = j.josefa.mirando
	_anda = false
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
	if espera and presa: # se habla: lo suelta
		_suelta()
		_a("quieto")
	if not espera or modo in ZANCADA:
		_actua(dt, espera)
	dibuja()

func _actua(dt: float, espera: bool) -> void:
	var el := j.josefa.centro()
	if presa:
		_ataca(dt)
		return
	var oculto: Enemigo = null ## el que todavía no los vio
	var encima: Enemigo = null ## el que tiene más cerca, ya despierto
	for q in j.rivales():
		if not q.vivo():
			continue
		var d := absf(q.x - x)
		if not (q as Poseido).vio:
			if d < HUELE and (oculto == null or d < absf(oculto.x - x)):
				oculto = q
		elif q.en_el_piso() and d < 220.0 and (encima == null or d < absf(encima.x - x)):
			encima = q
	if encima and not espera:
		if _descansa <= 0.0 and _elige():
			return
		var meta := el + (el - encima.x) / maxf(1.0, absf(el - encima.x)) * 30.0 # atrás de Tomero
		if absf(meta - x) > 22.0:
			_va(dt, 1 if meta > x else -1, minf(130.0, absf(meta - x) / dt))
			return
		cara = 1 if encima.x > x else -1
		_v = 0.0
		_a("ladra")
		if _voz <= 0.0:
			_voz = randf_range(1.9, 3.2)
			j.sonido.toca_en("perro-torea", x, 0.8)
		return
	var falta := el - j.josefa.mirando * _lejos() - x
	if oculto and absf(el - x) < 100.0 and not espera:
		cara = 1 if oculto.x > x else -1
		_v = 0.0
		_a("grune")
		_anda = false
		if _voz <= 0.0:
			_voz = 2.1
			j.sonido.toca_en("perro-grune", x)
		return
	if not _anda and absf(falta) > 26.0:
		_anda = true
	elif absf(falta) < 3.0:
		_anda = false
	if _anda:
		_quieto = 0.0
		_va(dt, 1 if falta > 0.0 else -1, minf(130.0 if absf(falta) > 60.0 or j.josefa.estado == "corre" else 48.0, absf(falta) / dt))
		return
	_v = 0.0
	_quieto += dt
	cara = 1 if el > x else -1
	_a("quieto" if _quieto < 2.5 else "huele" if fmod(_quieto, 9.0) > 7.0 else "sentado")

## A quién se le tira: primero al que tiene agarrado a alguien, y si no, al que esté más cerca de Tomero. Devuelve si hay uno.
func _elige() -> bool:
	var el := j.josefa.centro()
	var mejor := 190.0
	for q in j.rivales():
		var z := q as Poseido
		if z == null or not z.vivo() or not z.vio or z.piernas < 2 or z.ficha.has("duro") or z.hondo > 6.0 or z.modo in ["levanta", "empujado"]:
			continue
		var d := absf(z.x - el) - (400.0 if z.modo in ["tiene", "tieneE"] else 0.0)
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
	_descansa = randf_range(j.ajustes.perro_descansa.x, j.ajustes.perro_descansa.y) if j else 1.0

func _ataca(dt: float) -> void:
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
				_va(dt, -lado, 165.0)
			else:
				cara = -lado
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
	j.sonido.toca_en("muerde", x, 0.7)
	j.sonido.toca_en("perro-grune", x)

func _tironea(dt: float, lado: int) -> void:
	var tiron := maxf(0.0, sin(_t * TAU * 13.0 / 8.0)) * 13.0 * dt * lado # para atrás, con el tirón del dibujo
	if presa.modo == "tiene":
		x = presa.x + lado * float(DE[_de][1])
		if j.josefa.agarre:
			j.josefa.agarre.lleva += j.ajustes.perro_ayuda * dt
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
		if z.vivo():
			z.empujar(lado, 16.0) # trastabilla para el lado del que lo tiraban
	_suelta()

func _va(dt: float, hacia: int, v: float) -> void:
	if hacia != cara:
		_v = 0.0
	cara = hacia
	_v = v if v < _v and v < 40.0 else move_toward(_v, v, ARRANCA * dt)
	_avanza(_v * dt)

func _avanza(cuanto: float) -> void:
	x += cara * cuanto
	_paso_de(cuanto, _v)

## Al paso, al trote o al galope, según a cuánto va. Para cambiar tiene que pasarse un poco, así no duda entre dos.
func _paso_de(cuanto: float, v: float) -> void:
	var de := modo
	if v > AL_GALOPE or modo == "corre" and v > AL_GALOPE * 0.8:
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
	cara = mira
	_t += dt
	_a(que)
	dibuja()

func dibuja() -> void:
	if not visible:
		return
	var a: Array = Datos.cuadros.anims["perro_" + modo]
	var k := "perro_%s_%d" % [modo, int((_vuelta * a[0]) if modo in ZANCADA else minf(_t * a[1], 2.0) if modo == "salta" else _t * a[1]) % int(a[0])]
	var c := medida(k)
	hondo = -2.0 if _hace in ["salta", "tiene"] else 4.0 # un paso más atrás que la gente, menos cuando muerde
	poner(k, x - c[2] / 2.0, Datos.PISO - (PIE_PARADO if modo == "cuelga" else PIE), cara < 0)
