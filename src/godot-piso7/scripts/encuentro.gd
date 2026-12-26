class_name Encuentro
extends Cap6
## Cap. 7, "El encuentro": la San Martín al amanecer. Tomero, el perro y Clara se cruzan con Josefa y Espe en la esquina de la Peatonal; allá
## en la montaña se enciende la nave, vienen los drones, cae un mecatrónico, y se van los cuatro. Se maneja a uno de los dos (partida.con_quien) y el otro acompaña (companero.gd).
## Lo modela herramientas/modelar_cap7.py. En partida.c7: -1 se elige con quién, 0 empieza, 1 ya se encontraron, 2 la bocacalle de los drones,
## 3 la plazoleta, 4 cayó la máquina, 5 se van.

const NUMERO := 26
const ELIGE := -1
const ESQUINA := 715.0 ## la Peatonal
const JUNTAN := 640.0 ## dónde se abrazan
const NAVE := Vector2(206, 0) ## dónde está la nave en el cielo, encima de la cordillera
const PARA := 1040.0 ## donde la lluvia se queda quieta
const TIRADOS := [1552.0, 1628.0, 1716.0]
const MOCHILA := 2102.0
const PLAZA := Vector2(2010, 2620)
const CAE := 2400.0
const RELOJ := 2844.0
const CRUCES := [[560.0, 870.0], [1536.0, 1734.0]] ## la Peatonal y CALLE, en modelar_cap7.py
const FAROLES := [200.0, 950.0, 1790.0, 2560.0, 3040.0] ## LUCES_E, en modelar_cap7.py

var otro: Josefa ## el que acompaña
var compa: Companero
var suya: Espe ## la que venía con él
var drones: Array[Dron] = []
var mec: Mecatronico
var tirados: Array[Gente] = []
var _alba := 0.3
var _sale := -1.0 ## hace cuánto apareció el otro por la Peatonal
var _escena := false
var _para := -1.0 ## hace cuánto la lluvia está quieta
var _parada := 0.0 ## cuánto estuvo quieta en total
var _nave := 0.0 ## cuánto se encendió la nave, allá en la montaña, de 0 a 1
var _pasa := "" ## en qué va la pelea
var _final := -1.0
var _hora := 47
var _poses := {} ## los que se acercan caminando en una escena: quién -> {x, meta, vel, cara, una}
var _aviso_coraza := false

func _init() -> void:
	super()
	numero = NUMERO
	cual = "c7"
	hoja_gente = "cap7"

func archivo() -> String:
	return "encuentro"

func exterior() -> bool:
	return true

## Al final se queda en la relojería, y ellos siguen.
func camara() -> Vector2:
	return Vector2(-60, RELOJ + j.ancho / 2.0 if _final > 0.0 else 3400.0)

func paredes() -> Vector2:
	return Vector2(-400, 3700)

func topes() -> Array:
	return [-280, 3500]

func limites() -> Vector2:
	match va_por:
		0: return Vector2(20, 700)
		1: return Vector2(500, 1800)
		2: return Vector2(1240, 1850) if _pasa != "" else Vector2(1200, 1900)
		3: return PLAZA if _pasa != "" else Vector2(1500, 2700)
	return Vector2(1900, 3500)

func musica() -> String:
	return "ente" if va_por == 3 and _pasa == "jefe" else ""

func se_ve(tipo: String) -> bool:
	return _hora == 47 if tipo == "reloj47" else _hora == 48 if tipo == "reloj48" else true

func _puebla() -> void:
	_pone_cielo()
	_cielo.set_shader_parameter("uNaveA", load("res://arte/nave-a.png"))
	_cielo.set_shader_parameter("uNaveB", load("res://arte/nave-b.png"))
	_llueve(220)
	for i in 3:
		tirados.append(_alguien(["c7joven", "c7chica", "c7viejo"][i], TIRADOS[i], [1, -1, 1][i], [34.0, 16.0, 44.0][i]))
	for i in 5:
		var d := Dron.new()
		d.name = "Dron%d" % i
		d.preparar("dron", load("res://arte/dron.png"), load("res://arte/dron-n.png"), Color(1, 1, 0), j.vp_sil)
		d.zona = "piso"
		_suma(d)
		d.agarra_al_otro.connect(func(q: Dron) -> void: compa.agarrado(q))
		d.solto.connect(_solto.bind(d))
		d.chispea.connect(_chispas)
		d.set_meta("tanda", "drones")
		drones.append(d)
	mec = Mecatronico.new()
	mec.name = "Mecatronico"
	mec.preparar("maquinas", load("res://arte/maquinas.png"), load("res://arte/maquinas-n.png"), Color(1, 1, 0), j.vp_sil)
	mec.zona = "piso"
	_suma(mec)
	mec.set_meta("tanda", "jefe")
	mec.chispea.connect(_chispas)
	mec.sangra.connect(manchas.salpica.bind("josefa"))
	mec.onda.connect(_onda)
	mec.le_pega_al_otro.connect(func(danio: int) -> void: otro.herir(danio, mec.x))
	mec.murio.connect(_cayo_la_maquina)
	for q: Array in [["poseido", 1960.0], ["mujer", 2010.0], ["gordo", 1250.0]]:
		var z := _uno("calle%d" % enemigos.size(), q[0], q[1], "calle", -1, 900.0, "piso", Vector2(1150, 2100))
		z.sumar_hoja("fal", load("res://arte/fal.png"), load("res://arte/fal-n.png")) # los que muerde el perro

