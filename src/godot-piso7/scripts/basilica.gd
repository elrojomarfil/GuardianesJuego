class_name Basilica
extends Cap6
## Cap. 6 adentro de San Francisco. Primero es un refugio: el fraile les ofrece frazadas, duermen en la sacristía (ahí se guarda la partida) y salen a
## preguntar por Clara mientras oscurece. Después hay que cerrar la puerta principal con él, trabarla con bancos y aguantar; cuando no se puede más, la
## sacristía, el patio y la campana vieja, que se lleva a la horda. herramientas/modelar_cap6.py.
## En partida.c6: 10 entra, 11 ya durmió, 12 la puerta, 13 la horda, 14 no se aguanta más, 15 en la sacristía, 16 ya tocó la campana.

const PARTES := {"piso": Vector2(0, 1700), "sacristia": Vector2(1900, 2340), "patio": Vector2(2500, 3340)}
const PUERTA := 62.0 ## la principal
const POR_LA_PUERTA := 14.0 ## dónde aparecen los que entran
const A_LA_SACRISTIA := 1352.0
const ALTAR := 1532.0
const BIBLIA := 571.0
const MAUSOLEO := 430.0
const CONFESIONARIO := 982.0
const CUADRO := 2160.0
const CAJONERA := 2112.0
const FRAZADAS := 2078.0
const A_LA_NAVE := 1948.0
const A_LA_CALLE := 2024.0
const AL_PATIO := 2290.0
const DEL_PATIO := 2562.0
const SOGA := 3100.0
const PREGUNTA := [[704.0, "c6oficinista", "OFICINISTA"], [880.0, "c6joven", "CHICA"], [1030.0, "c6obrero", "OBRERO"]]
const LAMPARAS := [330.0, 730.0, 1130.0]
const VITRALES := Vector4(192, 200, 6, 3) ## dónde empieza el primero, cada cuánto están, hasta cuántos y cuál falta (ahí va el altar del costado)
const BAJA := [34.0, 59.0] ## cuánto baja el ojo de la cámara para que entren los arcos y, frente al altar, el retablo
const VELAS := [[1524.0, 60.0, 34.0], [1566.0, 60.0, 34.0], [430.0, 176.0, 0.0], [150.0, 60.0, 0.0], [830.0, 194.0, 36.0]] ## x, al fondo y a qué altura

var fraile: Gente
var senora: Gente
var muchacho: Peleador
var padre: Peleador
var heridos: Array[Gente] = []
var _refugiados: Array[Gente] = []
var _velas: Array[Gente] = []
var _frazadas: Gente
var _duerme := false
var _espera := INF ## cuánto falta para que suene la tercera
var _busca := false ## el fraile viene a pedir ayuda
var _t := 0.0 ## cuánto hace que empezó lo que está pasando
var _cerro := false ## ya cerraron la puerta
var _tapas := 0 ## cuántos bancos tiene la puerta
var _aguanta := 1.0
var _tope := 1.0
var _le_dan := false
var _entra_t := 0.0
var _golpe_t := 0.0
var _arrima := false ## está empujando un banco
var _camp := 0 ## las veces que tiró de la soga
var _hamaca := 0.0 ## cuánto se mueve la campana
var _noche := 0.0 ## de 0, de día, a 1

func _init() -> void:
	super()
	numero = BASILICA

func exterior() -> bool:
	return j != null and j.zona == "patio"

func camara() -> Vector2:
	var p: Vector2 = PARTES[j.zona]
	var falta := maxf(0.0, j.ancho - (p.y - p.x)) / 2.0
	return p + Vector2(-falta, falta)

func paredes() -> Vector2:
	return PARTES[j.zona]

func limites() -> Vector2:
	return (PARTES[j.zona] as Vector2) + (Vector2(20, -120) if j.zona == "piso" else Vector2(6, -58))

func topes() -> Array:
	return [6, 1690, 1910, 2330, 2510, 3330]

func baja_ojo() -> float:
	return lerpf(BAJA[0], BAJA[1], smoothstep(1330.0, 1480.0, j.josefa.centro())) if j.zona == "piso" else Negocios.OJO if j.zona == "sacristia" else 0.0

## La iglesia sigue con lo suyo aunque la rompan (pedido de Cris): la horda entra recién al salir al patio de la campana, y sigue hasta que se van a la calle.
func musica() -> String:
	return "horda" if va_por >= 16 or j.zona == "patio" else "basilica"

