class_name Centro
extends Cap6
## Cap. 6 en la calle: sale del edificio Gómez con Espe, los vecinos que escaparon le dan lo que tienen, unos hablan de la basílica, cruzan Gutiérrez y
## Necochea y va amaneciendo. Al final salen por la puertita de la sacristía a Necochea (pedido de Cris): se mira al norte,
## al costado rosado de la iglesia, y se corre por la vereda hasta la esquina mientras los otros vienen por la calle, más cerca de la cámara. Lo modela herramientas/modelar_cap6.py.
## En partida.c6: 0 sale, 1 le dieron las cosas, 2 sabe a dónde ir, 20 escapó de la iglesia.

const SERVICIO := 156.0
const IGLESIA := 3680.0
const SACRISTIA := 5020.0 ## la puertita, del lado de Necochea (PUERTITA en modelar_cap6.py)
const ESQUINA := 5704.0 ## la fachada, vista de costado
const BAJA := 59.0 ## cuánto baja el ojo en la portada, para que la basílica entre entera
## El camino a la basílica no sigue derecho: desde antes de Necochea va doblando de a poco hacia el fondo, y termina de frente a la puerta, arriba de la
## escalinata (idea de Cris).
const DOBLA_DESDE := 2940.0
const DOBLA := 1.7 ## 1: derecho en diagonal; más: al principio casi no se nota y al final dobla más
const PUERTA_Z := 226.0 ## a qué distancia de la calle queda parada frente a la puerta
const ESCALINATA := Vector2(146, 218) ## dónde empieza y dónde termina, hacia el fondo
const ESCALINATA_X := 3455.0 ## y dónde empieza de costado, contra Necochea
const ESCALINATA_ALTO := 36.0
const ESCALONES := 7.0
const MIRA_DE_ABAJO := 46.0 ## cuánto baja la cámara en ese trayecto, para que la iglesia se vea más grande. El horizonte del cielo baja con ella
const BAJA_BANCO := 74.0
const VECINOS := 316.0
const TOLDO := 990.0 ## debajo del marquesón del Súper Express
const BANCO := 1560.0 ## la placita del ex Banco Hipotecario: ahí también baja el ojo
const CORDON := 1850.0 ## la esquina de Gutiérrez, donde corre agua por la acequia del cordón
const CRUCES := [[1882.0, 2096.0], [3210.0, 3410.0], [5866.0, 6076.0]] ## las calles que cruzan (GUT, NEC, ESP en modelar_cap6.py)
const FIN := 5800.0
## Los que atrae la campana vienen por la calzada: a qué distancia de la vereda, cuánto más abajo y hasta dónde siguen llegando
const POR_LA_CALLE := [-76.0, -92.0, -84.0, -100.0]
const CORDON_ALTO := 4.0
const DEJAN_DE_LLEGAR := 5430.0
const MIRA_AL_COSTADO := 22.0 ## cuánto baja la cámara ahí, para que entre la torre
const FAROLES := [230.0, 744.0, 1170.0, 1620.0, 3434.0, 4110.0, 5170.0, 5450.0, 5838.0] ## LUCES_C, en modelar_cap6.py

## los que salen corriendo con ellas: quién, a cuánto de la puertita y qué tan al fondo
const SALEN := [["c6madre", 66.0, 34.0], ["c6oficinista", 40.0, 50.0], ["c6viejo", 96.0, 26.0], ["c6joven", 8.0, 40.0], ["c6fraile", -14.0, 16.0], ["c6muchacho", -34.0, 30.0]]

var padre: Gente
var madre: Gente
var rubia: Gente
var grupo: Array[Gente] = []
var _alba := 0.0
var _van: Array[Gente] = [] ## los que van llegando a la iglesia
var _salen: Array[Gente] = [] ## los que escapan al final
var _final := -1.0
var _campana := 2.0
var _afuera_t := 0.0 ## cuánto hace que salieron por la puertita
var _adentro := 0.0 ## cuánto se metió Josefa hacia el fondo, camino a la puerta de la basílica
var _de_x := INF
var _sube_ya := 0.0 ## y cuánto subió

func _init() -> void:
	super()
	numero = CENTRO

func exterior() -> bool:
	return true

