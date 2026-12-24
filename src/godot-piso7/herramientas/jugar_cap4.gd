extends "res://herramientas/jugar.gd"
## Juega el Cap. 4 con toques simulados, por partes:  godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cap4.gd -- cinco | bajada | bajadamal | hall | solaespe
const BASE := {"entra": "escalera", "vidas": 3, "vida": 6, "balas": 60, "armada": true, "pistola": true, "linterna": true, "apagado": true, "bateria": 300.0, "puerta_b": true, "puerta_a": true, "banio": true, "etapa": "muerto", "llaves": true, "barreta": true, "piso6": true}

func _capitulo() -> int:
	return 4

func _corre() -> void:
	await espera(20)
	j.josefa.lastimada.connect(func() -> void: hizo["heridas"] += 1)
	j.josefa.zafo.connect(func(_d: int, _c: float) -> void: hizo["zafadas"] += 1)
	var como := OS.get_cmdline_user_args()[0]
	match como:
		"cinco": await _cinco()
		"bajada", "bajadamal": await _bajada(como == "bajada")
		"bajadamuere": await _bajada_muere()
		"hall": await _hall()
		"solaespe": await _sola_espe()

func _titulo() -> void:
	for i in 400:
		if h.capitulo_t >= 0.0:
			break
		await espera(1)
	bien(h.capitulo_t >= 0.0, "sale el título del capítulo")
	await espera(100)
	await toca(Vector2(190, 120))

func _cinco() -> void:
	var p := j.partida
	j._entra(BASE.merged({"piso": 5, "de": 6}))
	await _titulo()
	await oye("c4Llega")
	bien(p.piso5 and j.planta.numero == 5, "está en el 5")
	print("— el pasillo inundado —")
	await _pelea_con(["gordo", "hombre"], false)
	await usa(580, "ASCENSOR", "c4Ascensor")
	await usa(694, "CARTELERA", "c4Cartelera")
	await usa(786, "CAÑO", "c4Cano")
	bien("chapoteo" in sonaron, "el agua salpica al caminar")
	await usa(898, "BAJAR", "c4NoBajar")
	print("— el 5 B —")
	await usa(490, "5 B")
	bien(p.puerta_5b, "se abre el 5 B")
	await ir(430)
	bien("comiendo" in sonaron or j.planta.esposa.en_el_suelo(), "ella se lo está comiendo")
	await _pelea_con(["esposa", "marido"], false)
	bien(not j.planta.esposa.vivo() and not j.planta.marido.vivo(), "caen los dos")
	await usa(376, "PLACARD", "c5Balas")
	await usa(300, "MUEBLE", "c5Alfajor")
	await usa(426, "BAÑO", "c5Botiquin")
	await usa(236, "FOTO", "c5Foto")
	print("— el 5 A —")
	await usa(755, "5 A", "c4Entra5A")
	await usa(1140, "MESITA", "c4Pilas")
	await usa(1374, "ALACENA", "c4Jugo")
	await usa(1436, "PIEZA", "c4PiezaEspe")
	for q: Array in [["lcCarpa", "c4Carpa"], ["lcDibujos", "c4Dibujos"], ["lcVentana", "c4Ventana"], ["lcCama", "c4Cama"], ["lcEstrellas", "c4Estrellas"]]:
		await cosa(q[0], "", q[1])
	await cosa("lcPlacard", "Escuchar", "c4Llanto")
	await cosa("lcPlacard", "Abrir", "c4Espe")
	bien(p.espe and not h.de_cerca, "Espe la sigue")
	await cosa("lcPlacard", "", "c4PlacardVacio")
	await cosa("salir")
	await espera(110)
	bien(j.espe.visible and absf(j.espe.x - j.josefa.centro()) < 60.0, "Espe sale con ella")
	await usa(1016, "SALIR")
	await oye("c4Escalera", 400)
	bien(p.ramirez5 == "vivo", "Ramírez en el techo")
	print("— Ramírez —")
	var r: Ramirez = j.planta.ramirez
	var t0 := reloj
	var modos := {}
	while p.ramirez5 == "vivo" and reloj - t0 < 60 * 150:
		modos[r.modo] = true
		await _un_tiro(r.caja().get_center(), r.vivo())
	bien(p.ramirez5 == "huyo", "se escapa por el ducto (%.0f s; %d corazones, %d vidas, Espe %d, %d balas; %s)" % [(reloj - t0) / 60.0, p.vida, p.vidas, j.espe.vida, p.balas, modos.keys()])
	await oye("c4MutHuyo", 500)
	print("  ", hizo)
	await usa(898, "BAJAR", "c4Bajar")
	await espera(60)
	bien(j.bajada.visible, "empieza la bajada")
	_cuenta()

