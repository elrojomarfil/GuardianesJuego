class_name IsoESeis
extends RefCounted
## El piso 6, con los lugares y los diálogos del juego publicado: el 6 B de Hernán, los dos del pasillo y el 6 A de doña Nélida.

const GENTE := [["poseido", Vector2(10.3, 7.9), Vector2(-0.3, 1), false], ["mujer", Vector2(9.75, 5.75), Vector2(-1, 0.25), false], ["viejita", Vector2(20.5, 4.12), Vector2(0.9, -1), true]]
## En qué andan los del pasillo: él da vueltas al fondo y ella mira la mancha de la pared.
const HACEN := {0: ["vaga", [Vector2(10.3, 8.9), Vector2(11.2, 7.2), Vector2(10.0, 7.6)]], 1: ["mira", Vector2(9.1, 6.6)]}
var j: Node
var h: IsoEHistoria
var gente: Array = []

func arma(historia: IsoEHistoria) -> void:
	h = historia; j = h.j; var di := h._di; var L := h.L
	# la pieza de Hernán
	L.call("pieza6", .15, 1.5, 1.9, 1.35, "PIZARRA", _pizarra); L.call("pieza6", 2.1, 1.6, .1, .8, "VENTANA", di.call("c3HnVentana")); L.call("pieza6", .3, 1.2, 3.75, .95, "BIBLIOTECA", di.call("c3HnLibros")); L.call("pieza6", 1.3, .95, .5, .8, "COMPUTADORA", di.call("c3HnCompu")); L.call("pieza6", 1.85, .8, .7, .68, "CUADERNO", _papel("c3Cuaderno"))
	L.call("pieza6", 2.25, .85, .62, .72, "PARCIALES", di.call("c3HnParciales")); L.call("pieza6", 2.62, .85, .62, .64, "TAZA", di.call("c3HnTaza")); L.call("pieza6", 3.5, .6, 1.2, .85, "CAMA", di.call("c3HnCama")); L.call("pieza6", 2.5, .1, 2.75, .7, "CARPETA", _papel("c3HnPapeles")); L.call("hall6", 4.2, 1.1, 3.52, .85, "PIEZA", func() -> void: h.abre("pieza6"); j.despues(.6, func() -> void: j.dice("c3PiezaHernan")), _cerrada("pieza6"))
	# el resto del 6 B
	L.call("living6", 2.35, 1.6, 4.5, 1.05, "MAPA", _papel("c3MapaHn")); L.call("living6", .95, 1.1, 7.1, .95, "TELESCOPIO", di.call("c3Telescopio")); L.call("living6", 4.1, 1.4, 4.6, 1.1, "CORCHO", di.call("c3Corcho")); L.call("living6", 3.45, .6, 5.1, .85, "ESCRITORIO", _una("pilasHn", "c3PilasHn", "c3EscritorioVacio", func() -> void: j.josefa.pilas += 2)); L.call("living6", .62, 1.2, 4.8, .85, "BIBLIOTECA", di.call("c3HnLibros"))
	L.call("hall6", 5.4, 1.1, 2.6, .8, "BAÑO", func() -> void: h.abre("bano6"); j.despues(.7, func() -> void: j.dice("c3HnBano")), _cerrada("bano6")); L.call("cocina6", 7.3, 1.1, 1.55, .85, "HELADERA", di.call("c3HeladeraHn")); L.call("cocina6", 6.95, 1.1, 2.55, .85, "ALACENA", _una("aguaHn", "c3AguaHn", "c3AlacenaVacia", func() -> void: j.josefa.vida = mini(IsoEAjustes.VIDAS, j.josefa.vida + IsoEAjustes.AGUA)))
	L.call("living6", 8.75, .7, 7.25, .9, "BARRETA", func() -> void: h._agarra("barreta"); j.josefa.toma(); j.josefa.barreta = true; j.dice("c3Barreta", false), func() -> bool: return not h.tiene.has("barreta"))
	# el pasillo
	L.call("pasillo6", 9.95, 1.2, 1.85, .95, "ASCENSOR", func() -> void: j.son.toca("ascensor", .6); j.dice("c3Ascensor6", false)); L.call("pasillo6", 9.5, .9, 4.35, 1.0, "CARRITO", di.call("c3Carrito")); L.call("pasillo6", 9.1, 1.2, 6.6, .85, "MANCHA", di.call("c3Mancha")); L.call("pasillo6", 12.0, 1.2, 5.45, .95, "6 A", _seis_a, _cerrada("6a"))
	L.call("pasillo6", 11.3, 1.75, 1.85, .95, "BAJAR", _baja); h._lugares[-1]["otra"] = ["SUBIR", _sube]
	# el 6 A
	L.call("living6a", 14.6, .6, 3.95, .72, "BASTÓN", di.call("c3Baston")); L.call("living6a", 15.35, 1.3, 3.8, .8, "ESTAMPITAS", di.call("c3Estampitas")); L.call("living6a", 16.45, 1.4, 3.8, .85, "FOTOS", di.call("c3Fotos")); L.call("living6a", 12.5, .8, 7.6, 1.0, "TELE", di.call("c3Tele6A")); L.call("living6a", 20.4, .9, 7.6, 1.0, "MÁQUINA", di.call("c3Maquina")); L.call("cocina6a", 13.35, 1.5, .1, 1.15, "VENTANA", di.call("c3Ventana6A")); L.call("cuarto6a", 17.0, 1.5, .1, 1.1, "VENTANA", di.call("c3Ventana6A"))
	L.call("living6a", 17.62, 1.1, 3.6, .8, "PIEZA", func() -> void: h.abre("cuarto6a"), _cerrada("cuarto6a")); L.call("living6a", 19.62, 1.1, 3.6, .85, "BAÑO", func() -> void: h.abre("bano6a"), _cerrada("bano6a"))
	L.call("bano6a", 18.7, 1.4, 1.75, 1.05, "BOTIQUÍN", _una("botiquin6", "c3Botiquin6", "c3AlacenaVacia", func() -> void: j.josefa.botiquin += IsoEAjustes.BOTIQUIN_NELIDA), func() -> bool: return not h.tiene.has("botiquin6"))
