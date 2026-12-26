class_name Mochila
extends Control
## La bandolera de Josefa (linterna, pistola, pilas, botiquín y llaves) o la mochila del Tomero (escopeta, mapa, botiquín, campera y bidón). Mientras está abierta el juego espera.

var hud: Hud
var partida: Partida
var ajustes: Ajustes
var sonido: Sonido
var abierta := false
var _i := 0

func abrir() -> void:
	abierta = true
	_i = 0
	sonido.toca("elige")
	queue_redraw()

func cerrar() -> void:
	abierta = false
	queue_redraw()

func cosas() -> Array:
	var p := partida
	var l := []
	if hud.quien == "TOMERO":
		if p.escopeta: l.append(["recortada" if p.recortada else "escopeta", "Escopeta recortada" if p.recortada else "Escopeta del abuelo", "%d cartuchos" % p.cartuchos])
		if p.mapa: l.append(["mapa", "Mapa del Valle de Uco", "ver"])
		if p.botiquines > 0: l.append(["botiquin", "Botiquín", "×%d · usar" % p.botiquines])
		if p.campera: l.append(["campera", "Campera de cuero", "puesta · -%d %%" % roundi(ajustes.campera * 100.0)])
		if p.barreta: l.append(["barreta", "Barreta", ""])
		if p.bidon: l.append(["bidon", "Bidón de nafta", "20 L"])
		return l
	if p.linterna: l.append(["linterna", "Linterna", "%d %%" % _carga()])
	if p.pistola: l.append(["pistola", "Pistola 9 mm", "%d balas" % p.balas])
	if p.revolver: l.append(["revolver", "Revólver .38", "%d balas" % p.balas38])
	if p.barreta: l.append(["barreta", "Barreta de Hernán", ""])
	if p.pilas > 0: l.append(["pilas", "Pilas", "×%d · usar" % p.pilas])
	if p.botiquines > 0: l.append(["botiquin", "Botiquín", "×%d · usar" % p.botiquines])
	if p.llaves: l.append(["llaves", "Llaves del 7 B", ""])
	if p.llaves_servicio: l.append(["llaves", "Llaves de servicio", ""])
	return l

func _carga() -> int:
	return roundi(partida.bateria / ajustes.bateria * 100.0)

func _caja() -> Rect2:
	return Rect2(roundf(size.x / 2.0 - 105), 28, 210, 30 + maxi(1, cosas().size()) * 22)

func toque(p: Vector2) -> void:
	var c := _caja()
	var i := int((p.y - c.position.y - 22.0) / 22.0)
	if not c.has_point(p):
		cerrar()
	elif p.y > c.position.y + 22.0 and i < cosas().size():
		_i = i
		usar()

func mover(d: int) -> void:
	_i = posmod(_i + d, maxi(1, cosas().size()))
	sonido.toca("elige")
	queue_redraw()

func usar() -> void:
	var l := cosas()
	if _i >= l.size():
		return
	var p := partida
	var dice := ""
	match l[_i][0]:
		"escopeta":
			hud.decir("escopetaVer")
			return
		"recortada":
			hud.decir("c5RecortadaVer")
			return
		"campera":
			hud.decir("camperaVer")
			return
		"bidon":
			hud.decir("bidonVer")
			return
		"mapa":
			sonido.toca("papel")
			hud.mapa = true
			return
		"linterna": dice = "La linterna de Potrerillos. Pila al %d %%." % _carga()
		"pistola": dice = "La pistola de Ramírez. Me quedan %d balas." % p.balas
		"barreta": dice = "La barreta de la ferretería. No hace ruido." if hud.quien == "TOMERO" else "La barreta de Hernán. Pesa lo justo."
		"revolver": dice = "El revólver del taller. Me quedan %d balas." % p.balas38
		"llaves": dice = "Las llaves de servicio del edificio." if l[_i][1] != "Llaves del 7 B" else "Las llaves de mi departamento."
		"pilas":
			if p.bateria > ajustes.bateria * 0.8:
				dice = "La linterna todavía anda bien. Las guardo."
			else:
				p.pilas -= 1
				p.bateria = ajustes.bateria
				sonido.toca("clic")
				dice = "Pilas nuevas. Ahora sí se ve."
		"botiquin":
			if p.vida >= ajustes.vida:
				dice = ("Estoy entero." if hud.quien == "TOMERO" else "Estoy entera.") + " Lo guardo para cuando haga falta."
			else:
				p.botiquines -= 1
				p.vida = minf(ajustes.vida, p.vida + ajustes.botiquin_cura)
				sonido.toca("agarra")
				dice = "Me vendo como puedo. Mucho mejor."
	_i = mini(_i, maxi(0, cosas().size() - 1))
	hud.decir_texto(dice)
	queue_redraw()