func _chispas(p: Vector2, n: int) -> void:
	for i in n:
		manchas.suelta(Vector3(p.x, p.y, randf_range(-6, 6)), Vector3(randf_range(-90, 90), randf_range(-110, 20), randf_range(-30, 30)), 1.0, Color(0.6, 1, 0.8) if i % 3 else Color(1, 0.8, 0.5), randf_range(0.2, 0.5), 0.8, 1.0)

## Lo soltó a quien tenía, porque le pegaron.
func _solto(d: Dron) -> void:
	if d.es_el_otro:
		compa.libre()
	elif d.objetivo.agarre and d.objetivo.estado == "agarrada": # no j.josefa: el tiro puede ser del que acompaña
		d.objetivo.agarre.lleva = 999.0

func empezar() -> void:
	j.titulo_de_capitulo(7, "EL\nENCUENTRO", func() -> void: pass, false)

## De fondo en la portada: la esquina vacía, con la nave a lo lejos sobre la cordillera.
func de_adorno() -> void:
	j.partida.c7 = ELIGE
	acomodar()
	_nave = 0.6

func foco() -> float:
	return ESQUINA if va_por == ELIGE else INF

func punto() -> Array:
	return ["piso", [90.0, 800.0, 1390.0, 1900.0, 2300.0, 2300.0][maxi(0, va_por)], 1]

func pone_al_llegar() -> void:
	super()
	if va_por >= 1:
		_junta()

## El otro y la que lo acompaña quedan al lado.
func _junta() -> void:
	var x := j.josefa.centro()
	compa.en(x - 46.0, 1)
	suya.venir(true)
	suya.x = x - 66.0
	j.espe.x = x - 26.0

func acomodar() -> void:
	var con_tomero := j.partida.con_quien != "josefa"
	otro = j.ella if con_tomero else j.tomero
	suya = j.nena if con_tomero else j.clara
	compa = Companero.new(j, otro)
	for e: Espe in [j.nena, j.clara]:
		e.guia = null
		e.refugio = INF
		e.queda = ""
		e.pose = ""
		e.hondo = 0.0
	suya.guia = otro
	otro.hondo = 0.0
	super()

func _acomoda() -> void:
	_sale = -1.0
	_escena = false
	_para = -1.0
	_pasa = ""
	_final = -1.0
	_hora = 47
	_poses.clear()
	_mira = INF
	_nave = 0.0 if va_por < 1 else 0.45 if va_por == 1 else 1.0
	_alba = [0.26, 0.3, 0.34, 0.38, 0.42, 0.42][maxi(0, va_por)]
	j.partida.perro = va_por >= 1 or va_por == 0 and j.partida.con_quien == "tomero"
	if va_por != ELIGE:
		j.partida.espe = true
		j.partida.clara = true
	for i in 3:
		tirados[i].planta_en(TIRADOS[i], [1, -1, 1][i])
		tirados[i].hace("tirado")
		tirados[i].alto = 0.0
		tirados[i].hondo = [34.0, 16.0, 44.0][i]
		tirados[i]._hondo = tirados[i].hondo
		tirados[i].visible = va_por < 3
	for d in drones:
		d.afuera()
		d.objetivo = j.josefa
		d.es_el_otro = false
		d.w = Vector2(1180, 1900)
	mec.afuera()
	mec.objetivo = j.josefa
	mec.otro = otro
	mec.w = PLAZA + Vector2(50, -50)
	if va_por >= 4:
		mec.tirado_en(CAE)
	for z in _de("calle"): # entran con los drones
		z.modo = "nada"
		z.visible = false
	if va_por < 1:
		otro.visible = false
		otro.silueta.visible = false
		suya.visible = false
		suya.silueta.visible = false

