extends "res://herramientas/jugar.gd"
## Que los capítulos en vista isométrica estén bien unidos: los títulos y el orden, lo que pasa de uno a otro, seguir una partida y volver a las camas.
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_todo.gd -- historia | sur | seguir1 | seguir3 | seguir5 | seguir6 | viejas3 | viejas5 | viejas6 | camas | costado
## Cada capítulo por dentro lo juega el probar.gd de su carpeta (iso_valle/, iso_edificio/, iso_cap5/, iso_cap6/).

func _capitulo() -> int:
	return 1

func _de_costado() -> bool:
	return "costado" in OS.get_cmdline_user_args()

func _corre() -> void:
	await espera(20)
	j._borra_guardada()
	if j.historia().size() > 0:
		DirAccess.remove_absolute(Juego.HISTORIA)
	var a := OS.get_cmdline_user_args()[0]
	match a.rstrip("1356"):
		"historia": await _historia()
		"sur": await _sur()
		"seguir": await _seguir(int(a.right(1)))
		"viejas": await _viejas(int(a.right(1)))
		"camas": await _camas()
		"costado": await _lo_de_costado()
	_fin()

## Espera que esté abierta la escena de ese capítulo.
func _abierta(n: int) -> Node:
	for i in 900:
		if j.iso and j.iso.is_inside_tree() and j.iso_cap == n and j.process_mode == Node.PROCESS_MODE_DISABLED:
			break
		await espera(1)
	await espera(5)
	bien(j.iso != null and j.iso_cap == n and j.iso.scene_file_path == "res://%s/juego.tscn" % Juego.ISO[n], "se abre la escena del Cap. %d" % n)
	return j.iso

## El título, con las palabras del menú.
func _con_titulo(n: int) -> void:
	for i in 600:
		if j.iso.hud._cap[0] == "CAPÍTULO %d" % n:
			break
		await espera(1)
	bien(j.iso.hud._cap[0] == "CAPÍTULO %d" % n and " ".join(j.iso.hud._cap[1]) == Menu.CAPITULOS[n - 1], "sale el título: %s" % [j.iso.hud._cap])

func _lo_guardado(n: int, donde := "") -> void:
	await espera(5)
	var d := j._guardada()
	bien(int(d.get("capitulo", 0)) == n and d.has("iso") and d.nombre == "CAPÍTULO %d" % n + (" · " + donde if donde else ""), "queda guardado: %s" % d.get("nombre", ""))

func _cierra() -> void:
	j.iso.free()
	j.iso = null
	j._duerme(false)

## Como si se cerrara el juego y se volviera a abrir con CONTINUAR.
func _de_nuevo(n: int) -> Node:
	_cierra()
	j.abrir_portada()
	await espera(10)
	bien(h.menu.puede_continuar.begins_with("CAPÍTULO %d" % n), "la portada ofrece: " + h.menu.puede_continuar)
	j._eligio("continuar", 0)
	return await _abierta(n)

func _termina() -> void:
	j.iso._muerto = 0.0
	j.iso.fin()
	var i := j.iso
	for k in 400:
		if j.iso != i:
			break
		await espera(1)

func _del_uno_al_dos(con_mapa: bool) -> Node:
	h.menu.tapado = false
	j._eligio("nueva", 1)
	for k in 2400:
		if j.iso:
			break
		await espera(1)
	var i := await _abierta(1)
	await _con_titulo(1)
	await _lo_guardado(1)
	i.tiene.escopeta = true
	i.tiene.mochila = true
	if con_mapa:
		i.historia.tomado.mapa = true
	i.tomero.cartuchos = 9
	i.historia.termino_el_uno()
	await _con_titulo(2)
	await _lo_guardado(2)
	bien(j.iso == i and j.con_mapa() == con_mapa and i.historia.va == 2, "sigue en el mismo lugar, sin corte, %s el mapa" % ("con" if con_mapa else "sin"))
	return i

