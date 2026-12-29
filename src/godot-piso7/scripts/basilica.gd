class_name Basilica
extends Cap6
## Cap. 6 adentro de San Francisco. Primero es un refugio: el fraile les ofrece frazadas, duermen en la sacristía (ahí se guarda la partida) y salen a
## preguntar por Clara mientras oscurece. Después hay que cerrar la puerta principal con él, trabarla con bancos y aguantar: la iglesia se va
## llenando y la música sube con ella. Cuando ya son demasiados, el fraile dice lo de la campana, Josefa le da la pistola y él se queda peleando con el
## muchacho y el vecino. En la sacristía los demás salen a la calle y Espe se queda a esperarla. Josefa toca la campana, mientras se oyen, contados,
## los tiros del fraile. Cuando la horda se va para el patio, salen las dos solas a Necochea. herramientas/modelar_cap6.py.
## En partida.c6: 10 entra, 11 ya durmió, 12 la puerta, 13 la horda, 14 va a tocar la campana, 15 en la sacristía, 16 ya la tocó.

const PARTES := {"piso": Vector2(0, 1700), "sacristia": Vector2(1900, 2340), "patio": Vector2(2500, 3340)}
const PUERTA := 62.0 ## la principal
const HOJAS := 6.0 ## dónde se apoyan las manos para cerrarla
const BANCO_X := 20.0 ## donde empieza el primer banco que la traba; los otros van atrás, uno contra otro
const BANCO_ANCHO := 28.0
const MANOS := 11.0 ## de las manos al medio del cuerpo, con los brazos contra el banco: Josefa
const MANOS_FRAILE := 11.0
const MANOS_ALTO := 11.0 ## contra las hojas, con los brazos arriba
const MANOS_TIRA := 7.0 ## del canto del banco a él, con las manos en el respaldo
const ACUDE := 175.0 ## lo rápido que corren hasta el banco
const FRAILE_HONDO := 34.0 ## del lado de allá de los bancos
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
const CON_LOS_DEMAS := 2046.0 ## dónde está Espe, escondida con los otros, cuando Josefa entra a la sacristía
const DEL_PATIO := 2562.0
const SOGA := 3100.0
const PREGUNTA := [[704.0, "c6oficinista", "OFICINISTA"], [880.0, "c6joven", "CHICA"], [1030.0, "c6obrero", "OBRERO"]]
const LAMPARAS := [330.0, 730.0, 1130.0]
const VENTANALES := [285.0, 195.0, 20.0] ## los de la fachada, por donde entra la luz: desde qué altura, hasta cuál y el centro de la nave
const LUZ_VA := Vector3(100, 28, 5) ## cae de lejos, a lo largo de la nave
const BAJA := [34.0, 59.0] ## cuánto baja el ojo de la cámara para que entren los arcos y, frente al altar, el retablo
const TIROS := ["UNO", "DOS", "TRES", "CUATRO", "CINCO", "SEIS", "SIETE", "OCHO"]
const VELAS := [[1524.0, 60.0, 34.0], [1566.0, 60.0, 34.0], [430.0, 176.0, 0.0], [150.0, 60.0, 0.0], [830.0, 194.0, 36.0]] ## x, al fondo y a qué altura

var fraile: Peleador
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
var _atras_t := 0.0
var _lleno := 0.0 ## cuánto se llenó la iglesia, de 0 a 1: por ahí va la música
var _golpe_t := 0.0
var _arrima := false ## está empujando un banco
var _empuje := {} ## de dónde viene Josefa, hasta dónde van las manos, desde qué lejos empujan, cuánto dura y cuánto tarda en llegar
var _manos_x := 0.0 ## dónde están apoyadas las manos de Josefa
var _puesto := [] ## el lugar del fraile mientras ayuda: dónde, para qué lado mira y qué hace
## La música de la iglesia repite el mismo bajo cada 32 segundos, desde el 24: "lacrimosa" lo tiene igual desde el principio (tools/music/capitulos.py).
const VUELTA := Vector2(24.0, 32.0)
var _camp := 0 ## las veces que tiró de la soga
var _soga_t := 0.0 ## cuánto falta para que la soga esté arriba de nuevo
var _van_tiros := 0 ## los que ya tiró el fraile
var _tiro_t := 0.0
var _callo_t := -1.0 ## cuánto hace que no tira más
var _golpe_s := 0.0
var _hamaca := 0.0 ## cuánto se mueve la campana
const ANOCHECE := [0.35, 0.55, 0.7, 0.85] ## hasta dónde oscurece según a cuántos ya les preguntaron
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

