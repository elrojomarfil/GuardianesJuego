extends "res://herramientas/jugar_cap4.gd"
## Los siete cuerpos animados en 3D, fuera de la pelea contra varios (el piso 5, con Josefa): que todo lo que hacen se vea con ellos y que la pelea dure lo de siempre.
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_cuerpos.gd -- cuerpos
##   xvfb-run -a godot --path . --resolution 1280x720 --fixed-fps 60 -s herramientas/jugar_cuerpos.gd -- fotos | agarres carpeta [dibujada]   (los agarres, los de Josefa y los de Tomero, con dibujada para comparar)
const LUGAR := 700.0
var _otros := {} ## lo que se dibujó con otra cosa

func _corre() -> void:
	await espera(20)
	seed(3)
	j.ajustes.pelea_3d = "dibujada" not in OS.get_cmdline_user_args()
	j._entra(BASE.merged({"piso": 5, "de": 6}))
	await _titulo()
	await oye("c4Llega")
	await lee()
	for e in j.planta.enemigos:
		e.modo = "nada"
	j.josefa.px = LUGAR - 23.0
	await espera(30)
	if OS.get_cmdline_user_args()[0] == "agarres":
		await _agarres(OS.get_cmdline_user_args()[1])
		quit()
		return
	for q: String in Poseido.TIPOS:
		print("— %s —" % q)
		if OS.get_cmdline_user_args()[0] == "fotos":
			await _fotos(q, OS.get_cmdline_user_args()[1])
		else:
			await _uno(q)
	if OS.get_cmdline_user_args()[0] != "fotos":
		bien(_otros.is_empty(), "todo con los cuerpos en 3D %s" % [_otros.keys()])
		_fin()
	quit()

func _nuevo(q: String, donde := 24.0) -> Poseido:
	_suelta()
	for e in j.planta.enemigos:
		e.modo = "nada"
		e.visible = false
	j.partida.vida = 6.0
	j.josefa.px = LUGAR - 23.0
	var z := j.planta._pone_uno("prueba%d" % reloj, q, "piso", j.josefa.centro() + donde, -1, Vector2(44, 920), 220.0)
	j.sumar_material(z)
	z.despierta = true
	z.vio = true
	z._a("camina")
	return z

func _suelta() -> void:
	if j.josefa.estado == "agarrada":
		j._tiene.suelta()
		j.se_solto()
		j.josefa.agarre = null
		j.josefa.estado = "quieto"

## Lo mira hasta que se cumpla o pasen n cuadros. Devuelve cuántos pasaron.
func _mira(z: Poseido, n: int, hasta := Callable()) -> int:
	for i in n:
		if hasta.is_valid() and hasta.call():
			return i
		await espera(1)
		if z.visible and z.modo != "nada" and z._clave_3d() == "":
			_otros["%s %s" % [z.tipo, z.modo]] = true
	return n

