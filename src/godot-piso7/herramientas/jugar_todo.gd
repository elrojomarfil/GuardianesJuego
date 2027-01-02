extends "res://herramientas/jugar.gd"
## Que los capítulos en vista isométrica estén bien unidos: los títulos y el orden, lo que pasa de uno a otro, seguir una partida y volver a las camas.
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_todo.gd -- historia | sur | seguir1 | seguir3 | seguir5 | seguir6 | seguir7 ... seguir11 | viejas3 | viejas5 | viejas6 | viejas7 | camas | costado
## Cada capítulo por dentro lo juega el probar.gd de su carpeta (iso_valle/, iso_edificio/, iso_cap5/, iso_cap6/, iso_cap7/, iso_cap8/, iso_nave/, iso_sueno/, iso_nodriza/).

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
	match a.rstrip("0123456789"):
		"historia": await _historia()
		"sur": await _sur()
		"seguir": await _seguir(int(a.trim_prefix("seguir")))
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
	bien(j.iso != null and j.iso_cap == n and _es_de(n), "se abre la escena del Cap. %d" % n)
	return j.iso

## El título, con las palabras del menú.
func _con_titulo(n: int) -> void:
	for i in 600:
		if j.iso.hud and j.iso.hud._cap[0] == "CAPÍTULO %d" % n:
			break
		await espera(1)
	bien(j.iso.hud._cap[0] == "CAPÍTULO %d" % n and " ".join(j.iso.hud._cap[1]) == Menu.CAPITULOS[n - 1], "sale el título: %s" % [j.iso.hud._cap])
	bien(j.iso.hud._cap_t < 5.4, "y se ve")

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
	bien(i.historia.inicial.tapa() and i.hud._cap[0] == "", "empieza con la cinemática, sin el cartel")
	i.historia.inicial.toca()
	i.historia.inicial.toca()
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
	bien(not i.perro.visible, "sin el perro, que aparece en el 7")
	i.tomero.balas = 19
	await _termina()
	i = await _abierta(6)
	hi = j.historia()
	bien(hi.perro == "" and int(hi.balasFal) == 19 and int(hi.cartuchos5) > 0, "del 5 queda: %s" % hi)
	await _con_titulo(6)
	await _lo_guardado(6, "EL CENTRO")
	bien(i.con_rubia and i.historia.rubia.visible and i.josefa.cargada + i.josefa.balas == 24 and i.josefa.tambor + i.josefa.balas38 >= 12, "con lo del 4, y la vecina que salvó: %s" % i.lleva())
	i.empieza_en(13)
	i.josefa.balas38 = 21
	i.josefa.tambor = 5
	await _termina()
	i = await _abierta(7)
	bien(int(j.historia().balas386) == 26, "con las balas del revólver")
	await _con_titulo(7)
	await _lo_guardado(7, "EL CENTRO")
	bien(i.parte == "josefa" and i.j.josefa.tambor + i.j.josefa.balas38 == 26 and not i.j.josefa.pistola, "primero Josefa, con lo que le quedó: %s" % i.lleva())
	i.j.fin()
	for k in 1500:
		if i.parte == "tomero" and i._cartel == "":
			break
		await espera(1)
	bien(i.parte == "tomero" and i._cartel == "" and i.j.tomero.balas >= 19, "y un rato antes, Tomero: %s" % i.lleva())
	await _lo_guardado(7, "GARIBALDI")
	i.j._hechos.merge({"nombre": "Moro", "perro": true, "confianza": 0.5})
	i.j.tomero.cartuchos = 21
	i = await _pasa(i.j, 8)
	hi = j.historia()
	bien(hi.perro == "Moro" and int(hi.cartuchos5) > 20, "el perro sigue con su nombre: %s" % hi)
	await _con_titulo(8)
	await _lo_guardado(8, "DÍA 1")
	bien(i._hechos.nombre == "Moro" and i.perro.visible, "en la casa, con el perro")
	i = await _pasa(i, 9)
	await _con_titulo(9)
	await _lo_guardado(9, "LA SUBIDA")
	bien(i.controles.botones().all(func(b: Array) -> bool: return b[0] != "pixeles") and i.pixeles, "la nieve, con píxeles")
	i.termina()
	i = await _abierta(10)
	await _con_titulo(10)
	await _lo_guardado(10, "EL BLANCO")
	i = await _pasa(i, 11)
	await _con_titulo(11)
	await _lo_guardado(11, "LOS ESCUDOS")
	bien(not i.hud.hablando(), "no hablan arriba del título")
	for k in 500:
		if i.hud.hablando():
			break
		await espera(1)
	bien(i.hud.hablando() and i.hud._cap_t > 5.0, "hablan cuando termina")
	i._termina = true
	for k in 400:
		await espera(1)
		if i.final_t > 1.7:
			break
	i.toco()
	await espera(20)
	bien(j.iso == null and h.menu.abierto and h.visible and j._guardada().is_empty(), "termina la historia: vuelve la portada y no queda nada para continuar")
	bien(root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS and Input.emulate_touch_from_mouse, "con la pantalla y los toques de siempre")

