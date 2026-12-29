class_name Asalto
extends RefCounted
## El viaje por el Centro y el choque del Cap. 5, todo seguido y sin cortes (pedido de Cris del 2026-12-27): un cuadrúpedo les corre al lado por la vereda, se
## adelanta, cruza la calle y la camioneta lo atropella. El cuerpo rueda por el capó y el techo y cae atrás; el chofer pierde el control y se dan contra un
## árbol de la plazoleta Pellegrini, después de llevarse puesta la baranda: la cámara retrocede con ella, y ahí se arranca a pie (pedido de Cris del 2026-12-29). Va al compás de la grabación de Cris (sonidos/miedo-fx.ogg): el primer golpe de cuerdas es cuando aparece, y el choque, cuando termina de subir.
## t es el tiempo de esa grabación. Después del choque se cuenta aparte, en u. La camioneta la modela herramientas/camioneta.py; la caída del cuerpo la
## calcula arte/atropello.px.js, a FPS cuadros por segundo, y va clavada a la camioneta: si cambian VEL, CHOCA o GOLPE, hay que volver a calcularla.

const CUERDAS := 0.85 ## cuándo sale a la vereda: el golpe de cuerdas está en 1.15
const SE_ADELANTA := 3.7 ## y cuándo se lo deja de ver
const CRUZA := 4.4
const BAJA := 5.1 ## deja la vereda y se tira a la calle
const GOLPE := 5.9
const CHOCA := 7.35
const FPS := 24.0
const EMPIEZA := -4.3
const VEL := 158.0
const LUGAR := Vector3(-2340, 38, -0.36) ## donde queda la camioneta: x, hondo y giro. Es la 'chocado' de modelar_cuadras.py
const CORRE := 340.0 ## cuánto cruza la calle hasta el choque: HASTA, en modelar_cuadras.py. Es lo que corre el lugar (plazoleta.gd): la camioneta no se aleja de los demás
const SE_VA := 6.0 ## desde cuándo
const CAE := 6.9 ## cuándo el cuerpo termina de pasar por arriba y queda en la calle
const ARBOL := LUGAR.x + 56.0 ## el tronco
const TROMPA := 60.0 ## del medio de la camioneta al paragolpes
const PEGA := LUGAR.x - 4.0 - VEL * (CHOCA - GOLPE) + TROMPA ## dónde lo agarra
## Hacia dónde se va la camioneta después del golpe: [cuándo, qué tan al fondo].
const VOLANTE := [[GOLPE - 0.12, 6.0], [6.2, -18.0], [6.6, -2.0], [6.9, -10.0], [CHOCA, 36.0]]
const TIROS := [2.1, 2.6, 3.3]
## Los que bajan después, por el otro lado: [cuándo, a dónde va cada uno, hacia dónde queda mirando, qué tan al fondo].
const BAJAN := {"soldado": [1.9, LUGAR.x + 186.0, 1, 3.0], "pibe": [2.3, LUGAR.x + 166.0, -1, 5.0], "voluntaria": [2.7, LUGAR.x + 140.0, -1, 6.0], "chofer": [3.1, LUGAR.x + 82.0, 1, 0.0]}
const BAJA_TOMERO := 3.7

var calle: Calle
var j: Juego
var t := EMPIEZA
var u := -1.0 ## hace cuánto chocaron
var x := 0.0 ## el medio de la camioneta
var hondo := 6.0
var giro := 0.0
var salta := 0.0 ## cuánto la levantan los barquinazos
var destello := 0.0 ## del fusil del soldado
var bicho := SpriteMundo.new()
var _sube := 0.0
var _humo := 0.0
var _tocado := 0 ## el último cuadro de la caída
var _bajo := {}

func _init(c: Calle) -> void:
	calle = c
	j = c.j
	bicho.preparar("cuadrupedo", load("res://arte/cuadrupedo.png"), load("res://arte/cuadrupedo-n.png"), Color(1, 1, 0), j.vp_sil)
	bicho.name = "Cuadrupedo"
	calle.add_child(bicho)
	calle.materiales.append(bicho.material_override)
	reinicia()

func reinicia() -> void:
	t = EMPIEZA
	u = -1.0
	salta = 0.0
	_sube = 0.0
	_tocado = 0
	destello = 0.0
	_bajo.clear()
	bicho.visible = false
	bicho.silueta.visible = false
	_pose()

func choco() -> bool:
	return u >= 0.0