func escapan() -> bool: # Espe corre a la sacristía con los demás
	return va_por == 14

## Cuando cede la puerta, a la música de la iglesia se le suma un coro ("lacrimosa", pedido de Cris: drama y tensión, no acción), que sigue por la sacristía y la campana hasta que salen a la calle.
func musica() -> String:
	return "lacrimosa" if va_por >= 14 or va_por == 13 and _aguanta <= 0.0 else "basilica"

func _puebla() -> void:
	_pone_cielo()
	_llueve(260)
	fraile = _uno_que_pelea("c6fraile", 168, -1, false, 6.0, "FRAILE")
	fraile.entre = Vector2(60, 1330)
	senora = _alguien("c6senora", 520, 1, 22.0, "SEÑORA")
	muchacho = _uno_que_pelea("c6muchacho", 620, -1, false, 8.0, "MUCHACHO")
	muchacho.entre = Vector2(120, 1340)
	padre = _uno_que_pelea("c6padre", 268, 1, false, 10.0, "VECINO")
	padre.entre = Vector2(30, 1300)
	for p in peleadores: # se quedan hasta el final
		p.firme = true
		p.en_guardia = false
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
	for i in 20:
		_uno("horda%d" % i, ["poseido", "mujer", "poseido", "gordo", "mujer", "poseido", "viejita"][i % 7], 0, "horda", 1, 2000.0, "piso", Vector2(8, 1640))
	for i in j.ajustes.horda_atras: # los que no llegan a pelear: entran por atrás de los bancos y van tapando la nave
		_uno("atras%d" % i, ["mujer", "poseido", "gordo", "poseido", "viejita"][i % 5], 0, "atras", 1, 900.0, "piso", Vector2(8, 1640)).de_relleno = true
	_uno("muerto0", "marido", 1150, "muertos", 1, 900.0, "piso", Vector2(8, 1640))
	_uno("muerto1", "esposa", 1268, "muertos", -1, 900.0, "piso", Vector2(8, 1640))
	for i in 7:
		_uno("patio%d" % i, ["poseido", "mujer", "gordo"][i % 3], 0, "patio", -1, 900.0, "patio", Vector2(2510, 3330))

func se_ve(tipo: String) -> bool:
	if tipo in ["sacristia", "trabada", "patio", "campana", "soga"]:
		return j.zona == ("sacristia" if tipo in ["sacristia", "trabada"] else "patio")
	if j.zona != "piso":
		return false
	match tipo:
		"abierta": return not _cerro
		"puerta": return _cerro and _aguanta > 0.0
		"vencida": return _cerro and _aguanta <= 0.0
		"empujado": return _arrima and j.josefa.t >= _empuje.get("llega", 0.0) # lo agarran cuando llegan
		"caido": return _cerro and _aguanta <= 0.0 and _tapas == j.ajustes.bancos
	if tipo.begins_with("tapa"): # tapa1 es el primer banco; con la puerta vencida queda uno solo, tirado (caido)
		return _tapas >= int(tipo.right(1)) and _aguanta > 0.0
	return true

func mover_puertas(dt: float) -> void:
	super(dt)
	_empujan()
	_va_a_su_puesto(dt)
	for g in _grupos:
		var n: Node3D = g.nodo
		match g.tipo:
			"campana": n.rotation.z = sin(j.tiempo * 5.2) * 0.5 * _hamaca
			"soga": n.position = (g.pivote as Vector3) + Vector3(0, sin(j.tiempo * 5.2) * 7.0 * _hamaca, 0)
			"empujado":
				if _arrima:
					n.position = Datos.p3(_manos_x - BANCO_ANCHO, 0, 0)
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
		j.partida.hecho.erase("c6SeFueron")
	if va_por == 12: # y la horda, entera de nuevo
		j.partida.visto.erase("muertos%d" % numero)
		j.partida.visto.erase("tandas%d" % numero)
		if j.partida.hecho.has("c6Pistola"): # el fraile todavía no la necesita
			j.partida.pistola = true
			j.partida.con_revolver = false
			j.partida.balas = int(j.partida.hecho.c6Pistola)
			j.partida.hecho.erase("c6Pistola")
	super()