func vuelve_a_su_modo() -> bool:
	var p := j.partida
	p.cartuchos = maxi(p.cartuchos, 3)
	p.balas_fal = maxi(p.balas_fal, j.ajustes.mochila_soldado) if p.fal else 0
	return super()

# ---------- paso a paso ----------

func antes(e: Dictionary) -> void:
	if _final > 0.0: # se van caminando
		e.merge({"palanca": Vector2(0.6, 0), "accion": false, "accion_toco": false, "salto": false, "corre": false, "empuja": false}, true)

func paso(dt: float) -> void:
	super(dt)
	if _para >= 0.0 and _para < 1.0:
		_para += dt
		_parada += dt
		j.sonido.sigue("lluvia", j.josefa.centro(), 0.0)
	(_agua.material_override as ShaderMaterial).set_shader_parameter("uPara", _parada)
	(_gotas.material_override as ShaderMaterial).set_shader_parameter("uPara", 1.0 if _para >= 0.0 and _para < 1.0 else 0.0)
	# quieta sobre la cordillera (NAVE se corre lo mismo que los picos); lo que cambia es cuánto se le prenden las luces
	_cielo.set_shader_parameter("uNaveP", Vector4(roundf(NAVE.x - j.cam_x * 0.05), roundf(NAVE.y + sin(j.tiempo * 0.3)), 1.0, lerpf(0.35, 1.0, _nave) * (0.9 + 0.1 * sin(j.tiempo * 1.1))))
	if _nave > 0.0:
		j.sonido.sigue("nave", j.josefa.centro(), 0.2 * _nave * (0.5 if j.en_portada() else 1.0))
	if j.en_portada() or va_por == ELIGE:
		return
	_mueve_poses(dt)
	if va_por >= 1 or _sale >= 0.0:
		if _sale >= 0.0 and va_por == 0:
			_sale += dt
			otro.hondo = lerpf(96.0, 0.0, smoothstep(0.0, 1.7, _sale))
			suya.hondo = lerpf(110.0, 0.0, smoothstep(0.3, 2.2, _sale))
		else:
			otro.hondo = move_toward(otro.hondo, 5.0, dt * 20.0)
		compa.paso(dt, j.josefa.quieta and _final < 0.0)
		suya.paso(dt if not j.josefa.quieta or suya.pose != "" or _sale >= 0.0 and va_por == 0 else 0.0)
		suya.acomodar_silueta(j.cam_x)
	for d in drones:
		if d.modo in ["vuela", "fija", "baja", "carga"] and d.visible:
			j.sonido.sigue("dron", d.x, 0.5)
			break

## Los que se acercan en una escena, y se quedan en una pose.
func _mueve_poses(dt: float) -> void:
	for q: Espe in _poses:
		var p: Dictionary = _poses[q]
		p.x = move_toward(p.x, p.meta, p.vel * dt)
		q.junto = p.x - q._lider().centro()
		q.cara = p.cara
		if p.una and p.x == p.meta:
			var a: Array = Datos.cuadros.anims[q.pose]
			q.t = minf(q.t, (a[0] - 0.5) / a[1])

func _pose(q: Espe, que: String, x: float, meta: float, vel: float, cara: int, una := false) -> void:
	if q.pose != que:
		q.t = 0.0
	q.pose = que
	_poses[q] = {"x": x, "meta": meta, "vel": vel, "cara": cara, "una": una}
	q.junto = x - q._lider().centro()

func _suelta_poses() -> void:
	for q: Espe in _poses:
		q.pose = ""
		q.x = _poses[q].meta
	_poses.clear()

func mira() -> float:
	return _mira

