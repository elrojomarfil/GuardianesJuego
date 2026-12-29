class_name Cap5
extends Planta
## Lo que comparten los lugares del Cap. 5 (campamento.gd, viaje.gd, calle.gd, hospital.gd): la gente, los poseídos que entran por tandas, los que
## trae el ruido del fusil, por dónde va la historia (partida.c5) y desde dónde se vuelve si lo alcanzan.

const CAMPAMENTO := 20
const CALLE := 21
const HOSPITAL := 22
const VIAJE := 23 ## la camioneta, entre el campamento y la calle

var gente: Array[Gente] = []
var peleadores: Array[Peleador] = []
var _rondas: Array[Gente] = [] ## los que van y vienen con lo suyo
var _mira := INF ## la cámara va para ahí un rato, sin que Tomero desaparezca
var _tiros := 0
var _ruido_viene := -1.0
var _cielo: ShaderMaterial
var _fondo: MeshInstance3D ## el cielo
var _agua: MeshInstance3D ## la lluvia, donde llueve
var _gotas: MeshInstance3D ## y lo que salta cuando pega en el piso

var cual := "c5" ## en qué campo de la partida está por dónde va
var hoja_gente := "cap5"

var va_por: int: ## por dónde va el capítulo
	get: return j.partida.get(cual)
	set(v): j.partida.set(cual, v)

func archivo() -> String:
	return ["campamento", "calle", "hospital", "viaje"][numero - CAMPAMENTO]

## Pasa al momento que sigue y lo guarda.
func _sigue(n: int) -> void:
	va_por = n
	j.guardar_cap5(numero)

func mira() -> float:
	return _mira

func _alguien(quien: String, x: float, cara: int, lejos := 0.0, voz := "", en := "piso", g: Gente = null) -> Gente:
	if g == null:
		g = Gente.new()
	g.de_hoja = hoja_gente
	g.name = quien.capitalize().replace(" ", "")
	g.nacer(j, quien, x, cara, lejos, voz)
	g.zona = en
	add_child(g, true)
	gente.append(g)
	materiales.append(g.material_override)
	return g

## Alguien que se defiende. con_fusil: tira; si no, pega con lo que tenga.
func _uno_que_pelea(quien: String, x: float, cara: int, con_fusil: bool, lejos := 0.0, voz := "", en := "piso") -> Peleador:
	var g := Peleador.new()
	g.tira = con_fusil
	_alguien(quien, x, cara, lejos, voz, en, g)
	peleadores.append(g)
	return g

## Alguien que va y viene entre a y b. como: qué lleva cuando va; vuelve con las manos vacías. corre: apurado. para: cuánto se queda en cada punta.
func _de_ronda(quien: String, a: float, b: float, lejos: float, como := "camina", corre := false, para := Vector2(0.6, 3.0), en := "piso") -> Gente:
	var g := _alguien(quien, lerpf(a, b, randf()), 1, lejos, "", en)
	g.set_meta("ronda", {"a": a, "b": b, "como": como, "corre": corre, "para": para, "falta": 0.0})
	_rondas.append(g)
	return g

func _hace_rondas(dt: float) -> void:
	for g in _rondas:
		if not g.visible or g.yendo() or g.zona != j.zona:
			continue
		var r: Dictionary = g.get_meta("ronda")
		r.falta -= dt
		if r.falta > 0.0:
			continue
		r.falta = randf_range(r.para.x, r.para.y)
		var va_a_b := absf(g.x - float(r.b)) > absf(g.x - float(r.a))
		g.anda = r.como if va_a_b else "camina"
		g.va(r.b if va_a_b else r.a, r.corre)