func camara() -> Vector2:
	return Vector2(4800, 6200) if va_por >= 20 else Vector2(-60, 4040)

func paredes() -> Vector2:
	return Vector2(-400, 6400)

func limites() -> Vector2:
	return Vector2(4900, 6240) if va_por >= 20 else Vector2(20, IGLESIA + 8.0)

func topes() -> Array:
	return [-300, 6400]

func _frente() -> float:
	return 1.0 if j.en_portada() else smoothstep(560.0, 260.0, absf(j.josefa.centro() - IGLESIA)) if va_por < 20 else 0.0

## Frente al ex Banco Hipotecario, que también es altísimo.
func _placita() -> float:
	return 0.0 if j.en_portada() or va_por >= 20 else smoothstep(420.0, 190.0, absf(j.josefa.centro() - BANCO))

func tecnicas() -> Dictionary:
	return {"luz": "centro", "desde": 0.2, "agua": 1.0}

func cruces() -> Array:
	return CRUCES

func baja_ojo() -> float:
	return MIRA_AL_COSTADO if va_por >= 20 and not j.en_portada() else BAJA_BANCO * _placita() + _baja_de_a_poco()

# ---------- el camino hasta la puerta de la basílica ----------

## De 0, donde empieza a doblar, a 1, frente a la puerta.
func _trayecto(x: float) -> float:
	return clampf((x - DOBLA_DESDE) / (IGLESIA - 6.0 - DOBLA_DESDE), 0.0, 1.0) if va_por < 20 and not j.en_portada() else 0.0

## Cuánto se mete hacia el fondo el camino en cada x.
func _camino(x: float) -> float:
	return PUERTA_Z * pow(_trayecto(x), DOBLA)

## Cuánto baja la cámara: a lo largo de todo el trayecto, así no se nota.
func _baja_de_a_poco() -> float:
	return MIRA_DE_ABAJO * smoothstep(0.0, 1.0, _trayecto(j.josefa.centro()))

## Cuánto sube el piso ahí: el escalón en el que se está parado. La escalinata da la vuelta en la esquina, así que también cuenta de costado.
func _escalon(x: float, z: float) -> float:
	var sube := minf(z - ESCALINATA.x, x - ESCALINATA_X) / (ESCALINATA.y - ESCALINATA.x)
	return ESCALINATA_ALTO * ceilf(clampf(sube, 0.0, 1.0) * ESCALONES) / ESCALONES

## Josefa se queda en su plano, así se la dibuja y apunta como siempre, y lo que se le acerca es la calle: la cámara va con ella hacia la puerta y sube con los
## escalones. Como además de avanzar se mete, de costado avanza un poco menos.
func _sube(dt: float) -> void:
	var x := j.josefa.centro()
	if _de_x != INF and absf(x - _de_x) < 12.0 and not j.josefa.quieta:
		var dobla := (_camino(x + 1.0) - _camino(x - 1.0)) / 2.0
		j.josefa.px -= (x - _de_x) * (1.0 - 1.0 / sqrt(1.0 + dobla * dobla))
	_de_x = j.josefa.centro()
	_adentro = lerpf(_adentro, _camino(_de_x), minf(1.0, dt * 9.0))
	if _adentro < 0.05:
		_adentro = 0.0
	_sube_ya = move_toward(_sube_ya, _escalon(_de_x, _adentro), dt * 46.0)
	position = Vector3(0, -_sube_ya, _adentro)
	var z := _camino(j.nena.x)
	j.nena.metido = z - _adentro if _adentro > 0.0 else 0.0
	j.nena.baja = _sube_ya - _escalon(j.nena.x, z) if _adentro > 0.0 else 0.0
	for e in enemigos: # doblan por el mismo camino
		e.metido = _camino(e.x)
	for g in _van: # los que llegan a pie también doblan y suben
		g.metido = _camino(g.x)
		g.alto = _escalon(g.x, g.hondo + g.metido)

## De a poco, la cámara deja de seguirla y pone la puerta en el medio.
func encuadre() -> float:
	var va := smoothstep(0.55, 1.0, _trayecto(j.josefa.centro()))
	return lerpf(j.josefa.centro() + j.ancho * 0.08 + j.josefa.mirando * 20.0, IGLESIA, va) if va > 0.0 else super()

