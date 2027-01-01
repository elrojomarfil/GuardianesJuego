class_name IsoECinco
extends RefCounted
## El piso 5, donde empieza el Cap. 4, con los lugares y los diálogos del juego publicado: el pasillo inundado, el 5 B de la pareja joven, el 5 A donde está escondida Espe, y el otro como Ramírez, que se escapa por el ducto.

const GENTE := [["gordo", Vector2(9.75, 8.2), Vector2(-1, 0), false], ["poseido", Vector2(10.0, 5.3), Vector2(-0.5, 1), false], ["esposa", Vector2(3.55, 7.42), Vector2(0.75, -0.65), true], ["marido", Vector2(3.95, 7.0), Vector2(-1, 0.05), true]]
const HACEN := {0: ["golpea", Vector2(9.0, 8.25)], 1: ["mira", Vector2(9.4, 6.8)]} ## el gordo golpea la puerta del 5 B, el otro mira el caño
const PLACARD := Vector2(14.98, 0.98)
const REJILLA := Vector2(9.1, 4.95)
const CANO := Vector3(9.24, 1.72, 6.78)
var j: Node
var h: IsoEHistoria
var gente: Array = []
var ramirez: IsoERamirez
var _asoma := 0.0 ## la punta de tentáculo que asoma del ascensor
var _llanto := 3.0
var _gota := 0.0
var _saluda := false

func arma(historia: IsoEHistoria) -> void:
	h = historia; j = h.j; var di := h._di; var L := h.L
	ramirez = IsoERamirez.new(); ramirez.j = j; ramirez.se_va = true; ramirez.cuarto = "pasillo5"; ramirez.toda = IsoEAjustes.R5_VIDA; j.vp.add_child(ramirez); ramirez.arma_(); ramirez.escapa.connect(_por_el_ducto)
	# el pasillo
	L.call("pasillo5", 9.95, 1.2, 1.85, .95, "ASCENSOR", func() -> void: j.son.toca("ascensor", .8); _asoma = 2.4; j.dice("c4Ascensor", false)); L.call("pasillo5", 9.1, 1.1, 5.8, .8, "MATAFUEGOS", di.call("c4Matafuegos")); L.call("pasillo5", 9.1, 1.5, 3.2, .9, "CARTELERA", _papel("c4Cartelera")); L.call("pasillo5", 9.2, 1.4, 6.8, .75, "CAÑO", di.call("c4Cano"))
	L.call("pasillo5", 12.0, 1.2, 5.45, .95, "5 A", _cinco_a, _cerrada("5a")); L.call("pasillo5", 9.0, 1.1, 8.25, .85, "5 B", _cinco_b, _cerrada("5b"))
	L.call("pasillo5", 11.3, 1.75, 1.85, .95, "BAJAR", _baja); h._lugares[-1]["otra"] = ["SUBIR", _sube]
	# el 5 B
	L.call("hall5", 4.2, 1.1, 3.52, .8, "PIEZA", func() -> void: j.son.toca("puerta-cerrada", .8); j.mundo.puertas.pieza5["tiembla"] = 1.0; j.dice("c5Pieza", false)); L.call("living5", 3.25, 1.6, 4.45, .8, "FOTO", di.call("c5Foto")); L.call("living5", 8.74, .7, 6.55, .95, "MUEBLE", _una("alfajor", "c5Alfajor", "c5MuebleVacio", func() -> void: _come(IsoEAjustes.ALFAJOR)))
	L.call("hall5", 4.5, 1.2, 2.95, .85, "PLACARD", _una("balas5", "c5Balas", "c5PlacardVacio", func() -> void: j.josefa.balas += IsoEAjustes.BALAS_5B; j.hud.ayuda("+%d BALAS 9 MM" % IsoEAjustes.BALAS_5B, 3.0))); L.call("hall5", 5.4, 1.1, 2.6, .8, "BAÑO", func() -> void: h.abre("bano5"), _cerrada("bano5")); L.call("bano5", 6.0, 1.2, .3, 1.3, "BOTIQUÍN", _una("botiquin5", "c5Botiquin", "c5BanoVacio", func() -> void: j.josefa.botiquin += 1)); L.call("living5", .1, 1.5, 7.1, 1.1, "VENTANA", di.call("c4Ventana5B"))
	# el 5 A
	L.call("living5a", 12.15, 1.2, 4.5, .85, "PILOTÍN", di.call("c4Pilotin")); L.call("living5a", 15.8, .2, 5.7, .95, "JUGUETES", di.call("c4Juguetes")); L.call("living5a", 14.4, .5, 8.1, 1.05, "MESITA", _una("pilas5", "c4Pilas", "c4MesitaVacia", func() -> void: j.josefa.pilas += 1)); L.call("cocina5a", 13.0, 1.5, .1, 1.05, "VENTANA", di.call("c4Ventana5A")); L.call("living5a", 17.7, .9, 7.3, 1.3, "MESA", di.call("c4Mesa"))
	L.call("cocina5a", 14.1, 1.1, 1.5, .9, "HELADERA", di.call("c4Heladera")); L.call("cocina5a", 13.7, 1.2, .3, .85, "ALACENA", _una("jugo", "c4Jugo", "c4AlacenaVacia", func() -> void: _come(1))); L.call("living5a", 19.62, 1.1, 3.6, .85, "BAÑO", func() -> void: j.son.toca("puerta-cerrada", .8); j.dice("c4Bano5A", false)); L.call("living5a", 17.62, 1.1, 3.6, .8, "PIEZA", func() -> void: h.abre("cuarto5a"), _cerrada("cuarto5a"))
	# la pieza de los chicos
	L.call("cuarto5a", 15.15, 1.0, .98, .85, "PLACARD", _placard); h._lugares[-1]["otra"] = ["ESCUCHAR", di.call("c4Llanto")]; h._lugares[-1]["otra_si"] = func() -> bool: return not h.tiene.has("espe")
	L.call("cuarto5a", 16.7, .6, 2.5, 1.35, "CARPA", di.call("c4Carpa")); L.call("cuarto5a", 15.8, 1.5, .1, .75, "DIBUJOS", di.call("c4Dibujos")); L.call("cuarto5a", 17.0, 1.5, .1, .9, "VENTANA", di.call("c4Ventana")); L.call("cuarto5a", 18.1, .6, 1.2, 1.15, "CAMITA", di.call("c4Cama")); L.call("cuarto5a", 14.7, 1.9, 2.75, .9, "ESTRELLITAS", di.call("c4Estrellas"))