func _puebla() -> void:
	_pone_cielo()
	_llueve(260)
	fraile = _alguien("c6fraile", 168, -1, 6.0, "FRAILE")
	senora = _alguien("c6senora", 520, 1, 22.0, "SEÑORA")
	muchacho = _uno_que_pelea("c6muchacho", 620, -1, false, 8.0, "MUCHACHO")
	muchacho.entre = Vector2(440, 1360)
	padre = _uno_que_pelea("c6padre", 268, 1, false, 10.0, "VECINO")
	padre.entre = Vector2(30, 560)
	for q: Array in PREGUNTA:
		_refugiados.append(_alguien(q[1], q[0], -1, 26.0, q[2]))
	for q: Array in [["c6madre", 300.0, 28.0], ["c6viejo", 212.0, 26.0], ["c6senora", 768.0, 80.0], ["c6obrero", 960.0, 78.0], ["c6rubia", 402.0, 30.0]]:
		_refugiados.append(_alguien(q[0], q[1], 1, q[2]))
	heridos = [_cosa("c6herido", 1150.0, 30.0), _cosa("c6herida", 1268.0, 44.0)]
	_frazadas = _cosa("c6frazadas", FRAZADAS, 34.0, "sacristia")
	for q: Array in VELAS:
		var v := _cosa("c6velas", q[0], q[1], "piso", "alta")
		v.alto = q[2]
		_velas.append(v)
	for i in 14:
		_uno("horda%d" % i, ["poseido", "mujer", "poseido", "gordo", "mujer", "poseido", "viejita"][i % 7], 0, "horda", 1, 2000.0, "piso", Vector2(8, 1640))
	_uno("muerto0", "marido", 1150, "muertos", 1, 900.0, "piso", Vector2(8, 1640))
	_uno("muerto1", "esposa", 1268, "muertos", -1, 900.0, "piso", Vector2(8, 1640))
	for i in 7:
		_uno("patio%d" % i, ["poseido", "mujer", "gordo"][i % 3], 0, "patio", -1, 900.0, "patio", Vector2(2510, 3330))

func se_ve(tipo: String) -> bool:
	if tipo in ["sacristia", "patio", "campana", "soga"]:
		return j.zona == ("sacristia" if tipo == "sacristia" else "patio")
	if j.zona != "piso":
		return false
	match tipo:
		"abierta": return not _cerro
		"puerta": return _cerro and _aguanta > 0.0
		"vencida": return _cerro and _aguanta <= 0.0
		"empujado": return _arrima
	if tipo.begins_with("vidrio"): # de vidrio0, de día, a vidrio6, de noche
		return int(tipo.right(1)) == roundi(_noche * 6.0)
	if tipo.begins_with("tapa"): # tapa1 es el primer banco; con la puerta vencida queda uno tirado
		var n := int(tipo.right(1))
		return _tapas >= n and (_aguanta > 0.0 or n == 3)
	return true

func mover_puertas(dt: float) -> void:
	super(dt)
	for g in _grupos:
		var n: Node3D = g.nodo
		match g.tipo:
			"campana": n.rotation.z = sin(j.tiempo * 5.2) * 0.5 * _hamaca
			"soga": n.position = (g.pivote as Vector3) + Vector3(0, sin(j.tiempo * 5.2) * 7.0 * _hamaca, 0)
			"empujado":
				if _arrima:
					n.position = Datos.p3(j.josefa.centro() + j.josefa.mirando * 30.0 - 14.0, Datos.PISO, 0)
			"puerta", "tapa1", "tapa2", "tapa3": # tiembla cuando le dan
				n.position = (g.pivote as Vector3) + (Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * maxf(0.0, _golpe_t) * 4.0 if _le_dan else Vector3.ZERO)

# ---------- quién está y dónde ----------

func punto() -> Array:
	if va_por >= 15:
		return ["sacristia", A_LA_NAVE + 26.0, 1]
	if va_por == 11: # se levanta al lado de las frazadas
		return ["sacristia", FRAZADAS - 34.0, -1]
	return ["piso", 90.0, 1] if va_por < 11 else ["piso", 170.0, -1]

func acomodar() -> void:
	if va_por in [13, 14]: # si la alcanzan, vuelve a trabar la puerta
		va_por = 12
	elif va_por == 16:
		va_por = 15
	if va_por == 12: # y la horda, entera de nuevo
		j.partida.visto.erase("muertos%d" % numero)
		j.partida.visto.erase("tandas%d" % numero)
	super()

