extends "res://herramientas/jugar_cap5.gd"
## Juega la horda del edificio (scripts/asedio.gd) con toques simulados y mide cómo va:
##   godot --headless --path . --fixed-fps 60 -s herramientas/jugar_asedio.gd -- nada | pinias | piensa | tira | corre | invicto [semilla]
##   nada: no se defiende. pinias: pega sin parar. piensa: empuja al que se tira y pisa al caído. tira: con el fusil. corre: trata de irse. invicto: nunca pierde vida y los mata de a uno.

func _corre() -> void:
	await espera(20)
	var a := OS.get_cmdline_user_args()
	seed(int(a[1]) if a.size() > 1 else 1)
	await _una(a[0])
	_fin()

func _una(como: String) -> void:
	var p := j.partida
	await _desde(Cap5.CALLE, 31, FUSIL.merged({"perro": true, "nombre_perro": "Moro", "clara": true, "con_fal": como == "tira", "balas_fal": 14 if como in ["tira", "invicto"] else 6, "cartuchos": 6, "visto": {"c5Vecino": true, "c5Casa": true}}))
	var c := j.planta as Calle
	var s := c.asedio
	var t := j.tomero
	var t0 := reloj
	var baja := [6.0, 3]
	var linea := []
	var cayo := false
	while p.c5 == 31 and reloj - t0 < 60 * 130:
		await espera(1)
		baja = [minf(baja[0], p.vida), mini(baja[1], j.clara.vida)]
		cayo = cayo or not t.viva() or p.vidas < 3
		if (reloj - t0) % 300 == 0:
			linea.append("%d/%d(%d,C%d)" % [s.cerca().size(), s.quedan().size(), s.cerca().filter(func(z: Poseido) -> bool: return z.x < t.centro()).size(), roundi(j.clara.x - t.centro())])
		await _juega(como, c)
	palanca(Vector2.ZERO)
	dedo(1, h._accion_c(), false)
	var hay := s.quedan()
	var izq := hay.filter(func(z: Poseido) -> bool: return z.x < t.centro()).size()
	print("  cerca/hay (a la izquierda, dónde está Clara) cada 5 s: ", " ".join(linea))
	bien(p.c5 == 32 and not cayo, "%s: suenan a los %.0f s, con %d corazones y Clara %d; llegaron %d, quedan %d (%d y %d a los lados)" % [como, s.t, p.vida, j.clara.vida, s.llegaron, hay.size(), izq, hay.size() - izq])
	bien(s.cerca().size() >= 5 and (izq > 0 and izq < hay.size() or como == "invicto"), "y parecía todo perdido: %d encima" % s.cerca().size())
	var t1 := reloj
	var van := []
	var tocan := _veces("campana")
	while not h.hablando() and reloj - t1 < 60 * 45:
		await espera(1)
		cayo = cayo or not t.viva() or p.vidas < 3
		if _veces("campana") != tocan:
			tocan = _veces("campana")
			van.append(s.quedan().size())
		if como != "corre":
			await _juega(como, c)
	palanca(Vector2.ZERO)
	dedo(1, h._accion_c(), false)
	bien(not cayo and s.quedan().is_empty(), "se van con las campanadas (quedan %s), y a los %.0f s hablan" % [van, (reloj - t1) / 60.0])
	await oye("c5Campanas")
	for e: Poseido in c.enemigos:
		if e.vivo() and e.visible and (absf(e.x - t.centro()) < 200.0 or e.modo == "tiene" or e.se_va() and e.llama == INF):
			print("    . ", e.name, " ", e.modo, " ", roundi(e.x - t.centro()), " llama ", e.llama, " va ", e.se_va())
	print("    Tomero ", t.estado, ", a Clara: ", j.clara.quien.name + " " + j.clara.quien.modo if j.clara.quien else "nadie")
	bien(t.estado not in ["agarrada", "zafa"] and j.clara.quien == null, "nadie los tiene")
	palanca(Vector2(0.95, 0))
	await _hasta(func() -> bool: return c._fin >= 0.0, 1800)
	palanca(Vector2.ZERO)
	bien(c._fin >= 0.0 and not cayo, "y termina el capítulo (%d corazones)" % p.vida)

func _juega(como: String, c: Calle) -> void:
	var t := j.tomero
	if como == "nada" or h.hablando():
		return
	if h._dedo_accion >= 0 and reloj % 4 == 0:
		dedo(1, h._accion_c(), false)
	if como == "invicto":
		j.partida.vida = 6.0
		j.clara.vida = 3
		if reloj % 90 == 0 and not c.asedio.cerca().is_empty():
			c.asedio.cerca()[0].herir(20, Vector2(c.asedio.cerca()[0].x, Datos.PISO - 30.0), 1)
		return
	if t.estado == "agarrada":
		if h.forcejeo == "lados":
			palanca(Vector2(0.9 if reloj % 24 < 12 else -0.9, 0))
		elif reloj % 12 == 0:
			dedo(1, h._accion_c(), true)
		return
	if como == "corre":
		palanca(Vector2(0.95, 0))
		return
	if como == "piensa" and reloj % 9 == 0 and t.estado not in ["empuja", "pisa"]:
		for z in c.rodeo.todos:
			if z.modo == "ataca" and z.t > 0.1:
				palanca(Vector2(signf(z.x - t.centro()) * 0.5, 0))
				await espera(1)
				await toca(h._empuja_c())
				palanca(Vector2.ZERO)
				return
	if reloj % 14 != 0 or c.rodeo.todos.is_empty():
		return
	var l := c.rodeo.todos.filter(func(z: Poseido) -> bool: return z.modo != "caido" and z.hondo < 12.0)
	if l.is_empty():
		return
	var d: float = l[0].x - t.centro()
	if como != "tira" and h.puede != "PISAR":
		palanca(Vector2(signf(d) * (0.6 if absf(d) > 34.0 else 0.0), 0))
	else:
		palanca(Vector2(signf(d) * 0.3, 0))
	dedo(1, h._accion_c(), true)
