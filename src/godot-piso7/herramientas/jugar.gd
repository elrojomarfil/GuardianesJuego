extends SceneTree
## Juega el piso 7 entero con toques simulados en la pantalla y avisa si algo no pasa como en el juego de siempre.
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar.gd -- [morir | punos | empuje | empujepunos | solo | seis | seispunos | seismorir]
##   morir: no se defiende. empuje: empuja o retrocede ante cada ataque y pega cuando él queda mal parado. solo: no lo remata.
const DEL_4 := ["acido", "chapoteo", "comiendo", "gordo", "grito-hombre", "grito-lejos", "grito-mujer", "llanto-bebe", "marido", "miedo-fx", "monstruo", "mutado-pasos", "rejilla", "rejilla-tira", "revolver", "revolver-equipa", "rubia", "solloza"]
const DEL_VALLE := ["avioneta-arranca", "avioneta-tose", "avioneta-vuela", "casa", "compuerta", "ente-carga", "ente-escupe", "ente-grita-lejos", "ente-despierta", "ente-muere", "ente-pasos", "ente-rayo", "ente-ruge", "escopeta", "manivela", "nafta", "quema", "radio"] ## los que suenan en los Caps. 1 y 2
const DEL_5 := ["arrastre", "auto-motor", "campana", "choque", "estatica", "fal", "lona", "perro-grune", "perro-ladra", "perro-torea", "tictac", "sierra-corta", "trompeta", "portazos", "silbido",
	"banco", "lluvia", "madera", "murmullo", "vidrio", "chispa", "dron", "dron-cae", "dron-ve", "mec-abre", "mec-golpe", "mec-grita", "mec-pisa", "bufido", "casco-camina", "casco-trota", "casco-galopa", "caballo-asustado", "fuego", "martillo", "relincho"] ## y los que siguen
var j: Juego
var h: Hud
var fallas := 0
var reloj := 0
var salio: Array[String] = []
var hizo := {"empujones": 0, "pasos atrás": 0, "agarres de frente": 0, "agarres del techo": 0, "zafadas": 0, "mordidas": 0, "heridas": 0, "remates": 0}
var tardo := 0.0 ## segundos agarrada, en total
var sonaron := {} ## cuántas veces sonó cada cosa, y de qué lados

func _initialize() -> void:
	j = (load("res://escenas/juego.tscn") as PackedScene).instantiate()
	root.add_child(j)
	h = j.get_node("Hud")
	h.tactil = true
	(j.get_node("Sonido") as Sonido).sono.connect(func(n: String, lado: float) -> void:
		var q: Array = sonaron.get_or_add(n, [0, 0.0, 0.0])
		q[0] += 1
		q[1] = minf(q[1], lado)
		q[2] = maxf(q[2], lado))
	j.ready.connect(func() -> void: # con PAQUETES=carpeta juega con lo que se baja en la web, y nada más
		j.costado = _de_costado()
		for n: String in Paquetes.DE_CADA[j._lo_de(_capitulo()) if _capitulo() < Paquetes.TUNUYAN_DE_COSTADO else _capitulo()]:
			j.paquetes._baja(n))
	_corre()

## Con las partes de qué capítulo se juega (ver scripts/paquetes.gd).
func _capitulo() -> int:
	return 3

## Las pruebas que heredan de esta juegan lo de costado (?costado); las que no, lo dicen.
func _de_costado() -> bool:
	return true

var fogonazos: Array[String] = []

func espera(n: int) -> void:
	for i in n:
		await process_frame
		reloj += 1
		_mira_el_fogonazo()

## El fogonazo está dibujado en algunos cuadros: solo pueden verse al disparar.
func _mira_el_fogonazo() -> void:
	if j == null or j.josefa == null or j.josefa.estado in ["dispara", "remate"]:
		return
	var k: String = j.josefa.clave()
	if k.ends_with("escopeta_1") or k.ends_with("escopeta_2") or ("apunta" in k and k.ends_with("_1") and not (j.josefa == j.tomero and j.tomero.en_rafaga())): # en la ráfaga tira sin dejar de apuntar
		if not k in fogonazos:
			fogonazos.append(k)
			bien(false, "se ve el fogonazo sin disparar: %s, %s" % [j.josefa.estado, k])