func _historia(dt: float) -> void:
	if j.en_portada() or va_por == ELIGE:
		return
	if _final > 0.0:
		_se_van(dt)
		return
	if va_por >= 1 and _para >= 1.0:
		_nave = move_toward(_nave, 1.0 if va_por > 1 else 0.7, dt * 0.09)
	_alba = move_toward(_alba, 0.26 + 0.18 * smoothstep(500.0, 2600.0, j.josefa.centro()), dt * 0.02)
	if va_por >= 2:
		_nave = move_toward(_nave, 1.0, dt * 0.06)
	if _pasa == "drones" and _en_pie() == 0:
		_segunda()
	elif _pasa == "segunda" and _en_pie() == 0 and not _quedan("calle"):
		_pasa = ""
		_sigue(3)
		j.despues(1.0, func() -> void: j.sonido.toca("trompeta", 0.9))
	elif _pasa == "jefe":
		j.hud.jefe = float(maxi(0, mec.vida)) / j.ajustes.mec_vida
		j.hud.jefe_nombre = "MECATRÓNICO"
		j.hud.jefe_nota = "" if mec.abierto() else "coraza %d" % mec.coraza if mec.vivo() else ""
		if mec.rebotes >= 4 and not _aviso_coraza and j.josefa != j.tomero:
			_aviso_coraza = true
			j.hud.avisar("NO LE ENTRA. QUE TOMERO LE ABRA LA CORAZA")
	if j.josefa.quieta or not j.josefa.viva() or _escena:
		return
	var x := j.josefa.centro()
	match va_por:
		0:
			if x > 552.0:
				_se_cruzan()
		1:
			if x > PARA and _para < 0.0:
				_para = 0.0
				_nave = 0.02
			if x > 1350.0:
				_sigue(2)
		2:
			if x > 1400.0 and _pasa == "":
				_los_levantan()
		3:
			if x > 2200.0 and _pasa == "":
				_cae_la_maquina()
		4:
			_la_pulsera()
		5:
			_y_se_van()

func _en_pie() -> int:
	return drones.filter(func(d: Dron) -> bool: return d.vivo()).size()

# ---------- la esquina ----------

## El perro gruñe; doblan la esquina apuntándose, y nadie tira.
func _se_cruzan() -> void:
	_escena = true
	_mira = 668.0
	var con_tomero := j.josefa == j.tomero
	j.josefa.hacer("fal_guardia" if con_tomero else "josefa_linterna", 1.1, Callable(), 1)
	if con_tomero:
		j.sonido.toca_en("perro-grune", j.perro.x)
	else:
		j.sonido.toca_en("perro-grune", 760.0, 0.8)
	j.despues(0.8, func() -> void:
		_sale = 0.0
		compa.en(806.0, -1)
		compa.va = 752.0
		suya.venir(true)
		_pose(suya, suya.prefijo + "camina", 830.0, 784.0, 22.0, -1)
		if not con_tomero:
			j.partida.perro = true
			j.perro.venir()
			j.perro.x = 790.0)
	j.despues(1.5, func() -> void:
		j.sonido.toca_en("amartilla", 600.0)
		j.josefa.hacer(_apuntando(j.josefa), 30.0, Callable(), 1))
	j.despues(2.5, func() -> void:
		j.sonido.toca_en("amartilla", 750.0)
		compa.va = INF
		compa.quieto = true
		otro.hacer(_apuntando(otro), 30.0, Callable(), -1)
		_pose(suya, suya.prefijo + "quieto", 784.0, 784.0, 1.0, -1))
	j.despues(4.6, func() -> void: # las bajan
		j.josefa.hacer("fal_guardia" if con_tomero else "josefa_linterna", 60.0, Callable(), 1)
		otro.hacer("josefa_linterna" if con_tomero else "fal_guardia", 60.0, Callable(), -1))
	j.despues(5.3, func() -> void: j.hud.decir("c7MamaGrita", _corren))

func _apuntando(q: Josefa) -> String:
	return "fal_apunta2" if q == j.tomero else "josefa_lapunta2"

## Espe corre, Clara la recibe de rodillas.
func _corren() -> void:
	var nena := j.nena
	var mama := j.clara
	var lado := 1 if mama == j.espe else -1 # para dónde mira la mamá
	_pose(mama, "clara_camina", mama.x, JUNTAN - 7.0 * lado, 46.0, lado)
	_pose(nena, "espe_corre", nena.x, JUNTAN + 4.0 * lado, 92.0, -lado)
	mama.hondo = 5.0
	nena.hondo = 2.0
	j.despues(1.25, func() -> void: _pose(mama, "clara7_baja", _poses[mama].x, JUNTAN - 7.0 * lado, 46.0, lado, true))
	j.despues(2.0, func() -> void:
		_pose(mama, "clara7_abraza", JUNTAN - 7.0 * lado, JUNTAN - 7.0 * lado, 1.0, lado)
		_pose(nena, "espe7_abraza", JUNTAN + 4.0 * lado, JUNTAN + 4.0 * lado, 1.0, -lado))
	j.despues(3.6, func() -> void:
		j.hud.decir("c7Mama", func() -> void: j.despues(1.3, func() -> void:
			j.hud.decir("c7Nombres", func() -> void: j.despues(0.8, _ya_son_cuatro)))))