func musica() -> String:
	return ""

func _puebla() -> void:
	_pone_cielo() # de frente se mira al oeste: atrás está la cordillera
	_llueve(300)
	padre = _alguien("c6padre", VECINOS, -1, 6.0, "VECINO")
	madre = _alguien("c6madre", VECINOS + 34.0, -1, 16.0, "VECINA")
	rubia = _alguien("c6rubia", 470, -1, 4.0, "RUBIA")
	grupo = [_alguien("c6obrero", TOLDO, -1, 10.0, "OBRERO"), _alguien("c6oficinista", TOLDO - 44.0, 1, 16.0, "OFICINISTA"), _alguien("c6joven", TOLDO + 36.0, -1, 24.0, "CHICA"), _alguien("c6viejo", TOLDO + 66.0, -1, 40.0)]
	_alguien("c6senora", 1062, -1, 44.0).hace("rosario")
	for q: Array in [["c6obrero", 3340.0, 30.0], ["c6senora", 3260.0, 40.0], ["c6joven", 3420.0, 36.0], ["c6muchacho", 3210.0, 26.0]]:
		_van.append(_alguien(q[0], q[1], 1, q[2]))
	for q: Array in SALEN:
		_salen.append(_alguien(q[0], SACRISTIA + q[1], 1, q[2]))
	for q: Array in [["mujer", 2330.0], ["poseido", 2500.0], ["marido", 2690.0], ["gordo", 2870.0], ["poseido", 3030.0]]:
		_uno("calle%d" % enemigos.size(), q[0], q[1], "calle", -1, 165.0, "piso", Vector2(2070, 3340))
	for i in 10: # los que se lleva la campana: por la calle, del otro lado del cordón
		_uno("oyen%d" % i, ["poseido", "mujer", "gordo", "mujer", "poseido", "viejita"][i % 6], SACRISTIA + 190.0 + i * 62.0, "oyen", -1, 40.0, "piso", Vector2(4600, 6500))
	for i in 4: # y los que ya llegaron: se suben a la vereda atrás de ellas
		_uno("atras%d" % i, ["mujer", "poseido", "mujer", "poseido"][i], SACRISTIA - 150.0 - i * 34.0, "atras", 1, 900.0, "piso", Vector2(4600, 6500))

func empezar() -> void:
	j.titulo_de_capitulo(6, "MATEO\n27:52-53", _di("c6Sale"), false)

## De fondo en la portada: la basílica al alba.
func de_adorno() -> void:
	j.partida.c6 = 2
	acomodar()
	for g in gente:
		g.visible = g in _van
	for z in enemigos:
		z.visible = false
	_alba = 0.3

func punto() -> Array:
	match va_por:
		0: return ["piso", SERVICIO + 22.0, 1]
		1: return ["piso", 520.0, 1]
		2: return ["piso", 1780.0 if j.partida.visto.get("c6Acequia", false) else 1100.0, 1]
	return ["piso", SACRISTIA + 10.0, 1]

func _acomoda() -> void:
	_final = -1.0
	_campana = 2.0
	_adentro = 0.0
	_sube_ya = 0.0
	_de_x = INF
	position = Vector3.ZERO
	var antes := va_por < 20
	for g in gente:
		g.visible = antes and g not in _van and g not in _salen
	rubia.visible = antes and j.partida.hecho.get("rubiaSalvada", false)
	padre.planta_en(VECINOS, -1)
	rubia.planta_en(470, -1)
	for i in _van.size():
		_van[i].planta_en([3340.0, 3260.0, 3420.0, 3210.0][i], 1)
		_van[i].visible = antes
	for i in _salen.size():
		_salen[i].planta_en(SACRISTIA + float(SALEN[i][1]), 1)
		_salen[i].visible = not antes
		if not antes:
			_salen[i].va(6440.0, true, _se_fue.bind(_salen[i]))
	_afuera_t = 0.0
	if _cielo: # al norte está la ciudad, no la cordillera
		_cielo.set_shader_parameter("uCapas", load("res://arte/%s.png" % ("cielo" if antes else "ciudad")))
	if antes:
		_larga("calle", false)
	else:
		for t: String in ["oyen", "atras"]:
			_larga(t, false)
		for i in _de("oyen").size():
			_por_la_calle(_de("oyen")[i], i)
		for i in _de("atras").size():
			_por_la_calle(_de("atras")[i], i)
			(_de("atras")[i] as Poseido).llama = SACRISTIA - 20.0
	_alba = _hora()

