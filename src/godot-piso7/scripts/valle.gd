class_name Valle
extends Planta
## El Valle de Uco de noche: los Caps. 1 y 2 a pie. La acequia de tierra, las casas, los viñedos y, atrás, la cordillera y el portal.
## Lo modelan herramientas/exportar_valle.js y herramientas/modelar_valle.py; la cordillera sale de herramientas/montanas.py.

const NUMERO := 10
const LARGO := 3960.0
const COMPUERTAS := [610.0, 980.0, 1460.0, 1900.0]
const SUBE := 11.0 ## cuánto se levanta la hoja de una compuerta
const LUNA := Vector3(34, 58, -62)
const NUBES := [[0.5, 0.03, 70.0, 380.0, 3.0], [1.1, 0.06, 88.0, 430.0, 11.0], [1.9, 0.085, 112.0, 520.0, 24.0]] ## atrás de la cordillera, delante de los picos y más abajo
const VOLANTE := Vector3(8, 161, -57) ## el volante, desde la x de su compuerta
const ALCANZA := 18.0 ## a cuánto del volante se lo puede agarrar
const CASA := 80.0
const DEL_CAP1 := [[520, "poseido"], [700, "mujer"], [900, "poseido"], [1080, "gordo"], [1250, "mujer"], [1400, "poseido"], [1560, "gordo"], [1640, "mujer"], [1820, "poseido"]]
const PUERTAS := {"tomero": 335.0, "vecino": 1240.0, "cerrada": 1805.0, "galpon": 3557.0}
const DEL_CAP2 := [[2990, "poseido"], [3190, "mujer"], [3330, "gordo"], [3480, "poseido"], [3700, "mujer"]]
const REFUERZOS := [[3880, "mujer"], [3060, "poseido"], [2860, "gordo"]] ## salen cuando vuelve con el segundo bidón
const CAJA := 1840.0 ## la caja de cartuchos

var agua := -200.0 ## hasta qué x llegó el agua
var ola := -9999.0 ## por dónde va la ola del final
var abiertas: Array[float] = [0.0, 0.0, 0.0, 0.0] ## cuánto se levantó cada compuerta, de 0 a 1
var portal := 1.0
var _datos: Dictionary = Datos.json("res://datos/valle.json")
var _luces_fijas: Array = _datos.luces
var _cielo := ShaderMaterial.new()
var _agua := ShaderMaterial.new()
var capitulo := 1
var _meta := -200.0 ## hasta dónde va a llegar el agua
var _angulo: Array[float] = [0.0, 0.0, 0.0, 0.0] ## de cada volante
var _angulo0 := 0.0
var _vueltas: Array[int] = [0, 0, 0, 0]
var _va_la_ola := false
var _volantes: Array[Node3D] = []
var _caja: MeshInstance3D
var ente := Ente.new()
var pista := Aerodromo.new()

func _init() -> void:
	numero = NUMERO

func archivo() -> String:
	return "valle"

func exterior() -> bool:
	return true

func topes() -> Array:
	return [-20, LARGO + 20]