func _ya_son_cuatro() -> void:
	_suelta_poses()
	j.clara.hondo = 0.0
	j.nena.hondo = 0.0
	j.josefa._pasa("quieto")
	otro._pasa("quieto")
	compa.quieto = false
	_mira = INF
	_escena = false
	_sale = -1.0
	_sigue(1)

# ---------- los drones ----------

## Al principio no atacan: pasan la luz y levantan a los tirados. Recién después los ven.
func _los_levantan() -> void:
	_escena = true
	_pasa = "levantan"
	_mira = 1634.0
	for i in 3:
		drones[i].a_levantar(tirados[i])
		drones[i].t = -0.45 * i
	j.despues(7.6, func() -> void:
		drones[3].llega(1790.0)
		drones[3].alto = 150.0
		drones[3]._espera = 1.1
		drones[3].t = 0.0
		j.sonido.toca_en("dron-ve", 1790.0))
	j.despues(8.4, func() -> void:
		_mira = INF
		_escena = false
		_pasa = "drones"
		drones[0].llega(1500.0, 1.2)
		drones[1].llega(1700.0, 2.2)
		drones[1].es_el_otro = true
		drones[1].objetivo = otro
		if j.partida.con_quien == "josefa":
			j.hud.avisar("SUBÍ LA PALANCA PARA APUNTAR ARRIBA"))

func _segunda() -> void:
	_pasa = "segunda"
	drones[2].llega(1300.0, 0.6)
	drones[4].llega(1800.0, 1.6)
	drones[4].es_el_otro = true
	drones[4].objetivo = otro
	_larga("calle")

# ---------- la plazoleta ----------

func _cae_la_maquina() -> void:
	_pasa = "jefe"
	_escena = true
	_mira = CAE - 60.0
	for d in drones:
		if d.modo == "roto":
			d.t = 5.0
	j.sonido.musica("ente")
	j.despues(0.5, func() -> void: mec.llega(CAE))
	j.despues(3.4, func() -> void:
		_mira = INF
		_escena = false)

## El pisotón levanta el piso: al que no salta lo tira para atrás.
func _onda() -> void:
	for i in 26:
		var k := randf_range(-1, 1)
		manchas.suelta(Vector3(mec.x + k * 60.0, Datos.PISO - 1.0, randf_range(-8, 20)), Vector3(k * 190.0, randf_range(-120, -30), 0), randf_range(1.0, 2.0), Color(0.36, 0.33, 0.3), randf_range(0.4, 0.8))
	for q: Josefa in [j.josefa, otro]:
		var d := q.centro() - mec.x
		if absf(d) < j.ajustes.mec_onda and q.alto < 6.0 and q.viva():
			if q == otro:
				q.herir(1, mec.x)
			else:
				j.le_pega(1, mec.x, mec)
			q.impulso = signf(d) * 120.0

func _cayo_la_maquina() -> void:
	_pasa = ""
	j.sonido.musica("")
	j.hud.jefe = -1.0
	_escena = true
	_sigue(4)
	j.despues(3.0, func() -> void: _escena = false)

## Adentro había alguien, con la pulsera del Hospital Central. Clara se tapa la suya. Nadie dice nada.
func _la_pulsera() -> void:
	_escena = true
	var lado := 1 if mec.cara > 0 else -1 # se para adelante
	_mira = mec.x + 34.0 * lado
	var cl := j.clara
	var donde := mec.x + 74.0 * lado
	var hacia := 1 if donde > cl.x else -1
	var tarda := absf(donde - cl.x) / 46.0
	_pose(cl, "clara_camina", cl.x, donde, 46.0, hacia)
	_pose(j.nena, "espe_camina", j.nena.x, donde + 20.0 * lado, 50.0, 1 if donde + 20.0 * lado > j.nena.x else -1)
	j.despues(tarda + 0.05, func() -> void: _pose(cl, "clara7_mira", donde, donde, 1.0, -lado))
	j.despues(maxf(tarda, absf(donde + 20.0 * lado - j.nena.x) / 50.0) + 0.1, func() -> void: _pose(j.nena, "espe7_mira", donde + 20.0 * lado, donde + 20.0 * lado, 1.0, -lado))
	j.despues(tarda + 2.6, func() -> void: _pose(cl, "clara7_tapa", donde, donde, 1.0, -lado, true))
	j.despues(tarda + 6.0, func() -> void:
		_suelta_poses()
		_mira = INF
		_escena = false
		_sigue(5))