## Cada poseído va por el que tiene más cerca: Tomero o uno que pelea, y nunca más de dos por el mismo.
func _reparte_rivales() -> void:
	var cuantos := {}
	for e in enemigos:
		var z := e as Poseido
		if z == null or not z.vivo() or not z.visible or z.llama != INF: # el que va para donde suena no pelea con nadie
			if z:
				z.rival = null
			continue
		if z.modo in ["tiene", "tieneE"]:
			if z.rival:
				cuantos[z.rival] = cuantos.get(z.rival, 0) + 1
			continue
		var mejor: Peleador = null
		var d := INF if z.get_meta("solo_a_ellos", false) else absf(j.josefa.centro() - z.x) - 14.0
		for p in peleadores:
			if p.en_pie() and cuantos.get(p, 0) < 2 and absf(p.x - z.x) < d:
				mejor = p
				d = absf(p.x - z.x)
		z.rival = mejor
		if mejor:
			cuantos[mejor] = cuantos.get(mejor, 0) + 1

## Un dibujo quieto: un catre, una sábana, la camilla en el piso.
func _cosa(cual: String, x: float, lejos := 0.0, en := "piso", hace := "") -> Gente:
	var g := _alguien(cual, x, 1, lejos, "", en)
	g.haciendo = hace
	g.pie = 3.0
	return g

## Un poseído que entra con su tanda. "": está desde el principio.
func _uno(nombre: String, tipo: String, x: float, tanda := "", cara := -1, ve := 170.0, en := "piso", entre := Vector2(-3400, 6400)) -> Poseido:
	var z := _pone_uno(nombre, tipo, en, x, cara, entre, ve)
	z.sumar_hoja("fal", load("res://arte/fal.png"), load("res://arte/fal-n.png")) # ahí están los que muerde el perro
	if j.ajustes.pelea_3d and numero == CALLE:
		z.sumar_hoja("pelea3d", load("res://arte/pelea3d.png"), load("res://arte/pelea3d-n.png")) # los de la pelea contra varios
	z.set_meta("tanda", tanda)
	return z

func _sueltas() -> Array:
	return j.partida.visto.get_or_add("tandas%d" % numero, [])

## Entra una tanda, y va para donde está Tomero.
func _larga(tanda: String, despiertos := true) -> void:
	if tanda not in _sueltas():
		_sueltas().append(tanda)
	for z in _de(tanda):
		if String(z.name) in j.partida.visto.get("muertos%d" % numero, []):
			continue
		z.volver(true)
		z.visible = true
		if despiertos:
			z.despertar()

func _de(tanda: String) -> Array:
	return enemigos.filter(func(e: Enemigo) -> bool: return e.get_meta("tanda") == tanda)

func _quedan(tanda: String) -> bool:
	return _de(tanda).any(func(e: Enemigo) -> bool: return e.vivo())

func acomodar() -> void:
	_acomoda_poseidos()
	for e in enemigos:
		var t: String = e.get_meta("tanda")
		if t != "" and t not in _sueltas():
			e.modo = "nada"
			e.visible = false
		if e is Poseido:
			(e as Poseido).llama = INF
	_mira = INF
	_ruido_viene = -1.0
	j.tomero.lleva = ""
	_acomoda()

## Quién está y dónde, según por dónde va la historia.
func _acomoda() -> void:
	pass

## Desde dónde se sigue: [zona, x, hacia dónde mira].
func punto() -> Array:
	return ["piso", 60.0, 1]

## Lo pone donde se sigue, con los que van con él.
func pone_al_llegar() -> void:
	var p := punto()
	j.zona = p[0]
	j.josefa.reiniciar(float(p[1]) - 22.0)
	j.josefa.mirando = p[2]
	j.cam_x = (foco() if foco() != INF else float(p[1])) - j.ancho / 2.0 # si viene arriba de algo, la cámara empieza ahí
	j.espe.venir(true)
	j.perro.venir()

func vuelve_a_su_modo() -> bool:
	var p := j.partida
	p.vida = j.ajustes.vida
	if p.vidas <= 0:
		p.vidas = j.ajustes.vidas
	p.cartuchos = maxi(p.cartuchos, j.ajustes.cartuchos_minimos)
	if p.fal:
		p.balas_fal = maxi(p.balas_fal, j.ajustes.fal_minimas)
	acomodar()
	pone_al_llegar()
	j.sonido.musica(musica())
	return true

