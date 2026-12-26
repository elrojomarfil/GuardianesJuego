class_name Aerodromo
extends Node3D
## La pista de tierra del fumigador en el Cap. 2: la avioneta parada, la carga de nafta, la nave nodriza que sale de la tormenta y, con el
## tanque lleno, el arranque, el carreteo, la curva hacia la cordillera, la elección del rumbo y el despegue. Es parte del valle (valle.gd).

const PARADA := Vector2(2700, 110) ## dónde apoya las ruedas: x y cuánto para el fondo
const AL_LADO := 2724.0 ## donde se para Tomero, junto a la trompa
const RADIO := 70.0 ## el de la curva
const CODO := 2873.0 ## el eje de la pista que va a la cordillera
const NAVE_ADENTRO := 88.0 ## cuánto le falta salir en el Cap. 1
const NAVE_AFUERA := 18.0 ## y al terminar el 2
const NAVE_SUBE := 4.0 ## para que quede encima de los picos

signal despego(rumbo: String) ## "S" o "N"

var j: Juego
var valle: Valle
var avioneta := Avioneta.new()
var fase := "parada" ## parada, cabina, calienta, carreteo, giro, pista, elige, despegue
var t := 0.0
var materiales: Array[ShaderMaterial] = []
var _vel := 0.0
var _anduvo := 0.0 ## lo recorrido en la curva
var _sube := 0.0
var _lado := 0
var _nave_t := -1.0 ## desde que apareció

func armar(v: Valle) -> void:
	valle = v
	j = v.j
	add_child(avioneta)
	avioneta.armar(j)
	materiales.append_array(avioneta.materiales)
	reiniciar()

func reiniciar() -> void:
	fase = "parada"
	t = 0.0
	j.hud.limpio = false
	j.hud.rumbo = {}
	_vel = 0.0
	_sube = 0.0
	_nave_t = -1.0
	avioneta.con_piloto(false)
	avioneta.vueltas = 0.0
	avioneta.rumbo = 0.0
	avioneta.cabeceo = Avioneta.PARADA
	avioneta.alabeo = 0.0
	avioneta.poner(PARADA.x, Datos.PISO, PARADA.y)

## Tomero ya está arriba.
func a_bordo() -> bool:
	return fase != "parada"

## Hacia dónde mira la cámara.
func foco() -> float:
	return minf(avioneta.position.x, CODO) - 24.0

func _pasa(a: String) -> void:
	fase = a
	t = 0.0

# ---------- al lado de la avioneta ----------

func cartel() -> String:
	var p := j.partida
	if p.cargados >= j.ajustes.bidones:
		return "SUBIR"
	return "CARGAR NAFTA" if p.bidon else "AVIONETA · %d L" % (p.cargados * 20) if p.cargados else "AVIONETA"

func usar() -> void:
	var p := j.partida
	if p.cargados < j.ajustes.bidones:
		if p.bidon:
			j.tomero.px = AL_LADO - 22.0
			j.tomero.cargar()
			j.sonido.toca_en("nafta", AL_LADO, 2.0)
			return
		j.sonido.toca("puerta-cerrada")
		j.hud.decir("cargaMitad" if p.cargados else "avionetaOtra" if p.visto.get("avioneta", false) else "avionetaSeca")
		p.visto.avioneta = true
	elif not p.mapa:
		j.hud.decir("sinMapa")
	else:
		j.hud.decir("despegue", _subir)

func cargo() -> void:
	var p := j.partida
	p.cargados += 1
	p.bidon = false
	j.sonido.toca("agarra")
	j.hud.decir("cargaHecha" if p.cargados >= j.ajustes.bidones else "cargaMitad")

## Se arrepintió y se bajó.
func baja() -> void:
	fase = "parada"
	j.hud.limpio = false
	avioneta.con_piloto(false)
	j.josefa.px = AL_LADO - 22.0

func _subir() -> void:
	j.hud.limpio = true
	_pasa("cabina")
	j.partida.bidon = false
	avioneta.con_piloto(true)
	j.entrar_pieza("cabina", "cabina", "cabina")

# ---------- la pista ----------

## Arrancó el motor: se la ve de afuera.
func arranco() -> void:
	_pasa("calienta")
	j.sacudir(0.15)
	j.sonido.musica("vuelo")

## Ya está derecha sobre la huella.
func alineada() -> void:
	_pasa("elige")
	avioneta.rumbo = PI / 2.0
	if not j.partida.tomado.get("mapa", false): # sin el mapa de los vecinos no sabe que hay otro lugar adonde ir
		_elige(1)
		return
	j.hud.decir("elegirRumbo", func() -> void: j.hud.rumbo = {"hace": _elige})

func _elige(lado: int) -> void:
	_lado = lado
	_pasa("despegue")
	_vel = 6.0
	j.sonido.toca("elige")
	j.hud.decir("rumboSur" if lado < 0 else "rumboNorte")

func paso(dt: float) -> void:
	_paso_nave(dt)
	if a_bordo():
		t += dt
		_anda(dt)
	avioneta.paso(dt)