func _cerrada(n: String) -> Callable: return func() -> bool: return j.mundo.puertas.has(n) and not j.mundo.puertas[n].abierta
func _papel(k: String) -> Callable: return func() -> void: j.son.toca("papel", .7); j.dice(k, false)
func _una(n: String, si: String, no: String, que: Callable) -> Callable: return h._junta.bind(n, si, no, que)
func _come(n: int) -> void: j.josefa.vida = mini(IsoEAjustes.VIDAS, j.josefa.vida + n)
func _cinco_a() -> void: h.abre("5a"); h.tiene["puerta5a"] = true
func _cinco_b() -> void: h.abre("5b"); h.tiene["puerta5b"] = true
func _placard() -> void:
	if h.tiene.has("espe"): j.dice("c4PlacardVacio", false); return
	if h._quieta: return
	h._quieta = true; j.son.toca("puerta-abre", .8, PLACARD); _puertas_placard(true); j.espe.en_el_placard(PLACARD); j.despues(1.1, func() -> void: j.hud.cuadro = "espe"; j.dice("c4Espe", false); j.al_callar(_con_espe))
func _con_espe() -> void:
	j.hud.cuadro = ""; h._quieta = false; h.tiene["espe"] = true; j.espe.vida = IsoEAjustes.E_VIDA; j.espe.venir(); j.espe.pos = j.mundo.saca(PLACARD + Vector2(0.75, 0.1), 0.2); j.espe.mira = Vector2.RIGHT; j.son.toca("agarra", .8); j.hud.ayuda("ESPE TE SIGUE", 4.0); h._guardar()
func _puertas_placard(abierto: bool) -> void: var p: Dictionary = j.mundo.piezas; p.placardCerrado.visible = not abierto; p.placardAbierto.visible = abierto
func _sube() -> void: h._quieta = true; h.abre("escalera"); j.escalera.cruza(5, 6, h.seis.llega)
func _baja() -> void:
	if not h.tiene.has("espe"): j.dice("c4NoSinElla" if j._hechos.has("c4Entra5A") else "c4NoBajar", false); return
	j.dice("c4Bajar", false); j.al_callar(func() -> void: h._quieta = true; h.abre("escalera"); j.bajada.empieza(h.cero.llega))

