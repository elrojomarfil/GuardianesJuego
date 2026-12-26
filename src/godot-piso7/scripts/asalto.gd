class_name Asalto
extends RefCounted
## El viaje por el Centro y el choque del Cap. 5, todo seguido y sin cortes (pedido de Cris del 2026-12-26): un cuadrúpedo cae de los techos, corre a
## la camioneta, se le sube encima, el chofer pierde el control y se dan contra un árbol de la vereda. Va al compás de la grabación de Cris
## (sonidos/miedo-fx.ogg): el primer golpe de cuerdas es cuando aparece, y el choque, cuando termina de subir.
## t es el tiempo de esa grabación. Después del choque se cuenta aparte, en u. La camioneta la modela herramientas/camioneta.py.

const CUERDAS := 0.85 ## cuándo salta del techo: el golpe de cuerdas está en 1.15
const CAE := 1.35
const CORRE := 1.6
const SALTA := 3.35
const ARRIBA := 3.85
const CHOCA := 7.35
const EMPIEZA := -4.3
const VEL := 158.0
const LUGAR := Vector3(1300, 38, 0.36) ## donde queda la camioneta: x, hondo y giro. Es la 'chocado' de modelar_cap5.py
const ARBOL := 1356.0 ## el tronco, en la vereda
## Hacia dónde se va la camioneta con eso encima: [cuándo, qué tan al fondo].
const VOLANTE := [[ARRIBA, 6.0], [4.4, -26.0], [5.0, -4.0], [5.7, -32.0], [6.3, -12.0], [6.7, -8.0], [CHOCA, 36.0]]
const TIROS := [2.35, 2.85, 4.7, 5.3, 6.0]
const TECHO_AUTO := 56.0
## Los que bajan después, por el otro lado: [cuándo, a dónde va cada uno, hacia dónde queda mirando, qué tan al fondo].
const BAJAN := {"soldado": [1.9, 1486.0, 1, 3.0], "pibe": [2.3, 1466.0, -1, 5.0], "voluntaria": [2.7, 1440.0, -1, 6.0], "chofer": [3.1, 1382.0, 1, 0.0]}
const BAJA_TOMERO := 3.7
const SE_VA := 3.2 ## el cuadrúpedo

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

func _pose() -> void:
	if choco():
		x = LUGAR.x
		hondo = LUGAR.y
		giro = LUGAR.z
		return
	x = _donde(t)
	hondo = _al_fondo(t)
	giro = clampf(atan((_al_fondo(t + 0.04) - _al_fondo(t - 0.04)) / 0.08 / VEL), -LUGAR.z, LUGAR.z)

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
	j.sonido.sigue("auto-motor", x, 0.9 if t < 0.8 else 0.55, 1.0 + 0.04 * sin(j.tiempo * 1.7) + (0.12 * sin(t * 5.0) if t > ARRIBA else 0.0))
	if _pasa(antes, EMPIEZA + 0.3):
		j.hud.decir("c5Auto")
	if _pasa(antes, 0.0):
		j.sonido.toca("miedo-fx")
	if _pasa(antes, CUERDAS):
		j.hud.callar()
	if _pasa(antes, CAE):
		j.sonido.toca_en("golpe", bicho.position.x, 1.0, 0.8)
		j.sacudir(0.3)
		_polvo(x - 100.0, 14.0, 10)
	if _pasa(antes, CORRE):
		j.sonido.toca_en("mutado-pasos", x - 120.0, 0.9)
	for m: float in TIROS:
		if _pasa(antes, m):
			destello = 1.0
			j.sonido.toca("fal", 0.45)
	if _pasa(antes, SALTA):
		j.sonido.toca("mutado-ataca", 0.9)
	if _pasa(antes, ARRIBA): # le cae en el techo
		_sube -= 90.0
		j.sacudir(0.6)
		j.sonido.toca("choque", 0.35, 1.3)
		j.sonido.toca("grito-lejos", 0.8)
	if _pasa(antes, 4.95): # el parabrisas
		j.sonido.toca("vidrio", 0.8)
		j.sacudir(0.3)
		_vidrios(16)
	if t > ARRIBA:
		if randf() < dt * 5.0:
			_sube += randf_range(-22.0, 26.0)
		if absf(giro) > 0.1 and randf() < dt * 40.0: # las gomas, de costado
			var p := punto(-32.0, -22.0)
			j.manchas.suelta(Vector3(p.x, Datos.PISO - 2.0, p.y), Vector3(randf_range(-30, 40), randf_range(-26, -8), randf_range(-14, 14)), randf_range(1.6, 3.6), Color(0.42, 0.42, 0.45), 0.7, 0.03)
	if t >= CHOCA:
		_choca()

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
		j.manchas.suelta(Vector3(ARBOL + randf_range(-70, 70), randf_range(-10, 70), 62.0 + randf_range(-20, 20)), Vector3(randf_range(-20, 20), randf_range(-10, 24), 0), randf_range(1.2, 2.4), [Color(0.55, 0.42, 0.2), Color(0.42, 0.42, 0.2), Color(0.34, 0.42, 0.22)][i % 3], randf_range(1.6, 3.2), 0.12)
	for i in 14:
		j.manchas.suelta(Vector3(ARBOL - 6.0, Datos.PISO - randf_range(14, 40), 44.0), Vector3(randf_range(-120, 90), randf_range(-150, -20), randf_range(-80, 20)), randf_range(1.0, 2.2), Color(1.0, 0.72, 0.34), 0.5, 1.0, 1.5)