## Un tiro apuntado a un punto; si la agarran, se zafa; si se muere, sigue.
func _un_tiro(c: Vector2, sirve: bool) -> void:
	if not j.josefa.viva():
		palanca(Vector2.ZERO)
		if h._dedo_accion >= 0:
			dedo(1, h._accion_c(), false)
		await espera(100)
		await toca(Vector2(190, 120))
		await espera(60)
		await lee()
		return
	if h.hablando():
		await lee()
		return
	if j.josefa.estado == "agarrada":
		if h._dedo_accion >= 0:
			dedo(1, h._accion_c(), false)
		if h.forcejeo == "lados":
			palanca(Vector2(0.9 if reloj % 24 < 12 else -0.9, 0))
			await espera(12)
		else:
			await toca(h._accion_c())
			await espera(8)
		return
	if not sirve:
		await espera(2)
		return
	var d := c - Vector2(j.josefa.centro() + j.josefa.mirando * 14.0, Datos.PISO - 28.0)
	palanca(d.normalized())
	if h._dedo_accion < 0:
		dedo(1, h._accion_c(), true)
		await espera(14)
	dedo(1, h._accion_c(), false)
	palanca(Vector2.ZERO)
	await espera(20)

func _bajada(acierta: bool) -> void:
	var p := j.partida
	j._entra(BASE.merged({"piso": 5, "de": 6, "piso5": true, "cap4": true, "espe": true, "ramirez5": "huyo", "hecho": {"entro5A": true, "tras5A": true, "placard": true}}))
	await espera(60)
	j.bajar_todo()
	await espera(30)
	var b: Bajada = j.bajada
	var t0 := reloj
	var vistas := {}
	var corrida := [0.0, 0] ## cuánto se aparta la mira del cuadrúpedo
	var cayo := false
	while b.visible and reloj - t0 < 60 * 120:
		if j._cayo_t > 1.5: # toca para volver
			cayo = true
			await toca(Vector2(190, 120))
			await espera(40)
			bien(p.vida == j.ajustes.vida and b.barra.is_empty(), "vuelve con los corazones llenos, un poco antes de la frenada")
		if not b.barra.is_empty():
			vistas[b.barra.tipo] = true
			if (acierta or b.barra.tipo == "final") and b.barra.fin == "":
				if b.barra.tipo == "forcejeo":
					await toca(h._accion_c())
				elif b._blanco != Vector2.INF:
					palanca((b._blanco - b._hombro()).normalized())
					await espera(9)
					if b._apunta() and b._blanco != Vector2.INF:
						corrida[0] += absf(b._rumbo().angle_to(b._blanco - b._hombro()))
						corrida[1] += 1
					if h._dedo_accion < 0 and b._apunta():
						dedo(1, h._accion_c(), true)
						await espera(3)
						dedo(1, h._accion_c(), false)
			elif b.barra.tipo == "forcejeo":
				palanca(Vector2.ZERO)
		await espera(1)
	palanca(Vector2.ZERO)
	bien(corrida[1] > 0 and corrida[0] / corrida[1] < 0.2, "la pistola va adonde está el cuadrúpedo (se aparta %.2f rad)" % (corrida[0] / maxf(1.0, corrida[1])))
	print("  la bajada dura %.0f s; le quedan %d corazones y %d balas" % [(reloj - t0) / 60.0, p.vida, p.balas])
	bien(vistas.size() == 3 or not acierta and vistas.size() >= 2, "se jugaron: %s" % ", ".join(vistas.keys()))
	if acierta:
		bien(p.hecho.get("ramirezMuerto", false) and p.hecho.get("rubiaSalvada", false), "salva a la rubia y el cuadrúpedo revienta")
	else:
		bien(not p.hecho.get("rubiaSalvada", false) and cayo and p.vidas == 2, "si no hace nada, la rubia no se salva y el cuadrúpedo la mata a la segunda vez (quedan %d vidas)" % p.vidas)
	await oye("c4Lobby", 400)
	bien(j.planta.numero == 0 and p.espe, "llega a la planta baja con Espe")
	var faltan := ["acido", "grito-hombre", "grito-lejos", "grito-mujer", "llanto-bebe", "miedo-fx", "mutado-pasos", "mutado-ataca", "rubia", "solloza", "respira", "pasos-escalera"].filter(func(n: String) -> bool: return n not in sonaron)
	bien(faltan.is_empty(), "suenan los audios de la bajada (faltan %s)" % ", ".join(faltan))
	_fin()