func _acomoda() -> void:
	_t = 0.0
	_camp = 0
	_hamaca = 0.0
	_arrima = false
	_golpe_t = 0.0
	_cerro = va_por >= 13
	_tapas = 0
	_aguanta = 1.0
	_tope = 1.0
	_le_dan = false
	_entra_t = 0.0
	_espera = INF
	_busca = va_por == 11 and _preguntados() == 3
	_duerme = false
	_frazadas.quien = "c6frazadas"
	_frazadas.visible = va_por < 15
	if j.nena.queda == "durmiendo":
		j.nena.queda = ""
	_noche = 1.0 if va_por >= 12 else 0.0
	for v in _velas:
		v.hace("alta" if va_por < 11 else "media" if va_por < 12 else "baja")
	fraile.zona = "piso"
	senora.zona = "piso"
	for g in _refugiados + heridos + ([muchacho, padre, fraile, senora] as Array[Gente]):
		g.visible = true
		g.zona = "piso"
	_refugiados[7].visible = j.partida.hecho.get("rubiaSalvada", false)
	muchacho.en_guardia = false
	padre.en_guardia = false
	heridos[0].hace("")
	if va_por < 12:
		_en_paz()
	elif va_por < 15:
		_al_altar(true)
	else:
		_en_la_sacristia()

func _en_paz() -> void:
	fraile.planta_en(168 if va_por < 11 else 1440, -1)
	senora.planta_en(520, 1)
	senora.hace("rosario")
	muchacho.planta_en(620, -1)
	padre.planta_en(268, 1)
	var donde := [704.0, 880.0, 1030.0, 300.0, 212.0, 768.0, 960.0, 402.0] if va_por < 11 else [704.0, 880.0, 1030.0, 300.0, 236.0, 1450.0, 1480.0, 362.0]
	for i in _refugiados.size():
		_refugiados[i].planta_en(donde[i], [-1, 1][i % 2] if i > 2 else -1)
	if va_por >= 11:
		for q: Array in [[4, "duerme"], [3, "sentado"], [5, "reza"], [6, "reza"]]:
			_refugiados[q[0]].hace(q[1])
	else:
		_refugiados[4].hace("sentado")
		_refugiados[3].hace("sentado")
		_refugiados[5].hace("reza")
	for i in 3:
		_refugiados[i].voz = PREGUNTA[i][2]

## Todos atrás, contra el altar. ya: están ahí de entrada.
func _al_altar(ya := false) -> void:
	var l := _refugiados.filter(func(g: Gente) -> bool: return g.visible)
	l.append(senora)
	for i in l.size():
		var g: Gente = l[i]
		var x := 1444.0 + i * 17.0
		g.voz = ""
		if ya:
			g.planta_en(x, -1)
			_se_tapa(g)
		else:
			g.va(x, true, _se_tapa.bind(g), 20.0 + (i % 3) * 9.0)
	if ya:
		fraile.planta_en(PUERTA + 58.0, -1)
		muchacho.planta_en(1080, -1)
		padre.planta_en(150, -1)
	else:
		fraile.va(PUERTA + 58.0, true, func() -> void: fraile.cara = -1, 16.0)
		muchacho.va(1080, true)
		padre.va(150, true)
	muchacho.en_guardia = true
	padre.en_guardia = true
	j.nena.refugio = ALTAR

func _se_tapa(g: Gente) -> void:
	g.cara = -1
	g.hace("tapa" if Datos.cuadros.anims.has(g.quien + "_tapa") else "quieto")

func _en_la_sacristia() -> void:
	var l: Array = _refugiados.filter(func(g: Gente) -> bool: return g.visible) + [senora, padre, muchacho]
	muchacho.en_guardia = false
	padre.en_guardia = false
	for i in l.size():
		var g: Gente = l[i]
		g.zona = "sacristia"
		g.voz = ""
		g.planta_en(2060.0 + i * 22.0, 1 if i % 2 else -1)
		g.hondo = 18.0 + (i % 3) * 14.0
		g._hondo = g.hondo
		g.hace("quieto" if g is Peleador or i % 3 == 0 or not Datos.cuadros.anims.has(g.quien + "_tapa") else "tapa")
	fraile.zona = "sacristia"
	fraile.planta_en(A_LA_NAVE - 8.0, -1)
	fraile.hace("empuja")
	fraile.cara = -1
	heridos[0].visible = false
	heridos[1].visible = false

# ---------- la historia ----------