func _historia() -> void:
	var i := await _del_uno_al_dos(false)
	i.historia.aterrizo("N")
	i = await _abierta(3)
	bien(j.historia().destino == "N" and int(j.historia().cartuchos) >= 8, "voló a la Ciudad: %s" % j.historia())
	await _con_titulo(3)
	await _lo_guardado(3, "PISO 7")
	bien(not i.hud.hablando(), "Josefa no habla arriba del título")
	for k in 700:
		if i.hud.hablando():
			break
		await espera(1)
	bien(i.hud.hablando() and i.hud._cap_t > 5.0, "habla cuando termina")
	i._guarda = i.historia.desde(7)
	i._guarda.erase("dichos")
	i._guarda.dichos = i.historia.desde(6).dichos
	i._guarda.balas = 17
	i._empieza()
	await _con_titulo(4)
	i.historia._guardar()
	await _lo_guardado(4, "PISO 5")
	i.historia.tiene.rubia = true
	i.josefa.revolver = true
	i.josefa.balas38 = 7
	await _termina()
	i = await _abierta(5)
	var hi := j.historia()
	bien(hi.rubia and int(hi.balas38) >= 7 and int(hi.balas) == 30 and hi.barreta, "del edificio se lleva: %s" % hi)
	await _con_titulo(5)
	await _lo_guardado(5, "CAMPAMENTO")
	for k in 900:
		if i.hud.hablando():
			break
		await espera(1)
	bien(i.hud._dice == i.dialogos.c5Llega.slice(-i.hud._dice.size()), "dice lo de llegar volando: %s" % [i.hud._dice[0].text])
	i.empieza_en(5)
	i._hechos.nombre = "Moro"
	i._hechos.confianza = 0.8
	i.tomero.balas = 19
	await _termina()
	i = await _abierta(6)
	hi = j.historia()
	bien(hi.perro == "Moro" and is_equal_approx(hi.confianza, 0.8) and int(hi.balasFal) == 19 and int(hi.cartuchos5) > 0, "del 5 queda: %s" % hi)
	await _con_titulo(6)
	await _lo_guardado(6, "EL CENTRO")
	bien(i.con_rubia and i.historia.rubia.visible and i.josefa.cargada + i.josefa.balas == 24 and i.josefa.tambor + i.josefa.balas38 >= 12, "con lo del 4, y la vecina que salvó: %s" % i.lleva())
	i.empieza_en(13)
	i.josefa.balas38 = 21
	i.josefa.tambor = 5
	await _termina()
	for k in 600:
		if not h.opciones.is_empty():
			break
		await espera(1)
	bien(j.iso == null and j.planta is Encuentro and h.opciones.size() == 2 and h.visible, "sale de la iglesia y sigue el 7, de costado: pregunta con quién")
	bien(int(j.historia().balas386) == 26, "con las balas del revólver")
	h._elige(1)
	for k in 500:
		if h.capitulo_t >= 0.0:
			break
		await espera(1)
	bien(h._capitulo[0] == 7 and j.partida.con_quien == "josefa" and j.partida.balas38 == 26 and j.partida.nombre_perro == "Moro", "empieza EL ENCUENTRO: %s" % [h._capitulo])
	bien(root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS and Input.emulate_touch_from_mouse, "con la pantalla y los toques de siempre")

func _sur() -> void:
	var i := await _del_uno_al_dos(true)
	i.historia.aterrizo("S")
	i = await _abierta(8)
	bien(j.historia().destino == "S" and i.historia.va == -1, "con el mapa voló al sur: Tunuyán")
	await _termina_tunuyan()
	i = await _abierta(3)
	await _con_titulo(3)
	bien(j.historia().tunuyan, "y vuelve al 3")
	_cierra()
	j._sigue(4)
	i = await _abierta(5)
	bien(i.trae.llega == "tuPromesa", "en el campamento se acuerda de Tunuyán")
	for k in 900:
		if i.hud.hablando():
			break
		await espera(1)
	bien(i.hud.hablando(), "y lo dice: %s" % [i.hud._dice[0].text if i.hud.hablando() else ""])