func dedo(i: int, p: Vector2, abajo: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = root.get_final_transform() * p
	e.pressed = abajo
	Input.parse_input_event(e)

func palanca(d: Vector2) -> void:
	if d == Vector2.ZERO:
		dedo(0, h._palanca_c(), false)
	elif h._dedo_palanca < 0:
		dedo(0, h._palanca_c() + d * 25.0, true)
	else:
		var e := InputEventScreenDrag.new()
		e.index = 0
		e.position = root.get_final_transform() * (h._palanca_c() + d * 25.0)
		Input.parse_input_event(e)

func toca(p: Vector2) -> void:
	dedo(2, p, true)
	await espera(2)
	dedo(2, p, false)
	await espera(2)

func lee() -> void: # pasa los diálogos tocando, como cualquiera
	while h.hablando():
		var s: String = h._dialogo[0].text
		if salio.is_empty() or salio[-1] != s:
			salio.append(s)
		await toca(Vector2(190, 120))
		await espera(4)

## Si ya salió ese texto, aunque sea en medio de otros.
func dijo(clave: String) -> bool:
	var a: Variant = Datos.textos[clave][0]
	return (a.text if a is Dictionary else a) in salio

## Espera a que salga un texto y lo lee.
func oye(clave: String, cuadros := 260) -> void:
	for i in cuadros:
		if h.hablando():
			break
		await espera(1)
	var esta: bool = h.hablando() and h._dialogo[0].text == (Datos.textos[clave][0].text if Datos.textos[clave][0] is Dictionary else Datos.textos[clave][0])
	bien(esta, "dice %s%s" % [clave, "" if esta else " (dijo: %s)" % (h._dialogo[0].text if h.hablando() else "nada")])
	await lee()

func ir(x: float) -> void:
	for i in 1500:
		var d := x - j.josefa.centro()
		if absf(d) < 3.0:
			break
		palanca(Vector2(signf(d) * (0.95 if absf(d) > 30.0 else 0.6), 0))
		await espera(1)
	palanca(Vector2.ZERO)
	await espera(8)

func usa(x: float, que: String, clave := "") -> void:
	await ir(x)
	bien(h.cartel == que, "aparece el cartel %s (dice '%s', x %.0f)" % [que, h.cartel, j.josefa.centro()])
	await toca(h._salto_c())
	if clave != "":
		await oye(clave)

## En una pieza: toca una cosa y, si hay menú, la opción.
func cosa(que: String, opcion := "", clave := "") -> void:
	var l := j.pieza.cosas()
	for i in l.size():
		if l[i][0] == que:
			await toca(j.pieza.recuadro(i, j.ancho).get_center())
	if opcion != "":
		for i in j.pieza.menu.size():
			if j.pieza.menu[i][0] == opcion:
				await toca(j.pieza.menu_caja(j.ancho).position + Vector2(20, 11 + i * 16))
				break
	if clave != "":
		await oye(clave)

func bien(ok: bool, que: String) -> void:
	print("  bien  " if ok else "  FALLA ", que)
	if not ok:
		fallas += 1

func _corre() -> void:
	var como := "".join(OS.get_cmdline_user_args())
	var p := j.partida
	await espera(20)
	j.josefa.empuja.connect(func(_d: int, _c: float) -> void: hizo["empujones"] += 1)
	j.josefa.retrocede.connect(func() -> void: hizo["pasos atrás"] += 1)
	j.josefa.zafo.connect(func(_d: int, _c: float) -> void: hizo["zafadas"] += 1)
	j.josefa.mordida.connect(func() -> void: hizo["mordidas"] += 1)
	j.ramirez.agarra_a_josefa.connect(func(como: String) -> void:
		if j.josefa.estado == "agarrada":
			hizo["agarres de frente" if como == "ramirez_frente" else "agarres del techo"] += 1)
	j.josefa.remato.connect(func(_t: bool) -> void: hizo["remates"] += 1)
	j.josefa.lastimada.connect(func() -> void: hizo["heridas"] += 1)
	if como.begins_with("seis"):
		await _piso_6(como)
		return
	j._empieza() # sin pasar por la portada (ver jugar_menu.gd)
	await oye("c3Intro")
	print("— la pieza de Josefa —")
	await cosa("pzVelador", "", "c3VeladorPre")
	await cosa("pzCajon", "", "c3CajonPre")
	await cosa("pzFoto", "", "c3PzFoto")
	await cosa("salir", "", "c3NoSalir")
	await cosa("pzVentana", "", "c3VentanaPre")
	await espera(60)
	await cosa("salir", "", "c3Espera")
	await oye("c3Apagon", 400)
	bien(p.apagado, "se corta la luz")
	await cosa("salir", "", "c3SinLinterna")
	await cosa("pzCajon", "", "c3Linterna")
	bien(p.linterna, "agarra la linterna")
	await cosa("pzVentana", "", "c3VentanaPost")
	await cosa("salir", "", "c3Living")
	bien(not j.pieza.abierta() and j.zona == "piso", "sale al departamento")
	print("— el cuerpo —")
	await ir(110)
	palanca(Vector2(0.25, 0.9)) # el pulgar un poco de costado
	await espera(70)
	bien(j.josefa.estado == "pecho", "abajo mantenido: cuerpo a tierra (%s)" % j.josefa.estado)
	var x0 := j.josefa.centro()
	palanca(Vector2(0.95, 0.1))
	await espera(60)
	bien(j.josefa.centro() > x0 + 8.0 and j.josefa.estado == "repta", "se arrastra")
	palanca(Vector2(0, -0.9))
	await espera(40)
	bien(not j.josefa.tirada(), "la palanca para arriba la levanta")
	palanca(Vector2.ZERO)
	await espera(4)
	await toca(h._accion_c())
	await espera(4)
	bien(j.josefa.estado == "ataque", "sin pistola, ACCIÓN pega")
	await espera(60)
	print("— el departamento —")
	await usa(354, "HELADERA", "c3Heladera")
	await usa(354, "HELADERA", "c3HeladeraOtra")
	await usa(319, "BAÑO", "c3Botiquin")
	await usa(398, "CAJÓN", "c3Pilas")
	await usa(447, "PUERTA", "c3PuertaLlave")
	await ir(470)
	bien(j.josefa.centro() < 452.0, "la puerta cerrada no deja pasar")
	await usa(430, "LLAVES", "c3Llaves")
	p.vida = 2.0
	p.bateria = 40.0
	await toca(h._bandolera_c().get_center())
	bien(h.mochila.abierta, "se abre la bandolera")
	for que: String in ["pilas", "botiquin"]:
		var l := h.mochila.cosas()
		for i in l.size():
			if l[i][0] == que:
				await toca(h.mochila._caja().position + Vector2(60, 32 + i * 22))
				break
		await lee()
	bien(p.vida == 5.0 and p.bateria > 299.0 and p.pilas == 0 and p.botiquines == 0, "las pilas cargan la linterna y el botiquín cura")
	await toca(Vector2(4, 210))
	bien(not h.mochila.abierta, "se cierra tocando afuera")
	p.vida = 6.0
	await usa(447, "PUERTA", "c3Pasillo")
	print("— el pasillo —")
	await usa(580, "ASCENSOR", "c3Ascensor")
	await usa(694, "CARTELERA", "c3Cartelera")
	await usa(890, "ESCALERA", "c3EscaleraNo")
	await usa(755, "TOCAR", "c3Toca")
	await oye("c3Toca2")
	await oye("c3Abierta")
	await usa(755, "ENTRAR", "c3Entra7A")
	print("— el 7 A —")
	bien(j.zona == "7A", "entra al 7 A")
	await usa(1048, "UNIFORME", "c3A7Uniforme")
	await usa(1515, "BAÑO", "c3A7BanoCerrado")
	await usa(1455, "PIEZA", "c3DeptoVigi")
	await cosa("vgCargador", "", "c3CargadorSin")
	await cosa("vgPistola", "Examinar", "c3PistolaVer")
	await cosa("vgPistola", "Tomar", "c3Pistola")
	await cosa("vgCargador", "", "c3Cargador")
	await cosa("vgPilas", "", "c3PilasVigi")
	bien(p.balas == 30 and p.pilas == 1, "pistola, cargador y pilas (%d balas)" % p.balas)
	await cosa("salir")
	await espera(110)
	await oye("c3BanoAbierto")
	await espera(50)
	bien(h._tutorial and not j.ramirez.vivo(), "la primera vez con la pistola sale la tarjeta, y Ramírez espera")
	await toca(Vector2(190, 120))
	await espera(60)
	bien(j.ramirez.vivo() and not h.hablando(), "Ramírez sale del baño y ataca sin charla")
	var t0 := reloj
	var modos := {}
	if como == "morir":
		for v in [2, 1, 0]:
			while j.josefa.viva() and reloj - t0 < 60 * 400:
				await espera(1)
			bien(not j.josefa.viva() and p.vidas == v, "sin defenderse, cae: quedan %d vidas (a los %.0f s)" % [p.vidas, (reloj - t0) / 60.0])
			await espera(100)
			await toca(Vector2(190, 120))
			await espera(40)
			if v == 0:
				await oye("c3Reinicio")
			bien(j.josefa.viva() and p.vida == 6.0 and j.ramirez.vivo() and p.vidas == (v if v > 0 else 3), "vuelve en la entrada del 7 A, con %d vidas" % p.vidas)
		bien("herida" in sonaron and "mutado-sisea" in sonaron, "suenan los golpes que recibe y Ramírez en el techo")
		bien(hizo["mordidas"] > 0 and "muerde" in sonaron, "si no se resiste, la muerde (%d veces)" % hizo["mordidas"])
		return _fin()
	if como.ends_with("punos"):
		await toca(h._arma_c())
		bien(not p.armada, "ARMA guarda la pistola")
	while p.etapa == "vivo" and reloj - t0 < 60 * 240:
		modos[j.ramirez.modo] = true
		if j.ramirez.modo == "rendido" and como == "solo":
			bien(j.hud.jefe < 0.0, "queda rendido")
			while p.etapa == "vivo" and reloj - t0 < 60 * 240:
				await espera(1)
			bien(hizo.remates == 0, "si nadie lo remata, se muere solo")
			break
		if not j.ramirez.vivo() and j.josefa.viva():
			if h._dedo_accion >= 0:
				dedo(1, h._accion_c(), false)
			var falta := j.ramirez.x - j.josefa.centro()
			palanca(Vector2(signf(falta) * 0.95, 0) if absf(falta) > 80.0 and j.ramirez.modo == "rendido" else Vector2.ZERO)
			if h.puede == "REMATAR":
				await toca(h._accion_c())
			await espera(1)
			continue
		if j.josefa.estado == "agarrada": # se resiste como cualquiera: unos cinco toques por segundo, o la palanca de un lado al otro
			if h._dedo_accion >= 0:
				dedo(1, h._accion_c(), false)
			tardo += 0.2
			if h.forcejeo == "lados":
				palanca(Vector2(0.9 if reloj % 24 < 12 else -0.9, 0))
				await espera(12)
			else:
				await toca(h._accion_c())
				await espera(8)
			continue
		if como.begins_with("empuje") and j.josefa.viva():
			var r := j.ramirez
			var lado := signf(r.x - j.josefa.centro())
			var cerca := absf(r.x - j.josefa.centro()) < 46.0
			if r.modo in ["ataca", "agarra"] and r.t > 0.2 and not r._pego and cerca:
				if hizo["empujones"] > hizo["pasos atrás"]:
					palanca(Vector2(-lado * 0.6, 0))
					await espera(1)
				await toca(h._empuja_c())
				palanca(Vector2.ZERO)
			elif r.mal_parado() and como == "empujepunos":
				palanca(Vector2(lado * 0.6, 0) if not cerca else Vector2.ZERO)
				if cerca:
					await toca(h._accion_c())
			elif r.mal_parado():
				palanca(Vector2(lado, 0.35))
				dedo(1, h._accion_c(), true)
				await espera(8)
				dedo(1, h._accion_c(), false)
				palanca(Vector2.ZERO)
			else:
				palanca(Vector2.ZERO)
			await espera(1)
			continue
		if not j.josefa.viva() or j.espe.esta() and j.espe.vida <= 0:
			await espera(100)
			await toca(Vector2(190, 120))
			await espera(60)
			await lee()
			continue
		if como == "punos":
			var dx := j.ramirez.x - j.josefa.centro()
			if absf(dx) > 30.0:
				palanca(Vector2(signf(dx) * 0.95, 0))
			else:
				palanca(Vector2.ZERO)
				await toca(h._accion_c())
			await espera(3)
			continue
		var c := j.ramirez.caja().get_center()
		var d := c - Vector2(j.josefa.centro() + j.josefa.mirando * 14.0, Datos.PISO - 28.0)
		palanca(d.normalized())
		if h._dedo_accion < 0:
			dedo(1, h._accion_c(), true)
			await espera(14)
		dedo(1, h._accion_c(), false)
		palanca(Vector2.ZERO)
		await espera(20)
	palanca(Vector2.ZERO)
	print("  pelea: %.0f s, le quedan %d corazones, %d vidas y %d balas; Ramírez pasó por %s" % [(reloj - t0) / 60.0, p.vida, p.vidas, p.balas, modos.keys()])
	print("  ", hizo)
	bien(not j.ramirez.vivo(), "Ramírez muere")
	bien(como == "solo" or hizo.remates == 1, "Josefa lo remata")
	var agarres: int = hizo["agarres de frente"] + hizo["agarres del techo"]
	bien(como.begins_with("empuje") or agarres == 0 or hizo["zafadas"] > 0, "la agarró %d veces y se zafó %d, en %.1f s de promedio" % [agarres, hizo["zafadas"], tardo / maxf(1.0, agarres)])
	if como.begins_with("empuje"):
		bien(hizo["empujones"] > 0 and hizo["pasos atrás"] > 0, "lo empuja y retrocede")
	await oye("c3VigiMuerto", 700)
	bien(p.etapa == "muerto", "termina la pelea")
	p.armada = true
	p.balas = 0
	await toca(h._accion_c())
	await espera(30)
	await usa(1016, "SALIR")
	await espera(60)
	await usa(890, "ESCALERA", "c3Escalera")
	await espera(60)
	bien(j.escalera != null and j.escalera.visible, "se la ve bajar por la escalera")
	await oye("c3Piso6", 900)
	bien(p.piso6 and j.planta.numero == 6, "llega al 6")
	p.balas = 20
	await _pelea_con(["hombre", "mujer"], false)
	await usa(874, "SUBIR")
	await espera(110)
	await toca(Vector2(190, 120)) # un toque la saltea
	await oye("c3Vuelve7")
	bien(j.planta.numero == 7 and j.zona == "piso" and absf(j.josefa.centro() - 890.0) < 8.0 and p.puerta_b and p.etapa == "muerto", "vuelve al 7 y el piso está como lo dejó")
	await usa(755, "ENTRAR")
	await espera(60)
	bien(j.ramirez.modo == "cadaver", "el cadáver sigue donde cayó")
	var faltan: Array = j.sonido._tomas.keys().filter(func(n: String) -> bool: return n not in sonaron and n not in DEL_4 and n not in DEL_VALLE and n not in DEL_5 and n not in ["nelida", "nelida-lejos", "deshace", "muere", "grune", "fondo", "cosa", "herida", "mutado-sisea", "respira", "muerde"] and (not como.ends_with("punos") or n not in ["pistola", "casquillo"]))
	bien(faltan.is_empty(), "suenan todos los sonidos del piso %s" % ("" if faltan.is_empty() else "(faltan %s)" % ", ".join(faltan)))
	_fin()

## El 6 de punta a punta: seis, a los tiros; seispunos, con la barreta; seismorir, sin defenderse.
func _piso_6(como: String) -> void:
	var p := j.partida
	var punos := como == "seispunos"
	j._entra({"entra": "escalera", "piso": 6, "de": 7, "vidas": 3, "vida": 6, "balas": 24, "armada": true, "pistola": true, "linterna": true, "apagado": true, "bateria": 200.0, "puerta_b": true, "puerta_a": true, "banio": true, "etapa": "muerto", "llaves": true})
	await oye("c3Piso6")
	bien(p.piso6 and j.planta.numero == 6, "está en el 6")
	if como == "seismorir":
		for v in [2, 1]:
			var t0 := reloj
			while j.josefa.viva() and reloj - t0 < 60 * 120:
				await espera(1)
			bien(p.vidas == v, "sin defenderse, cae (a los %.0f s)" % ((reloj - t0) / 60.0))
			await espera(100)
			await toca(Vector2(190, 120))
			await espera(60)
		bien(hizo["mordidas"] > 0, "la agarran y la muerden (%d veces)" % hizo["mordidas"])
		return _fin()
	if punos:
		p.barreta = true
		await toca(h._arma_c())
	print("— el pasillo del 6 —")
	await _pelea_con(["hombre", "mujer"], punos)
	await usa(820, "MANCHA", "c3Mancha")
	await usa(662, "CARRITO", "c3Carrito")
	await usa(580, "ASCENSOR", "c3Ascensor6")
	print("— el 6 B —")
	await ir(440)
	await oye("c3Hernan")
	if not punos:
		await usa(440, "BARRETA", "c3Barreta")
	p.vida = 3.0
	await usa(406, "ALACENA", "c3AguaHn")
	bien(p.vida == 5.0, "el agua y las barritas curan")
	await usa(406, "ALACENA", "c3AlacenaVacia")
	await usa(360, "HELADERA", "c3HeladeraHn")
	await usa(327, "BAÑO", "c3HnBano")
	await usa(286, "BIBLIOTECA", "c3HnLibros")
	await usa(240, "ESCRITORIO", "c3PilasHn")
	bien(p.pilas == 2, "dos pilas")
	await usa(240, "ESCRITORIO", "c3EscritorioVacio")
	await usa(212, "CORCHO", "c3Corcho")
	await usa(160, "TELESCOPIO", "c3Telescopio")
	await usa(79, "MAPA", "c3MapaHn")
	await usa(42, "PIEZA", "c3PiezaHernan")
	await cosa("hnPizarra", "", "c3Pizarra")
	bien(h.pizarra, "la pizarra se ve de cerca")
	await toca(Vector2(190, 120))
	bien(not h.pizarra and j.pieza.abierta(), "un toque la cierra")
	await cosa("hnCuaderno", "", "c3Cuaderno")
	for q: String in ["Ventana", "Libros", "Compu", "Parciales", "Taza", "Cama", "Papeles"]:
		await cosa("hn" + q, "", "c3Hn" + q)
	await cosa("salir")
	await espera(110)
	bien(absf(j.josefa.centro() - 42.0) < 4.0, "sale por la puerta de la pieza")
	print("— el 6 A —")
	await usa(755, "6 A", "c3Puerta6A")
	await oye("c3Entra6A")
	bien("nelida-lejos" in sonaron, "se la oye a doña Nélida al fondo")
	await usa(1066, "BASTÓN", "c3Baston")
	await usa(1102, "ESTAMPITAS", "c3Estampitas")
	await usa(1148, "VENTANA", "c3Ventana6A")
	await usa(1232, "FOTOS", "c3Fotos")
	await usa(1304, "TELE", "c3Tele6A")
	await usa(1366, "MÁQUINA", "c3Maquina")
	await usa(1426, "BOTIQUÍN", "c3Botiquin6")
	bien(p.botiquines == 4 and not (j.planta as Planta6).nelida.despierta, "el botiquín grande, y ella todavía de espaldas")
	palanca(Vector2(0.95, 0))
	for i in 200:
		if (j.planta as Planta6).nelida.despierta:
			break
		await espera(1)
	palanca(Vector2.ZERO)
	bien(p.visto.get("nelida", false), "al acercarse, se da vuelta")
	await _pelea_con(["nelida"], punos)
	await oye("c3ViejaMuerta", 400)
	print("  ", hizo)
	await usa(1016, "SALIR")
	await espera(60)
	bien((p.visto.muertos6 as Array).size() == 3, "los tres quedan anotados como muertos")
	await usa(898, "BAJAR", "c3Bajar")
	await espera(60)
	bien(j.escalera != null and j.escalera.visible, "baja por la escalera al 5")
	var d: Dictionary = JSON.parse_string(JSON.stringify(p.a_dic()))
	j._entra(d.merged({"entra": "escalera", "piso": 6, "de": 5}))
	await espera(120)
	bien(j.rivales().is_empty() and p.puerta_6a and p.hecho.get("pilasHn", false), "al volver, los muertos siguen muertos y lo que sacó no está")
	_fin()

## Pelea con los que estén vivos hasta que no quede ninguno.
func _pelea_con(cuales: Array, punos: bool) -> void:
	var t0 := reloj
	while reloj - t0 < 60 * 120:
		if h.hablando():
			await lee()
		var z: Poseido = null
		for e: Enemigo in j.planta.enemigos:
			var q := e as Poseido
			if q and q.vivo() and String(q.name) in cuales and q.zona == j.zona and (z == null or absf(q.x - j.josefa.centro()) < absf(z.x - j.josefa.centro())):
				z = q
		if z == null:
			break
		if not j.josefa.viva() or j.espe.esta() and j.espe.vida <= 0:
			await espera(100)
			await toca(Vector2(190, 120))
			await espera(60)
			continue
		var d := z.x - j.josefa.centro()
		if "dbg" in OS.get_cmdline_user_args() and reloj % 60 < 4: print("   . %s x%.0f %s vida%d pies%d | J x%.0f %s cara%d bal%d %s arm%s quieta%s clara%s neg%s" % [z.name, z.x, z.modo, z.vida, z.piernas, j.josefa.centro(), j.josefa.estado, j.josefa.mirando, j.partida.balas, h.hablando(), j.partida.armada, j.josefa.quieta, j.clara.vida, j._negro])
		if j.josefa.estado == "agarrada":
			if h._dedo_accion >= 0:
				dedo(1, h._accion_c(), false)
			hizo.get_or_add("agarres " + str(z.ficha.agarre), 0)
			hizo["agarres " + str(z.ficha.agarre)] += 1
			while j.josefa.estado == "agarrada":
				if h.forcejeo == "lados":
					palanca(Vector2(0.9 if reloj % 24 < 12 else -0.9, 0))
					await espera(12)
				elif h.forcejeo == "tiron":
					palanca(Vector2(0.9 * h.tira if reloj % 24 < 12 else 0.0, 0))
					await espera(12)
				else:
					await toca(h._accion_c())
					await espera(8)
			palanca(Vector2.ZERO)
			continue
		if punos or j.josefa == j.tomero and j.partida.cartuchos == 0:
			if absf(d) > 26.0 or signf(d) != j.josefa.mirando:
				palanca(Vector2(signf(d) * 0.95, 0))
			else:
				palanca(Vector2.ZERO)
				await toca(h._accion_c())
			await espera(3)
			continue
		if absf(d) > 120.0:
			palanca(Vector2(signf(d) * 0.95, 0))
			await espera(4)
			continue
		var alto := -4.0 if reloj % 3 == 0 else -28.0 # a veces a las piernas
		palanca((Vector2(z.x, Datos.PISO + alto) - Vector2(j.josefa.centro() + j.josefa.mirando * 14.0, Datos.PISO - 28.0)).normalized())
		if h._dedo_accion < 0:
			dedo(1, h._accion_c(), true)
			await espera(14)
		dedo(1, h._accion_c(), false)
		palanca(Vector2.ZERO)
		await espera(20)
	palanca(Vector2.ZERO)
	if h._dedo_accion >= 0:
		dedo(1, h._accion_c(), false)
	bien(j.planta.enemigos.filter(func(q: Enemigo) -> bool: return q.vivo() and String(q.name) in cuales).is_empty(), "mueren %s (%.0f s, le quedan %d corazones y %d balas)" % [cuales, (reloj - t0) / 60.0, j.partida.vida, j.partida.balas])
	await espera(60)

func _fin() -> void:
	for n: String in sonaron:
		print("    %-15s %4d veces, lados %.2f a %.2f" % [n, sonaron[n][0], sonaron[n][1], sonaron[n][2]])
	var raros := 0
	for c: RigidBody3D in j.objetos._cuerpos:
		raros += int(c.position.y < -Datos.PISO - 2.0 or absf(c.position.z) > 140.0)
	bien(raros == 0, "ningún objeto atravesó el piso o las paredes")
	print("RESULTADO: ", "todo bien" if fallas == 0 else "%d fallas" % fallas, " (%.0f s de juego)" % (reloj / 60.0))
	quit(fallas)