func _historia(dt: float) -> void:
	_golpe_t = maxf(0.0, _golpe_t - dt)
	if j.zona == "piso" and va_por < 13:
		j.sonido.sigue("murmullo", j.josefa.centro(), 0.55 if va_por < 12 else 0.25)
	if j.zona == "patio":
		_hamaca = move_toward(_hamaca, 1.0 if va_por == 16 else 0.0, dt * 0.22)
	if j.josefa.quieta or not j.josefa.viva():
		return
	match va_por:
		10:
			if j.josefa.centro() > 104.0 and not j.partida.visto.get("c6Adentro", false):
				j.partida.visto.c6Adentro = true
				j.hud.decir("c6Adentro", _elige_si_descansa)
		11: _esperan(dt)
		12:
			_noche = move_toward(_noche, 1.0, dt * 0.12)
			if not _cerro:
				return
			_t += dt
			if _golpe_t <= 0.0 and fmod(_t, 4.5) < dt:
				_golpean(0.5)
			if _bancos() == 0 and not _arrima or _t > 40.0:
				_empieza_la_horda()
		13: _resisten(dt)
		14:
			_t += dt
			if absf(j.nena.x - A_LA_SACRISTIA) < 6.0 and j.nena.vida > 0 and j.nena.queda == "":
				j.nena.queda = "sacristia"
			_entran(dt, 0.0) # menos: ya es bastante con llegar
		15:
			_t += dt
			if j.zona == "sacristia" and fmod(_t, 3.4) < dt:
				_golpe_t = 0.4
				j.sonido.toca_en("portazos", A_LA_NAVE, 0.7)
				j.sacudir(0.06)

## Las frazadas de la sacristía: se puede ir a dormir ya, o cuando se quiera. Hasta que no duermen, no pasan las horas.
func _elige_si_descansa() -> void:
	j.hud.elegir([["DESCANSAR", func() -> void: j.cambiar_zona("sacristia", FRAZADAS - 34.0, 1, func() -> void:
			j.nena.venir()
			_se_acuestan())],
		["TODAVÍA NO", func() -> void: fraile.hace("quieto")]])

## Duermen las dos: se las ve tapadas, y al despertar Josefa tiene toda la vida y la partida guardada.
func _se_acuestan() -> void:
	j._negro_meta = 1.0
	_mira = FRAZADAS
	j.luego(0.6, func() -> void:
		_duerme = true
		_frazadas.quien = "c6duermen"
		_frazadas._t = 0.0
		j.nena.queda = "durmiendo"
		j._negro_meta = 0.0)
	j.luego(4.4, func() -> void: j._negro_meta = 1.0)
	j.luego(5.3, func() -> void:
		_mira = INF
		_duerme = false
		_frazadas.quien = "c6frazadas"
		if j.nena.queda == "durmiendo":
			j.nena.queda = ""
		if j.planta != self or j.en_portada(): # se fue al menú mientras dormían
			return
		var primera := va_por < 11
		if primera:
			_sigue(11)
			acomodar()
		j._negro_meta = 0.0
		j.partida.vida = j.ajustes.vida
		j.josefa.px = FRAZADAS - 34.0 - 22.0
		j.josefa.mirando = -1
		j.nena.venir(true)
		j.hud.avisar("PARTIDA GUARDADA" if j.guardar_en_la_cama(6) else "ESTE NAVEGADOR NO DEJA GUARDAR")
		if primera:
			j.despues(1.0, _di("c6Durmio")))

func duermen() -> bool:
	return _duerme

func foco() -> float:
	return FRAZADAS if _duerme else super()

func _pregunta(i: int) -> void:
	var k := "c6Pide%d" % i
	if j.partida.hecho.get(k, false):
		j.hud.decir("c6PideOtra")
		return
	j.partida.hecho[k] = true
	j.josefa.mirando = 1 if _refugiados[i].x > j.josefa.centro() else -1
	_refugiados[i].cara = -j.josefa.mirando
	j.nena.pose = "espe6_pregunta"
	j.nena.junto = -14.0 * j.josefa.mirando
	j.nena.cara = j.josefa.mirando
	j.nena.t = 0.0
	j.hud.decir(k, func() -> void:
		j.nena.pose = ""
		if _preguntados() == 2:
			_espera = 3.0
		if _preguntados() == 3:
			j.despues(0.7, func() -> void: j.hud.decir("c6Capaz", func() -> void: j.despues(3.0, _llaman_a_la_puerta)))
		else:
			j.hud.avisar("%d DE 3" % _preguntados()))

func _preguntados() -> int:
	return range(3).filter(func(i: int) -> bool: return j.partida.hecho.get("c6Pide%d" % i, false)).size()