func _vidrios(n: int) -> void:
	for i in n:
		var p := punto(randf_range(10, 26), randf_range(-20, 10))
		j.manchas.suelta(Vector3(p.x, Datos.PISO - randf_range(42, 54), p.y), Vector3(randf_range(-60, 170), randf_range(-130, -10), randf_range(-70, 20)), 1.0, Color(0.72, 0.82, 0.9), randf_range(0.5, 1.0), 1.0, 0.4)

func _polvo(donde: float, z: float, n: int) -> void:
	for i in n:
		j.manchas.suelta(Vector3(donde + randf_range(-20, 20), Datos.PISO - 2.0, z), Vector3(randf_range(-46, 46), randf_range(-34, -6), randf_range(-16, 16)), randf_range(1.4, 3.2), Color(0.4, 0.38, 0.36), 0.7, 0.05)

## Lo que se ve por las ventanillas. El soldado le tira; el chofer mira para arriba cuando lo siente en el techo.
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
	s.cara = -1 if t > CAE and t < ARRIBA else 1
	calle._asientos[0].quien = "ventana_chofer_mira" if t > ARRIBA and t < 4.6 else "ventana_chofer"
	calle._asientos[3].quien = "ventana_tomero%s_0" % ("cuero" if j.partida.campera else "")

# ---------- después ----------

func _despues(antes: float, dt: float) -> void:
	humea(dt)
	if _pasa(antes, 0.8, u): # cae y rueda
		j.sonido.toca_en("golpe", bicho.position.x, 1.0, 0.8)
		j.sacudir(0.3)
		_polvo(1462.0, 0.0, 12)
	if _pasa(antes, 2.4, u):
		j.sonido.toca_en("mutado-sisea", 1500.0, 0.9)
	if _pasa(antes, SE_VA, u):
		j.sonido.toca_en("mutado-pasos", 1600.0, 0.9)
	for q: String in BAJAN:
		var d: Array = BAJAN[q]
		if _pasa(antes, d[0], u):
			_bajo[q] = true
			var g: Peleador = calle.get(q)
			g.visible = true
			g.planta_en(1326.0, 1)
			g.hondo = 78.0
			g.va(d[1], true, func() -> void: g.cara = d[2], d[3])
	if _pasa(antes, BAJA_TOMERO, u): # salta por la ventanilla
		_bajo["tomero"] = true
		j.josefa.reiniciar(1318.0 - 22.0)
		j.josefa.alto = 24.0
		j.josefa.mirando = 1

## El motor queda largando vapor.
func humea(dt: float) -> void:
	_humo -= dt
	if _humo > 0.0:
		return
	_humo = 0.09
	var g := randf_range(0.34, 0.5)
	j.manchas.suelta(Vector3(1344.0 + randf_range(-10, 8), Datos.PISO - 38.0, 44.0 + randf_range(-10, 10)), Vector3(randf_range(-6, 14), randf_range(-46, -22), 0), randf_range(1.8, 4.2), Color(g, g, g * 1.06), 1.5, -0.05)

## Cuánto se mueve el árbol.
func sacude_el_arbol() -> float:
	return 0.05 * exp(-2.4 * u) * sin(u * 17.0) if choco() else 0.0

# ---------- el cuadrúpedo ----------