func _acomoda() -> void:
	_t = 0.0
	_camp = 0
	_hamaca = 0.0
	_arrima = false
	_empuje = {}
	_puesto = []
	_golpe_t = 0.0
	_golpe_s = 1.0
	_soga_t = 0.0
	_van_tiros = 0 if va_por < 15 else 2
	_tiro_t = 3.0 if va_por < 15 else 0.5
	_callo_t = -1.0
	_cerro = va_por >= 13
	_tapas = 0
	_aguanta = 1.0
	_tope = 1.0
	_le_dan = false
	_entra_t = 0.0
	_atras_t = 0.0
	_lleno = 0.0
	_espera = INF
	_busca = va_por == 11 and _preguntados() == 3
	_duerme = false
	_frazadas.quien = "c6frazadas"
	_frazadas.visible = va_por < 15
	if j.nena.queda == "durmiendo":
		j.nena.queda = ""
	_noche = 1.0 if va_por >= 12 else maxf(0.0, ANOCHECE[_preguntados()] - 0.25) if va_por == 11 else 0.0
	for v in _velas:
		v.hace("alta" if va_por < 11 else "media" if va_por < 12 else "baja")
	fraile.zona = "piso"
	senora.zona = "piso"
	for g in _refugiados + heridos + ([muchacho, padre, fraile, senora] as Array[Gente]):
		g.visible = true
		g.zona = "piso"
	_refugiados[7].visible = j.partida.hecho.get("rubiaSalvada", false)
	for p in peleadores:
		p.en_guardia = false
		p.tira = false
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
		padre.planta_en(190, -1)
	else:
		fraile.va(PUERTA + 58.0, true, func() -> void: fraile.cara = -1, 16.0)
		muchacho.va(1080, true)
		padre.va(190, true)
	muchacho.en_guardia = true
	padre.en_guardia = true
	j.nena.refugio = ALTAR
	if ya:
		j.nena.x = ALTAR

func _se_tapa(g: Gente) -> void:
	g.cara = -1
	g.hace("tapa" if Datos.cuadros.anims.has(g.quien + "_tapa") else "quieto")

## En la sacristía están los que no pelean, hasta que Josefa los hace salir. El fraile, el muchacho y el vecino siguen en la nave.
func _en_la_sacristia() -> void:
	for i in 3:
		peleadores[i].planta_en([700.0, 560.0, 640.0][i], -1)
		peleadores[i].en_guardia = true
	var l: Array = _refugiados.filter(func(g: Gente) -> bool: return g.visible) + [senora]
	for i in l.size():
		var g: Gente = l[i]
		g.zona = "sacristia"
		g.voz = ""
		g.planta_en(2060.0 + i * 22.0, 1 if i % 2 else -1)
		g.hondo = 18.0 + (i % 3) * 14.0
		g._hondo = g.hondo
		g.hace("quieto" if i % 3 == 0 or not Datos.cuadros.anims.has(g.quien + "_tapa") else "tapa")
		g.visible = not j.partida.hecho.get("c6Quedate", false)
	heridos[0].visible = false
	heridos[1].visible = false
	_espe_espera(true, AL_PATIO - 46.0 if j.partida.hecho.get("c6Quedate", false) else CON_LOS_DEMAS)

# ---------- la historia ----------

func _historia(dt: float) -> void:
	_golpe_t = maxf(0.0, _golpe_t - dt)
	if j.zona == "piso" and va_por < 13:
		j.sonido.sigue("murmullo", j.josefa.centro(), 0.55 if va_por < 12 else 0.25)
	if j.zona == "patio":
		_hamaca = move_toward(_hamaca, 0.0, dt * 0.22)
	if j.josefa.quieta or not j.josefa.viva():
		return
	match va_por:
		10:
			if j.josefa.centro() > 104.0 and not j.partida.visto.get("c6Adentro", false):
				j.partida.visto.c6Adentro = true
				j.hud.decir("c6Adentro", _elige_si_descansa)
		11: _esperan(dt)
		12:
			_noche = move_toward(_noche, 1.0, dt * 0.05)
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
			_entran(dt, 1.0)
			var demora: Vector2 = j.ajustes.horda_demora
			if _t > demora.x and fmod(_t - demora.x, demora.y) < dt:
				_se_adelanta()
			_los_tiros(dt, 2 if _t > 4.0 else 1)
		15:
			_t += dt
			if not j.partida.hecho.get("c6Quedate", false): # se oye el primero, y recién ahí hablan
				_los_tiros(dt, 3)
				if _t > 1.5 and j.zona == "sacristia":
					j.hud.decir("c6Quedate", _se_queda)
				return
			_los_tiros(dt, j.ajustes.tiros_fraile[mini(_camp, j.ajustes.tiros_fraile.size() - 1)])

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

## Empieza a anochecer apenas salen de la sacristía (pedido de Cris) y sigue de a poco: mientras preguntan, las velas se gastan y afuera oscurece. Suena por tercera vez, y cada uno lo lee a su manera. Al final, el fraile viene a pedir ayuda.
func _esperan(dt: float) -> void:
	if j.zona == "piso":
		_noche = move_toward(_noche, ANOCHECE[_preguntados()], dt * 0.022)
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