func _cerrada(n: String) -> Callable: return func() -> bool: return j.mundo.puertas.has(n) and not j.mundo.puertas[n].abierta
func _papel(k: String) -> Callable: return func() -> void: j.son.toca("papel", .7); j.dice(k, false)
func _una(n: String, si: String, no: String, que: Callable) -> Callable: return h._junta.bind(n, si, no, que)
func _pizarra() -> void: j.hud.pizarra = true; j.dice("c3Pizarra")
func _seis_a() -> void:
	j.dice("c3Puerta6A", false); j.al_callar(func() -> void: h.abre("6a"); h.tiene["puerta6a"] = true)
func _baja() -> void: j.dice("c3Bajar", false); j.al_callar(func() -> void: h._quieta = true; h.abre("escalera"); j.escalera.cruza(6, 5, h.cinco.llega))
func _sube() -> void: h._quieta = true; h.abre("escalera"); j.escalera.cruza(6, 7, func() -> void: h.vuelve_al_7())

func foto() -> Array: return gente.map(func(z): return z.foto())
## Pone a cada uno donde estaba, o donde empieza.
func puebla(f: Array) -> void:
	for z in gente: z.queue_free()
	gente = []
	for i in GENTE.size():
		var g: Array = GENTE[i]; var q: Dictionary = f[i] if f.size() > i else {}; var z := IsoEPoseido.new(); j.vp.add_child(z); z.nace(j, g[0], q.get("pos", g[1]), q.get("mira", g[2]), g[3]); if q: z.de_foto(q)
		ocupa(z, HACEN.get(i, []))
		gente.append(z); if g[0] == "viejita": z.desperto.connect(func() -> void: j.sacude(4.0); j.son.toca("golpe-musica", .8); j.hud.cartel("¡DOÑA NÉLIDA!")); z.murio.connect(func() -> void: j.despues(1.2, func() -> void: j.dice("c3ViejaMuerta"); j.al_callar(h._guardar)))
		else: z.murio.connect(func() -> void: if gente.slice(0, 2).all(func(w): return not w.vivo()): j.despues(1.0, h._guardar))
static func ocupa(z: IsoEPoseido, q: Array) -> void:
	if q.is_empty() or z.estado != "quieto": return
	if q[0] == "vaga": var r: Array[Vector2] = []; r.assign(q[1]); z.ocupa("vaga", z.pos, r)
	else: z.ocupa(q[0], q[1])
## La primera vez que ve a uno que no la vio, cómo se hace.
func explica() -> void:
	if j._hechos.has("sigilo") or j.hud.hablando() or not j.hay_sigilo() or not gente.any(func(z): return z.vivo() and not z.sabe and not z.dormida() and z.pos.distance_to(j.josefa.pos) < 8.0 and j.se_ve(z.pos)): return
	j._hechos["sigilo"] = true; j.hud.ayuda(j.como_se_hace(), 10.0)
## Recién llega por la escalera.
func llega() -> void:
	j.mundo.pone("piso6"); acomoda(); j.quienes(); j.mundo.abre("escalera", true, true); j.despues(.5, func() -> void: j.mundo.abre("escalera", false); j.son.toca("puerta-cierra", .6)); h.paso = "seis"; h._quieta = false; h._guardar()
func acomoda() -> void:
	j.mundo.abre("6b", true, true); if h.tiene.has("puerta6a"): j.mundo.abre("6a", true, true)
	h.piezas()
func avanza(dt: float, c: String) -> void:
	h._ruido -= dt; if h._ruido < 0.0: h._ruido = randf_range(10.0, 18.0); j.son.toca("ascensor" if randf() < .3 else "hueco", .2)
	if j.escalera.fase == 0 and j.titulo <= 0.0: j.dice("c3Piso6"); explica()
	if c in ["living6", "hall6"] and j.josefa.pos.x < 8.5 and not peligro(): j.dice("c3Hernan")
	if c == "living6a" and j.josefa.pos.x > 12.5 and not j._hechos.has("c3Entra6A"): j.dice("c3Entra6A"); h._guardar(); if gente[2].vivo(): j.al_callar(func() -> void: j.son.toca("nelida-lejos", 1.2, gente[2].pos))
## Con alguno encima no se pone a mirar cuadros.
func peligro() -> bool: return gente.any(func(z): return z.despierto() and z.estado != "duda" and z.pos.distance_to(j.josefa.pos) < 4.5)
func luces() -> Array:
	return [[Vector3(11.3, 2.15, 2.25), 4.2, Color(.10, .85, .40) * (.75 + .1 * sin(Time.get_ticks_msec() * .002)), j.mundo.cuartos["pasillo6"]], [Vector3(1.35, .95, .7), 1.8, Color(.3, .5, 1.0) * .5, j.mundo.cuartos["pieza6"]]]