## Termina lo que se está jugando (fin()) y espera el capítulo que sigue.
func _pasa(que: Node, a: int) -> Node:
	que.fin()
	return await _abierta(a)

func _sur() -> void:
	var i := await _del_uno_al_dos(true)
	i.historia.aterrizo("S")
	i = await _abierta(Tunuyan.CAPITULO)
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
	if n > 6:
		await _seguir_nuevo(n)
		return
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

## Lo mismo en los nuevos: el 7 son dos partes; el 9, el 10 y el 11 guardan desde qué punto.
func _seguir_nuevo(n: int) -> void:
	j._abre_iso(n)
	var i := await _abierta(n)
	if n == 7:
		for q: Array in [["josefa", 4], ["tomero", 0], ["tomero", 10], ["tomero", 20], ["tomero", 30]]:
			i._nombre = "Moro"
			i.abre(q[0], q[1])
			for k in 900:
				await espera(1)
				if i.j and i._cartel == "":
					break
			await espera(20)
			var antes := _foto(i.j)
			i = await _de_nuevo(7)
			await espera(20)
			bien(i.parte == q[0] and _foto(i.j) == antes, "%s: sigue igual %s" % [q, _foto(i.j) if _foto(i.j) == antes else [antes, _foto(i.j)]])
			bien(i.j.hud._cap_t > 5.0, "sin repetir el título")
		return
	for k: int in range(8 if n == 8 else i.DESDE.size() if n < 11 else 7):
		if n == 9:
			i._llego = -1
		if n == 10:
			i.va_a(k)
		else:
			i.empieza_en(k)
		if n == 8:
			i.guarda(i.historia.va)
		if n == 11 and k == 2:
			i.guarda.rotos = [1]
		await espera(30)
		var antes: Dictionary = _foto(i) if n == 8 else i.estado()
		i = await _de_nuevo(n)
		await espera(20)
		var ahora: Dictionary = _foto(i) if n == 8 else i.estado()
		bien(antes == ahora and (n == 8 or n == 9 or int(ahora.desde) == k), "punto %d: sigue igual %s" % [k, ahora if antes == ahora else [antes, ahora]])
		bien(i.hud._cap_t > 5.0 or n == 8 and k == 0, "sin repetir el título")

func _foto(i: Node) -> Dictionary:
	var g: Dictionary = i._guarda.duplicate(true)
	var d := {"pos": Vector2(g.pos).snapped(Vector2.ONE * 0.1), "va": g.get("va", g.get("paso"))}
	for k: String in ["parte", "hechos", "muertos", "tiene", "dichos", "cartuchos", "balas", "balas38", "lleva", "pilas"]:
		if g.has(k):
			d[k] = g[k]
	return d

## Partidas guardadas cuando se jugaba de costado: [lugar, de dónde venía, lo que tenía, adónde tiene que ir].
func _viejas(n: int) -> void:
	if n == 7: # el 7 de costado, y Tunuyán cuando era el 8
		for q: Array in [[7, Encuentro.NUMERO, 7, "CAPÍTULO 7 · SAN MARTÍN"], [8, Tunuyan.CASA, Tunuyan.CAPITULO, "TUNUYÁN · LA CASA"]]:
			j.partida.de_cero()
			j.partida.de_dic({"vida": 3.0, "c8": 11, "con_quien": "tomero"})
			j._escribe(Juego.ARCHIVO, j._como_va(q[2], q[1], q[1]).merged({"capitulo": q[0], "nombre": q[3]}, true))
			j._continua()
			var i := await _abierta(q[2])
			await espera(20)
			bien(i.parte == "josefa" if q[0] == 7 else i.historia.va == 12, "%s: sigue donde corresponde" % q[3])
			_cierra()
			j.abrir_portada()
			await espera(5)
		return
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
		if n == 5:
			bien(not i.lleva().perro and not i.perro.visible, "y sin el perro, aunque antes lo tuviera")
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
		i._hechos.merge({"nombre": "Moro", "perro": true}, true)
		if k == 7:
			i._hechos.c5ClaraAnda = true
		i.tomero.balas = 17
		i.guarda(30 if k == 7 else i.historia.va)
		await espera(10)
		i = await _de_nuevo(5)
		await espera(20)
		bien(i.parte == "calle" and i.historia.va == 30 and i.tomero.balas == 17 and not i.lleva().perro and i.historia.despedida.paso == 0, "de la vuelta (%d), a la salida del hospital" % k)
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

## Que la escena abierta sea la del capítulo: la suya, o la que le suma el inventario (que hereda de la suya).
func _es_de(n: int) -> bool:
	var s: Script = j.iso.get_script()
	while s:
		if s.resource_path.begins_with("res://%s/" % Juego.ISO[n]): return true
		s = s.get_base_script()
	return false