## Ya están todos abajo: se puede seguir.
func termino() -> bool:
	return u >= BAJA_TOMERO

## Donde está cada parte de la camioneta: a, a lo largo desde el medio; b, hacia el fondo.
func punto(a: float, b: float) -> Vector2:
	return Vector2(x + a * cos(giro) - b * sin(giro), hondo + a * sin(giro) + b * cos(giro))

func _donde(cuando: float) -> float:
	var falta := cuando - CHOCA
	if cuando >= 0.0:
		return LUGAR.x - 4.0 + VEL * falta
	var x0 := LUGAR.x - 4.0 - VEL * CHOCA
	if cuando > -1.0: # viene más despacio, y acelera
		return x0 + VEL * cuando + 24.0 * cuando * cuando
	return x0 - 134.0 + 110.0 * (cuando + 1.0)

func _al_fondo(cuando: float) -> float:
	for i in range(1, VOLANTE.size()):
		if cuando < VOLANTE[i][0]:
			var k := clampf((cuando - VOLANTE[i - 1][0]) / (VOLANTE[i][0] - VOLANTE[i - 1][0]), 0.0, 1.0)
			return lerpf(VOLANTE[i - 1][1], VOLANTE[i][1], pow(k, 1.7) if i == VOLANTE.size() - 1 else smoothstep(0.0, 1.0, k))
	return VOLANTE[-1][1]

## Cuánto se fue de la calle, hasta que choca.
func corrida(cuando := t) -> float:
	var k := clampf((cuando - SE_VA) / (CHOCA - SE_VA), 0.0, 1.0)
	return CORRE if choco() else CORRE * k * k

func _pose() -> void:
	if choco():
		x = LUGAR.x
		hondo = LUGAR.y
		giro = LUGAR.z
		return
	x = _donde(t)
	hondo = _al_fondo(t)
	giro = clampf(atan((_al_fondo(t + 0.04) - corrida(t + 0.04) - _al_fondo(t - 0.04) + corrida(t - 0.04)) / 0.08 / VEL), LUGAR.z, -LUGAR.z)

func paso(dt: float) -> void:
	destello = maxf(0.0, destello - dt * 9.0)
	if choco():
		var antes := u
		u += dt
		_despues(antes, dt)
	else:
		var antes := t
		t += dt
		_pose()
		_viaja(antes, dt)
	_bicho(dt)
	_a_bordo()

func _pasa(antes: float, momento: float, ahora := t) -> bool:
	return antes < momento and ahora >= momento

# ---------- hasta el choque ----------

func _viaja(antes: float, dt: float) -> void:
	_sube -= salta * 300.0 * dt + _sube * 7.0 * dt
	if randf() < dt * 2.0: # la calle está rota
		_sube += randf_range(5.0, 11.0)
	salta += _sube * dt
	j.sonido.sigue("auto-motor", x, 0.9 if t < 0.8 else 0.55, 1.0 + 0.04 * sin(j.tiempo * 1.7) + (0.12 * sin(t * 5.0) if t > GOLPE else 0.0))
	if _pasa(antes, EMPIEZA + 0.3):
		j.hud.decir("c5Auto")
	if _pasa(antes, 0.0):
		j.sonido.toca("miedo-fx")
	if _pasa(antes, CUERDAS):
		j.hud.callar()
		j.sonido.toca_en("mutado-pasos", x - 100.0, 0.9)
	for m: float in TIROS:
		if _pasa(antes, m):
			destello = 1.0
			j.sonido.toca("fal", 0.45)
	if _pasa(antes, CRUZA + 0.3):
		j.sonido.toca_en("mutado-pasos", x + 180.0, 1.0)
	if _pasa(antes, GOLPE):
		_lo_agarra()
	if t > GOLPE:
		if randf() < dt * 5.0:
			_sube += randf_range(-22.0, 26.0)
		if absf(giro) > 0.1 and randf() < dt * 40.0: # las gomas, de costado
			var p := punto(-32.0, -22.0)
			j.manchas.suelta(Vector3(p.x, Datos.PISO - 2.0, p.y), Vector3(randf_range(-30, 40), randf_range(-26, -8), randf_range(-14, 14)), randf_range(1.6, 3.6), Color(0.42, 0.42, 0.45), 0.7, 0.03)
	if t >= CHOCA:
		_choca()