func _termina_tunuyan() -> void:
	j.iso.historia.acomoda(15)
	j.iso.historia.despega()
	var i := j.iso
	for k in 2400:
		if j.iso != i:
			break
		await espera(1)

## Guarda en cada punto de partida, cierra y sigue: el mismo lugar, el mismo momento y lo mismo encima.
func _seguir(n: int) -> void:
	var puntos: Dictionary = {1: [0, 1, 2], 3: [1, 3, 4, 5, 6, 7, 8, 9, 10, 11], 5: [30, 31, 40, 6, 0, 1, 2, 3, 5, 10, 11, 12, 13], 6: [0, 10, 11, 12, 13, 20, 21, 22, 23, 24]}
	j._abre_iso(n)
	var i := await _abierta(n)
	for k: int in puntos[n]:
		i.empieza_en(k)
		if n > 1:
			i._por_guardar = true
		await espera(30)
		var antes := _foto(i)
		var m := j.iso_cap
		i = await _de_nuevo(m)
		await espera(20)
		var ahora := _foto(i)
		bien(antes == ahora, "punto %d: sigue igual %s" % [k, ahora if antes == ahora else [antes, ahora]])
		bien(i.hud._cap_t > 5.0 or k == 7 and n == 3, "sin repetir el título")

func _foto(i: Node) -> Dictionary:
	var g: Dictionary = i._guarda.duplicate(true)
	var d := {"pos": Vector2(g.pos).snapped(Vector2.ONE * 0.1), "va": g.get("va", g.get("paso"))}
	for k: String in ["parte", "hechos", "muertos", "tiene", "dichos", "cartuchos", "balas", "balas38", "lleva", "pilas"]:
		if g.has(k):
			d[k] = g[k]
	return d

## Partidas guardadas cuando se jugaba de costado: [lugar, de dónde venía, lo que tenía, adónde tiene que ir].
func _viejas(n: int) -> void:
	var l: Array = {
		3: [[3, 7, 7, {}, "pieza"], [3, 6, 7, {"piso6": true, "linterna": true, "pistola": true, "balas": 22}, "seis"], [3, 7, 6, {"piso6": true, "pistola": true, "balas": 5}, "seis"], [4, 5, 6, {"piso6": true, "balas": 9}, "cinco"], [4, 0, 5, {"espe": true, "hall": true, "hecho": {"rubiaSalvada": true}}, "cero"], [4, 1, 0, {"espe": true, "hall": true, "piso1": true, "revolver": true}, "cero"]],
		5: [[5, 20, 20, {"c5": 0, "cartuchos": 8}, 0], [5, 20, 20, {"c5": 8}, 8], [5, 23, 23, {"c5": 9}, 0], [5, 21, 21, {"c5": 10}, 0], [5, 21, 21, {"c5": 12, "perro": true, "nombre_perro": "Moro", "balas_fal": 60}, 2], [5, 21, 21, {"c5": 13, "perro": true, "nombre_perro": "Moro"}, 3], [5, 21, 21, {"c5": 30}, 30], [5, 22, 22, {"c5": 20}, 20], [5, 22, 22, {"c5": 22}, 21], [5, 21, 21, {"c5": 31}, 30]],
		6: [[6, 24, 24, {"c6": 0, "hecho": {"rubiaSalvada": false}}, 0], [6, 24, 24, {"c6": 2}, 11], [6, 25, 25, {"c6": 10}, 20], [6, 25, 25, {"c6": 13}, 23], [6, 25, 25, {"c6": 15}, 25], [6, 24, 24, {"c6": 20}, 13]]}[n]
	if n == 5: await _de_la_vuelta()
	for q: Array in l:
		j.partida.de_cero()
		j.partida.de_dic({"vida": 3.0, "vidas": 3}.merged(q[3], true))
		j._escribe(Juego.ARCHIVO, j._como_va(q[0], {20: Cap5.CAMPAMENTO, 21: Cap5.CALLE, 22: Cap5.HOSPITAL, 23: Cap5.VIAJE, 24: Cap6.CENTRO, 25: Cap6.BASILICA}.get(q[1], q[1]), {20: Cap5.CAMPAMENTO, 21: Cap5.CALLE, 22: Cap5.HOSPITAL, 23: Cap5.VIAJE, 24: Cap6.CENTRO, 25: Cap6.BASILICA}.get(q[2], q[2])))
		j._continua()
		var i := await _abierta(q[0])
		await espera(20)
		var va: Variant = i._guarda.get("va", i._guarda.get("paso"))
		bien(va == q[4], "%s %s: sigue en %s con %s" % [j._guardada().nombre, q[3], va, i.lleva()])
		if n == 5 and q[3].has("nombre_perro"):
			bien(i.lleva().nombre_perro == "Moro" and i.lleva().perro, "con su perro")
		if n == 6:
			bien(i.con_rubia == q[3].get("hecho", {}).get("rubiaSalvada", true), "la vecina está solo si la salvó")
		_cierra()
		j.abrir_portada()
		await espera(5)