## Va para donde suena, sin mirar a nadie.
func _por_la_calle(z: Poseido, i: int) -> void:
	z.lejos = POR_LA_CALLE[i % POR_LA_CALLE.size()]
	z.hondo = z.lejos
	z.baja = CORDON_ALTO
	z.llama = 4500.0
	z.prisa = randf_range(1.7, 2.4)

## Mientras corren, por la calle siguen llegando; y los que ya estaban en la puerta se suben a la vereda.
func _los_de_la_calle(dt: float) -> void:
	var antes := _afuera_t
	_afuera_t += dt
	var fin := j.cam_x + j.ancho
	for z: Poseido in _de("oyen"):
		if z.vivo() and z.x < j.cam_x - 70.0 and j.josefa.centro() < DEJAN_DE_LLEGAR:
			z.x = fin + randf_range(50.0, 190.0)
	for z: Poseido in _de("atras"):
		if antes < 2.2 and _afuera_t >= 2.2:
			z.llama = INF
			z.lejos = 0.0
			z.prisa = 1.5
			z.despertar()
		z.baja = CORDON_ALTO * clampf(-z.hondo / 26.0, 0.0, 1.0)
		if z.hondo > -20.0:
			z.silueta.scale = Vector2.ONE

func _se_fue(g: Gente) -> void:
	g.visible = false

func escapan() -> bool:
	return va_por >= 20

## Va amaneciendo a medida que se camina.
func _hora() -> float:
	if va_por >= 20:
		return 0.24
	return 0.03 + 0.27 * smoothstep(900.0, 3580.0, j.josefa.centro()) if va_por >= 2 else 0.03

func _historia(dt: float) -> void:
	if j.en_portada():
		return
	if _final >= 0.0:
		_se_van(dt)
		return
	if not j.josefa.quieta: # al pasar por al lado, la miran
		_alba = move_toward(_alba, _hora(), dt * 0.05)
	if j.josefa.quieta or not j.josefa.viva():
		return
	var x := j.josefa.centro()
	match va_por:
		0:
			if x > VECINOS - 62.0:
				_le_dan()
		1:
			if rubia.visible and x > 424.0 and not j.partida.hecho.get("c6Rubia", false):
				_la_rubia()
			elif x > TOLDO - 84.0:
				j.hud.decir("c6Grupo")
				_sigue(2)
		2:
			if x > CORDON - 30.0 and not j.partida.visto.get("c6Acequia", false):
				_no_la_pises()
			if x > 3020.0:
				for g in _van:
					if g.visible and not g.yendo():
						g.va(IGLESIA + 8.0, false, _se_fue.bind(g), 14.0)
		20:
			_los_de_la_calle(dt)
			_campana -= dt
			if _campana <= 0.0:
				_campana = j.ajustes.campana_cada
				j.sonido.toca_en("campana", SACRISTIA - 80.0, clampf(1.0 - (x - SACRISTIA) / 1400.0, 0.35, 0.8))
			if x > FIN:
				_y_si_llega()

func _le_dan() -> void:
	padre.hace("da")
	j.hud.decir("c6Vecinos", func() -> void:
		j.partida.botiquines += 1
		j.partida.pilas += 1
		j.sonido.toca("agarra")
		j.hud.avisar("BOTIQUÍN Y PILAS · A LA BANDOLERA")
		padre.hace("quieto")
		_sigue(1))

func _la_rubia() -> void:
	j.partida.hecho.c6Rubia = true
	rubia.hace("da")
	j.hud.decir("c6Rubia", func() -> void:
		j.partida.balas += j.ajustes.cap6_rubia
		j.sonido.toca("agarra")
		j.hud.avisar("%d BALAS" % j.ajustes.cap6_rubia)
		rubia.hace("quieto")
		j.guardar_cap5(numero))

