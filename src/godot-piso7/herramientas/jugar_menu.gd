extends "res://herramientas/jugar.gd"
## El menú y el paso de un capítulo a otro, con teclas simuladas:  godot --headless --path . --fixed-fps 60 -s herramientas/jugar_menu.gd -- menu

func _tecla(k: Key) -> void:
	for si: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.pressed = si
		Input.parse_input_event(e)
		await espera(2)

func _titulo(n: int, que: String) -> void:
	for i in 500:
		if h.capitulo_t >= 0.0:
			break
		await espera(1)
	bien(h.capitulo_t >= 0.0 and h._capitulo[0] == n, que)
	h.capitulo_t = 5.3
	await espera(60)

func _hasta_elegir(que: String) -> void:
	for i in 500:
		if not h.opciones.is_empty():
			break
		await espera(1)
	bien(not h.opciones.is_empty() and j.planta is Encuentro, que)

func _corre() -> void:
	var m: Menu = j.menu
	DirAccess.remove_absolute("user://partida.json")
	DirAccess.remove_absolute("user://historia.json")
	await espera(20)
	bien(m.abierto and m.tapado, "arranca en la pantalla negra")
	var antes := root.size
	for t: Vector2i in [Vector2i(2620, 1075), Vector2i(2620, 1280), Vector2i(2700, 1100), Vector2i(2620, 1280)]: # el celu, con la barra del navegador y sin ella
		root.size = t
		await espera(3)
		bien(absf(j.ancho - 216.0 * t.x / t.y) < 1.0 and root.content_scale_size.x == int(j.ancho) and root.get_final_transform().origin.length() < 6.0, "llena la pantalla en %d x %d" % [t.x, t.y])
	root.size = antes
	await espera(3)
	await _tecla(KEY_SPACE)
	await espera(60)
	bien(not m.tapado and j.portada.visible, "el primer toque muestra la torre")
	bien(m.items().size() == 2, "sin nada guardado no hay CONTINUAR")
	await _tecla(KEY_DOWN)
	await _tecla(KEY_ENTER)
	bien(m.items().size() == 9 and m.items()[2][0] == "???", "CAPÍTULOS abre la lista, con un ??? entre el 2 y el 3")
	for i in 4:
		await _tecla(KEY_DOWN)
	await espera(400)
	bien(j.portada._en == "hall", "la cámara queda en el hall")
	await _tecla(KEY_DOWN)
	await espera(400)
	bien(j.portada._en == "cancha" and j.planta is Campamento, "la del 5, en el campamento")
	await _tecla(KEY_DOWN)
	await espera(400)
	bien(j.portada._en == "iglesia" and j.planta is Centro, "la del 6, frente a la basílica")
	await _tecla(KEY_DOWN)
	await espera(400)
	bien(j.portada._en == "esquina" and j.planta is Encuentro, "y la del 7, en San Martín (el último elegido)")
	await _tecla(KEY_ESCAPE)
	await espera(150)
	bien(j.portada._en == "torre" and m.items().size() == 2, "Esc vuelve a la torre")
	await _tecla(KEY_UP)
	await _tecla(KEY_ENTER)
	await espera(120)
	bien(m.abierto, "NUEVA PARTIDA viaja")
	await _titulo(1, "y empieza el Cap. 1")
	bien(not m.abierto and j.planta is Valle and j.josefa == j.tomero, "con el Tomero en la finca")
	bien(h.hablando(), "y habla")
	h._dialogo = []
	await espera(120)
	(j.planta as Valle).ente.modo = "muerto"
	j.partida.cartuchos = 9
	j.partida.mapa = true
	j.fin_del_capitulo(1)
	await _titulo(2, "del Cap. 1 pasa al 2")
	bien(j.partida.cartuchos == 9 and j.partida.mapa, "con lo que traía")
	h._dialogo = []
	j.fin_del_capitulo(2)
	await _titulo(3, "del 2 pasa al 3")
	bien(j.josefa == j.ella and j.pieza.cual == "josefa" and not j.partida.linterna and h.hablando(), "Josefa en su pieza")
	h._dialogo = []
	j.partida.de_dic({"linterna": true, "pistola": true, "balas": 7, "vida": 1.0, "apagado": true, "etapa": "muerto", "puerta_b": true, "puerta_a": true})
	j.pieza.cual = ""
	j._llega_por_la_escalera(6, 7)
	await espera(30)
	h._dialogo = []
	j.partida.balas = 2
	j.abrir_portada()
	await espera(30)
	bien(m.abierto and m.items().size() == 3 and m.puede_continuar == "CAPÍTULO 3 · PISO 6", "queda guardado: " + m.puede_continuar)
	await _tecla(KEY_ENTER)
	await espera(120)
	bien(not m.abierto and j.planta.numero == 6 and j.partida.balas == 7 and j.partida.vida == 3.0, "CONTINUAR vuelve al 6 con lo que tenía")
	j.abrir_portada()
	await espera(30)
	await _tecla(KEY_4)
	await espera(30)
	await _tecla(KEY_SPACE) # corta el viaje
	await _titulo(4, "el Cap. 4 desde la lista, salteando el viaje")
	bien(j.planta.numero == 5 and j.partida.balas == 12, "en el 5")
	h._dialogo = []
	j.fin_del_capitulo(4)
	await _titulo(5, "del 4 pasa al 5")
	bien(j.planta is Campamento and j.josefa == j.tomero and j.partida.escopeta and not j.partida.fal, "con el Tomero en el campamento")
	h._dialogo = []
	j.fin_del_capitulo(5)
	await _titulo(6, "del 5 pasa al 6")
	bien(j.planta is Centro and j.josefa == j.ella and j.espe == j.nena and j.partida.pistola and j.partida.balas >= j.ajustes.cap6_minimas, "con Josefa y Espe en el Centro")
	h._dialogo = []
	j.fin_del_capitulo(6)
	await _hasta_elegir("del 6 pasa al 7, y pregunta con quién")
	h._elige(1)
	await _titulo(7, "empieza el 7")
	bien(j.planta is Encuentro and j.josefa == j.ella and j.espe == j.nena and j.partida.con_quien == "josefa", "con Josefa en San Martín")
	h._dialogo = []
	j.abrir_portada()
	await espera(30)
	bien(m.puede_continuar.begins_with("CAPÍTULO 7 · "), "queda guardado: " + m.puede_continuar)
	await _tecla(KEY_ENTER)
	await espera(120)
	bien(not m.abierto and j.planta is Encuentro and j.josefa == j.ella, "CONTINUAR en el Cap. 7 sigue con Josefa")
	h._dialogo = []
	j.fin_del_capitulo(7)
	await espera(120)
	bien(m.abierto and not m.tapado and m.items().size() == 2, "al terminar vuelve a la portada, sin partida guardada")
	await _tecla(KEY_2)
	await _titulo(2, "el Cap. 2 desde la lista")
	bien(j.partida.cartuchos == j.ajustes.cap2_cartuchos and absf(j.josefa.px - j.ajustes.ente_x + 40.0) < 30.0, "con lo de siempre")
	h._dialogo = []
	j.abrir_portada()
	await espera(30)
	await _tecla(KEY_ENTER)
	await _titulo(2, "CONTINUAR en el Cap. 2")
	h._dialogo = []
	j.abrir_portada()
	await espera(30)
	await _tecla(KEY_5)
	await _titulo(5, "el Cap. 5 desde la lista")
	h._dialogo = []
	j.abrir_portada()
	await espera(30)
	bien(m.puede_continuar == "CAPÍTULO 5 · CAMPAMENTO", "queda guardado: " + m.puede_continuar)
	await _tecla(KEY_6)
	await _titulo(6, "el Cap. 6 desde la lista")
	h._dialogo = []
	j.abrir_portada()
	await espera(30)
	bien(m.puede_continuar.begins_with("CAPÍTULO 6 · "), "queda guardado: " + m.puede_continuar)
	await _tecla(KEY_3)
	await _titulo(3, "el Cap. 3 desde la lista")
	h._dialogo = []
	await espera(60)
	bien(j.partida.cartuchos == 0 and j.josefa.viva(), "de cero")
	DirAccess.remove_absolute("user://partida.json")
	DirAccess.remove_absolute("user://historia.json")
	_fin()