# ---------- se van ----------

func _y_se_van() -> void:
	_escena = true
	j.despues(0.6, func() -> void: j.hud.decir("c7Fin", func() -> void: _final = 0.01))

func _se_van(dt: float) -> void:
	var antes_ := _final
	_final += dt
	if j.josefa.centro() < RELOJ + j.ancho / 2.0 + 30.0:
		_final = minf(_final, 1.0)
	elif antes_ < 5.6 and _final >= 5.6: # ya no queda nadie
		_hora = 48
		j.sonido.toca("tictac")
	elif antes_ < 8.0 and _final >= 8.0:
		j.fin_del_capitulo(7)

# ---------- lo que se usa y la luz ----------

func ocupado() -> bool:
	return super() or _escena or _pasa == "levantan"

func lugares() -> Array:
	if va_por == 3:
		return [[MOCHILA, "MOCHILA", _la_mochila]]
	return []

## La de un soldado que ya no está: siempre queda para volver a cargar.
func _la_mochila() -> void:
	var p := j.partida
	var da := j.ajustes.mochila_soldado
	var con_tomero := j.josefa == j.tomero
	var tiene := p.balas_fal if con_tomero else p.balas
	if tiene >= da:
		j.hud.avisar("CON LO QUE TENÉS ALCANZA")
		return
	if con_tomero:
		p.balas_fal = da
		p.con_fal = true
	else:
		p.balas = da
	j.sonido.toca("agarra")
	j.hud.avisar("%d BALAS" % (da - tiene))

func tesoros() -> Array:
	return []

func brillos() -> Array:
	var l := []
	for d in drones:
		l.append_array(d.brillos())
	l.append_array(mec.brillos())
	if compa and compa.destello > 0.0:
		l.append([otro.boca(), 26.0, Color(1, 0.78, 0.47) * compa.destello])
	return l

func luces(pone: Callable) -> void:
	if compa and compa.destello > 0.0:
		var b := otro.boca()
		pone.call(Vector3(b.x, b.y, -12), 230.0, Vector3(5, 3.6, 2) * compa.destello, 1.0)
	var medio := j.cam_x + j.ancho / 2.0
	var de_noche := clampf(1.3 - _alba * 2.2, 0.25, 1.0)
	if absf(RELOJ - medio) < j.ancho / 2.0 + 140.0:
		pone.call(Vector3(RELOJ, Datos.PISO - 44.0, 96), 110.0, Vector3(1.9, 1.2, 0.6), 0.4)
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 110.0:
			pone.call(Vector3(FAROLES[i], Datos.PISO - 112.0, 50), 220.0, Vector3(2.2, 1.6, 0.85) * (0.86 + 0.1 * sin(j.tiempo * 7.0 + i * 5.0)) * de_noche, 0.35)
	for d in drones:
		if d.vivo() and (d.alumbra_abajo() or d.modo in ["fija", "baja"]) and absf(d.x - medio) < j.ancho / 2.0 + 60.0:
			if d.alumbra_abajo():
				pone.call(Vector3(d.carga.x, Datos.PISO - 34.0 - d.carga.alto, 10), 96.0, Vector3(2.3, 1.5, 0.55), 0.7)
			else:
				pone.call(Vector3(d.x, Datos.PISO - d.alto + 14.0, -10), 110.0, Vector3(2.0, 1.3, 0.5) if d.modo == "fija" and d.t < j.ajustes.dron_avisa * 0.62 else Vector3(2.6, 0.5, 0.3), 0.5)
	if mec.vivo() and mec.modo != "nada":
		pone.call(Vector3(mec.x + mec.cara * 22.0, Datos.PISO - 90.0 - mec.alto, -16), 120.0, Vector3(1.8, 0.5, 0.4) if mec.abierto() else Vector3(0.12, 0.62, 0.42), 0.4)

func tecnicas() -> Dictionary:
	return {"luz": "encuentro", "desde": 0.2, "agua": 1.0}

func cruces() -> Array:
	return CRUCES

func luz() -> Dictionary:
	var d := _luz_de_afuera(_alba, Vector3(44, 60, 40), Vector3(1.0, 0.72, 0.38), 96.0)
	d.uNiebla.x = lerpf(d.uNiebla.x, 0.0007, _cruce())
	d.uNiebla.w *= 1.0 - 0.65 * _cruce()
	return d