func _no_la_pises() -> void:
	j.partida.visto.c6Acequia = true
	j.nena.pose = "espe6_senala"
	j.nena.junto = 16.0
	j.nena.cara = 1
	j.nena.t = 0.0
	j.hud.decir("c6Acequia", func() -> void:
		j.josefa.hacer("josefal_quieto", 1.3, func() -> void: j.nena.pose = "") # Espe se encoge de hombros
		j.nena.pose = "espe6_pregunta"
		j.nena.t = 0.0
		j.guardar_cap5(numero))

func paso(dt: float) -> void:
	super(dt)
	_sube(dt)

func _entra() -> void:
	j.va_a_cap5(BASILICA, 10)

func lugares() -> Array:
	if va_por >= 20:
		return [] # no se vuelve
	var l := [[SERVICIO, "ENTRAR", _cerrada]]
	if va_por >= 1:
		l.append([VECINOS, "HABLAR", _di("c6VecinosOtra")])
	if va_por == 2:
		l.append_array([[TOLDO - 14.0, "HABLAR", _di("c6GrupoOtra")], [IGLESIA, "ENTRAR", _entra]])
	return l

# ---------- afuera, casi de día ----------

func _y_si_llega() -> void:
	_final = 0.0
	for z in enemigos:
		z.visible = false
		z.modo = "nada"
	j.nena.pose = "espe_quieto"
	j.nena.junto = -17.0
	j.nena.cara = 1
	j.josefa.hacer("josefal_quieto", 1e6)
	j.hud.decir("c6Afuera", func() -> void: _final = 0.01)

## No le contesta: le da la mano, y siguen.
func _se_van(dt: float) -> void:
	if _final <= 0.0:
		return
	var antes := _final
	_final += dt
	if antes < 1.6 and _final >= 1.6:
		j.nena.pose = "espe6_mano"
		j.josefa.hacer("josefa6_mano", 1e6)
	elif antes < 3.2 and _final >= 3.2:
		j.nena.pose = "espe6_manocamina"
		j.josefa.hacer("josefa6_manocamina", 1e6)
	elif _final > 3.2:
		j.josefa.px += 30.0 * dt
		if antes < 6.6 and _final >= 6.6:
			j.fin_del_capitulo(6)

func mira() -> float:
	return FIN + 40.0 if _final >= 0.0 else super()

# ---------- la luz ----------

func luces(pone: Callable) -> void:
	_fogonazos(pone)
	var medio := j.cam_x + j.ancho / 2.0
	var aca := Vector3(0, _sube_ya, -_adentro) # las luces van con la calle
	var de_noche := clampf(1.3 - _alba * 2.6, 0.25, 1.0)
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 110.0:
			var f := 0.86 + 0.1 * sin(j.tiempo * 7.0 + i * 5.0) if i % 3 != 1 or sin(j.tiempo * 9.0 + i) * sin(j.tiempo * 3.1) < 0.5 else 0.2
			pone.call(aca + Vector3(FAROLES[i], Datos.PISO - 116.0, 50), 220.0, Vector3(2.2, 1.6, 0.85) * f * de_noche, 0.35)
	for q: Array in [[SERVICIO, 86.0, 104.0, 90.0, Vector3(1.9, 1.3, 0.6)], [990.0, 58.0, 70.0, 170.0, Vector3(1.7, 1.05, 0.5)], [SACRISTIA - 26.0, 94.0, 150.0, 110.0, Vector3(1.8, 1.1, 0.5)], [ESQUINA + 70.0, 110.0, 320.0, 300.0, Vector3(2.4, 1.6, 0.8)], [IGLESIA, 108.0, 230.0, 280.0, Vector3(2.4, 1.6, 0.8)]]:
		if absf(q[0] - medio) < j.ancho / 2.0 + 140.0:
			pone.call(aca + Vector3(q[0], Datos.PISO - q[1], q[2]), q[3], q[4], 0.4)

func luz() -> Dictionary:
	var d := _luz_de_afuera(_alba, Vector3(44, 60, 40), Vector3(1.0, 0.72, 0.38), 96.0 + (MIRA_AL_COSTADO if va_por >= 20 else _baja_de_a_poco()))
	d.uNiebla.x = lerpf(lerpf(d.uNiebla.x, 0.0007, maxf(_cruce(), _placita())), 0.0003, _frente())
	d.uNiebla.w *= 1.0 - 0.65 * _cruce()
	return d