## Dónde van las manos: en el respaldo del último banco, o en las hojas si todavía no hay ninguno.
func apoyo() -> float:
	return HOJAS if _tapas == 0 else BANCO_X + BANCO_ANCHO * _tapas

## Dónde se para Josefa para trabar o sostener.
func al_lado() -> float:
	return PUERTA if _tapas == 0 else apoyo() + MANOS

## El fraile va del lado de allá de los bancos. Con lleva, tira del que empuja Josefa; si no, aguanta: contra las hojas, o contra el respaldo del
## banco anterior al de ella, así se lo ve entero. Va corriendo hasta ahí (_va_a_su_puesto).
func _ayuda_el_fraile(lleva := false) -> void:
	fraile.planta_en(fraile.x, fraile.cara)
	if lleva:
		_puesto = [_lleva_x(), 1, "tira"]
	elif _tapas < 2:
		_puesto = [HOJAS + MANOS_ALTO, -1, "alto"]
	else:
		_puesto = [apoyo() - BANCO_ANCHO + MANOS_FRAILE, -1, "aguanta"]
	fraile._hondo = 20.0 if _tapas == 0 and not lleva else FRAILE_HONDO

func _lleva_x() -> float:
	return _manos_x - BANCO_ANCHO + MANOS_TIRA

func _va_a_su_puesto(dt: float) -> void:
	if _puesto.is_empty() or j.josefa.quieta:
		return
	if _arrima:
		_puesto[0] = _lleva_x()
	var falta: float = _puesto[0] - fraile.x
	if absf(falta) > 4.0:
		fraile.cara = 1 if falta > 0.0 else -1
		fraile.hace("corre")
		fraile.x = move_toward(fraile.x, _puesto[0], ACUDE * dt)
	else:
		fraile.x = _puesto[0]
		fraile.cara = _puesto[1]
		fraile.hace(_puesto[2])

## Los dos apoyan las manos y empujan desde ahí hasta el apoyo; si no hay nada que mover, lejos es 0.
func _apoyan(dibujo: String, dura: float, lejos: float, al_terminar: Callable) -> void:
	var hasta := apoyo() + (BANCO_ANCHO if _arrima else 0.0)
	_manos_x = hasta + lejos
	var falta := _manos_x + MANOS - j.josefa.centro()
	_empuje = {"de": j.josefa.px, "hasta": hasta, "lejos": lejos, "dura": dura, "llega": clampf(absf(falta) / ACUDE, 0.05, 0.45), "dibujo": dibujo}
	_ayuda_el_fraile(_arrima)
	j.josefa.hacer("josefal_corre", dura, func() -> void:
		_empuje = {}
		al_terminar.call(), 1 if falta > 0.0 else -1)

## Primero corre hasta el banco; después los cuerpos y el banco van juntos, así las manos no se despegan.
func _empujan() -> void:
	if _empuje.is_empty():
		return
	if j.josefa.estado != "hace": # la interrumpieron: el banco queda para después
		_empuje = {}
		_arrima = false
		_ayuda_el_fraile()
		return
	var t: float = j.josefa.t
	var falta: bool = t < _empuje.llega
	_manos_x = _empuje.hasta + _empuje.lejos * (1.0 - smoothstep(_empuje.llega, _empuje.dura - 0.1, t))
	j.josefa.px = lerpf(_empuje.de, _manos_x + MANOS - 22.0, clampf(t / _empuje.llega, 0.0, 1.0))
	j.josefa._obra = "josefal_corre" if falta else _empuje.dibujo
	if not falta:
		j.josefa.mirando = -1

## Entre los dos cierran las hojas.
func _cierra() -> void:
	j.sonido.toca_en("banco", PUERTA, 0.6, 0.8)
	_apoyan("josefa6_banco", 1.3, 16.0, func() -> void:
		_cerro = true
		_t = 0.0
		_puesto = []
		fraile.hace("quieto")
		j.sonido.toca_en("puerta-cierra", PUERTA)
		_golpean(0.7)
		j.hud.avisar("%d BANCOS PARA TRABARLA" % _bancos()))

func _tapia() -> void:
	_arrima = true
	j.sonido.toca_en("banco", PUERTA)
	_apoyan("josefa6_banco", j.ajustes.banco_tarda, 34.0, func() -> void:
		_arrima = false
		_tapas += 1
		_aguanta = minf(1.0, _aguanta + 0.35)
		_ayuda_el_fraile()
		j.sonido.toca_en("golpe", PUERTA)
		if _bancos() > 0:
			j.hud.avisar("QUEDAN %d BANCOS" % _bancos() if _bancos() > 1 else "QUEDA UN BANCO"))