func foto() -> Array: return gente.map(func(z): return z.foto())
func puebla(f: Array) -> void:
	for z in gente: z.queue_free()
	gente = []; _asoma = 0.0; _saluda = false; ramirez.fuera()
	for i in GENTE.size():
		var g: Array = GENTE[i]; var q: Dictionary = f[i] if f.size() > i else {}; var z := IsoEPoseido.new(); j.vp.add_child(z); z.nace(j, g[0], q.get("pos", g[1]), q.get("mira", g[2]), g[3]); if q: z.de_foto(q)
		IsoESeis.ocupa(z, HACEN.get(i, []))
		gente.append(z); z.murio.connect(func() -> void: if not (gente[0].vivo() or gente[1].vivo()) and gente[2].vivo() == gente[3].vivo(): j.despues(1.2, func() -> void: if not ramirez.vivo(): h._guardar()))
	for par: Array in [[2, 3], [3, 2]]: gente[par[0]].desperto.connect(func() -> void: j.despues(IsoEAjustes.PAREJA_OTRO, gente[par[1]].se_levanta))
	gente[2].murio.connect(func() -> void: j.despues(IsoEAjustes.PAREJA_OTRO, gente[3].se_levanta)) # si la agarran por atrás mientras come, él igual se levanta
func quienes() -> Array: return gente + [ramirez]
func llega() -> void:
	j.mundo.pone("piso5"); acomoda(); j.quienes(); j.mundo.abre("escalera", true, true); j.despues(.5, func() -> void: j.mundo.abre("escalera", false); j.son.toca("puerta-cierra", .6)); h.paso = "cinco"; h._quieta = false; h._guardar()
func acomoda() -> void:
	for n in ["5a", "5b"]: j.mundo.abre(n, h.tiene.has("puerta" + n), true)
	j.mundo.abre("cuarto5a", h.tiene.has("espe"), true); h.piezas(); _puertas_placard(h.tiene.has("espe")); _rejilla(h.tiene.has("huyo5")); j.mundo.piezas.tentaculo.visible = false
func _rejilla(rota: bool) -> void: j.mundo.piezas.rejilla.visible = not rota; j.mundo.piezas.rejillaFloja.visible = rota
func avanza(dt: float, c: String) -> void:
	var J: IsoEJosefa = j.josefa; h._ruido -= dt; if h._ruido < 0.0: h._ruido = randf_range(11.0, 19.0); j.son.toca("ascensor" if randf() < .5 else "hueco", .25); if c == "pasillo5" and not ramirez.vivo(): _asoma = 2.4; j.sacude(.7)
	if not _saluda and j.escalera.fase == 0 and j.titulo <= 0.0:
		_saluda = true; if not j._hechos.has("c4Llega"): j.paso.emit(3); j.hud.capitulo("CAPÍTULO 4", ["UNA PEQUEÑA", "ESPERANZA"]); j.despues(5.2, func() -> void: j.dice("c4Llega"))
	if c == "living5a" and J.pos.x > 12.5 and not j._hechos.has("c4Entra5A"): j.dice("c4Entra5A"); h._guardar()
	if c == "cuarto5a" and not h.tiene.has("espe"): j.dice("c4PiezaEspe")
	if not h.tiene.has("espe") and not j.hud.hablando(): # el llanto, que viene de la pieza del fondo
		_llanto -= dt; if _llanto < 0.0: _llanto = randf_range(8.0, 13.0); j.son.toca("solloza", 1.0 if j.mundo.puertas.cuarto5a.abierta else .6, PLACARD, .12)
	for i in [2, 3]: var z: IsoEPoseido = gente[i]; if z.dormida(): j.son.sigue("comiendo" if i == 2 else "marido", maxf(0.02, 0.85 - z.pos.distance_to(J.pos) / 11.0) * (.8 if h.tiene.has("puerta5b") else .4))
	if h.tiene.has("espe") and not h.tiene.has("huyo5") and ramirez.estado == "fuera" and c == "pasillo5" and J.pos.x < 11.75: _aparece()
	_agua(dt, c)
	_asoma = maxf(0.0, _asoma - dt); var n: MeshInstance3D = j.mundo.piezas.tentaculo; n.visible = _asoma > 0.0; if n.visible: var a := minf(minf(1.0, _asoma), (2.4 - _asoma) * 2.0); var s := Time.get_ticks_msec() * .001; n.position = Vector3(10.2, 0, 1.98); n.scale = Vector3(1, 1, maxf(.05, a)); n.rotation.y = sin(s * 5.0) * .16 * a