## Mientras preguntan, las velas se gastan y afuera oscurece. Suena por tercera vez, y cada uno lo lee a su manera. Al final, el fraile viene a pedir ayuda.
func _esperan(dt: float) -> void:
	_noche = move_toward(_noche, [0.0, 0.3, 0.6, 0.9][_preguntados()], dt * 0.04)
	if _noche > 0.5 and _velas[0].haciendo != "baja":
		for v in _velas:
			v.hace("baja")
	if _espera != INF:
		_espera -= dt
		if _espera <= 0.0 and _espera + dt > 0.0:
			j.sonido.toca("trompeta", 0.8)
			j.sacudir(0.12)
		if _espera < -4.0:
			if j.zona == "piso" and absf(j.josefa.centro() - 570.0) < 190.0:
				_la_tercera()
	if _busca and j.zona == "piso" and not fraile.yendo():
		if absf(fraile.x - j.josefa.centro()) < 48.0:
			_busca = false
			fraile.cara = 1 if j.josefa.centro() > fraile.x else -1
			j.josefa.mirando = -fraile.cara
			fraile.hace("habla")
			j.hud.decir("c6Ayuda", _a_la_puerta)
		else:
			fraile.va(j.josefa.centro() + (34.0 if fraile.x > j.josefa.centro() else -34.0), true, func() -> void: fraile.hace("quieto"), 6.0)

func _llaman_a_la_puerta() -> void:
	_golpean(0.8)
	_busca = true

func _la_tercera() -> void:
	if j.partida.hecho.get("c6Tercera", false):
		return
	j.partida.hecho.c6Tercera = true
	_espera = INF
	senora.hace("habla")
	j.hud.decir("c6Tercera", func() -> void: senora.hace("rosario"))

func _a_la_puerta() -> void:
	_t = 0.0
	_sigue(12)
	_al_altar()
	j.hud.avisar("A LA PUERTA PRINCIPAL")

# ---------- la puerta y los bancos ----------

func _bancos() -> int:
	return j.ajustes.bancos - _tapas - (1 if _arrima else 0)

## El fraile empuja al lado de ella.
func _ayuda_el_fraile() -> void:
	fraile.planta_en(PUERTA + 46.0, -1)
	fraile.hondo = 20.0
	fraile._hondo = 20.0
	fraile.hace("empuja")

## Entre los dos cierran las hojas.
func _cierra() -> void:
	j.josefa.px = PUERTA + 12.0
	_ayuda_el_fraile()
	j.sonido.toca_en("banco", PUERTA, 0.6, 0.8)
	j.josefa.hacer("josefa6_banco", 1.3, func() -> void:
		_cerro = true
		_t = 0.0
		fraile.hace("quieto")
		j.sonido.toca_en("puerta-cierra", PUERTA)
		_golpean(0.7)
		j.hud.avisar("%d BANCOS PARA TRABARLA" % _bancos()), -1)

func _tapia() -> void:
	_arrima = true
	_ayuda_el_fraile()
	j.josefa.px = PUERTA + 12.0
	j.sonido.toca_en("banco", PUERTA)
	j.josefa.hacer("josefa6_banco", j.ajustes.banco_tarda, func() -> void:
		_arrima = false
		_tapas += 1
		_aguanta = minf(1.0, _aguanta + 0.35)
		fraile.hace("quieto")
		j.sonido.toca_en("golpe", PUERTA)
		if _bancos() > 0:
			j.hud.avisar("QUEDAN %d BANCOS" % _bancos() if _bancos() > 1 else "QUEDA UN BANCO"), -1)

## Pone el cuerpo contra la puerta: aguanta un rato más, pero cada vez menos.
func _sostiene() -> void:
	j.sonido.toca_en("banco", PUERTA, 0.5, 1.2)
	j.josefa.hacer("josefa6_banco", 1.0, func() -> void:
		if _aguanta > 0.0:
			_tope = maxf(0.3, _tope - j.ajustes.entrada_cede)
			_aguanta = clampf(_aguanta + j.ajustes.entrada_sostiene, 0.0, _tope), -1)

func _golpean(vol: float) -> void:
	_golpe_t = 0.35
	j.sonido.toca_en("portazos", PUERTA, vol)
	if absf(j.josefa.centro() - PUERTA) < 260.0:
		j.sacudir(0.12 * vol)

# ---------- la horda ----------

func _empieza_la_horda() -> void:
	_t = 0.0
	va_por = 13
	_ayuda_el_fraile()
	j.hud.avisar("AGUANTEN")
	j.sonido.toca("grito-lejos")

func _resisten(dt: float) -> void:
	var antes := _t
	_t += dt
	_le_dan = _aguanta > 0.0
	if _le_dan:
		_aguanta = maxf(0.0, _aguanta - dt / (j.ajustes.entrada_aguanta + j.ajustes.entrada_banco * _tapas))
		if int(antes / 1.7) != int(_t / 1.7):
			_golpean(0.75)
		if _aguanta <= 0.0 or _t > j.ajustes.horda_dura * j.ajustes.horda_rompe:
			_cede()
	if antes < 14.0 and _t >= 14.0: # el que está peor se muere. Y acá los que mueren se levantan
		heridos[0].hace("quieto")
	if antes < 21.0 and _t >= 21.0:
		_se_levanta(0)
	if antes < 58.0 and _t >= 58.0:
		_se_levanta(1)
	_entran(dt, clampf(_t / j.ajustes.horda_dura, 0.0, 1.0))
	if _t >= j.ajustes.horda_dura:
		_no_se_puede_mas()

