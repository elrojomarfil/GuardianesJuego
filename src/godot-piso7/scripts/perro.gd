class_name Perro
extends SpriteMundo
## El perro que rescata Tomero en el Cap. 5. Lo sigue; le gruñe a lo que todavía no se levantó o no los vio, así se sabe de qué lado está
## el peligro; ladra durante la pelea, desde atrás; y si se le vienen encima se va corriendo y vuelve cuando pasó. No se puede morir.

const HUELE := 270.0 ## desde qué distancia siente lo que Tomero no ve
const PIE := 29.0 ## a qué altura del dibujo están las patas
const ZANCADA := {"camina": 11.9, "trota": 18.1, "corre": 46.0} ## cuánto avanza en una vuelta de patas: el cuadro sale de lo que caminó, así no patina
const AL_TROTE := 34.0 ## desde qué velocidad
const AL_GALOPE := 92.0
const ARRANCA := 260.0 ## cuánto tarda en tomar velocidad y en frenar

var j: Juego
var x := 0.0
var cara := 1
var modo := "quieto"
var _t := 0.0
var _voz := 0.0
var _ido := 0.0 ## cuánto falta para que vuelva
var _huye := 0 ## para qué lado se va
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
	_huye = 0
	_ido = 0.0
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
	if not espera or modo in ZANCADA:
		_actua(dt, espera)
	dibuja()

func _actua(dt: float, espera: bool) -> void:
	var el := j.josefa.centro()
	if _huye:
		if absf(x - el) < j.ancho * 0.75:
			_va(dt, _huye, 170.0)
			return
		visible = false
		_ido -= dt
		if _ido <= 0.0 and not _hay_pelea():
			_huye = 0
			x = el - j.josefa.mirando * j.ancho * 0.6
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
		var d := absf(encima.x - x)
		if d < 24.0 and encima.modo != "tiene":
			_huye = 1 if x > encima.x else -1
			_ido = 2.5
			j.sonido.toca_en("perro-ladra", x)
			return
		var meta := el + (el - encima.x) / maxf(1.0, absf(el - encima.x)) * 30.0 # atrás de Tomero
		if absf(meta - x) > 22.0:
			_va(dt, 1 if meta > x else -1, minf(130.0, absf(meta - x) / dt))
			return
		cara = 1 if encima.x > x else -1
		_v = 0.0
		_a("ladra")
		if _voz <= 0.0:
			_voz = randf_range(1.0, 2.2)
			j.sonido.toca_en("perro-ladra", x)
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

func _hay_pelea() -> bool:
	return j.rivales().any(func(q: Enemigo) -> bool: return q.alerta(j.josefa.centro()))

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
	var k := "perro_%s_%d" % [modo, int((_vuelta * a[0]) if modo in ZANCADA else _t * a[1]) % int(a[0])]
	var c := medida(k)
	hondo = 4.0 # un paso más atrás que la gente
	poner(k, x - c[2] / 2.0, Datos.PISO - PIE, cara < 0)
