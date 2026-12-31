extends "res://herramientas/jugar.gd"
## Que Tunuyán isométrico (iso/) esté bien conectado con el resto: lo que Tomero trae, lo que se guarda, seguir desde ahí y volver a la historia.
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_iso.gd -- entra | viejas | menu
## El nivel en sí lo juega iso/herramientas/probar.gd.

func _capitulo() -> int:
	return Tunuyan.CAPITULO

func _de_costado() -> bool:
	return false

func _corre() -> void:
	await espera(20)
	match OS.get_cmdline_user_args()[0]:
		"entra": await _entra()
		"viejas": await _viejas()
		"menu": await _menu()
	_fin()

func _abierta() -> void:
	for i in 200:
		if j.iso and j.iso.is_inside_tree() and j.process_mode == Node.PROCESS_MODE_DISABLED:
			break
		await espera(1)
	await espera(5)

## Como si se cerrara el juego y se volviera a abrir con CONTINUAR.
func _de_nuevo() -> void:
	j.iso.free()
	j.iso = null
	j._duerme(false)
	j.abrir_portada()
	await espera(10)
	bien("TUNUYÁN" in h.menu.puede_continuar, "la portada ofrece continuar: " + h.menu.puede_continuar)
	j._eligio("continuar", 0)
	await espera(60)
	await _abierta()

func _entra() -> void:
	var estira := root.content_scale_mode
	j._borra_guardada()
	j._anota({"cartuchos": 9, "botiquines": 2, "campera": true, "caballito": true, "destino": "S", "tunuyan": false})
	j._cierra_portada()
	j._tunuyan()
	await _abierta()
	var i: Node = j.iso
	bien(i != null and i.historia.va == -1, "llega en la avioneta")
	bien(i.tomero.cartuchos + i.tomero.cargada == 9 and i.botiquines == 2 and i.tomero.vida == 6, "baja con lo que traía: %s" % i.lleva())
	bien(i.caballito, "se acuerda del caballito del nene")
	bien(not h.visible and j.vp_mundo.render_target_update_mode == SubViewport.UPDATE_DISABLED, "lo demás duerme")
	bien(root.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED, "dibuja a la medida de la pantalla")
	for k in 1500:
		if i.historia.va == 0:
			break
		await espera(1)
	await espera(10)
	var d := j._guardada()
	bien(i.historia.va == 0 and int(d.get("capitulo", 0)) == Tunuyan.CAPITULO and d.partida.visto.has("tuIso"), "baja y queda guardado: " + str(d.get("nombre", "")))
	print("— pausa, música y botiquín —")
	for k in 400:
		if i.hud.hablando():
			break
		await espera(1)
	bien(i.hud.quien() == "TOMERO" and i.hud._cap_t >= 5.3, "habla cuando termina el título")
	i.hud._dice = []
	j.puente.pausa.emit()
	await espera(3)
	bien(i.pausado and AudioServer.is_bus_mute(0) and not h._pausa, "el botón de pausa frena esta escena")
	i.toco(Vector2(200, 200))
	bien(not i.pausado and not AudioServer.is_bus_mute(0), "y con un toque sigue")
	j.puente.musica.emit(false)
	bien(i.son._musica.volume_linear == 0.0, "el botón de la música la calla")
	j.puente.musica.emit(true)
	bien(i.son._musica.volume_linear > 0.0, "y la devuelve")
	i.tomero.vida = 2
	i.boton("cura")
	await espera(120)
	bien(i.tomero.vida == 5 and i.botiquines == 1, "un botiquín cura tres")
	print("— pierde antes de llegar a ningún lado —")
	i.tomero.vida = 0
	i.perdio()
	await espera(420)
	bien(i.historia.va == 0 and i.tomero.vida == 6, "vuelve al campo, sin aterrizar de nuevo")
	i._hechos.tuManso = true
	i.tomero.cartuchos += 6
	i._muertos[3] = true
	i._guarda.pos = Vector2(60.5, 4.5)
	await espera(5)
	await _de_nuevo()
	i = j.iso
	bien(i.historia.va == 0 and i._hechos.has("tuManso") and i._muertos.has(3) and i.tomero.pos.distance_to(Vector2(60.5, 4.5)) < 1.0, "sigue en el campo, donde estaba")
	bien(i.tomero.cartuchos + i.tomero.cargada == 15 and i.botiquines == 1, "con lo suyo: %s" % i.lleva())
	print("— la casa —")
	i.historia.empieza_la_tarde()
	await espera(150)
	bien(i.hud.quien() == "NENE" and i.historia.nene.hace == "caballito", "el nene pregunta por el caballito")
	i.hud._dice = []
	i.historia.h = {"tapas": [1, 2, 0], "lena": 1, "agua": 0, "comida": 2}
	i.historia.tarde = 40.0
	i.historia.guarda()
	await _de_nuevo()
	i = j.iso
	bien(i.historia.va == 10 and i.historia.h.tapas == [1, 2, 0] and i.historia.h.comida == 2 and i.historia.tarde > 39.0, "sigue en la tarde, con lo juntado: %s" % i.historia.h)
	bien("LA CASA" in j._guardada().nombre, j._guardada().nombre)
	print("— el despegue —")
	i.historia.acomoda(15)
	i.tomero.vida = 4
	i.historia.despega()
	for k in 2400:
		if j.iso != i:
			break
		await espera(1)
	bien(j.iso != i, "despega y se cierra")
	await espera(60)
	var hi := j.historia()
	bien(hi.tunuyan and hi.destino == "S" and int(hi.cartuchos) == 15 and int(hi.botiquines) == 1 and int(hi.vida) == 4, "la historia se lleva: %s cartuchos, %s botiquines, %s corazones" % [hi.cartuchos, hi.botiquines, hi.vida])
	await _abierta()
	bien(j.iso_cap == 3 and j.iso.scene_file_path.contains("iso_edificio") and int(j._guardada().capitulo) == 3, "sigue el Cap. 3, en el edificio")
	bien(j.iso.hud._cap == ["CAPÍTULO 3", ["MIEDO A LA", "OSCURIDAD"]], "sale el título del Cap. 3")
	j.iso.free()
	j.iso = null
	j._duerme(false)
	bien(h.visible and j.vp_mundo.render_target_update_mode == SubViewport.UPDATE_ALWAYS and root.content_scale_mode == estira and Input.emulate_touch_from_mouse, "al cerrarla, todo como estaba")