## Pone el cuerpo contra la puerta: aguanta un rato más, pero cada vez menos.
func _sostiene() -> void:
	j.sonido.toca_en("banco", PUERTA, 0.5, 1.2)
	_apoyan("josefa6_aguanta", 1.0, 0.0, func() -> void:
		if _aguanta > 0.0:
			_tope = maxf(0.3, _tope - j.ajustes.entrada_cede)
			_aguanta = clampf(_aguanta + j.ajustes.entrada_sostiene, 0.0, _tope))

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
	if _t >= j.ajustes.horda_dura and j.josefa.agarre == null and not ocupado():
		_la_idea()

func _cede() -> void:
	_aguanta = 0.0
	_le_dan = false
	_entra_t = 0.7
	j.sacudir(0.35)
	j.sonido.toca_en("madera", PUERTA, 1.0)
	j.sonido.se_suma(musica(), VUELTA.x, VUELTA.y)
	j.hud.avisar("¡CEDIÓ LA PUERTA!")
	_puesto = []
	fraile.va(PUERTA + 70.0, true, func() -> void: fraile.cara = -1, 16.0) # agarra el cirial y se queda a pelear
	fraile.en_guardia = true

func _se_levanta(i: int) -> void:
	heridos[i].visible = false
	var z: Poseido = _de("muertos")[i]
	z.volver(true)
	z.visible = true
	z.levantarse()

## Por la puerta vencida van entrando, cada vez más: los que vienen a pelear, por el pasillo, y los otros por atrás, que llenan la nave.
func _entran(dt: float, cuanto: float) -> void:
	if _aguanta > 0.0:
		return
	var a := j.ajustes
	var va := clampf((cuanto - a.horda_rompe) / (1.0 - a.horda_rompe), 0.0, 1.0) # desde que cede la puerta
	var hay := enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.zona == "piso")
	var atras := hay.filter(func(e: Enemigo) -> bool: return e.get_meta("tanda") == "atras")
	_lleno = move_toward(_lleno, clampf(float(hay.size()) / (a.horda_juntos.y + a.horda_atras), 0.0, 1.0), dt * 0.12)
	_entra_t -= dt
	_atras_t -= dt
	if _entra_t <= 0.0:
		_entra_t = lerpf(a.horda_cada.x, a.horda_cada.y, va) * randf_range(0.85, 1.15)
		if hay.size() - atras.size() < roundi(lerpf(a.horda_juntos.x, a.horda_juntos.y, va)):
			_mete("horda", POR_LA_PUERTA, 0.0)
	if _atras_t <= 0.0:
		_atras_t = a.horda_atras_cada * randf_range(0.7, 1.3)
		if atras.size() < roundi(a.horda_atras * va):
			var z := _mete("atras", POR_LA_PUERTA, 0.0)
			if z:
				z.lejos = randf_range(26.0, 84.0)
				z.prisa = randf_range(1.2, 1.9)
				z.vio = false
				z.llama = z.x
	for z: Poseido in atras.filter(func(e: Enemigo) -> bool: return e.de_relleno): # se van juntando atrás de los bancos, a la altura de Josefa
		var i := int(String(z.name).trim_prefix("atras"))
		var va_a := clampf(j.josefa.centro() + ((i * 97) % 440) - 230.0, 40.0, 1290.0)
		if absf(va_a - z.llama) > 50.0:
			z.llama = va_a
	_la_cubren()

## El fraile, el muchacho y el vecino pelean al lado de Josefa: los tres vuelven con ella cuando se quedan sin nadie enfrente.
func _la_cubren() -> void:
	for q: Array in [[fraile, -46.0], [muchacho, -84.0], [padre, 40.0]]:
		var p: Peleador = q[0]
		p.entre = Vector2(j.josefa.centro() - 120.0, j.josefa.centro() + 90.0) if va_por == 13 else Vector2(60, 1300)
		var x := clampf(j.josefa.centro() + q[1], 50.0, 1330.0) if va_por == 13 else p.x
		if p.en_guardia and not p.ocupado() and not p.yendo() and absf(p.x - x) > 60.0:
			p.va(x, true, func() -> void: p.cara = -1, 6.0)