## El paragolpes le da de lleno: se levanta la trompa, estalla el parabrisas y salpica.
func _lo_agarra() -> void:
	_sube -= 110.0
	j.sacudir(1.1)
	j.sonido.toca("choque", 0.6, 1.25)
	j.sonido.toca("golpe", 1.0, 0.7)
	j.sonido.toca("vidrio", 0.7)
	j.sonido.toca("mutado-ataca", 0.8, 1.15)
	_vidrios(18)
	j.manchas.salpica(PEGA, Datos.PISO - 34.0, 16, 1.0, "josefa")

func _choca() -> void:
	t = CHOCA
	u = 0.0
	salta = 0.0
	_pose()
	j.sacudir(1.5)
	j.sonido.toca("choque")
	j.sonido.toca("vidrio", 0.7, 0.9)
	_vidrios(26)
	for i in 34: # las hojas y la corteza
		j.manchas.suelta(Vector3(ARBOL + randf_range(-70, 70), randf_range(-10, 70), 14.0 + randf_range(-20, 20)), Vector3(randf_range(-20, 20), randf_range(-10, 24), 0), randf_range(1.2, 2.4), [Color(0.55, 0.42, 0.2), Color(0.42, 0.42, 0.2), Color(0.34, 0.42, 0.22)][i % 3], randf_range(1.6, 3.2), 0.12)
	for i in 14:
		j.manchas.suelta(Vector3(ARBOL - 6.0, Datos.PISO - randf_range(14, 40), 10.0), Vector3(randf_range(-120, 90), randf_range(-150, -20), randf_range(-80, 20)), randf_range(1.0, 2.2), Color(1.0, 0.72, 0.34), 0.5, 1.0, 1.5)

func _vidrios(n: int) -> void:
	for i in n:
		var p := punto(randf_range(10, 26), randf_range(-20, 10))
		j.manchas.suelta(Vector3(p.x, Datos.PISO - randf_range(42, 54), p.y), Vector3(randf_range(-60, 170), randf_range(-130, -10), randf_range(-70, 20)), 1.0, Color(0.72, 0.82, 0.9), randf_range(0.5, 1.0), 1.0, 0.4)

func _polvo(donde: float, z: float, n: int) -> void:
	for i in n:
		j.manchas.suelta(Vector3(donde + randf_range(-20, 20), Datos.PISO - 2.0, z), Vector3(randf_range(-46, 46), randf_range(-34, -6), randf_range(-16, 16)), randf_range(1.4, 3.2), Color(0.4, 0.38, 0.36), 0.7, 0.05)

## Lo que se ve por las ventanillas. El soldado le tira; el chofer mira para arriba cuando le pasa por el techo.
func _a_bordo() -> void:
	for g in calle._asientos:
		var a: Array = g.get_meta("asiento")
		var p := punto(a[0], a[1])
		g.x = p.x
		g.hondo = p.y
		g._hondo = p.y
		g.alto = float(a[2]) + salta
		g.visible = not _bajo.has(a[3])
	var s := calle._asientos[4]
	s.quien = "ventana_soldado_%d" % (1 if destello > 0.45 else 0)
	s.cara = -1 if t > CUERDAS and t < 2.4 else 1
	calle._asientos[0].quien = "ventana_chofer_mira" if t > GOLPE and t < GOLPE + 0.6 else "ventana_chofer"
	calle._asientos[3].quien = "ventana_tomero%s_0" % ("cuero" if j.partida.campera else "")

# ---------- después ----------

func _despues(antes: float, dt: float) -> void:
	humea(dt)
	for q: String in BAJAN:
		var d: Array = BAJAN[q]
		if _pasa(antes, d[0], u):
			_bajo[q] = true
			var g: Peleador = calle.get(q)
			g.visible = true
			g.planta_en(LUGAR.x + 26.0, 1)
			g.hondo = 78.0
			g.va(d[1], true, func() -> void: g.cara = d[2], d[3])
	if _pasa(antes, BAJA_TOMERO, u): # salta por la ventanilla
		_bajo["tomero"] = true
		j.josefa.reiniciar(LUGAR.x + 18.0 - 22.0)
		j.josefa.alto = 24.0
		j.josefa.mirando = 1

## El motor queda largando vapor.
func humea(dt: float) -> void:
	_humo -= dt
	if _humo > 0.0:
		return
	_humo = 0.09
	var g := randf_range(0.34, 0.5)
	j.manchas.suelta(Vector3(LUGAR.x + 44.0 + randf_range(-10, 8), Datos.PISO - 38.0, 22.0 + calle.plazoleta.corrida - CORRE + randf_range(-10, 10)), Vector3(randf_range(-6, 14), randf_range(-46, -22), 0), randf_range(1.8, 4.2), Color(g, g, g * 1.06), 1.5, -0.05)