## Partidas guardadas en el Tunuyán de costado.
func _viejas() -> void:
	for q: Array in [[27, 0, -1], [27, 1, -1], [27, 20, 15], [28, 10, 10], [28, 12, 12], [28, 13, 13]]:
		j.partida.de_cero()
		j.partida.de_dic({"vida": 3.0, "vidas": 3, "escopeta": true, "cartuchos": 11, "botiquines": 0, "c8": q[1]})
		j._cierra_portada()
		var d: Dictionary = j._como_va(Tunuyan.CAPITULO, q[0], q[0])
		d.capitulo = 8 # así quedaba cuando los capítulos eran siete
		j._escribe(j.ARCHIVO, d)
		j._retoma(j._guardada())
		await _abierta()
		await espera(20)
		var i: Node = j.iso
		bien(i.historia.va == q[2] and i.tomero.cartuchos + i.tomero.cargada == 11, "piso %d, momento %d: sigue en %d con %s" % [q[0], q[1], i.historia.va, i.lleva()])
		i.free()
		j.iso = null
		j._duerme(false)
		j.abrir_portada()
		await espera(10)

func _menu() -> void:
	j._anota({"tunuyan_visto": true, "cartuchos": 7})
	j.abrir_portada()
	await espera(20)
	j._eligio("capitulo", Tunuyan.CAPITULO)
	for k in 1500:
		if j.iso and j.iso.is_inside_tree():
			break
		await espera(1)
	await _abierta()
	bien(j.iso != null and j.iso.historia.va == -1, "desde CAPÍTULOS también se llega")