## Si Josefa se demora después de que la mandan a la campana, los que llenaban la nave por atrás se le vienen encima: los tres hombres ya no alcanzan.
func _se_adelanta() -> void:
	var cerca: Poseido = null
	for z: Poseido in _de("atras"):
		if z.vivo() and z.visible and z.de_relleno and (cerca == null or absf(z.x - j.josefa.centro()) < absf(cerca.x - j.josefa.centro())):
			cerca = z
	if cerca:
		cerca.de_relleno = false
		cerca.lejos = 0.0
		cerca.llama = INF
		cerca.despertar()

## Uno más. Son siempre los mismos, que vuelven cuando ya nadie los mira.
func _mete(tanda: String, x: float, lejos: float) -> Poseido:
	for e: Enemigo in _de(tanda):
		if e.modo == "nada":
			var z := e as Poseido
			z.casa = x
			z.volver(true)
			z.de_relleno = tanda == "atras"
			z.hondo = lejos
			z.visible = true
			z.despertar()
			return z
	return null

## Ya son demasiados. Lo de la campana se le ocurre al fraile (pedido de Cris), que se queda con los otros dos para que ella llegue.
func _la_idea() -> void:
	if _aguanta > 0.0:
		_cede()
	va_por = 14
	_t = 0.0
	_van_tiros = 0
	_tiro_t = 0.0
	_se_le_acerca()
	j.hud.decir("c6Campana", _toma_padre)
	j.hud.cada_linea = 1.3

## El fraile deja lo que está haciendo y viene al lado de ella.
func _se_le_acerca() -> void:
	if fraile.agarrado:
		fraile.agarrado.empujar(-1, 95.0)
	fraile.agarrado = null
	fraile.blanco = null
	fraile._golpe_t = -1.0
	fraile.va(j.josefa.centro() - 25.0, true, func() -> void: fraile.cara = 1, 0.0)

## Antes de ir a la campana, Josefa le da la pistola (las palabras son de Cris). Va aparte, y con el gesto, para que no se pierda en la pelea.
func _toma_padre() -> void:
	fraile.planta_en(j.josefa.centro() - 25.0, 1)
	j.josefa.hacer("josefa6_da", 1e6, Callable(), -1)
	j.sonido.toca("amartilla")
	j.hud.decir("c6TomePadre", func() -> void:
		j.josefa._pasa("quieto")
		_le_da_la_pistola()
		j.hud.avisar("LE DISTE LA PISTOLA · TE QUEDA EL REVÓLVER")
		_tiro_t = 1.5
		j.partida.hecho.c6Campana = true
		j.despues(3.2, func() -> void:
			if va_por == 14:
				j.hud.avisar("CRUZÁ LA SACRISTÍA · TOCÁ LA CAMPANA"))
		j.nena.refugio = A_LA_SACRISTIA # corre con los demás
		for g: Gente in _refugiados + ([senora] as Array[Gente]):
			if g.visible:
				g.va(A_LA_SACRISTIA, true, _se_mete.bind(g), 70.0))
	j.hud.cada_linea = 1.6

## La pistola, con todas las balas, queda para el fraile, y Josefa sigue con el revólver (pedido de Cris).
func _le_da_la_pistola() -> void:
	var p := j.partida
	p.hecho.c6Pistola = p.balas
	p.pistola = false
	p.balas = 0
	p.revolver = true
	p.con_revolver = true
	p.armada = true
	p.balas38 = maxi(p.balas38, j.ajustes.cap6_minimas38)
	j.sonido.toca("revolver-equipa")
	fraile.tira = true # apunta; cuándo tira lo dice _los_tiros
	fraile.suena = "pistola"
	fraile.canio = Vector2(24, 32)
	fraile.a_pedido = true

## Los tiros del fraile, contados. Se oyen de lejos mientras Josefa cruza la sacristía (pedido de Cris) y desde el patio, y después no se oye más nada.
func _los_tiros(dt: float, van: int) -> void:
	_tiro_t -= dt
	if _van_tiros >= van or _tiro_t > 0.0:
		return
	var z: Poseido = null
	if j.zona == "piso":
		if fraile.agarrado:
			return
		z = fraile._elige()
		if z == null:
			return
	var cada := j.ajustes.tiros_cada if j.zona == "piso" else j.ajustes.tiros_sacristia if j.zona == "sacristia" else j.ajustes.tiros_lejos_cada
	_tiro_t = randf_range(cada.x, cada.y)
	_van_tiros += 1
	if z:
		fraile.dispara(z, true)
	else:
		_tiro_de_lejos()
	j.hud.avisar(TIROS[_van_tiros - 1])
	if _van_tiros == TIROS.size():
		fraile.tira = false # sin balas, sigue a los golpes
		_callo_t = 0.0