func _anda(dt: float) -> void:
	var a := avioneta
	var q := a.position
	var acel := 0.25
	match fase:
		"cabina", "pista":
			return
		"calienta":
			if randf() < 0.3:
				_humo()
			if t > j.ajustes.calienta:
				_pasa("carreteo")
		"carreteo":
			acel = 0.4
			_vel = minf(j.ajustes.carreteo, _vel + 20.0 * dt)
			q.x += _vel * dt
			a.cabeceo = Avioneta.PARADA + sin(t * 9.0) * 0.006
			if q.x >= CODO - RADIO:
				q.x = CODO - RADIO
				_anduvo = 0.0
				_pasa("giro")
		"giro": # un cuarto de vuelta, apoyada en una rueda
			acel = 0.35
			_vel = move_toward(_vel, 26.0, 12.0 * dt)
			_anduvo += _vel * dt / RADIO
			var g := minf(PI / 2.0, _anduvo)
			q = Datos.p3(CODO - RADIO + sin(g) * RADIO, Datos.PISO, PARADA.y + (1.0 - cos(g)) * RADIO)
			a.rumbo = g
			if g >= PI / 2.0:
				_pasa("pista")
				j.entrar_pieza("cabina", "pista", "")
		"despegue":
			var c := j.ajustes
			var k := clampf(t / 3.0, 0.0, 1.0)
			acel = 0.75 + 0.5 * k
			_vel += c.despegue * dt
			q.z -= _vel * dt
			if -q.z > c.despega_z: # ya en el aire: trepa y se recuesta para el lado que eligió
				_sube = minf(c.trepada * 2.4, _sube + c.trepada * dt)
				q.y += _sube * dt
				a.alabeo = move_toward(a.alabeo, _lado * 0.42, 0.35 * dt)
				a.rumbo -= _lado * 0.1 * dt
				q.x += _lado * _sube * 0.35 * dt
				a.cabeceo = lerpf(a.cabeceo, 0.16, minf(1.0, dt * 2.0))
			else: # primero levanta la cola
				a.cabeceo = lerpf(a.cabeceo, 0.0, minf(1.0, dt * 0.9))
			if t > 6.4:
				_pasa("lejos")
				despego.emit("S" if _lado < 0 else "N")
		"elige": _vel = 0.0
	a.position = q
	a.vueltas = move_toward(a.vueltas, 26.0 + 30.0 * acel, 30.0 * dt)
	var lejos := clampf((-q.z - 300.0) / 1200.0, 0.0, 0.8) if fase == "despegue" else 0.0
	j.sonido.sigue("avioneta-vuela", q.x, 0.9 * (1.0 - lejos), 0.62 + 0.5 * acel)
	if _vel > 12.0 and _sube == 0.0:
		_polvo()
		if j._sacudon < 0.05:
			j.sacudir(0.05)

func _humo() -> void:
	var p := avioneta.punto(Avioneta.ESCAPE)
	valle.manchas.suelta(p, Vector3(-30, -10, 0), randf_range(2.0, 4.0), Color(0.35, 0.35, 0.38), 0.9, -0.05)

func _polvo() -> void:
	for w: float in [-17.0, 17.0]:
		if randf() < 0.5:
			var p := avioneta.punto(Vector3(0, 1, w))
			var atras := avioneta.punto(Vector3(-10, 1, w)) - p
			valle.manchas.suelta(p, atras * randf_range(0.5, 2.0) + Vector3(randf_range(-6, 6), randf_range(-26, -8), randf_range(-6, 6)), randf_range(2.0, 4.5), Color(0.42, 0.36, 0.28), randf_range(0.6, 1.2), 0.05)

# ---------- la nave nodriza ----------

## La nave está en el cielo (shaders/cielo.gdshader), sobre la cordillera: en el Cap. 1 apenas asoma la proa de la tormenta y en el 2 ya salió entera, y se corre muy despacio.
func _paso_nave(dt: float) -> void:
	var c := j.ajustes
	if _nave_t < 0.0:
		if valle.capitulo != 2 or j.josefa.px < c.nodriza_x:
			return
		_nave_t = 0.0
	_nave_t += dt
	if not j.partida.visto.get("nodriza", false) and _nave_t > c.nodriza_dice and j.josefa.estado != "agarrada" and j.josefa.viva() and not a_bordo():
		j.partida.visto.nodriza = true
		j.hud.decir("nodriza")

## Cuánto le falta para salir de la nube y cuánto cabecea, en píxeles.
func nave() -> Vector2:
	var k := clampf(_nave_t / j.ajustes.nave_sale, 0.0, 1.0) if _nave_t > 0.0 else 0.0
	var de := NAVE_ADENTRO if valle.capitulo == 1 else NAVE_ADENTRO - 40.0
	return Vector2(lerpf(de, NAVE_AFUERA, k), sin(j.tiempo * 0.11) * 1.4 - NAVE_SUBE)