func _puebla() -> void:
	_cielo.shader = preload("res://shaders/cielo.gdshader")
	Tormenta.pone_sierra(_cielo, 690.0) # el Tupungato, abajo de la nave
	_cielo.set_shader_parameter("uTorA", load("res://arte/tormenta-a.png"))
	_cielo.set_shader_parameter("uTorB", load("res://arte/tormenta-b.png"))
	_cielo.set_shader_parameter("uNubes", Tormenta.NUBES)
	_cielo.render_priority = -10
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	_malla("Cielo", q, _cielo, Vector3.ZERO)
	var fuego := ShaderMaterial.new()
	fuego.shader = preload("res://shaders/fuego.gdshader")
	var llama := QuadMesh.new()
	llama.size = Vector2(26, 36)
	for f: Dictionary in _luces_fijas:
		if f.tipo == "fuego":
			_malla("Fuego", llama, fuego, Datos.p3(float(f.x), Datos.PISO - 21.0, 3))
	_agua.shader = preload("res://shaders/agua.gdshader")
	var p := PlaneMesh.new()
	p.size = Vector2(2600, 78)
	p.subdivide_width = 520
	p.subdivide_depth = 3
	_malla("Agua", p, _agua, Datos.p3(1100, Datos.PISO + 3.0, -79))
	for i in COMPUERTAS.size():
		_volantes.append(_un_volante(COMPUERTAS[i]))
	_caja = _bulto(Vector3(10, 6, 7), Color8(138, 88, 46), Datos.p3(CAJA, Datos.PISO - 3.0, 4), self)
	_bulto(Vector3(3, 2.4, 7.4), Color8(196, 52, 46), Vector3(0, 0.6, 0), _caja)
	ente.armar(j)
	add_child(ente)
	materiales.append(ente.material())
	ente.desperto.connect(func() -> void: j.luego(1.6, func() -> void:
		if ente.vivo() and visible:
			j.sonido.musica("ente")))
	ente.cayo.connect(_cayo_el_ente)
	for i in DEL_CAP1.size():
		var z := _pone_uno("p%d" % i, DEL_CAP1[i][1], "piso", DEL_CAP1[i][0] + 22.0, -1, Vector2(6, LARGO), j.ajustes.poseido_ve)
		z.set_meta("cap", 1)
	for i in DEL_CAP2.size():
		_pone_uno("v%d" % i, DEL_CAP2[i][1], "piso", DEL_CAP2[i][0] + 22.0, -1, Vector2(2060, LARGO), j.ajustes.poseido_ve).set_meta("cap", 2)
	for i in REFUERZOS.size():
		_pone_uno("r%d" % i, REFUERZOS[i][1], "piso", REFUERZOS[i][0] + 22.0, -1, Vector2(2060, LARGO), j.ajustes.refuerzos_ven).set_meta("cap", 3)
	pista.armar(self)
	add_child(pista)
	pista.despego.connect(j.volar)
	materiales.append_array(pista.materiales)
	j.tomero.cargo.connect(pista.cargo)