## El tiro viene de la nave, con el eco de la iglesia. La música y la campana le dejan lugar.
func _tiro_de_lejos() -> void:
	var a := j.ajustes
	var de := A_LA_NAVE if j.zona == "sacristia" else 2510.0
	j.sonido.despeja(a.tiro_despeja, ["campana"])
	j.sonido.toca_en("pistola", de, a.tiro_lejos, 0.92)
	j.despues(0.21, func() -> void: j.sonido.toca_en("pistola", de, a.tiro_lejos * 0.35, 0.84))

func _se_mete(g: Gente) -> void:
	g.zona = "sacristia"

# ---------- la sacristía y la campana ----------

func _ir(a: String, x: float, cara: int) -> Callable:
	return func() -> void: j.cambiar_zona(a, x, cara, _al_cambiar)

func _al_cambiar() -> void:
	j.sonido.musica(musica())
	if j.nena.queda == "":
		j.nena.venir()
	if j.zona != "sacristia":
		return
	if va_por == 14:
		var tiro := _van_tiros
		_sigue(15)
		acomodar()
		_van_tiros = tiro
	elif va_por == 16 and not j.partida.hecho.get("c6SeFueron", false):
		_se_fueron()

## Los demás se van por la puerta del costado; Espe no quiere irse sin ella (pedido de Cris).
func _se_queda() -> void:
	j.partida.hecho.c6Quedate = true
	j.guardar_cap5(numero)
	var l: Array = gente.filter(func(g: Gente) -> bool: return g.zona == "sacristia" and g.visible and g != _frazadas)
	for i in l.size():
		var g: Gente = l[i]
		g.va(A_LA_CALLE, true, func() -> void: g.visible = false, 70.0)
	j.sonido.toca_en("puerta-abre", A_LA_CALLE, 0.6)
	_espe_espera(false, AL_PATIO - 46.0)
	j.hud.avisar("AL PATIO · TOCÁ LA CAMPANA")

## Primero está escondida con los demás; después la espera al lado de la puerta del patio. ya: está ahí de entrada. A la sacristía no entra ninguno: el fraile y los otros dos los tienen en la nave (pedido de Cris).
func _espe_espera(ya: bool, x: float) -> void:
	j.nena.queda = "sacristia"
	j.nena.refugio = x
	if ya:
		j.nena.x = j.nena.refugio

## La horda se fue para la campana. Quedan las dos solas; del fraile no se sabe nada.
func _se_fueron() -> void:
	j.nena.refugio = INF
	j.nena.queda = ""
	j.partida.hecho.c6SeFueron = true
	j.despues(0.8, _di("c6SeFueron"))

func _a_la_calle() -> void:
	if va_por < 15:
		_cerrada()
		return
	if va_por == 15:
		j.hud.decir("c6Calle")
		return
	j.nena.queda = ""
	j.nena.refugio = INF
	j.va_a_cap5(CENTRO, 20)

func _al_patio() -> void:
	if va_por < 15:
		_cerrada()
		return
	j.cambiar_zona("patio", DEL_PATIO + 14.0, 1, func() -> void: j.sonido.musica(musica()))

## Cada tirón cuesta, y la soga tarda en volver. Los primeros que la oyen llegan de la nave por la galería.
func _toca_la_campana() -> void:
	j.sonido.toca_en("aire", SOGA, 0.6)
	j.josefa.hacer("josefa6_soga", 0.95, func() -> void:
		_camp += 1
		_soga_t = j.ajustes.soga_vuelve
		_hamaca = minf(1.0, _hamaca + 0.24)
		j.sonido.toca("campana", 0.66 + 0.04 * _camp)
		if _van_tiros < TIROS.size(): # los tiros caen entre una campanada y la otra, así no se tapan
			_tiro_t = j.ajustes.tiro_tras_campana
		j.sacudir(0.08)
		if _camp >= j.ajustes.tirones:
			_vienen()
		elif _camp == 2:
			_mete("patio", 3322.0, 0.0)
		elif _camp == 3:
			_mete("patio", 3322.0, 60.0), 1)

## La oyó toda la iglesia: dejan la nave y vienen por la galería, y ya no le hacen caso a ella.
func _vienen() -> void:
	_sigue(16)
	j.hud.avisar("VIENEN TODOS · VOLVÉ CON ESPE")
	for i in 4:
		_mete("patio", [3326.0, 2700.0, 3200.0, 2900.0][i], [0.0, 90.0, 90.0, 90.0][i])
	for z in _de("patio"):
		(z as Poseido).llama = 3060.0