## Sin disparar nunca: cada salto le saca tres corazones; con la última vida, vuelve a empezar la escalera.
func _bajada_muere() -> void:
	var p := j.partida
	j._entra(BASE.merged({"piso": 5, "de": 6, "piso5": true, "cap4": true, "espe": true, "ramirez5": "huyo", "hecho": {"entro5A": true, "tras5A": true, "placard": true}}))
	await espera(60)
	p.vidas = 2
	j.bajar_todo()
	await espera(30)
	var b: Bajada = j.bajada
	var t0 := reloj
	var ataques: Array[int] = []
	var muertes: Array[float] = []
	var antes := false
	var vida := p.vida
	while muertes.size() < 2 and reloj - t0 < 60 * 150:
		var ahora := not b._ataque.is_empty()
		if ahora and not antes:
			vida = p.vida
		elif antes and not ahora or j._cayo_t == 0.0:
			ataques.append(int(vida - p.vida))
		antes = ahora
		if j._cayo_t > 1.5:
			muertes.append(b.va)
			await toca(Vector2(190, 120))
			await espera(40)
			antes = false
			if muertes.size() == 1:
				bien(p.vidas == 1 and p.vida == j.ajustes.vida and b.va > 3.0 and b.va < muertes[0], "sigue un poco antes de la frenada donde cayó (%d vidas, %d corazones, a los %.1f de %.1f s)" % [p.vidas, p.vida, b.va, muertes[0]])
		await espera(1)
	bien(ataques.size() >= 4 and ataques.all(func(n: int) -> bool: return n == j.ajustes.b_muerde), "cada ataque saca %d corazones: %s" % [j.ajustes.b_muerde, ataques])
	bien(muertes.size() == 2 and p.vidas == j.ajustes.vidas and b.va < 3.0, "sin vidas, empieza la escalera otra vez con todas (%d vidas, a los %.1f s)" % [p.vidas, b.va])
	_fin()