func _bulto(medida: Vector3, color: Color, donde: Vector3, padre: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = medida
	n.mesh = b
	n.material_override = _pintura(color)
	n.position = donde
	padre.add_child(n)
	return n

func _pintura(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/mancha.gdshader")
	m.set_shader_parameter("uTinte", color)
	m.set_shader_parameter("uSuelto", 1.0)
	materiales.append(m)
	return m

## El volante de hierro de una compuerta: la rueda, tres rayos y la manija.
func _un_volante(g: float) -> Node3D:
	var eje := Node3D.new()
	eje.name = "Volante"
	eje.position = Datos.p3(g + VOLANTE.x, VOLANTE.y, VOLANTE.z)
	add_child(eje, true)
	var hierro := _pintura(Color8(150, 62, 44))
	var aro := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 7.0
	t.outer_radius = 9.4
	t.rings = 20
	t.ring_segments = 6
	aro.mesh = t
	aro.rotation.x = PI / 2.0
	aro.material_override = hierro
	eje.add_child(aro)
	for i in 3:
		var r := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(16, 1.6, 1.6)
		r.mesh = b
		r.rotation.z = i * PI / 3.0
		r.material_override = hierro
		eje.add_child(r)
	var c := _bulto(Vector3(4, 4, 4), Color8(96, 92, 92), Vector3.ZERO, eje)
	c.rotation.z = 0.5
	_bulto(Vector3(2.4, 2.4, 6), Color8(196, 150, 84), Vector3(0, 8.2, 3), eje)
	return eje

func _malla(nombre: String, malla: Mesh, mat: ShaderMaterial, donde: Vector3) -> void:
	var n := MeshInstance3D.new()
	n.name = nombre
	n.mesh = malla
	n.material_override = mat
	n.position = donde
	n.layers = 1
	n.custom_aabb = AABB(Vector3(-9000, -3000, -3000), Vector3(18000, 6000, 6000))
	add_child(n)
	materiales.append(mat)

func camara() -> Vector2:
	return Vector2(0, LARGO)

func paredes() -> Vector2:
	return Vector2(-400, LARGO + 400)

func muro() -> Vector4:
	return Vector4.ZERO

func limites() -> Vector2:
	return Vector2(6, ente.x - 14.0 - 22.0 if ente.vivo() else LARGO - 60) # del Ente no se pasa

## Las hojas de las compuertas, los molinos y lo que cuelga de los aleros.
func mover_puertas(_dt: float) -> void:
	for g in _grupos:
		var tipo: String = g.tipo
		var n: Node3D = g.nodo
		if tipo.begins_with("compuerta"):
			n.position.y = (g.pivote as Vector3).y + abiertas[int(tipo.right(1))] * SUBE
		elif tipo.begins_with("molino"):
			n.rotation.z = -j.tiempo * 0.7
		elif tipo.begins_with("colgante"):
			n.rotation.z = sin(j.tiempo * 1.1 + (g.pivote as Vector3).x) * 0.05
		elif tipo in ["fijo", "muebles"]: # lo que está lejos de la cámara no se dibuja
			n.visible = true

## La llama de cada luz titila distinto.
func _titila(i: int) -> float:
	return 0.86 + 0.09 * sin(j.tiempo * 7.0 + i * 5.0) + 0.05 * sin(j.tiempo * 17.0 + i * 3.0)

func luces(pone: Callable) -> void:
	ente.luces(pone)
	var medio := j.cam_x + j.ancho / 2.0
	for i in _luces_fijas.size():
		var q: Dictionary = _luces_fijas[i]
		var x := float(q.x)
		if absf(x - medio) > j.ancho / 2.0 + 180.0:
			continue
		var k := _titila(i)
		match q.tipo: # .30 en la última: el paisaje ya las tiene calculadas y solo alumbran a los que se mueven
			"fuego": pone.call(Vector3(x, Datos.PISO - 13.0, -3), 190.0, Vector3(4.4, 1.9, 0.62) * k, 0.3)
			"farol": pone.call(Vector3(x, Datos.PISO - 59.0, -3), 200.0, Vector3(3.0, 1.85, 0.84) * k, 0.3)

func luz() -> Dictionary:
	var k := maxf(0.35, 1.0 - j.cam_x / 1700.0) * portal
	var r := Tormenta.rayo(j.tiempo) * portal
	var f := (r.x + r.y + r.z) * j.ajustes.relampago # los relámpagos llegan, apenas, hasta el valle
	var pp := donde_el_portal()
	return {"uPortalP": pp, "uRayo": r, "uNave": pista.nave(), "uBan": Tormenta.bancos(j.tiempo, j.cam_x, NUBES), "uClaro": Vector4(pp.x, pp.y + 4.0, 150.0, 66.0),
		"uAstro": Vector4(floorf(j.ancho * 0.32 - j.cam_x * 0.02), 22.0, j.ajustes.rayos_luna, 270.0), "uAstroC": Vector3(0.42, 0.56, 0.9),
		"uExt": 1.0, "uAmb": Vector3(0.2, 0.25 + 0.05 * f, 0.4 + 0.02 * f), "uCie": Vector3(0.05, 0.07 + 0.09 * k + 0.16 * f, 0.13 + 0.03 * k + 0.07 * f), "uLunaD": LUNA, "uLunaC": Vector3(0.5, 0.66, 1.05), "uVen": Vector4.ZERO, "uLamp": Vector4.ZERO,
		"uZF": 2000.0, "TECHO": -400.0, "uRincon": 1.0, "uFaro": Vector3(1.0, 0.6, 0.28) * _titila(0), "uHasta": agua, "uOla": ola, "uAbiertas": _donde_abiertas(), "uPortal": portal}

## Dónde se ve el portal: lejísimos, detrás de la cordillera, así que casi no se corre al caminar.
func donde_el_portal() -> Vector2:
	return Vector2(floorf(j.ancho * 0.8 - j.cam_x * 0.02), 44.0)

func brillos() -> Array:
	return ente.brillos()

func _donde_abiertas() -> Vector4:
	var v := Vector4(-9999, -9999, -9999, -9999)
	for i in 4:
		if abiertas[i] > 0.5:
			v[i] = COMPUERTAS[i]
	return v

func musica() -> String:
	return "ente" if ente.despierto() else "" if ente.modo in ["muere", "muerto"] and capitulo == 1 else "camino"

func entrada() -> float:
	return 22.0 + CASA

# ---------- el capítulo ----------

func empezar(cual: int, guardada := false) -> void:
	if guardada:
		_de_cero()
	var sigue := guardada or capitulo == 1 and ente.modo == "muerto" and not j.desde_el_menu # viene de jugar el Cap. 1
	capitulo = cual
	var p := j.partida
	if cual == 1:
		p.de_cero()
		p.vida = j.ajustes.vida
		p.vidas = j.ajustes.vidas
		_de_cero()
		j.josefa.reiniciar(CASA)
		j.josefa.mirando = 1
		j.cam_x = 0.0
		j.sonido.musica("")
		j.luego(0.9, func() -> void:
			j.sonido.toca("ente-grita-lejos")
			j.luego(4.5, func() -> void:
				if visible:
					j.sonido.musica("camino")))
		j.titulo_de_capitulo(1, "UN GRITO\nEN LA NOCHE", _di("intro"), false)
	else:
		_empieza_el_viaje(sigue)
		if guardada:
			j.josefa.reiniciar(j.ajustes.ente_x - 40.0)
			j.josefa.mirando = 1
			j.cam_x = j.josefa.px - 140.0
		j.sonido.musica("camino")
		j.titulo_de_capitulo(2, "EL VIAJE", _di("cap2"), false)

## El valle de fondo en la portada: la finca como al empezar el Cap. 1, o la pista con la avioneta.
func de_adorno(con_la_pista: bool) -> void:
	capitulo = 1
	_de_cero()
	pista.reiniciar()
	j.josefa.visible = false
	j.tomero.reiniciar(CASA)
	j.tomero.mirando = 1
	if con_la_pista:
		_ya_paso_la_ola()
		ente.visible = false
		j.tomero.visible = false
		j.tomero.silueta.visible = false
		for e in enemigos:
			e.visible = false

func paso_de_adorno(dt: float) -> void:
	_mueve_agua(dt)
	pista.avioneta.paso(dt)

## Todo el valle como la primera noche: el agua atrás de la primera compuerta, los poseídos en su lugar.
func _de_cero() -> void:
	agua = COMPUERTAS[0]
	_meta = agua
	ola = -9999.0
	_va_la_ola = false
	abiertas = [0.0, 0.0, 0.0, 0.0]
	_vueltas = [0, 0, 0, 0]
	_angulo = [0.0, 0.0, 0.0, 0.0]
	portal = 1.0
	_caja.visible = true
	ente.reiniciar()
	j.partida.visto.erase("muertos%d" % NUMERO)
	manchas.limpiar_sangre()
	acomodar()

func acomodar() -> void:
	_acomoda_poseidos()
	for e in enemigos: # cada capítulo tiene los suyos, y los refuerzos esperan
		var cap: int = e.get_meta("cap")
		if cap != capitulo and not (cap == 3 and capitulo == 2 and j.partida.visto.get("refuerzos", false)):
			e.modo = "nada"
			e.visible = false

## Un rato después de matar al Ente: a buscar la avioneta. Si se empieza directo acá, con lo que se tendría a esa altura.
func _empieza_el_viaje(sigue: bool) -> void:
	var p := j.partida
	if not sigue:
		p.de_cero()
		_de_cero()
		p.mochila = true
		p.escopeta = true
		p.con_escopeta = true
		p.mapa = true
		p.botiquines = 1
		p.cartuchos = j.ajustes.cap2_cartuchos
		p.tomado.merge({"mochila": true, "escopeta": true, "mapa": j.con_mapa(), "botiquin": true})
		p.visto.merge({"casaTomero": true, "casaVecino": true, "tutorialEscopeta": true, "tutorialCompuerta": true})
		p.hecho.radio = true
	p.vida = j.ajustes.vida
	p.vidas = j.ajustes.vidas
	p.visto.traia = {"mapa": p.mapa, "botiquines": p.botiquines, "cartuchos": p.cartuchos}
	_ya_paso_la_ola()
	pista.reiniciar()
	acomodar()
	if not sigue:
		j.josefa.reiniciar(j.ajustes.ente_x - 40.0)
	j.josefa.mirando = 1
	j.cam_x = j.josefa.px - 140.0

## El valle con el agua corriendo y el Ente muerto.
func _ya_paso_la_ola() -> void:
	abiertas = [1.0, 1.0, 1.0, 1.0]
	_vueltas = [3, 3, 3, 3]
	agua = LARGO
	_meta = LARGO
	_va_la_ola = false
	ola = -9999.0
	_caja.visible = false
	ente.modo = "muerto"

## Sin vidas en el Cap. 2: el viaje vuelve a empezar, con lo que traía del Cap. 1.
func _otra_vez_el_viaje() -> void:
	var p := j.partida
	var traia: Dictionary = p.visto.get("traia", {"mapa": true, "botiquines": 1, "cartuchos": 5})
	p.vida = j.ajustes.vida
	p.vidas = j.ajustes.vidas
	p.mapa = traia.mapa
	p.botiquines = int(traia.botiquines)
	p.cartuchos = maxi(int(traia.cartuchos), j.ajustes.cartuchos_minimos)
	p.con_escopeta = p.escopeta
	p.bidon = false
	p.campera = false
	p.bidones = 0
	p.cargados = 0
	for k: String in ["bidon", "campera", "cartuchos"]:
		p.tomado.erase(k)
	for k: String in ["refuerzos", "avioneta", "muertos%d" % NUMERO]:
		p.visto.erase(k)
	pista.reiniciar()
	manchas.limpiar_sangre()
	acomodar()
	j.josefa.reiniciar(j.ajustes.cap2_x)
	j.josefa.mirando = 1
	j.cam_x = j.josefa.px - 140.0
	j.hud.decir("cap2Reinicio")

func _llegan_refuerzos() -> void:
	j.partida.visto.refuerzos = true
	for e in enemigos:
		if e.get_meta("cap") == 3:
			(e as Poseido).volver(true)
			e.visible = true
	j.hud.decir("refuerzos")

## Desde dónde vuelve: la última casa que pasó.
func _ultima_casa(x: float) -> float:
	var mejor := CASA
	for c: float in PUERTAS.values():
		if c - 22.0 < x - 30.0:
			mejor = maxf(mejor, c - 22.0)
	return mejor

func vuelve_a_su_modo() -> bool:
	var p := j.partida
	p.vida = j.ajustes.vida
	if p.vidas <= 0 and capitulo == 2:
		_otra_vez_el_viaje()
		return true
	if p.vidas <= 0:
		p.de_cero()
		p.vida = j.ajustes.vida
		p.vidas = j.ajustes.vidas
		_de_cero()
		j.josefa.reiniciar(CASA)
		j.cam_x = 0.0
		j.sonido.musica("camino")
		j.hud.decir_varios(["El valle vuelve a empezar...", "Otra vez a casa: la escopeta, la mochila, el mapa."])
		return true
	if p.escopeta: # unos cartuchos de yapa para no quedar a los puños
		p.cartuchos = maxi(p.cartuchos, j.ajustes.cartuchos_minimos)
		p.con_escopeta = true
	var con_el_ente := ente.despierto() and j.josefa.px > ente.x - 700.0
	var x := j.ajustes.ente_x - 220.0 if con_el_ente else _ultima_casa(j.josefa.px)
	if capitulo == 2: # con un bidón, o con nafta en el tanque, vuelve al lado de la avioneta
		x = Aerodromo.AL_LADO - 80.0 if p.bidon or p.cargados else maxf(j.ajustes.cap2_x, x)
	if con_el_ente:
		ente.sigue_la_pelea()
		if not ente.mojado: # la última compuerta queda para volver a usarla
			abiertas[3] = 0.0
			_vueltas[3] = 0
			_angulo[3] = 0.0
			agua = minf(agua, COMPUERTAS[3])
			_meta = agua
			_va_la_ola = false
			ola = -9999.0
	j.josefa.reiniciar(x)
	j.josefa.mirando = 1
	j.cam_x = x - j.ancho / 2.0
	for e in enemigos: # los muertos siguen muertos; a los otros no se los encuentra encima
		if e is Poseido and e.vivo():
			(e as Poseido).volver(false)
			if absf(e.x - x) < 90.0:
				e.x = x + (90.0 if e.x >= x else -90.0)
	return true

# ---------- el agua ----------

func _mueve_agua(dt: float) -> void:
	if agua < _meta:
		agua = minf(_meta, agua + j.ajustes.agua_corre * dt)
		if randf() < 0.5:
			_gota(agua, Vector3(20, randf_range(-40, -10), randf_range(-10, 10)))
	if _va_la_ola:
		ola += j.ajustes.ola_corre * dt
		agua = maxf(agua, ola)
		if ola > ente.x + 10.0:
			ente.lo_agarra_la_ola()
		for i in 5:
			_gota(ola - randf() * 14.0, Vector3(randf_range(40, 100), randf_range(-150, -60), randf_range(-20, 30)), 0.7)
		if ola > 2300.0:
			_va_la_ola = false
			ola = -9999.0

func _gota(x: float, v: Vector3, vida := 0.5) -> void:
	manchas.suelta(Vector3(x, Datos.PISO + 4.0, randf_range(-96, -62)), v, randf_range(1.0, 2.0), Color(0.72, 0.84, 0.98), vida, 0.6)

func _abre(i: int) -> void:
	j.sonido.toca_en("compuerta", COMPUERTAS[i])
	j.sacudir(0.15)
	abiertas[i] = 0.01
	for k in 40:
		_gota(COMPUERTAS[i] + VOLANTE.x + randf_range(-5, 5), Vector3(randf_range(30, 120), randf_range(-110, -30), randf_range(-20, 20)), randf_range(0.6, 1.1))
	if i < COMPUERTAS.size() - 1:
		_meta = COMPUERTAS[i + 1]
	else: # la última larga la ola
		_meta = LARGO
		_va_la_ola = true
		ola = COMPUERTAS[i] + 16.0
		j.sonido.toca_en("chapoteo", ola, 1.0, 0.6)

## La compuerta cerrada que tiene a mano, o -1.
func _compuerta() -> int:
	var q := j.josefa
	if q.alto > 0.0 or q.tirada() or q.apunta or j.partida.bidon or not q.viva() or q.estado in ["agarrada", "zafa", "cae"]:
		return -1
	for i in COMPUERTAS.size():
		if abiertas[i] == 0.0 and absf(q.centro() - COMPUERTAS[i] - VOLANTE.x) < ALCANZA:
			return i
	return -1

## Al lado de una compuerta cerrada, ACCIÓN agarra el volante (si no hay nadie encima).
func antes(e: Dictionary) -> void:
	if j.josefa != j.tomero or j.josefa.quieta:
		return
	var tom := j.tomero
	if tom.estado in Tomero.EN_EL_VOLANTE:
		j.hud.puede = "GIRAR"
		j.hud.marca_x = COMPUERTAS[tom.compuerta] + VOLANTE.x - j.cam_x
		j.hud.vueltas = _vueltas[tom.compuerta]
		return
	var i := _compuerta()
	if i < 0 or absf(tom.rival - tom.centro()) < 60.0:
		return
	if not j.partida.visto.get("tutorialCompuerta", false) and i == 0:
		j.partida.visto.tutorialCompuerta = true
		j.hud.tutorial("compuerta")
		return
	j.hud.puede = "GIRAR"
	j.hud.marca_x = COMPUERTAS[i] + VOLANTE.x - j.cam_x
	j.hud.vueltas = _vueltas[i]
	if e.accion_toco:
		if agua < COMPUERTAS[i] - 2.0:
			j.hud.avisar("ACÁ NO LLEGA EL AGUA · PRIMERO LA COMPUERTA DE ATRÁS")
			j.sonido.toca("vacia")
		else:
			_angulo0 = _angulo[i]
			tom.tomar_volante(i, COMPUERTAS[i])
	e.accion_toco = false
	e.accion = false

func _gira(i: int, cuanto: float) -> void:
	_angulo[i] = _angulo0 + cuanto

func _media_vuelta(i: int) -> void:
	_vueltas[i] += 1
	_angulo0 = _angulo[i]
	if _vueltas[i] >= j.ajustes.volante_vueltas:
		_abre(i)
		j.tomero.soltar_volante()

# ---------- un cuadro ----------

func golpe(desde: float, dir: int, llega: float, _saca: int) -> bool:
	return dir > 0 and ente.le_pega(Vector2(desde + dir * (llega + 8.0), Datos.PISO - 26.0), 0.0, false, false, 0.5)

func escopetazo(p: Vector2, d: float, ojo: bool, ya := false) -> bool:
	return ente.le_pega(p, d, ojo, ya)

func tiro_directo(desde: Vector2, dir: Vector2, alcance: float) -> Vector2:
	return ente.ojo_en_la_linea(desde, dir, alcance)

func _cayo_el_ente() -> void:
	j.hud.avisar("EL ENTE CAYÓ")
	j.despues(3.5, func() -> void: j.fin_del_capitulo(1))

func paso(dt: float) -> void:
	ente.paso(dt, not j.josefa.quieta and j.josefa.viva())
	if ente.despierto():
		j.hud.jefe = maxf(0.0, ente.vida / j.ajustes.ente_vida)
		j.hud.jefe_nombre = "EL ENTE"
		j.hud.jefe_nota = ""
		j.hud.pelea = true
	for i in 4:
		if abiertas[i] > 0.0:
			abiertas[i] = minf(1.0, abiertas[i] + dt / 0.45)
		_volantes[i].rotation.z = -_angulo[i]
		_volantes[i].position.y = -VOLANTE.y + abiertas[i] * SUBE
	_mueve_agua(dt)
	pista.paso(dt)
	var q := j.josefa
	if _caja.visible and capitulo == 1 and absf(q.centro() - CAJA) < 10.0 and q.alto < 6.0:
		_caja.visible = false
		j.partida.cartuchos += j.ajustes.caja_cartuchos
		j.partida.con_escopeta = j.partida.escopeta
		j.hud.avisar("+%d CARTUCHOS" % j.ajustes.caja_cartuchos)
		j.sonido.toca("amartilla")

# ---------- las casas ----------

func lugares() -> Array:
	var l := [[PUERTAS.tomero, "ENTRAR", _entra.bind("tomero", "casaTomero")], [PUERTAS.vecino, "ENTRAR", _entra.bind("vecino", "casaVecino")],
		[PUERTAS.cerrada, "PUERTA", func() -> void: j.sonido.toca("puerta-cerrada"); j.hud.decir("cerrada")]]
	if capitulo == 2:
		l.append([PUERTAS.galpon, "ENTRAR", _entra.bind("galpon", "galpon")])
		l.append([Aerodromo.AL_LADO, pista.cartel(), pista.usar])
	return l

func _entra(cual: String, visto: String) -> void:
	j.sonido.toca("casa")
	j.entrar_pieza(cual, visto, visto)

func ocupado() -> bool:
	return pista.a_bordo() or j.tomero.estado == "carga"

## Hacia dónde mira la cámara, si no es a Tomero.
func foco() -> float:
	return pista.foco() if pista.a_bordo() else INF

func sale_de_pieza() -> void:
	j.josefa.mirando = 1
	var p := j.partida
	if j.saliendo == "cabina":
		pista.baja()
	if j.saliendo == "galpon":
		j.josefa.mirando = -1
		if p.bidon and p.bidones >= j.ajustes.bidones and not p.visto.get("refuerzos", false):
			_llegan_refuerzos()
	if p.escopeta and not p.visto.get("tutorialEscopeta", false):
		p.visto.tutorialEscopeta = true
		j.hud.tutorial("escopeta")