func _cede() -> void:
	_aguanta = 0.0
	_le_dan = false
	_entra_t = 0.7
	j.sacudir(0.35)
	j.sonido.toca_en("madera", PUERTA, 1.0)
	j.hud.avisar("¡CEDIÓ LA PUERTA!")
	fraile.va(A_LA_SACRISTIA + 26.0, true, func() -> void: fraile.cara = -1, 6.0)

func _se_levanta(i: int) -> void:
	heridos[i].visible = false
	var z: Poseido = _de("muertos")[i]
	z.volver(true)
	z.visible = true
	z.levantarse()

## Por la puerta vencida van entrando, y nunca hay más de unos pocos a la vez.
func _entran(dt: float, cuanto: float) -> void:
	if _aguanta > 0.0:
		return
	_entra_t -= dt
	if _entra_t > 0.0:
		return
	_entra_t = lerpf(j.ajustes.horda_cada.x, j.ajustes.horda_cada.y, cuanto) * randf_range(0.85, 1.15)
	if enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.zona == "piso").size() < j.ajustes.horda_juntos:
		_mete("horda", POR_LA_PUERTA, 0.0)

## Uno más. Son los mismos catorce, que vuelven cuando ya nadie los mira.
func _mete(tanda: String, x: float, lejos: float) -> Poseido:
	for e: Enemigo in _de(tanda):
		if e.modo == "nada":
			var z := e as Poseido
			z.casa = x
			z.volver(true)
			z.hondo = lejos
			z.visible = true
			z.despertar()
			return z
	return null

func _no_se_puede_mas() -> void:
	if _aguanta > 0.0:
		_cede()
	va_por = 14
	_t = 0.0
	j.nena.refugio = A_LA_SACRISTIA # corre con los demás
	j.hud.avisar("NO AGUANTA MÁS · A LA SACRISTÍA")
	fraile.hace("senala")
	for g: Gente in _refugiados + ([senora] as Array[Gente]):
		if g.visible:
			g.va(A_LA_SACRISTIA, true, _se_mete.bind(g), 70.0)
	for p: Peleador in [muchacho, padre]:
		p.en_guardia = false
		p.blanco = null
		p.va(A_LA_SACRISTIA, true, _se_mete.bind(p), 70.0)

func _se_mete(g: Gente) -> void:
	g.zona = "sacristia"

# ---------- la sacristía y la campana ----------

func _ir(a: String, x: float, cara: int) -> Callable:
	return func() -> void: j.cambiar_zona(a, x, cara, _al_cambiar)

func _al_cambiar() -> void:
	j.sonido.musica(musica())
	j.nena.venir()
	if va_por == 14 and j.zona == "sacristia":
		_sigue(15)
		acomodar()
		j.despues(1.0, _lo_de_la_campana)

func _lo_de_la_campana() -> void:
	j.hud.decir("c6Campana", func() -> void:
		j.partida.hecho.c6Campana = true
		j.nena.queda = "sacristia"
		j.nena.refugio = 2076.0
		fraile.hace("senala"))

func _a_la_calle() -> void:
	if va_por < 16:
		_golpe_t = 0.3
		j.sonido.toca_en("portazos", A_LA_CALLE, 0.7)
		if va_por == 15:
			j.hud.decir("c6Calle")
		return
	j.nena.queda = ""
	j.nena.refugio = INF
	j.va_a_cap5(CENTRO, 20)

func _al_patio() -> void:
	if va_por == 15 and not j.partida.hecho.get("c6Campana", false):
		_lo_de_la_campana()
		return
	if va_por < 15:
		_cerrada()
		return
	j.cambiar_zona("patio", DEL_PATIO + 14.0, 1, func() -> void: j.sonido.musica(musica()))

func _toca_la_campana() -> void:
	j.sonido.toca_en("aire", SOGA, 0.6)
	j.josefa.hacer("josefa6_soga", 0.95, func() -> void:
		_camp += 1
		_hamaca = minf(1.0, _hamaca + 0.34)
		j.sonido.toca("campana", 0.7 + 0.06 * _camp)
		j.sacudir(0.08)
		if _camp >= j.ajustes.campanadas:
			_vienen()
			return
		j.hud.avisar("OTRA VEZ" if _camp > 1 else "SUENA")
		if _camp == 2:
			_mete("patio", 3322.0, 0.0)
		elif _camp == 3:
			_mete("patio", 2640.0, 86.0)
		elif _camp == 4:
			_mete("patio", 3322.0, 60.0), 1)