func paso(dt: float) -> void:
	super(dt)
	j.sonido.baja(_cuanta_musica())
	_soga_t = maxf(0.0, _soga_t - dt)
	if _callo_t >= 0.0 and not j.josefa.quieta:
		_callo_t += dt
		if _callo_t >= 2.8 and _callo_t - dt < 2.8:
			j.hud.avisar("NO TIRA MÁS")
	if va_por in [12, 13] and j.zona == "piso" and not j.josefa.quieta:
		if _cerro:
			j.hud.entradas.append(["PUERTA", _aguanta, _le_dan, -1 if PUERTA < j.cam_x else 0])

## La música crece con la horda, llega a lo más alto cuando sale a tocar la campana y ahí le deja lugar.
func _cuanta_musica() -> float:
	var a := j.ajustes
	if va_por >= 16 or _camp > 0:
		return a.horda_con_campana * (0.35 if _callo_t >= 0.0 and _callo_t < 5.0 else 1.0) # cuando el fraile deja de tirar, se nota
	if va_por < 13:
		return 1.0
	return a.horda_musica if va_por == 15 else lerpf(1.0, a.horda_musica, _lleno)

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
			if va_por < 15:
				l.append([A_LA_NAVE, "SALIR", _ir("piso", A_LA_SACRISTIA, -1)])
			if va_por < 12:
				l.append([FRAZADAS, "DORMIR", _se_acuestan])
			return l
		"patio":
			return [[DEL_PATIO, "ENTRAR", _ir("sacristia", AL_PATIO, -1)]] + ([[SOGA, "TOCAR", _toca_la_campana]] if va_por == 15 and _soga_t <= 0.0 else [])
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
			return [[al_lado(), "TRABAR · %d" % _bancos(), _tapia]] if _bancos() > 0 else []
		13:
			if _aguanta <= 0.0 or _aguanta >= _tope - 0.05:
				return []
			return [[al_lado(), "TRABAR", _tapia] if _bancos() > 0 else [al_lado(), "SOSTENER", _sostiene]]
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
	if va_por in [12, 13] and _aguanta > 0.0 and not _puesto.is_empty(): # lo que la linterna rebota en la madera: así se ve al fraile
		pone.call(Vector3(fraile.x + 8.0, Datos.PISO - 46.0, -6), 80.0, Vector3(2.3, 1.7, 1.1), 0.0)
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

## De la tarde a la noche, pasando por el sol bajo, que entra naranja, y por lo violeta que queda cuando se fue.
func _anochece(tarde: Vector3, sol_bajo: Vector3, crepusculo: Vector3, noche: Vector3) -> Vector3:
	if _noche < 0.35:
		return tarde.lerp(sol_bajo, _noche / 0.35)
	if _noche < 0.7:
		return sol_bajo.lerp(crepusculo, (_noche - 0.35) / 0.35)
	return crepusculo.lerp(noche, (_noche - 0.7) / 0.3)

func luz() -> Dictionary:
	if j.zona == "patio":
		return _luz_de_afuera(0.05, Vector3(40, 62, -30), Vector3(1.0, 0.7, 0.4), 60.0)
	if j.zona == "sacristia":
		return {"TECHO": Negocios.TECHO, "uBruma": j.ajustes.neblina_adentro, "uNieC": Vector3(0.12, 0.09, 0.06), "uAmb": Vector3(0.11, 0.1, 0.1), "uNiebla": Vector4(0.0006, 60.0, 46.0, 0.0002)}
	return {"uBruma": j.ajustes.neblina_adentro, "uNieC": _anochece(Vector3(0.15, 0.11, 0.065), Vector3(0.16, 0.085, 0.05), Vector3(0.09, 0.075, 0.11), Vector3(0.05, 0.08, 0.14)), "uFach": 1.0, "uLunaD": LUZ_VA, "uLunaC": _anochece(Vector3(2.6, 1.95, 1.15), Vector3(2.5, 1.25, 0.5), Vector3(1.2, 0.85, 1.15), Vector3(0.75, 1.0, 1.8)), "uVol": Vector4(lerpf(0.0016, 0.0017, _noche), 0, 0, 0.1),
		"uVen": Vector4(-j.cam_x, Datos.PISO - VENTANALES[0], Datos.PISO - VENTANALES[1], VENTANALES[2]), # está siempre: no depende de dónde esté Josefa
		"uAmb": _anochece(Vector3(0.46, 0.41, 0.4), Vector3(0.36, 0.28, 0.26), Vector3(0.22, 0.185, 0.225), Vector3(0.115, 0.12, 0.165)), "TECHO": -140.0, "uZF": 230.0, "uNiebla": Vector4(0.0006, 120.0, 60.0, 0.0002)}
