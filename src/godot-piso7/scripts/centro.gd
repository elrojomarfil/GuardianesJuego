class_name Centro
extends Cap6
## Cap. 6 en la calle: sale del edificio Gómez con Espe, los vecinos que escaparon le dan lo que tienen, unos hablan de la basílica, cruzan la acequia
## crecida y va amaneciendo. Al final salen por la puertita de la sacristía. Lo modela herramientas/modelar_cap6.py.
## En partida.c6: 0 sale, 1 le dieron las cosas, 2 sabe a dónde ir, 20 escapó de la iglesia.

const SERVICIO := 156.0
const IGLESIA := 2900.0
const SACRISTIA := 3520.0
const BAJA := 59.0 ## cuánto baja el ojo de la cámara para que la basílica entre entera
const VECINOS := 316.0
const TOLDO := 990.0
const ACEQUIA := 1596.0
const FIN := 4240.0
const FAROLES := [230.0, 1150.0, 1740.0, 2520.0, 3330.0, 4060.0] ## LUCES_C, en modelar_cap6.py

var padre: Gente
var madre: Gente
var rubia: Gente
var grupo: Array[Gente] = []
var _alba := 0.0
var _van: Array[Gente] = [] ## los que van llegando a la iglesia
var _salen: Array[Gente] = [] ## los que escapan al final
var _final := -1.0
var _campana := 2.0

func _init() -> void:
	super()
	numero = CENTRO

func exterior() -> bool:
	return true

func camara() -> Vector2:
	return Vector2(3300, 4940) if va_por >= 20 else Vector2(-60, 3260)

func paredes() -> Vector2:
	return Vector2(-400, 5000)

func limites() -> Vector2:
	return Vector2(3410, 4700) if va_por >= 20 else Vector2(20, 3010)

func topes() -> Array:
	return [-300, 4960]

func _frente() -> float:
	return 1.0 if j.en_portada() else smoothstep(560.0, 260.0, absf(j.josefa.centro() - IGLESIA)) if va_por < 20 else 0.0

func baja_ojo() -> float:
	return BAJA * _frente()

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
	for q: Array in [["c6obrero", 2560.0, 30.0], ["c6senora", 2480.0, 40.0], ["c6joven", 2640.0, 36.0], ["c6muchacho", 2430.0, 26.0]]:
		_van.append(_alguien(q[0], q[1], 1, q[2]))
	for q: Array in [["c6madre", 3540.0, 14.0], ["c6oficinista", 3500.0, 24.0], ["c6viejo", 3570.0, 20.0], ["c6joven", 3470.0, 10.0]]:
		_salen.append(_alguien(q[0], q[1], 1, q[2]))
	for q: Array in [["mujer", 1960.0], ["poseido", 2090.0], ["marido", 2230.0], ["gordo", 2350.0]]:
		_uno("calle%d" % enemigos.size(), q[0], q[1], "calle", -1, 165.0, "piso", Vector2(1700, 2560))
	for i in 5: # los que se lleva la campana
		_uno("oyen%d" % i, ["poseido", "mujer", "gordo", "mujer", "poseido"][i], 3860.0 + i * 74.0, "oyen", -1, 40.0, "piso", Vector2(3300, 5000))

func empezar() -> void:
	j.titulo_de_capitulo(6, "MATEO\n27:52", _di("c6Sale"), false)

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
		2: return ["piso", 1500.0 if j.partida.visto.get("c6Acequia", false) else 1100.0, 1]
	return ["piso", SACRISTIA + 10.0, 1]

func _acomoda() -> void:
	_final = -1.0
	_campana = 2.0
	var antes := va_por < 20
	for g in gente:
		g.visible = antes and g not in _van and g not in _salen
	rubia.visible = antes and j.partida.hecho.get("rubiaSalvada", false)
	padre.planta_en(VECINOS, -1)
	rubia.planta_en(470, -1)
	for i in _van.size():
		_van[i].planta_en([2560.0, 2480.0, 2640.0, 2430.0][i], 1)
		_van[i].visible = antes
	for i in _salen.size():
		_salen[i].planta_en([3540.0, 3500.0, 3570.0, 3470.0][i], 1)
		_salen[i].visible = not antes
		if not antes:
			_salen[i].va(4900.0, true, _se_fue.bind(_salen[i]))
	if antes:
		_larga("calle", false)
	else:
		_larga("oyen", false)
		for z in _de("oyen"):
			(z as Poseido).llama = 2600.0
	_alba = _hora()

func _se_fue(g: Gente) -> void:
	g.visible = false

## Va amaneciendo a medida que se camina.
func _hora() -> float:
	if va_por >= 20:
		return 0.24
	return 0.03 + 0.27 * smoothstep(900.0, 2800.0, j.josefa.centro()) if va_por >= 2 else 0.03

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
			if x > ACEQUIA - 40.0 and not j.partida.visto.get("c6Acequia", false):
				_no_la_pises()
			if x > 2240.0:
				for g in _van:
					if g.visible and not g.yendo():
						g.va(IGLESIA + 8.0, false, _se_fue.bind(g), 90.0)
		20:
			_campana -= dt
			if _campana <= 0.0:
				_campana = j.ajustes.campana_cada
				j.sonido.toca_en("campana", 3000.0, clampf(1.0 - (x - 3500.0) / 1400.0, 0.3, 0.8))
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

func _entra() -> void:
	j.va_a_cap5(BASILICA, 10)

func lugares() -> Array:
	if va_por >= 20:
		return [[SACRISTIA, "ENTRAR", _cerrada]]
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
	var de_noche := clampf(1.3 - _alba * 2.6, 0.25, 1.0)
	for i in FAROLES.size():
		if absf(FAROLES[i] - medio) < j.ancho / 2.0 + 110.0:
			var f := 0.86 + 0.1 * sin(j.tiempo * 7.0 + i * 5.0) if i % 3 != 1 or sin(j.tiempo * 9.0 + i) * sin(j.tiempo * 3.1) < 0.5 else 0.2
			pone.call(Vector3(FAROLES[i], Datos.PISO - 116.0, 50), 220.0, Vector3(2.2, 1.6, 0.85) * f * de_noche, 0.35)
	for q: Array in [[SERVICIO, 86.0, 104.0, 90.0, Vector3(1.9, 1.3, 0.6)], [986.0, 58.0, 70.0, 170.0, Vector3(1.7, 1.05, 0.5)], [SACRISTIA - 36.0, 94.0, 104.0, 90.0, Vector3(1.8, 1.1, 0.5)], [IGLESIA, 96.0, 400.0, 280.0, Vector3(2.4, 1.6, 0.8)]]:
		if absf(q[0] - medio) < j.ancho / 2.0 + 140.0:
			pone.call(Vector3(q[0], Datos.PISO - q[1], q[2]), q[3], q[4], 0.4)

func luz() -> Dictionary:
	var d := _luz_de_afuera(_alba, Vector3(44, 60, 40), Vector3(1.0, 0.72, 0.38), 96.0)
	d.uNiebla.x = lerpf(d.uNiebla.x, 0.0003, _frente())
	return d