func _hall() -> void:
	var p := j.partida
	j._entra(BASE.merged({"piso": 0, "de": 5, "balas": 90, "piso5": true, "cap4": true, "espe": true, "ramirez5": "huyo", "hecho": {"entro5A": true, "tras5A": true, "placard": true, "ramirezMuerto": true}}))
	await oye("c4Lobby", 400)
	var m: Monstruo = j.planta.monstruo
	await oye("c4Tentaculo", 700)
	var t0 := reloj
	var llego := false
	while m.vivo() and reloj - t0 < 60 * 200:
		if m.libre and not llego:
			llego = true
			print("  la suelta a los %.0f s" % ((reloj - t0) / 60.0))
		if j.josefa.viva() and not h.hablando() and absf(j.josefa.centro() - 580.0) > 190.0:
			await ir(580.0 + 150.0 * signf(j.josefa.centro() - 580.0))
		await _un_tiro(m._curva(m.tentaculos[0]).map(j.al_plano)[13] if not m.libre else Vector2(580, 145), m.modo == "pelea")
	palanca(Vector2.ZERO)
	bien(not m.vivo(), "muere el monstruo (%.0f s; %d corazones, %d vidas, %d balas)" % [(reloj - t0) / 60.0, p.vida, p.vidas, p.balas])
	await espera(400)
	await lee()
	bien(m.columna >= 1.0 and p.ascensor == "muerto", "cae la columna")
	await usa(580, "ASCENSOR", "c4AscensorMuerto")
	await usa(84, "PUERTA DE CALLE", "c4Tapada")
	await usa(330, "MOSTRADOR", "c4Mostrador")
	await usa(235, "BUZONES", "c4Buzones")
	await usa(668, "VECINO", "c4Claudio")
	await usa(755, "SERVICIO", "c4SinLlaves")
	await usa(890, "ESCALERA")
	await oye("c4Piso1", 900)
	print("— el 1 —")
	bien(j.planta.numero == 1, "sube al 1")
	await usa(580, "ASCENSOR", "c4Ascensor1")
	await usa(490, "1 B")
	await _pelea_con(["ruben"], false)
	await oye("c4RubenMuertoEspe", 400)
	await usa(364, "CAJÓN", "c4Revolver")
	bien(p.con_revolver and p.balas38 > 0, "el revólver")
	await toca(h._accion_c())
	await espera(60)
	bien("revolver" in sonaron, "tira con el revólver")
	await usa(301, "LLAVERO", "c4ManojoVer")
	bien(not h.opciones.is_empty(), "elige si lo agarra")
	await toca(h._caja_opciones().position + Vector2(20, 11))
	bien(p.llaves_servicio, "las llaves de servicio")
	for q: Array in [[43, "PIEZA", "c4PiezaRuben"], [72, "CASCO", "c4Casco"], [146, "VENTANA", "c4Ventana5B"], [237, "BANCO", "c4Banco"], [334, "RADIO", "c4Radio"], [394, "MALVINAS", "c4Malvinas"], [426, "ESTANTE", "c4Cinta"]]:
		await usa(q[0], q[1], q[2])
	await usa(898, "BAJAR")
	await espera(120)
	while j.en_escalera():
		await espera(10)
	bien(j.planta.numero == 0 and j.planta.monstruo.columna >= 1.0, "vuelve al hall como lo dejó")
	var fin := [0]
	j.termino.connect(func(n: int) -> void: fin[0] = n)
	await usa(755, "SERVICIO", "c4Sale")
	await espera(200)
	bien(fin[0] == 4, "termina el capítulo")
	_cuenta()

## Espe expuesta y sola: los poseídos van por ella.
func _sola_espe() -> void:
	var p := j.partida
	j._entra(BASE.merged({"piso": 5, "de": 6, "piso5": true, "cap4": true, "espe": true, "ramirez5": "huyo", "puerta_5b": true, "hecho": {"entro5A": true, "tras5A": true, "placard": true}}))
	await espera(60)
	var t0 := reloj
	var tuvo := false
	var z: Poseido = j.planta.get_node("hombre") if j.planta.has_node("hombre") else j.planta.enemigos[1]
	await espera(30)
	j.josefa.px = 600.0
	j.espe.x = 800.0
	z.x = 822.0
	while p.vidas == 3 and reloj - t0 < 60 * 60:
		p.vida = 6.0
		tuvo = tuvo or j.espe.quien != null
		if j.josefa.estado == "agarrada":
			await toca(h._accion_c())
		await espera(2)
	bien(tuvo, "la agarran a Espe")
	bien(p.vidas == 2, "si no la defiende, se pierde (a los %.0f s, Espe %d)" % [(reloj - t0) / 60.0, j.espe.vida])
	await espera(100)
	await toca(Vector2(190, 120))
	await espera(60)
	bien(j.espe.vida == j.ajustes.e_vida and j.josefa.viva(), "vuelven las dos")
	_cuenta()

func _cuenta() -> void:
	print("  sonaron: ", ", ".join(sonaron.keys()))
	_fin()
