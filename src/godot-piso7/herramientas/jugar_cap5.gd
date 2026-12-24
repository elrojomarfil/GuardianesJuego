extends "res://herramientas/jugar.gd"
## Juega el Cap. 5 con toques simulados, por partes:
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cap5.gd -- campamento | calle | hospital | vuelta | morir | ruido
const CON := {"vida": 6.0, "vidas": 3, "escopeta": true, "con_escopeta": false, "mochila": true, "cartuchos": 8, "botiquines": 1}
const FUSIL := {"fal": true, "con_fal": true, "balas_fal": 12}

func _capitulo() -> int:
	return 5

func _corre() -> void:
	await espera(20)
	match OS.get_cmdline_user_args()[0]:
		"campamento": await _campamento()
		"calle": await _calle()
		"hospital": await _hospital()
		"vuelta": await _vuelta()
		"morir": await _morir()
		"ruido": await _ruido()
	print("  corazones %d, vidas %d, cartuchos %d, balas del fusil %d" % [j.partida.vida, j.partida.vidas, j.partida.cartuchos, j.partida.balas_fal])
	_fin()

## Entra al capítulo por la mitad, como si se hubiera guardado ahí.
func _desde(piso: int, momento: int, mas := {}) -> void:
	j.partida.de_cero()
	j.partida.de_dic(CON.merged(mas, true).merged({"c5": momento}, true))
	j._al_cap5(piso)
	await espera(50)

func _nombres(tanda: String) -> Array:
	return (j.planta as Cap5)._de(tanda).map(func(e: Enemigo) -> String: return String(e.name))

func _hasta(que: Callable, cuadros: int) -> bool:
	for i in cuadros:
		if que.call():
			return true
		if h.hablando():
			await lee()
		else:
			await espera(1)
	return que.call()

func _campamento() -> void:
	var p := j.partida
	j.empezar_capitulo(5)
	await _hasta(func() -> bool: return h.capitulo_t >= 0.0, 400)
	bien(h.capitulo_t >= 0.0, "sale el título del capítulo")
	await espera(100)
	await toca(Vector2(190, 120))
	await oye("c5Llega")
	bien(p.escopeta and p.mochila and not p.fal, "Tomero llega con la escopeta y la mochila")
	print("— ayuda —")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 300)
	palanca(Vector2.ZERO)
	await oye("c5Enfermera")
	await oye("c5Voluntaria", 500)
	bien(j.tomero.lleva == "lona" and p.c5 == 1, "llevan la lona entre los dos")
	var x0 := j.josefa.centro()
	await toca(h._salto_c())
	await espera(20)
	bien(j.josefa.alto < 1.0 and "lleva" in j.josefa.clave(), "con las manos ocupadas no salta (%s)" % j.josefa.clave())
	palanca(Vector2(-0.95, 0))
	await espera(40)
	bien(absf(j.josefa.centro() - x0) < 4.0, "ni vuelve para atrás")
	palanca(Vector2.ZERO)
	await espera(3)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return p.c5 == 2, 900)
	palanca(Vector2.ZERO)
	bien(p.c5 == 2 and j.tomero.lleva == "", "la dejan en el armazón")
	await oye("c5Lona")
	await espera(200)
	await usa(776, "LEVANTAR", "c5Camilla")
	bien(j.tomero.lleva == "camilla", "llevan la camilla")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return p.c5 == 4, 900)
	palanca(Vector2.ZERO)
	await oye("c5Llegan")
	print("— la carpa —")
	await usa(1166, "ENTRAR")
	await espera(110)
	bien(j.zona == "carpa", "entra a la carpa")
	await usa(2889, "BEBEDERO", "c5NoTomar")
	await usa(3032, "FRASCOS", "c5Frascos")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 200)
	palanca(Vector2.ZERO)
	await oye("c5Medica")
	print("— el que se levanta —")
	var camp := j.planta as Campamento
	var z: Poseido = camp._de("carpa")[0]
	var vida := p.vida
	var cartuchos := p.cartuchos
	await oye("c5Guardia", 500)
	bien(z.vivo() and z.visible and "lona" in sonaron, "el que habían tapado se levanta")
	palanca(Vector2(-0.95, 0))
	await _hasta(func() -> bool: return "fal" in sonaron, 700)
	palanca(Vector2.ZERO)
	bien("fal" in sonaron and camp.guardias.all(func(g: Peleador) -> bool: return g.visible), "entran dos militares y le tiran")
	await oye("c5Despejado", 600)
	bien(not z.vivo() and p.vida == vida and p.cartuchos == cartuchos, "lo bajan ellos: Tomero no hizo nada")
	bien(p.c5 == 8 and camp.enemigos.filter(func(e: Enemigo) -> bool: return e.vivo() and e.visible).is_empty(), "y no queda ninguno en el campamento")
	await espera(40)
	await usa(2748, "SALIR")
	await espera(110)
	bien(j.zona == "piso" and camp.gente.filter(func(g: Gente) -> bool: return g.visible and g.zona == "piso").size() > 14, "afuera siguen todos en lo suyo")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 1800)
	palanca(Vector2.ZERO)
	await oye("c5Lista")
	bien(p.fal and p.balas_fal == j.ajustes.fal_balas and h._tutorial, "le dan el fusil, con su tarjeta")
	await espera(50)
	await toca(Vector2(190, 120))
	await usa(2036, "SUBIR")
	await espera(120)
	bien(j.planta is Calle and p.c5 == 10, "se van en el auto")