## Un tiro del fusil se oye lejos: cada tantos, aparece otro.
func ruido(_x: float) -> void:
	_tiros += 1
	if _tiros % j.ajustes.fal_ruido == 0:
		_ruido_viene = 1.6

func _llega_por_el_ruido() -> void:
	for e: Enemigo in _de("ruido"):
		if e.modo == "nada" and e.zona == j.zona and String(e.name) not in j.partida.visto.get("muertos%d" % numero, []):
			var z := e as Poseido
			var lado := -1.0 if randf() < 0.35 else 1.0
			var r := limites()
			var x := j.josefa.centro() + lado * (j.ancho * 0.5 + 40.0)
			if x < r.x or x > r.y:
				x = j.josefa.centro() - lado * (j.ancho * 0.5 + 40.0)
			z.casa = x
			z.volver(true)
			z.visible = true
			z.despertar()
			return

func _llueve(gotas: int) -> void:
	_agua = _de_agua("Lluvia", "lluvia", gotas)
	(_agua.material_override as ShaderMaterial).set_shader_parameter("uViento", j.ajustes.portada_viento)
	_gotas = _de_agua("Salpica", "salpica", roundi(gotas * 0.6))
	(_gotas.material_override as ShaderMaterial).set_shader_parameter("uFuerza", j.ajustes.salpica)

func _de_agua(nombre: String, shader: String, gotas: int) -> MeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	var n := MeshInstance3D.new()
	n.name = nombre
	n.mesh = Portada.gotas(gotas)
	n.material_override = m
	n.custom_aabb = AABB(Vector3(-20000, -3000, -9000), Vector3(60000, 6000, 18000))
	add_child(n)
	materiales.append(m)
	return n

func paso(dt: float) -> void:
	if _fondo:
		_fondo.visible = exterior()
	for g in gente:
		if g.zona == j.zona:
			g.paso(dt)
			g.acomodar_silueta(j.cam_x)
			g.silueta.visible = g.visible and g.hondo < 14.0
		else:
			g.silueta.visible = false
	if _ruido_viene > 0.0:
		_ruido_viene -= dt
		if _ruido_viene <= 0.0:
			_llega_por_el_ruido()
	_hace_rondas(dt)
	_reparte_rivales()
	_historia(dt)

func _historia(_dt: float) -> void:
	pass

func poner(si: bool) -> void:
	super(si)
	if not si:
		for g in gente:
			g.silueta.visible = false

## La cámara mira algo un rato y vuelve; después hace lo que sigue.
func _mostrar(x: float, segundos: float, despues := Callable()) -> void:
	_mira = x
	j.despues(segundos, func() -> void:
		_mira = INF
		if despues.is_valid():
			despues.call())

## La luz de los tiros de los otros. Va antes que los faroles, que si sobran no entran.
func _fogonazos(pone: Callable) -> void:
	for p in peleadores:
		if p.visible and p.destello > 0.0 and p.zona == j.zona:
			var b := p.boca()
			pone.call(Vector3(b.x, b.y, -12), 230.0, Vector3(5, 3.6, 2) * p.destello, 1.0)

func _cerrada() -> void:
	j.sonido.toca("puerta-cerrada")

# ---------- el cielo de afuera ----------

const NUBES := [[0.5, 0.012, 34.0, 380.0, 3.0], [0.9, 0.02, 46.0, 430.0, 11.0], [1.5, 0.03, 60.0, 520.0, 24.0]]