## La oyó toda la cuadra: vienen, y ya no le hacen caso a ella.
func _vienen() -> void:
	_sigue(16)
	j.hud.avisar("VIENEN TODOS · VOLVÉ A LA SACRISTÍA")
	for i in 4:
		_mete("patio", [3326.0, 2700.0, 3200.0, 2900.0][i], [0.0, 90.0, 90.0, 90.0][i])
	for z in _de("patio"):
		(z as Poseido).llama = 3060.0
	var l: Array = gente.filter(func(g: Gente) -> bool: return g.zona == "sacristia" and g.visible and g != fraile)
	for g: Gente in l:
		g.va(A_LA_CALLE, true, func() -> void: g.visible = false, 70.0)
	j.nena.refugio = A_LA_CALLE + 30.0

func _campana_sola(dt: float) -> void:
	_t += dt
	if fmod(_t, j.ajustes.campana_cada) < dt:
		j.sonido.toca_en("campana", 3060.0 if j.zona == "patio" else 2330.0, 0.8 if j.zona == "patio" else 0.4)

func paso(dt: float) -> void:
	super(dt)
	j.sonido.baja(j.ajustes.horda_de_fondo if va_por >= 16 or _camp > 0 else 1.0) # la campana va por encima
	if va_por == 16 and not j.josefa.quieta:
		_campana_sola(dt)
	if va_por in [12, 13] and j.zona == "piso" and not j.josefa.quieta:
		if _cerro:
			j.hud.entradas.append(["PUERTA", _aguanta, _le_dan, -1 if PUERTA < j.cam_x else 0])

# ---------- lo que se puede usar ----------

func _biblia() -> void:
	j.partida.hecho.c6Biblia = true
	j.sonido.toca("papel")
	j.hud.mostrar_libro("c6Versiculo", _di("c6Biblia"))

## Se lo ve de cerca, y después lo que dicen (las palabras son de Cris).
func _cuadro() -> void:
	j.partida.hecho.c6Cuadro = true
	j.hud.mostrar_foto(func() -> void:
		j.nena.pose = "espe6_senala"
		j.nena.junto = 18.0
		j.nena.cara = 1 if CUADRO > j.nena.x else -1
		j.nena.t = 0.0
		j.hud.decir("c6Cuadro", func() -> void: j.nena.pose = ""), "cuadro-1861")

func _cajonera() -> void:
	_una_vez("c6Cajonera", "c6Cajonera", "c6Vacio", func() -> void:
		if j.partida.revolver:
			j.partida.balas38 += j.ajustes.cap6_cajonera
		else:
			j.partida.balas += j.ajustes.cap6_cajonera)

func lugares() -> Array:
	match j.zona:
		"sacristia":
			var l := [[CUADRO, "CUADRO", _cuadro], [CAJONERA, "CAJONERA", _cajonera], [A_LA_CALLE, "CALLE", _a_la_calle], [AL_PATIO, "PATIO", _al_patio]]
			if va_por == 15 and j.partida.hecho.get("c6Campana", false):
				l.append([A_LA_NAVE - 2.0, "HABLAR", _di("c6CampanaOtra")])
			if va_por < 15:
				l.append([A_LA_NAVE, "SALIR", _ir("piso", A_LA_SACRISTIA, -1)])
			if va_por < 12:
				l.append([FRAZADAS, "DORMIR", _se_acuestan])
			return l
		"patio":
			return [[DEL_PATIO, "ENTRAR", _ir("sacristia", AL_PATIO, -1)]] + ([[SOGA, "TOCAR", _toca_la_campana]] if va_por == 15 else [])
	match va_por:
		10:
			return [[40.0, "SALIR", _di("c6NoSalir")], [MAUSOLEO, "MAUSOLEO", _di("c6Mausoleo")], [A_LA_SACRISTIA, "SACRISTÍA", _ir("sacristia", A_LA_NAVE, 1)]] \
				+ ([[fraile.x, "HABLAR", func() -> void: j.hud.decir("c6FraileOtra", _elige_si_descansa)]] if j.partida.visto.get("c6Adentro", false) else [])
		11:
			if _busca:
				return []
			return [[40.0, "SALIR", _di("c6NoSalir")], [MAUSOLEO, "MAUSOLEO", _di("c6Mausoleo")], [BIBLIA, "BIBLIA", _biblia], [CONFESIONARIO, "CONFESIONARIO", _di("c6Confesionario")], [A_LA_SACRISTIA, "SACRISTÍA", _ir("sacristia", A_LA_NAVE, 1)]] \
				+ range(3).map(func(i: int) -> Array: return [PREGUNTA[i][0], "PREGUNTAR", _pregunta.bind(i)]) \
				+ ([[510.0, "HABLAR", _la_tercera]] if _espera < 0.0 else [])
		12:
			if not _cerro:
				return [[PUERTA, "CERRAR", _cierra]]
			return [[PUERTA, "TRABAR · %d" % _bancos(), _tapia]] if _bancos() > 0 else []
		13:
			if _aguanta <= 0.0 or _aguanta >= _tope - 0.05:
				return []
			return [[PUERTA, "TRABAR", _tapia] if _bancos() > 0 else [PUERTA, "SOSTENER", _sostiene]]
		14:
			return [[A_LA_SACRISTIA, "SACRISTÍA", _ir("sacristia", A_LA_NAVE + 26.0, 1)]]
	return []