func _calle() -> void:
	var p := j.partida
	await _desde(Cap5.CALLE, 10, FUSIL)
	await oye("c5Auto", 400)
	await _hasta(func() -> bool: return "trompeta" in sonaron, 900)
	bien("trompeta" in sonaron and not h.hablando(), "suena la trompeta y nadie dice nada")
	await _hasta(func() -> bool: return "choque" in sonaron, 600)
	bien("choque" in sonaron, "chocan")
	await oye("c5Choque", 500)
	bien(p.c5 == 11 and not j.josefa.quieta, "siguen a pie")
	var calle := j.planta as Calle
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return "cruce" in calle._sueltas(), 900)
	palanca(Vector2.ZERO)
	var golpes := {}
	await _hasta(func() -> bool:
		for g in calle.peleadores:
			if g.haciendo in ["pega", "dispara", "forcejea"]:
				golpes[g.quien + " " + g.haciendo] = 1
		return h.hablando(), 4000)
	print("    ", golpes.keys())
	bien(golpes.size() >= 3 and not calle._quedan("cruce"), "los voluntarios y el militar pelean con los del cruce, y ganan")
	await oye("c5Sigan")
	await espera(150)
	bien(p.c5 == 12 and calle._de("atras").any(func(e: Enemigo) -> bool: return (e as Poseido).rival != null), "se quedan parando a los que vienen de atrás")
	print("— el perro —")
	await _pelea_con(["solo0", "solo1"], false)
	await _pelea_con(_nombres("perro"), false)
	if j.josefa.centro() < 2490.0:
		await ir(2520)
	await _hasta(func() -> bool: return h.nombra.is_valid(), 900)
	bien(h.nombra.is_valid() and salio[-1] == Datos.textos.c5Perro[0].text, "se acerca, y sale la tarjeta del nombre")
	for l: String in ["M", "O", "Ñ", "O"]:
		for t: Array in h._teclas():
			if t[1] == l:
				await toca((t[0] as Rect2).get_center())
	bien(h._nombre == "Moño", "se escribe tocando (%s)" % h._nombre)
	await toca((h._teclas()[-1][0] as Rect2).get_center())
	bien((j.planta as Calle)._grupo().all(func(g: Gente) -> bool: return not g.visible), "los voluntarios se pierden")
	bien(p.perro and p.nombre_perro == "Moño" and p.c5 == 13, "va con él, y se llama %s" % p.nombre_perro)
	await ir(2860)
	await espera(60)
	bien(j.perro.visible and absf(j.perro.x - j.josefa.centro()) < 200.0, "lo sigue")
	await _hasta(func() -> bool: return "perro-grune" in sonaron, 200)
	bien("perro-grune" in sonaron, "le gruñe al que todavía no se levantó")
	await _pelea_con(_nombres("ida"), false)
	await usa(3500, "ENTRAR")
	await espera(120)
	bien(j.planta is Hospital and p.c5 == 20 and j.perro.visible, "entran al hospital")