func _bicho(_dt: float) -> void:
	var se_ve := t > CUERDAS and u < 5.2
	bicho.visible = se_ve
	bicho.silueta.visible = false
	if not se_ve:
		return
	if choco():
		_bicho_despues()
	elif t < CAE: # de un techo a la calle
		var k := (t - CUERDAS) / (CAE - CUERDAS)
		_pone("salto_%d" % (1 + int(k * 3.9)), _donde(CAE) - 100.0 - 34.0 * (1.0 - k), 150.0 * (1.0 - k * k), lerpf(116.0, 14.0, k))
	elif t < CORRE:
		_pone("ataca_%d" % int((t - CAE) * 16.0), _donde(CAE) - 100.0, 0.0, 14.0)
	elif t < SALTA:
		var k := (t - CORRE) / (SALTA - CORRE)
		_pone("corre_%d" % (int(t * 30.0) % 16), x + lerpf(-100.0 - VEL * (CORRE - CAE), -80.0, smoothstep(0.0, 1.0, k)), 0.0, 14.0 - 8.0 * k)
	elif t < ARRIBA:
		var k := (t - SALTA) / (ARRIBA - SALTA)
		_pone("salto_%d" % (1 + int(k * 3.9)), x + lerpf(-80.0, -8.0, k), TECHO_AUTO * k + 34.0 * sin(PI * k), 6.0)
	else: # agarrado del techo, tirando manotazos por el parabrisas
		var q := fmod(t - ARRIBA, 1.7)
		var p := punto(-10.0 + 4.0 * sin(t * 5.0) - giro * 26.0, 0.0)
		_pone("ataca_%d" % mini(8, int(q * 12.0)) if q < 0.75 else "pencima0_%d" % (int(t * 11.0) % 6), p.x, TECHO_AUTO - 6.0 + salta, p.y)

## Sale despedido por arriba del capó, rueda, se levanta, los mira y se escapa.
func _bicho_despues() -> void:
	var x0 := LUGAR.x - 8.0
	if u < 0.8:
		_pone("salto_%d" % (1 + int(u * 4.9)), lerpf(x0, 1462.0, u / 0.8), TECHO_AUTO + 169.0 * u - 300.0 * u * u, lerpf(LUGAR.y, 0.0, u / 0.8), 1, -TAU * smoothstep(0.1, 1.0, u / 0.8))
	elif u < 2.0:
		var k := minf(1.0, (u - 0.8) / 0.5)
		_pone("pempujado_%d" % mini(11, 5 + int(k * 6.0)), 1462.0 + 38.0 * (1.0 - (1.0 - k) * (1.0 - k)), 0.0, 0.0)
	elif u < 2.4:
		_pone("golpeado_%d" % mini(2, int((u - 2.0) * 8.0)), 1500.0, 0.0, 0.0)
	elif u < SE_VA: # los mira
		_pone("quieto_%d" % (int(u * 9.0) % 10), 1500.0, 0.0, 0.0, -1)
	else:
		var d := (u - SE_VA) * 250.0
		_pone("corre_%d" % (int(u * 30.0) % 16), 1500.0 + d, 0.0, maxf(0.0, d - 160.0) * 0.9)

func _pone(cuadro: String, medio: float, alto: float, z: float, cara := 1, rota := 0.0) -> void:
	var k := "cuad_" + cuadro
	var m: Array = Datos.cuadros.cuadrupedo[k]
	bicho.hondo = z
	bicho.poner(k, medio - m[2] / 2.0, Datos.PISO + 2.0 - m[3] - alto, cara < 0)
	bicho.rotation.z = rota
	bicho.silueta.visible = z < 14.0 and rota == 0.0
	bicho.acomodar_silueta(j.cam_x)

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	if destello > 0.0:
		var p := punto(-30.0, -34.0)
		pone.call(Vector3(p.x, Datos.PISO - 58.0, p.y), 200.0, Vector3(5, 3.6, 2) * destello, 1.0)
	var falla := 1.0 if not choco() else 0.0 if u > 3.2 else 0.9 if sin(u * 31.0) * sin(u * 7.0) > -0.1 else 0.15
	if falla > 0.0:
		var p := punto(84.0, 0.0) if not choco() else Vector2(1366, 20)
		pone.call(Vector3(p.x, Datos.PISO - 30.0, p.y - 6.0), 130.0, Vector3(3.0, 2.6, 1.8) * falla, 0.9)