# ---------- la luz ----------

func _llama(i: int) -> float:
	return 0.88 + 0.08 * sin(j.tiempo * 9.0 + i * 4.0) + 0.05 * sin(j.tiempo * 21.0 + i * 2.0)

func luces(pone: Callable) -> void:
	_fogonazos(pone)
	if j.zona == "sacristia":
		if _duerme: # una vela al lado de las frazadas
			pone.call(Vector3(FRAZADAS + 30.0, Datos.PISO - 30.0, 6), 150.0, Vector3(2.4, 1.4, 0.6) * _llama(3), 0.7)
		pone.call(Vector3(2080, 93, 16), 230.0, Vector3(2.3, 1.5, 0.75) * _llama(0), 0.5)
		return
	if j.zona == "patio":
		pone.call(Vector3(DEL_PATIO, Datos.PISO - 46.0, 170), 190.0, Vector3(2.2, 1.4, 0.6) * _llama(1), 0.5)
		return
	var medio := j.cam_x + j.ancho / 2.0
	var gasta := 1.0 if va_por < 11 else 0.86 if va_por < 12 else 0.72
	for i in LAMPARAS.size():
		if absf(LAMPARAS[i] - medio) < j.ancho / 2.0 + 150.0:
			pone.call(Vector3(LAMPARAS[i], Datos.PISO - 106.0, 58), 230.0, Vector3(2.0, 1.3, 0.62) * _llama(i) * gasta, 0.5)
	if medio > 1280.0:
		pone.call(Vector3(1555, Datos.PISO - 96.0, 60), 240.0, Vector3(2.3, 1.35, 0.55) * _llama(7) * gasta, 0.7)
	for i in range(2, VELAS.size()):
		if absf(VELAS[i][0] - medio) < j.ancho / 2.0 + 90.0:
			pone.call(Vector3(VELAS[i][0], Datos.PISO - 26.0, float(VELAS[i][1]) - 10.0), 110.0, Vector3(1.7, 0.95, 0.36) * _llama(i + 9) * gasta, 0.6)

func luz() -> Dictionary:
	if j.zona == "patio":
		return _luz_de_afuera(0.05, Vector3(40, 62, -30), Vector3(1.0, 0.7, 0.4), 60.0)
	if j.zona == "sacristia":
		return {"TECHO": Negocios.TECHO, "uBruma": j.ajustes.neblina_adentro, "uNieC": Vector3(0.12, 0.09, 0.06), "uAmb": Vector3(0.11, 0.1, 0.1), "uNiebla": Vector4(0.0006, 60.0, 46.0, 0.0002)}
	return {"uBruma": j.ajustes.neblina_adentro, "uNieC": Vector3(0.15, 0.11, 0.065).lerp(Vector3(0.05, 0.08, 0.14), _noche), "uLunaD": Vector3(-46, 96, -150), "uLunaC": Vector3(1.2, 0.9, 0.52).lerp(Vector3(0.3, 0.42, 0.8), _noche), "uVol": Vector4(lerpf(0.0046, 0.004, _noche), 0, 0, 0.1),
		"uVen": Vector4(VITRALES.x - j.cam_x, Datos.PISO - 206.0, 76, 114), "uVenR": Vector3(VITRALES.y, VITRALES.z, VITRALES.w), # todos los vitrales dan luz a la vez, y siempre
		"uAmb": Vector3(0.46, 0.41, 0.4).lerp(Vector3(0.1, 0.105, 0.15), _noche), "TECHO": -140.0, "uZF": 230.0, "uNiebla": Vector4(0.0006, 120.0, 60.0, 0.0002)}
