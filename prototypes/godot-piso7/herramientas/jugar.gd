extends SceneTree
## Juega la prueba sola con toques simulados en la pantalla y avisa si algo no pasa.
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar.gd -- [morir]
var j: Juego
var h: Hud
var fallas := 0
var reloj := 0
var heridas := 0
var lamp_max := 0.0

func _initialize() -> void:
	j = (load("res://escenas/juego.tscn") as PackedScene).instantiate()
	root.add_child(j)
	h = j.get_node("Hud")
	_corre("morir" in OS.get_cmdline_user_args())

func espera(n: int) -> void:
	for i in n:
		await process_frame
		reloj += 1
		for l in j.objetos._lamparas:
			lamp_max = maxf(lamp_max, absf(l.a))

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
		await toca(Vector2(190, 120))
		await espera(4)

func ir(x: float) -> void:
	for i in 1500:
		await lee()
		var d := x - j.josefa.centro()
		if absf(d) < 4.0:
			break
		palanca(Vector2(signf(d) * (0.95 if absf(d) > 30.0 else 0.6), 0))
		await espera(1)
	palanca(Vector2.ZERO)
	await espera(8)

func usa(que: String) -> void:
	bien(h.cartel == que, "aparece el cartel %s (dice '%s', x %.0f)" % [que, h.cartel, j.josefa.centro()])
	await toca(h._salto_c())
	await espera(6)

func bien(ok: bool, que: String) -> void:
	print("  bien  " if ok else "  FALLA ", que)
	if not ok:
		fallas += 1

func _corre(morir: bool) -> void:
	await espera(20)
	j.josefa.lastimada.connect(func() -> void: heridas += 1)
	await toca(Vector2(190, 120))
	await espera(40)
	bien(not h.titulo, "empieza con un toque")
	await ir(470)
	bien(j.josefa.centro() < 452.0, "la puerta cerrada no deja pasar (x %.0f)" % j.josefa.centro())
	await ir(430)
	await usa("LLAVES")
	await lee()
	bien(j.llaves, "agarra las llaves")
	await ir(441)
	await usa("PUERTA")
	await lee()
	await ir(755)
	bien(j.josefa.centro() > 700.0, "sale al pasillo")
	await usa("TOCAR")
	for i in 60:
		await lee()
		await espera(10)
	bien(j.puerta_a, "la puerta del 7 A queda abierta")
	await ir(755)
	await usa("ENTRAR")
	await espera(90)
	await lee()
	bien(j.zona == "7A", "entra al 7 A")
	await ir(1515)
	await usa("BAÑO")
	await lee()
	await ir(1455)
	await usa("PIEZA")
	for i in 24:
		await espera(10)
		await lee()
	bien(j.ramirez.vivo(), "Ramírez sale del baño")
	var t0 := reloj
	var modos := {}
	if morir:
		while j.josefa.viva() and reloj - t0 < 60 * 120:
			await espera(1)
		bien(not j.josefa.viva(), "sin defenderse, Josefa cae (a los %.0f s)" % ((reloj - t0) / 60.0))
		await espera(240)
		await lee()
		bien(j.josefa.viva() and j.josefa.vida == j.ajustes.vida and j.ramirez.vivo(), "vuelve a empezar en el 7 A con la vida completa")
	else:
		while j.ramirez.vivo() and j.josefa.viva() and reloj - t0 < 60 * 180:
			await lee()
			modos[j.ramirez.modo] = true
			var c := j.ramirez.caja().get_center()
			var d := c - Vector2(j.josefa.centro() + j.josefa.mirando * 14.0, Datos.PISO - 28.0)
			palanca(d.normalized())
			if h._dedo_accion < 0:
				dedo(1, h._accion_c(), true)
				await espera(14)
			dedo(1, h._accion_c(), false)
			palanca(Vector2.ZERO)
			await espera(20)
		print("  pelea: %.0f s, le quedan %d corazones, %d balas; Ramírez pasó por %s" % [(reloj - t0) / 60.0, j.josefa.vida, j.josefa.balas, modos.keys()])
		bien(not j.ramirez.vivo(), "Ramírez muere")
		for i in 40:
			await espera(10)
			await lee()
		bien(j.etapa == "muerto" and j.ramirez.modo == "cadaver", "termina la prueba")
		await ir(1016)
		await usa("SALIR")
		await espera(60)
		bien(j.zona == "piso", "después puede salir al pasillo")
	var movidos := 0
	var raros := 0
	for i in j.objetos._cuerpos.size():
		var c: RigidBody3D = j.objetos._cuerpos[i]
		movidos += int(c.position.distance_to(j.objetos._inicio[i].origin) > 3.0)
		raros += int(c.position.y < -Datos.PISO - 2.0 or absf(c.position.z) > 140.0)
	print("  objetos movidos %d de %d; la lámpara llegó a %.2f rad; casquillos %d" % [movidos, j.objetos._cuerpos.size(), lamp_max, j.objetos._casquillos.size()])
	bien(raros == 0, "ningún objeto atravesó el piso o las paredes")
	print("RESULTADO: ", "todo bien" if fallas == 0 else "%d fallas" % fallas, " (%.0f s de juego)" % (reloj / 60.0))
	quit(fallas)