func _uno(q: String) -> void:
	var a := j.ajustes
	var duro: bool = Poseido.TIPOS[q].has("duro")
	var z := _nuevo(q, 90.0)
	bien(z.en_3d() and z.grupo == null, "está solo, y con el cuerpo en 3D")
	await _mira(z, 60)
	z = _nuevo(q, 18.0)
	z._espera = 0.0
	await _mira(z, 60, func() -> bool: return z.modo == "ataca")
	var n := await _mira(z, 90, func() -> bool: return z._pego)
	bien(absf(n / 60.0 - a.p_pega) < 0.05, "tarda en pegar lo de siempre (%.2f s)" % (n / 60.0))
	bien(j.josefa.estado == "agarrada" or duro and j.partida.vida == 4.0, "y %s" % ("pega el doble" if duro else "la agarra"))
	await _mira(z, 50)
	_suelta()
	for lado: int in [1, -1]: # de frente y de atrás
		z = _nuevo(q)
		z.vida = 30
		z.cara = -lado
		z._como = z._reaccion(1)
		z._a("golpeado")
		n = await _mira(z, 60, func() -> bool: return z.modo != "golpeado")
		bien(absf(n / 60.0 - Poseido.GOLPEADO) < 0.05, "se repone en lo de siempre (%.2f s)" % (n / 60.0))
	z = _nuevo(q)
	z.empujar(1, a.empujon)
	n = await _mira(z, 200, func() -> bool: return z.modo != "empujado")
	bien(absf(n / 60.0 - 0.7) < 0.06, "el empujón no lo tira (%.2f s)" % (n / 60.0))
	for m: String in ["come", "tirado"]:
		if not Datos.cuadros.anims.has("%s_%s" % [q, m]):
			continue
		z = _nuevo(q, 160.0)
		z._a(m)
		z.set_process(false)
		z.se_levanta = 0.0
		await _mira(z, 80)
		z.levantarse()
		n = await _mira(z, 200, func() -> bool: return z.modo == "camina")
		var b: Array = Datos.cuadros.anims["%s_levanta" % q]
		bien(absf(n / 60.0 - float(b[0]) / b[1]) < 0.05, "%s, y se levanta en lo de siempre (%.2f s)" % [m, n / 60.0])
	for d: String in ["perropierna", "perrobrazo"]:
		if Datos.cuadros.anims.has("%s_%s" % [q, d]):
			z = _nuevo(q, 60.0)
			z.lo_muerde(d, -1)
			await _mira(z, 40)
	var vio := {}
	for i in 10: # se muere de todas las maneras
		z = _nuevo(q, 60.0)
		var lado := 1 if i % 3 else -1
		z.vida = 1 if i < 7 else z.vida
		if i < 7:
			z.herir(1, Vector2(z.x, Datos.PISO - 24.0), lado, i % 2 == 0)
		elif duro:
			z.herir(99, Vector2(z.x, Datos.PISO - 38.0), lado, false, true)
		else:
			var c := z._cabeza()
			z.herir(1, Vector2(z.x + z.cara * c.x, Datos.PISO - c.y), lado, false, true)
			bien(z._muerte == "sincabeza", "un tiro en la cabeza lo mata (%s)" % z._muerte)
		vio[z._caida] = true
		n = await _mira(z, 400, func() -> bool: return z.modo == "nada")
		if n >= 400:
			bien(false, "no se deshace")
	bien(vio.size() >= 3, "cae de varias maneras: %s" % [vio.keys()])
	if duro:
		return
	z = _nuevo(q, 60.0)
	z.vida = 9
	z.herir(1, Vector2(z.x, Datos.PISO - 8.0), 1, false, true)
	bien(z.piernas == 1 and z.vivo(), "un tiro abajo le saca una pierna")
	await _mira(z, 200)
	z.herir(1, Vector2(z.x, Datos.PISO - 8.0), 1, false, true)
	await _mira(z, 200)
	bien(z.piernas == 0 and z.vivo(), "y otro, la otra")
	z.herir(99, Vector2(z.x, Datos.PISO - 8.0), 1)
	await _mira(z, 400, func() -> bool: return z.modo == "nada")
	bien(z.modo == "nada", "y se deshace")

func _foto(dir: String, n: String) -> void:
	RenderingServer.render_loop_enabled = true
	j.josefa.mirando = 1 if j.josefa.estado != "agarrada" else j.josefa.mirando
	await espera(2)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	RenderingServer.render_loop_enabled = false # va con --fixed-fps: lo que no se guarda no se dibuja

func _fotos(q: String, dir: String) -> void:
	h.tactil = false
	j.partida.linterna = true
	var z := _nuevo(q, 18.0)
	j.josefa.mirando = 1
	z._espera = 0.0
	await _mira(z, 60, func() -> bool: return z.modo == "ataca")
	await _mira(z, 14)
	await _foto(dir, q + "-1-ataca")
	await _mira(z, 40, func() -> bool: return z._pego)
	await _mira(z, 34)
	await _foto(dir, q + "-2-agarra")
	z = _nuevo(q, 40.0)
	z._como = "cara"
	z._a("golpeado")
	await _mira(z, 7)
	await _foto(dir, q + "-3-golpe")
	z = _nuevo(q, 40.0)
	z.vida = 1
	z.herir(1, Vector2(z.x, Datos.PISO - 24.0), 1, true)
	await _mira(z, 100)
	await _foto(dir, q + "-4-muere")

const DE_CADA := {"poseido": ["cuello", "sujeta"], "marido": ["cuello", "sujeta"], "mujer": ["espalda"], "esposa": ["espalda"], "gordo": ["abrazo", "sujeta"], "viejita": ["muneca"]}

func _agarres(dir: String) -> void:
	await _los_agarres(dir + "/josefa")
	j.partida.de_dic({"vida": 6.0, "vidas": 3, "mochila": true, "c5": 12, "visto": {"c5Pelea": true}})
	j._al_cap5(Cap5.CALLE)
	await espera(120)
	await lee()
	await _los_agarres(dir + "/tomero")

func _los_agarres(dir: String) -> void:
	h.tactil = false
	DirAccess.make_dir_recursive_absolute(dir)
	for q: String in DE_CADA:
		for a: String in DE_CADA[q]:
			if a == "sujeta" and j.josefa != j.tomero: # a ella no la agarran así
				continue
			var z := _nuevo(q, 18.0)
			j.josefa.mirando = -1 if a in ["espalda", "sujeta"] else 1
			j.la_agarra(a, z)
			await espera(16)
			await _foto(dir, "%s-%s" % [q, a])