func _draw() -> void:
	if not abierta:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
	var c := _caja()
	hud.ventana(self, c)
	hud.texto(self, "MOCHILA" if hud.quien == "TOMERO" else "BANDOLERA", c.position.x + 8, c.position.y + 5, Color8(255, 224, 138))
	var s := "tocá afuera para cerrar" if hud.tactil else "I para cerrar"
	hud.texto(self, s, c.end.x - 8 - hud.mide(s), c.position.y + 5, Color8(127, 147, 168))
	var l := cosas()
	if l.is_empty():
		hud.texto(self, "Vacía.", c.position.x + 12, c.position.y + 28, Color8(184, 196, 208))
	for i in l.size():
		var r := Rect2(c.position.x + 6, c.position.y + 22 + i * 22, c.size.x - 12, 20)
		draw_rect(r, Color(0.31, 0.39, 0.59, 0.45) if i == _i and not hud.tactil else Color(0.12, 0.16, 0.24, 0.6))
		_icono(l[i][0], r.position + Vector2(5, 3))
		hud.texto(self, l[i][1], r.position.x + 32, r.position.y + 5, Color8(232, 238, 248))
		hud.texto(self, l[i][2], r.end.x - 6 - hud.mide(l[i][2]), r.position.y + 5, Color8(255, 216, 144))

func _icono(que: String, o: Vector2) -> void:
	var f: Array = {
		"escopeta": [[0, 6, 7, 3, "6b4426"], [7, 5, 5, 3, "4a4650"], [12, 5, 10, 2, "262326"], [12, 5, 10, 1, "8a8890"]],
		"recortada": [[3, 7, 5, 4, "6b4426"], [7, 5, 5, 3, "4a4650"], [12, 5, 4, 3, "262326"], [12, 5, 4, 1, "8a8890"], [9, 8, 5, 1, "6b4426"]],
		"mapa": [[3, 1, 16, 12, "cebe8e"], [5, 6, 12, 1, "5a82aa"], [5, 3, 2, 1, "be2828"], [8, 5, 2, 1, "be2828"], [11, 3, 2, 1, "be2828"], [14, 5, 2, 1, "be2828"]],
		"campera": [[6, 2, 10, 11, "3e2c26"], [3, 3, 3, 9, "3e2c26"], [16, 3, 3, 9, "3e2c26"], [8, 1, 6, 3, "967a64"], [11, 4, 1, 9, "a8a090"]],
		"bidon": [[6, 3, 10, 11, "466440"], [8, 1, 5, 2, "2c4026"], [13, 1, 2, 2, "8a8e80"], [6, 12, 10, 2, "2c4026"], [10, 5, 2, 6, "2c4026"]],
		"linterna": [[3, 5, 12, 4, "4a4650"], [15, 4, 3, 6, "6a6670"], [18, 5, 1, 4, "ffe9a8"]],
		"pistola": [[4, 4, 14, 3, "26232a"], [6, 7, 4, 5, "26232a"], [4, 4, 14, 1, "6a6670"]],
		"revolver": [[4, 4, 14, 3, "4a4a54"], [7, 6, 5, 3, "3a3a44"], [4, 7, 4, 6, "6a4428"], [6, 4, 12, 1, "8a8a96"]],
		"barreta": [[2, 9, 17, 2, "8a3a30"], [18, 6, 2, 4, "8a3a30"], [2, 9, 17, 1, "b8584a"]],
		"pilas": [[5, 3, 5, 9, "2a2a30"], [5, 3, 5, 2, "c8a040"], [11, 3, 5, 9, "2a2a30"], [11, 3, 5, 2, "c8a040"], [7, 2, 1, 1, "a0a0a8"], [13, 2, 1, 1, "a0a0a8"]],
		"botiquin": [[4, 2, 14, 11, "ceced0"], [10, 4, 3, 7, "be2828"], [8, 6, 7, 3, "be2828"]],
		"llaves": [[5, 4, 4, 4, "d8b850"], [9, 5, 8, 2, "d8b850"], [14, 7, 1, 2, "d8b850"], [16, 7, 1, 2, "d8b850"]]}[que]
	for q: Array in f:
		draw_rect(Rect2(o.x + q[0], o.y + q[1], q[2], q[3]), Color(q[4] as String))