## Lo que cae del caño, y las ondas donde pisa.
func _agua(dt: float, c: String) -> void:
	if c != "pasillo5": return
	_gota -= dt; if _gota < 0.0: _gota = .03; j.chispas.salta(CANO, 1, Color(.50, .62, .74, .015), 1.1, Vector3(1.0, .1, randf_range(-.4, .4)), .62, 1.5); if randf() < .4: j.chispas.salta(Vector3(9.75 + randf_range(-.2, .2), .05, 6.8 + randf_range(-.3, .3)), 1, Color(.62, .74, .84, .015), 1.0, Vector3.UP, .3, 1.1)
func _aparece() -> void:
	ramirez.asoma(Vector2(11.0, 3.3)); j.mirada = ramirez.pos; j.josefa.mira = (ramirez.pos - j.josefa.pos).normalized(); j.nervios = 1.0; j.son.toca("portazo", 1.0); j.son.toca("miedo-fx", .8); j.son.musica("res://musica/ramirez.mp3", .55); j.sacude(4.0); j.hud.cartel("¡OTRO COMO RAMÍREZ!"); j.despues(.6, func() -> void: j.dice("c4Escalera"); j.al_callar(func() -> void: j.mirada = null; ramirez.trepa()))
func _por_el_ducto(que: String) -> void:
	match que:
		"rejilla": j.son.toca("rejilla-tira", .9, REJILLA)
		"arranca": _rejilla(true); j.son.toca("rejilla", 1.0, REJILLA); j.sacude(2.0); j.chispas.salta(Vector3(9.2, 2.0, 4.95), 14, Color("96927e", .02), 1.6, Vector3(1, .2, 0), 1.0, 1.4)
		"fuera":
			h.tiene["huyo5"] = true; j.son.musica("res://musica/miedo.mp3", .5); j.son.toca("mutado-pasos", .9, REJILLA); for i in 6: j.despues(.3 + i * .45, func() -> void: j.son.toca("mutado-paso", .8 - i * .12, REJILLA)) # se lo oye alejarse
			j.despues(3.2, func() -> void: j.son.toca("mutado-sisea", .3, REJILLA)); j.despues(1.4, func() -> void: j.dice("c4MutHuyo"); h._guardar())
func peligro() -> bool: return ramirez.estado != "fuera" or gente.any(func(z): return z.despierto() and z.estado != "duda" and z.pos.distance_to(j.josefa.pos) < 4.5)
func luces() -> Array:
	var c: Dictionary = j.mundo.cuartos; var t := Time.get_ticks_msec() * .001; var l := [[Vector3(11.3, 2.15, 2.25), 4.2, Color(.10, .85, .40) * (.75 + .1 * sin(t * 2.0)), c.pasillo5], [Vector3(9.95, .7, 2.15), 1.9, Color(.12, .8, .34) * (.42 + .16 * sin(t * 1.3)), c.pasillo5]]
	if h.tiene.has("puerta5b"): l.append([Vector3(4.55, .35, 6.75), 3.4, Color(.75, .84, 1.0) * (.62 + .05 * sin(t * 13.0) * sin(t * 3.1)), c.living5]) # el celular de él, tirado y prendido
	if ramirez.estado in ["asoma", "huye", "ducto"]: l.append([Vector3(ramirez.pos.x + .6, 1.6, ramirez.pos.y + .6), 2.6, Color(.75, 1.0, .6) * (2.3 + .2 * sin(t * 5.0)), c.pasillo5]) # los ojos y la baba
	l.append([Vector3(15.0, 1.9, 2.7), 2.0, Color(.6, .95, .5) * .16, c.cuarto5a]); return l