## Cuánto se mueve el árbol.
func sacude_el_arbol() -> float:
	return 0.05 * exp(-2.4 * u) * sin(u * 17.0) if choco() else 0.0

# ---------- el cuadrúpedo ----------

func _bicho(_dt: float) -> void:
	bicho.visible = choco() or t > CUERDAS and t < SE_ADELANTA or t > CRUZA
	bicho.silueta.visible = false
	if not bicho.visible:
		return
	if choco() or t >= GOLPE:
		_cae(t - GOLPE if not choco() else CHOCA - GOLPE + u)
	elif t < SE_ADELANTA: # por la vereda, a la par, y los pasa
		var k := (t - CUERDAS) / (SE_ADELANTA - CUERDAS)
		_pone("corre_%d" % (int(t * 32.0) % 16), x + lerpf(-250.0, 330.0, k * k * (1.6 - 0.6 * k)), 6.0 * absf(sin(t * 12.0)), 100.0)
	else: # vuelve para este lado, deja la vereda y cruza
		var falta := GOLPE - t
		var b := clampf((t - BAJA) / (GOLPE - BAJA), 0.0, 1.0)
		_pone("%s_%d" % ["cruza" if b > 0.0 else "corre", int(t * 34.0) % 16], PEGA + 26.0 + 250.0 * falta, 7.0 * absf(sin(t * 13.0)) * (1.0 - b), lerpf(100.0, 6.0, b), -1)

## La caída, cuadro por cuadro. s: hace cuánto lo tocó.
func _cae(s: float) -> void:
	var l: Array = Datos.cuadros.cuadrupedo.caida
	var i := mini(int(s * FPS), l.size() - 1)
	var m: Array = Datos.cuadros.cuadrupedo["cuad_vuela_%d" % i]
	bicho.hondo = 6.0 + maxf(0.0, calle.plazoleta.corrida - CORRE * pow((CAE - SE_VA) / (CHOCA - SE_VA), 2.0))
	bicho.poner("cuad_vuela_%d" % i, PEGA - float(l[i][0]) - m[2], Datos.PISO + 1.0 - float(l[i][1]), true)
	bicho.silueta.visible = true
	bicho.acomodar_silueta(j.cam_x)
	for q: Array in [[21, 0.3, 1.3], [32, 0.9, 0.8], [37, 0.5, 0.95]]: # el techo, y dos veces el piso
		if i >= q[0] and _tocado < q[0]:
			j.sonido.toca_en("golpe", bicho.position.x, q[1], q[2])
			if q[0] > 30:
				_polvo(PEGA + 42.0, 6.0, 8)
				j.manchas.salpica(PEGA + 42.0, Datos.PISO - 6.0, 6, 0.5, "josefa")
	_tocado = i

## Queda tirado atrás de la camioneta.
func queda_tirado(si: bool) -> void:
	bicho.visible = si
	bicho.silueta.visible = false
	if si:
		_tocado = 99 # ya cayó: sin ruido
		_cae(9.0)

func _pone(cuadro: String, medio: float, alto: float, z: float, cara := 1) -> void:
	var k := "cuad_" + cuadro
	var m: Array = Datos.cuadros.cuadrupedo[k]
	bicho.hondo = z
	bicho.poner(k, medio - m[2] / 2.0, Datos.PISO + 2.0 - m[3] - alto, cara < 0)
	bicho.silueta.visible = z < 14.0
	bicho.acomodar_silueta(j.cam_x)

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	if destello > 0.0:
		var p := punto(-30.0, -34.0)
		pone.call(Vector3(p.x, Datos.PISO - 58.0, p.y), 200.0, Vector3(5, 3.6, 2) * destello, 1.0)
	var falla := 1.0 if not choco() else 0.0 if u > 3.2 else 0.9 if sin(u * 31.0) * sin(u * 7.0) > -0.1 else 0.15
	if falla > 0.0:
		var p := punto(84.0, 0.0) if not choco() else Vector2(LUGAR.x + 66.0, 12)
		pone.call(Vector3(p.x, Datos.PISO - 30.0, p.y - 6.0), 130.0, Vector3(3.0, 2.6, 1.8) * falla, 0.9)