func _hospital() -> void:
	var p := j.partida
	await _desde(Cap5.HOSPITAL, 20, FUSIL.merged({"perro": true, "nombre_perro": "Moro"}))
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 500)
	palanca(Vector2.ZERO)
	await oye("c5Medico")
	await usa(372, "HABLAR", "c5MedicoOtra")
	await usa(400, "RELOJ", "c5Reloj")
	await usa(70, "SALIR", "c5Falta")
	await usa(723, "ARMARIO", "c5Armario")
	await usa(723, "ARMARIO", "c5Vacio")
	await _pelea_con(_nombres("pasillo").filter(func(n: String) -> bool: return n != "farmacia"), false)
	await usa(1010, "FARMACIA")
	await espera(110)
	bien(j.zona == "farmacia" and j.perro.visible, "entra a la farmacia, con el perro")
	await _pelea_con(["farmacia"], false)
	var b := p.balas_fal
	await usa(1935, "ESTANTE", "c5Estante")
	bien(p.balas_fal > b, "hay balas para el fusil")
	await usa(1846, "SALIR")
	await espera(110)
	await usa(1450, "SUBSUELO")
	await espera(110)
	bien(j.zona == "morgue", "baja a la morgue")
	await usa(2640, "MIRAR")
	await usa(2955, "HELADERA", "c5Heladera")
	var antes := salio.size()
	await usa(3140, "MIRAR")
	await espera(260)
	bien("arrastre" in sonaron and salio.size() == antes, "las marcas suben. Mira y no dice nada")
	await usa(2446, "SUBIR")
	await espera(110)
	await _pelea_con(_nombres("sube"), false)
	palanca(Vector2(-0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 1200)
	palanca(Vector2.ZERO)
	print("— Clara —")
	await oye("c5Clara")
	await espera(70)
	bien(h.foto, "muestra la foto")
	await toca(Vector2(190, 120))
	await oye("c5ClaraSigue")
	bien(p.clara and j.espe == j.clara and j.clara.visible, "Clara va con él")
	await usa(70, "SALIR")
	await espera(120)
	bien(j.planta is Calle and p.c5 == 30 and j.clara.visible and j.perro.visible, "salen los tres")

func _vuelta() -> void:
	var p := j.partida
	var mas := FUSIL.merged({"perro": true, "nombre_perro": "Moro", "clara": true, "balas_fal": 14, "cartuchos": 10})
	await _desde(Cap5.CALLE, 30, mas)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return h.hablando(), 500)
	palanca(Vector2.ZERO)
	await oye("c5ClaraAnda")
	await _pelea_con(_nombres("vuelta").slice(0, 3) + _nombres("ruido"), false)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return j.josefa.centro() > 4230.0, 900)
	palanca(Vector2.ZERO)
	await _pelea_con(_nombres("vuelta").slice(0, 4) + _nombres("ruido"), false)
	await _pelea_con(_nombres("vuelta") + _nombres("ruido"), false)
	bien(j.partida.visto.get("c5Vecino", false) and (j.planta as Calle).vecino.visible, "el vecino que peleaba solo sigue con ellos")
	bien(j.partida.visto.get("c5Vecina", false), "una mujer pasa escapando")
	bien(j.clara.visible, "Clara llega (%d corazones)" % j.clara.vida)
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return p.c5 == 31, 4000)
	palanca(Vector2.ZERO)
	bien(p.c5 == 31, "se oye una campana")
	await espera(200)
	bien("campana" in sonaron and (j.planta as Cap5)._de("campana").all(func(e: Enemigo) -> bool: return (e as Poseido).llama != INF), "los de la cuadra van para ese lado")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return (j.planta as Calle)._fin >= 0.0, 1800)
	palanca(Vector2.ZERO)
	bien((j.planta as Calle)._fin >= 0.0, "termina el capítulo")
	await espera(500)
	await lee()
	await _hasta(func() -> bool: return j.en_portada(), 900)
	bien(j.en_portada(), "vuelve a la portada")

## Sin defenderse, en cada parte: vuelve cerca, con lo que tenía.
func _morir() -> void:
	var p := j.partida
	for q: Array in [[Cap5.CALLE, 12, FUSIL], [Cap5.HOSPITAL, 21, FUSIL.merged({"perro": true, "nombre_perro": "Moro"})], [Cap5.CALLE, 30, FUSIL.merged({"perro": true, "nombre_perro": "Moro", "clara": true})]]:
		await _desde(q[0], q[1], q[2])
		if q[0] == Cap5.HOSPITAL:
			await ir(880)
		else: # se mete solo donde están
			palanca(Vector2(0.95, 0))
		var ok: bool = await _hasta(func() -> bool: return not j.josefa.viva() or j._cayo_t >= 0.0, 60 * 90)
		palanca(Vector2.ZERO)
		bien(ok, "cae en %d · %d (x %.0f, %s, %d corazones)" % [q[0], q[1], j.josefa.centro(), j.josefa.estado, p.vida])
		await espera(110)
		await toca(Vector2(190, 120))
		await espera(80)
		await lee()
		bien(j.josefa.viva() and p.vida >= 3.0 and p.c5 == q[1] and p.vidas == 2 and j.planta.numero == q[0], "vuelve ahí mismo, con %d vidas y %d corazones" % [p.vidas, p.vida])
	var d := {}
	d = JSON.parse_string(JSON.stringify(p.a_dic()))
	j.abrir_portada()
	await espera(200)
	j._continua()
	await espera(120)
	bien(j.planta is Calle and p.c5 == 30 and p.clara and p.nombre_perro == d.nombre_perro and j.clara.visible and j.perro.visible, "CONTINUAR lo retoma en la calle, con Clara y %s" % p.nombre_perro)

func _ruido() -> void:
	await _desde(Cap5.HOSPITAL, 21, FUSIL.merged({"perro": true, "nombre_perro": "Moro"}))
	await ir(600)
	var b := j.partida.balas_fal
	for i in 2:
		palanca(Vector2(1, 0))
		dedo(1, h._accion_c(), true)
		await espera(14)
		dedo(1, h._accion_c(), false)
		palanca(Vector2.ZERO)
		await espera(50)
	bien(j.partida.balas_fal == b - 2 and "fal" in sonaron, "dispara el fusil")
	await espera(120)
	bien((j.planta as Cap5)._de("ruido").any(func(e: Enemigo) -> bool: return e.vivo()), "el ruido trae a otro")
	for q in ["PUÑOS", "ESCOPETA", "FAL"]:
		await toca(h._arma_c())
		await espera(6)
		print("    ARMA: escopeta %s, fusil %s" % [j.partida.con_escopeta, j.partida.con_fal])