## Una partida de cuando el Cap. 5 seguía hasta la casa de Clara: vuelve a la puerta del hospital, con lo que tenía.
func _de_la_vuelta() -> void:
	j._abre_iso(5)
	var i := await _abierta(5)
	for k: int in [7, 20, 21]:
		i.empieza_en(k)
		i._hechos.nombre = "Moro"
		if k == 7:
			i._hechos.c5ClaraAnda = true
		i.tomero.balas = 17
		i.guarda(30 if k == 7 else i.historia.va)
		await espera(10)
		i = await _de_nuevo(5)
		await espera(20)
		bien(i.parte == "calle" and i.historia.va == 30 and i.tomero.balas == 17 and i.lleva().nombre_perro == "Moro" and i.historia.despedida.paso == 0, "de la vuelta (%d), a la salida del hospital" % k)
	_cierra()
	j.abrir_portada()
	await espera(5)

func _camas() -> void:
	for q: Array in [[5, 31], [6, 21]]:
		var n: int = q[0]
		if FileAccess.file_exists(Juego.CAMAS[n][0]):
			DirAccess.remove_absolute(Juego.CAMAS[n][0])
		j._anota({"perro": "Marca %d" % n})
		j._abre_iso(n)
		var i := await _abierta(n)
		i.empieza_en(q[1])
		await espera(10)
		i.guarda(i.historia.va)
		if n == 5:
			i.guarda_en_la_cama()
		else:
			i.guarda_en_la_cama()
		_cierra()
		j._abre_iso(1)
		await _abierta(1)
		_cierra()
		j._anota({"perro": "otro"})
		j.abrir_portada()
		await espera(10)
		bien(h.menu.de_las_camas.any(func(c: Array) -> bool: return c[3] == n and c[1].begins_with("GUARDADA EL ")), "la portada ofrece volver: %s" % [h.menu.de_las_camas])
		j._eligio("cama", n)
		i = await _abierta(n)
		bien(i.parte == ("gambarte" if n == 5 else "basilica") and j.historia().perro == "Marca %d" % n, "vuelve a donde durmió, con la historia de entonces")
		_cierra()
		j.abrir_portada()
		await espera(10)
		DirAccess.remove_absolute(Juego.CAMAS[n][0])

## Con ?costado: todo como antes, y una partida guardada en la isométrica empieza el capítulo.
func _lo_de_costado() -> void:
	for n: int in [1, 2, 3, 4, 5, 6]:
		j.partida.de_cero()
		j._escribe(Juego.ARCHIVO, j._como_va_iso(n, {"capitulo": n, "va": n, "donde": "PRUEBA"}))
		j._retoma(j._guardada())
		await espera(60)
		bien(j.iso == null and h.visible and j.planta.numero in [[Valle.NUMERO], [Valle.NUMERO], [7], [5], [Cap5.CAMPAMENTO], [Cap6.CENTRO]][n - 1], "Cap. %d de costado: %s" % [n, j._guardada().nombre])
		j.abrir_portada()
		await espera(5)