## Al oeste está la cordillera; si se mira al norte, la ciudad. desde: qué parte de la cordillera (Tormenta.pone_sierra); casi siempre, el Cordón
## del Plata. tarde: el sol se pone atrás de los cerros, en vez de nacer enfrente.
func _pone_cielo(norte := false, desde := 1100.0, tarde := false) -> void:
	_cielo = ShaderMaterial.new()
	_cielo.shader = load("res://shaders/cielo_vuelo.gdshader")
	Tormenta.pone_sierra(_cielo, desde)
	_cielo.set_shader_parameter("uTarde", 1.0 if tarde else 0.0)
	if norte:
		_al_norte(true)
	_cielo.set_shader_parameter("uNubes", Tormenta.NUBES)
	_cielo.render_priority = -10
	var n := MeshInstance3D.new()
	n.name = "Cielo"
	_fondo = n
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	n.mesh = q
	n.material_override = _cielo
	n.custom_aabb = AABB(Vector3(-9000, -3000, -3000), Vector3(18000, 6000, 6000))
	add_child(n)
	materiales.append(_cielo)

## Se mira al norte, donde está la ciudad y no la cordillera.
func _al_norte(si: bool) -> void:
	if si:
		_cielo.set_shader_parameter("uCapas", load("res://arte/ciudad.png"))
	_cielo.set_shader_parameter("uCiudad", 1.0 if si else 0.0)

## Si lleva las técnicas de tecnicas.gd: luz, el nombre de su mapa de luna suave; desde, cuánto tiene que reflejar un piso para hacer charcos;
## agua, cuán mojado está, de 0 a 1.
func tecnicas() -> Dictionary:
	return {}

## Los cordones de las calles que cruzan ([desde, hasta]), si el lugar tiene.
func cruces() -> Array:
	return []

## Mirando por una calle que cruza: la bruma se corre un poco y se ve hasta el fondo.
func _cruce() -> float:
	var f := 0.0
	for q: Array in cruces():
		f = maxf(f, smoothstep(420.0, 160.0, absf(j.cam_x + j.ancho / 2.0 - (q[0] + q[1]) / 2.0)))
	return f

## La luz de afuera a cierta hora: 0 la noche, 0.5 rosado. l: hacia dónde va la que calculó Blender.
func _luz_de_afuera(alba: float, l: Vector3, faro: Vector3, horizonte: float) -> Dictionary:
	var hora := func(k: String) -> Vector3:
		var q: Array = Vuelo.NOCHE_ALBA_DIA[k + "N"]
		var u := clampf(alba, 0.0, 0.9999) * 2.0
		return (q[int(u)] as Vector3).lerp(q[int(u) + 1], fmod(u, 1.0))
	var noche := clampf(1.0 - alba * 1.25, 0.0, 1.0) # de día queda la bruma de siempre
	return {"uCono": j.ajustes.neblina_faroles * noche, "uExt": 1.0, "uAmb": hora.call("amb") * (1.0 - 0.28 * noche), "uCie": Vector3(0.06, 0.08, 0.14), "uLunaD": l, "uLunaC": hora.call("sol"), "uVen": Vector4.ZERO, "uLamp": Vector4.ZERO, "uZF": 2000.0, "TECHO": -400.0, "uRincon": 1.0, "uFaro": faro,
		"uAstro": Vector4(floorf(j.ancho * 0.3 - j.cam_x * 0.01), 24.0, j.ajustes.rayos_luna * maxf(0.0, 1.0 - alba * 2.0), 270.0), "uAstroC": Vector3(0.42, 0.56, 0.9), "uBan": Tormenta.bancos(j.tiempo, j.cam_x, NUBES),
		"uNiebla": Vector4(lerpf(0.0009, j.ajustes.neblina_lejos, noche), 120.0, lerpf(90.0, 150.0, noche), lerpf(0.0003, j.ajustes.neblina_calle, noche)), "uNieC": hora.call("nie"), "uAlba": alba, "uSur": 0.0, "uDist": j.cam_x * 0.3, "uHor": horizonte, "uVol": Vector4.ZERO, "uFlo": 0.0}

func topes() -> Array:
	return [-400, 6400]

func muro() -> Vector4:
	return Vector4.ZERO

func musica() -> String:
	return "camino"
