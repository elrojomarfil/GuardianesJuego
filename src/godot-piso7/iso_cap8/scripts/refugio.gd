class_name Iso8Refugio
extends Iso5Historia
## Los ocho días en la casa de Lorenzo Barcala. Cada día tiene su rato adentro y su salida a la misma calle, que está cada vez peor.
## va: 10 el primer día; 20, 50 y 70 a la mañana (o a la noche, el 7); 21, 51 y 71 afuera; 22, 52 y 72 de vuelta; 80 la lista en la radio. En el mapa, la x va de Mitre (-116) a España (118).

const QUIEN_ES := ["clara", "duena", "abuelo", "rubia", "padre", "madre"]
## Dónde está cada uno adentro: a (hacia el este), b (hacia el fondo), para dónde mira y qué hace.
const CASA := {
	10: {"duena": [3.4, -2.3, 0, 1, "quieto"], "clara": [7.6, -1.8, 0, 1, "quieto"], "abuelo": [6.6, -4.65, 0, 1, "sentado"], "rubia": [11.6, -2.2, -1, 0, "quieto"], "padre": [10.0, -5.0, -1, 0.3, "quieto"], "madre": [5.7, -4.65, 0, 1, "sentado"]},
	20: {"duena": [1.8, -2.9, 1, 0.4, "quieto"], "clara": [7.9, -1.4, 0, 1, "quieto"], "abuelo": [6.6, -4.65, 0, 1, "sentado"], "rubia": [12.2, -3.4, 1, 0, "quieto"], "padre": [10.4, -5.6, 0, -1, "quieto"], "madre": [5.7, -4.65, 0, 1, "sentado"]},
	22: {"duena": [3.4, -2.6, 0, 1, "quieto"], "clara": [2.6, -5.4, 0, -1, "quieto"], "abuelo": [6.6, -4.65, 0, 1, "come"], "rubia": [7.5, -4.65, 0, 1, "come"], "padre": [8.4, -4.65, 0, 1, "come"], "madre": [5.7, -4.65, 0, 1, "sentado"]},
	50: {"duena": [1.8, -2.9, 1, 0.4, "quieto"], "clara": [2.6, -5.4, 0, -1, "quieto"], "abuelo": [6.6, -4.65, 0, 1, "sentado"], "rubia": [12.2, -3.4, 1, 0, "quieto"], "padre": [4.4, -5.6, 1, 0.5, "quieto"], "madre": [5.7, -4.65, 0, 1, "tapa"]},
	52: {"duena": [6.0, -5.6, 0, 1, "quieto"], "clara": [8.4, -1.4, 0, 1, "quieto"], "abuelo": [6.6, -4.65, 0, 1, "come"], "rubia": [12.2, -3.4, 1, 0, "quieto"], "padre": [4.4, -5.6, 1, 0.5, "quieto"], "madre": [5.7, -4.65, 0, 1, "sentado"]},
	70: {"duena": [10.6, -5.6, 0, -1, "quieto"], "clara": [8.4, -1.4, 0, 1, "quieto"], "abuelo": [6.6, -4.65, 0, 1, "sentado"], "rubia": [12.2, -3.4, 1, 0, "quieto"], "padre": [4.4, -5.6, 1, 0.5, "quieto"], "madre": [5.7, -4.65, 0, 1, "sentado"]},
	72: {"duena": [10.6, -5.6, 0, -1, "quieto"], "clara": [8.8, -5.2, -1, 0.3, "quieto"], "abuelo": [6.6, -4.65, 0, 1, "sentado"], "rubia": [12.2, -3.4, 1, 0, "quieto"], "padre": [4.4, -5.6, 1, 0.5, "quieto"], "madre": [5.7, -4.65, 0, 1, "sentado"]},
	80: {"duena": [10.6, -4.8, 1, 0.3, "quieto"], "clara": [11.4, -3.9, 1, 0.3, "quieto"], "abuelo": [6.6, -4.65, 1, 0.2, "sentado"], "rubia": [12.3, -2.6, 1, -0.4, "quieto"], "padre": [9.6, -5.2, 1, 0.2, "quieto"], "madre": [5.7, -4.65, 0, 1, "sentado"]}}
## La cena: cada uno en su silla.
const CENA := {"duena": [5.7, -4.65, 0, 1], "madre": [6.6, -4.65, 0, 1], "padre": [7.5, -4.65, 0, 1], "abuelo": [4.8, -2.75, 0, -1], "rubia": [5.7, -2.75, 0, -1], "clara": [7.5, -2.75, 0, -1]}
const NOMBRE := {"duena": "NORMA", "abuelo": "CACHO", "clara": "CLARA", "rubia": "LA RUBIA", "padre": "EL PADRE", "madre": "LA MADRE"}
## Los poseídos de cada salida: tipo, x de la calle, cuánto corrido del medio (hacia el norte, positivo).
const HAY8 := {
	21: [["viejita", -92, 2.0], ["poseido", -84, -3.0], ["poseido", -29, 11.0], ["mujer", 42, 3.0], ["poseido", 54, -4.0], ["gordo", 80, 2.0]],
	51: [["poseido", -84, 1.0], ["mujer", -52, 0.0], ["poseido", -40, 8.0], ["poseido", -29, 11.0], ["viejita", -12, -3.0], ["gordo", 4, 3.0], ["mujer", 14, 8.0], ["poseido", 20, -2.0], ["poseido", 30, 6.0], ["mujer", 38, 9.5], ["viejita", 46, 1.0], ["poseido", 56, 7.0], ["gordo", 66, 3.0], ["mujer", 82, 0.0], ["poseido", 92, 5.0]],
	71: [["poseido", -36, 7.5], ["mujer", 2, 6.0], ["poseido", 27, 0.0], ["viejita", 47, 9.0], ["poseido", 72, 8.0], ["mujer", 90, 2.0]]}
## Qué hace cada uno hasta que oye o ve algo (iso_sigilo/scripts/sigilo.gd, pone_a_hacer): día y número. El 5, los que golpean las casas; la noche 7, dos comen de los que quedaron tirados.
const TAREAS8 := {
	21: [["vaga", 4.0], ["vaga", 6.0], ["golpea"], ["vaga", 5.0], ["come", 55.0, -4.5], ["vaga", -5.0]],
	51: [["golpea"], ["vaga", 6.0], ["golpea"], ["golpea"], ["vaga", 5.0], ["come", 7.0, 4.0], ["come", 7.0, 4.0], ["vaga", 6.0], ["vaga", 5.0], ["golpea"], ["vaga", -4.0], ["come", 61.0, 5.0], ["come", 61.0, 5.0], ["vaga", -6.0], ["golpea"]],
	71: [["vaga", 6.0], ["golpea"], ["tirado", 2], ["vaga", 5.0], ["tirado", 3], ["vaga", -6.0]]}
## Lo que hay para traer: clave, lugar, qué, cuánto.
const TRAER := {
	21: [["almacen_a", "comida", 2], ["almacen_b", "agua", 1], ["almacen_c", "comida", 1], ["kiosco", "comida", 1]],
	51: [["farmacia_a", "remedios", 2], ["farmacia_b", "remedios", 1], ["farmacia_c", "agua", 1], ["almacen_b", "agua", 2], ["almacen_c", "comida", 2]],
	71: [["radio_a", "pilas", 1], ["farmacia_c", "agua", 1], ["almacen_a", "comida", 1]]}
const ESCARBA := [["c8Escarba0", "escarba0", "cartuchos"], ["c8Escarba1", "escarba1", "vida"], ["c8Escarba2", "escarba2", ""]]
const HUYEN := [["joven", 26, 1.0, 0.0], ["senora", 30, -0.6, 0.6], ["oficinista", -6, 2.0, 6.0], ["vecino", 44, 0.0, 9.0], ["seniora", 48, 1.4, 9.8], ["obrero", 70, -1.0, 16.0]] ## quién, de dónde sale, por dónde y a los cuántos segundos
const FILA := ["vecina", "obrero", "senora", "senior", "joven", "oficinista", "seniora", "vecino"]
const TIRADOS := [["mujer", -16, 1.6], ["poseido", 16, -1.0], ["gordo", 33, 2.4], ["poseido", 63, 1.0], ["mujer", 80, -2.0]]
const RONDAS8 := [[[-58, 1.0], [-20, 3.0], [-20, -3.0], [-50, -4.0]], [[14, -2.0], [38, 4.0], [52, -1.0], [28, -5.0]], [[62, 3.0], [92, 0.0], [84, -4.0], [66, -2.0]]]

var hora := "tarde" ## qué luz hay (Iso8Ajustes.LUZ)
var _bot: Node3D ## la única botella del capítulo: el día 5, entre los bidones que dejó la fila
var casa := {} ## los de la casa, por nombre
var _claras: Array = [] ## el primer día, con la bata del hospital; después, con ropa de Norma
var fila: Array[Iso5Companero] = []
var huyen: Array[Iso5Companero] = []
var tirados: Array[Iso5Cuerpo] = []
var _drones: Array[Iso8Dron] = []
var gato: Node3D
var negro: Node3D
var saco: Node3D
var quemados: Array[Node3D] = []
var _pinta := Vector3.ZERO

func arma(juego: Node) -> void:
	j = juego; remate = "OCHO DÍAS"; for q in QUIEN_ES: casa[q] = Iso8Cosas.persona(j, q, amigos); casa[q].tope = 2.6
	_claras = [casa.clara, Iso8Cosas.persona(j, "clara_ropa", amigos)]; clara = casa.clara
	for q in FILA: fila.append(Iso8Cosas.persona(j, q, amigos))
	for q in HUYEN: huyen.append(Iso8Cosas.persona(j, q[0], amigos)); huyen[-1].apura = 3.5
	for q in TIRADOS: var c := Iso5Cuerpo.new(); j.vp.add_child(c); c.carga(q[0], [], Color(0.8, 0.84, 0.86)); c.visible = false; tirados.append(c)
	var M: Iso8Mundo = j.mundo; for i in RONDAS8.size(): var d := Iso8Dron.new(); d.arma(j, M); _drones.append(d)
	gato = Iso8Cosas.trae(M, "gato"); negro = Iso8Cosas.auto(M, "corola", Vector2.ZERO, 0.0, Color(0.13, 0.13, 0.16)); saco = Iso8Cosas.trae(M, "saco"); for i in 2: var L: Array = M.mapa.lugares["quemado%d" % (i + 1)]; quemados.append(Iso8Cosas.auto(M, ["corola", "furgon"][i], Vector2(L[0], L[1]), L[2], Color(0.27, 0.17, 0.12))); quemados[i].position.y = M.alto(L[0], L[1]) - 0.16
	var b: AABB = M.objetos.dia5_pintada.get_aabb(); _pinta = b.get_center()
func entra() -> void: pass
func sale() -> void:
	for o in amigos: o.visible = false
	for o in tirados: o.visible = false
	if _bot: _bot.visible = false
	for d in _drones: d.termina()
func afuera() -> bool: return va in [21, 51, 71]
func dia() -> int: return maxi(1, va / 10)
func segura() -> bool: return not afuera()
func drones() -> Array: return _drones
func quieta() -> bool: return _quieta or j.hud.elige.size() > 0
func a_cuidar() -> Iso5Companero: return null

# ---------- la mochila y la despensa ----------
func bolsa() -> Array:
	var d: Dictionary = j._hechos.get("mochila", {}) if afuera() else j._hechos.get("hay", {}); return ["agua", "comida", "remedios", "pilas"].filter(func(k): return d.get(k, 0) > 0).map(func(k): return [k, d[k]])
func _lleva() -> int:
	var n := 0; for q in bolsa(): n += q[1]
	return n
func _toma(clave: String, que: String, n: int) -> void:
	var H: Dictionary = j._hechos; var m: Dictionary = H.get_or_add("mochila", {}); var entra_ := mini(n, Iso8Ajustes.MOCHILA - _lleva()); if entra_ <= 0: j.hud.cartel("NO TE ENTRA MÁS: LLEVÁ LO QUE TENÉS"); return
	H[clave] = true; m[que] = m.get(que, 0) + entra_; j.son.toca("papel" if que in ["comida", "remedios"] else "salpica" if que == "agua" else "casquillo", 0.7); j.hud.cartel("%d %s" % [entra_, {"agua": "BIDÓN DE AGUA" if entra_ == 1 else "BIDONES DE AGUA", "comida": "DE COMIDA", "remedios": "DE REMEDIOS", "pilas": "JUEGO DE PILAS"}[que]])
	if _alcanza() and not H.has("alcanza%d" % va): H["alcanza%d" % va] = true; j.despues(2.4, func(): if afuera(): j.hud.ayuda("Con esto ya podés volver a la casa. Si querés seguir buscando, en la mochila entran seis cosas.", 7.0))
func _alcanza() -> bool: var m: Dictionary = j._hechos.get("mochila", {}); var q: Dictionary = Iso8Ajustes.META.get(va, {}); return q.keys().all(func(k): return m.get(k, 0) >= q[k])
func _guarda_todo() -> void:
	var h: Dictionary = j._hechos.get_or_add("hay", {}); var m: Dictionary = j._hechos.get("mochila", {}); for k in m: h[k] = mini(Iso8Ajustes.ESTANTE.get(k, 9), h.get(k, 0) + m[k])
	j._hechos.mochila = {}; _estante()
func _estante() -> void: var h: Dictionary = j._hechos.get("hay", {}); for k in Iso8Ajustes.ESTANTE: for i in Iso8Ajustes.ESTANTE[k]: j.mundo.muestra("ins%s%d" % [k, i], i < h.get(k, 0))

# ---------- de un momento al otro ----------
func desde(cual: int) -> Dictionary:
	var M: Iso8Mundo = j.mundo; var g := {"pos": M.casa(2.6, -1.6), "va": cual, "hechos": {"perro": true, "confianza": 0.5}, "muertos": {}, "cartuchos": 18, "balas": 0}; var H: Dictionary = g.hechos; H.hay = {"agua": 2, "comida": 2}
	if cual > 10: for q in ["tapiada", "c8Llegan", "c8Despensa", "c8Raya", "c8Dia2"]: H[q] = true
	if cual > 21: for q in ["c8Vuelta1", "c8Dia5", "c8Fila"]: H[q] = true; H.hay = {"agua": 3, "comida": 4}
	if cual > 51: for q in ["c8Vuelta2", "c8Dia7", "c8Nadie"]: H[q] = true; H.hay = {"agua": 3, "comida": 4, "remedios": 2}
	if cual > 71: H.hay.pilas = 1
	if cual == 80: for q in ["c8Pilas", "cena"]: H[q] = true
	if cual in [21, 51, 71]: g.pos = M.lugar2("puerta_out")
	return g
func acomoda(donde: int) -> void:
	va = donde; mira_a = null; pasea = []; guia = null; _quieta = false; _t = 0.0; var M: Iso8Mundo = j.mundo; var H: Dictionary = j._hechos; var T: Iso5Tomero = j.tomero; j.limpia(); T.botellas = int(H.get("botella", 0))
	M.pone_dia({1: 1, 2: 2, 5: 5, 7: 7, 8: 7}[dia()]); hora = {10: "tarde", 20: "manana", 21: "manana", 22: "tarde", 50: "humo", 51: "humo", 52: "humo"}.get(va, "alba" if va == 80 else "noche"); Iso8Ajustes.ilumina(M, hora); _la_mesa()
	for i in 8: M.muestra("raya%d" % (i + 1), i < (dia() if va != 10 or H.has("c8Raya") else 0))
	M.muestra("tapia", H.has("tapiada")); M.muestra("platos", false); M.muestra("plato_demas", va == 80); M.muestra("vela", va >= 70 and not afuera()); M.muestra("bolso", false); _estante()
	for o in amigos: o.visible = false; o.sigue = false
	clara = _claras[0 if va == 10 else 1]; casa.clara = clara
	for o in tirados: o.visible = false
	for d in _drones: d.termina()
	if not H.has("nombre"): H.nombre = "Perro"
	j.perro.planta(M.saca(T.pos + Vector2(0.9, 0.5), 0.3), Vector2.RIGHT, "sigue"); _el_gato(); _el_negro(); for o in quemados: o.visible = dia() in [5, 7]
	if afuera(): _afuera()
	else: _adentro()
func _pon(q: String, l: Array, que := "") -> void: var c: Iso5Companero = casa[q]; var p: Vector2 = j.mundo.casa(l[0], l[1]); c.visible = true; var h: String = que if que else l[4]; c.planta(p, _para_alla(l[2], l[3]), "sentado" if h == "come" and not c.ap.has_animation(h) else h)
func _para_alla(a: float, b: float) -> Vector2: return j.mundo.casa(a, b) - j.mundo.casa(0, 0)
func _adentro() -> void:
	for q in CASA[va]: _pon(q, CASA[va][q])
	var k: String = {10: "c8Llegan", 20: "c8Dia2", 22: "c8Vuelta1", 50: "c8Dia5", 52: "c8Vuelta2", 70: "c8Dia7", 72: "c8Pilas", 80: "c8Lista"}[va]
	var cartel: String = {10: "DÍA 1", 20: "DÍA 2", 50: "DÍA 5", 70: "NOCHE 7", 80: "DÍA 8, ANTES DE QUE ACLARE"}.get(va, ""); if cartel and va != 10: j.despues(0.6, func(): j.hud.cartel(cartel))
	if va == 10 and not j._hechos.has(k): j.despues(0.8, func(): if j.titulo <= 0.0 and va == 10: j.hud.capitulo("CAPÍTULO 8", ["OCHO DÍAS"])); j._hechos.titulo = true
## Pasa a otro momento, con un fundido.
func _etapa(n: int, p: Vector2) -> void:
	_para(); j.funde(func():
		for z in j.poseidos: z.queue_free()
		j.poseidos.clear(); if n in [22, 52, 72]: _guarda_todo()
		if n in [20, 50, 70]: _pasan_los_dias(n)
		j.tomero.pos = p; j.tomero.agachado = false; j.rumbo = Vector2.RIGHT; acomoda(n); j.guarda(n))
## Lo que se comió y se tomó mientras tanto. Si alcanzó, se levanta entero.
func _pasan_los_dias(n: int) -> void:
	var h: Dictionary = j._hechos.hay; var g: Dictionary = Iso8Ajustes.GASTAN[n]; var bien: bool = h.get("comida", 0) >= Iso8Ajustes.COMIERON; for k in g: h[k] = maxi(0, h.get(k, 0) - g[k])
	j.tomero.vida = Iso5Ajustes.VIDAS if bien else mini(Iso5Ajustes.VIDAS, maxi(j.tomero.vida, Iso8Ajustes.VIDA_MAL)); j._hechos["comieron%d" % n] = bien

# ---------- lo que se puede hacer ----------
func lugares() -> Array:
	var l := []; var M: Iso8Mundo = j.mundo; var H: Dictionary = j._hechos; if j.hud.hablando(): return l
	if afuera(): return _lugares_afuera(l, M, H)
	for q in casa: # con cada uno se puede hablar una vez por día
		var k := "c8%d%s" % [va, q]; if j.dialogos.has(k) and not H.has(k) and casa[q].visible and (va != 10 or H.has("c8Raya")): l.append([Vector3(casa[q].pos.x, 1.6, casa[q].pos.y), 1.35, "HABLAR", _habla.bind(q, k)])
	if not H.has("reloj8"): l.append([M.lugar("cocina"), 1.2, "MIRAR", func(): j.son.toca("tictac", 0.4); H.reloj8 = true; j.dice("c8Reloj")])
	if H.has("gato3") and gato.visible: l.append([gato.position + Vector3(0, 0.6, 0), 1.6, "MIRAR", func(): j.dice("c8GatoCasa")])
	match va:
		10:
			if not H.has("c8Llegan"): return l
			if not H.has("tapiada"): l.append([M.lugar("ventana"), 1.7, "TAPIAR", _tapia])
			if not H.has("c8Despensa"): l.append([M.lugar("despensa"), 1.6, "REVISAR", func(): j.dice("c8Despensa"); j.al_callar(_faltan)])
			if H.has("tapiada") and H.has("c8Despensa") and not H.has("c8Raya"): l.append([M.lugar("rayas"), 1.9, "HABLAR CON CLARA", _la_raya])
			if H.has("c8Raya"): l.append([M.lugar("cama"), 1.7, "DORMIR", _etapa.bind(20, M.casa(2.9, -8.6))])
		20, 50, 70: l.append([M.lugar("puerta_in"), 1.4, "SALIR", _sale])
		22, 52: l.append([M.lugar("cama"), 1.7, "DORMIR", _etapa.bind(50 if va == 22 else 70, M.casa(2.9, -8.6))])
		72:
			if not H.has("cena"): l.append([M.lugar("mesa"), 3.2, "SENTARSE", _cena])
			else: l.append([M.lugar("cama"), 1.7, "DORMIR", _etapa.bind(80, M.casa(5.8, -5.6))])
			if _cartas() == 4 and not H.has("c8Truco"): l.append([casa.abuelo.position + Vector3(0, 1.6, 0), 1.6, "DARLE LAS CARTAS", func(): j.dice("c8Truco"); j.al_callar(func(): _da(12); j.hud.cartel("12 CARTUCHOS"))])
		80: if H.has("c8Bolso"): l.append([M.lugar("puerta_in"), 1.5, "SALIR CON CLARA", _se_van])
	return l
func _lugares_afuera(l: Array, M: Iso8Mundo, H: Dictionary) -> Array:
	l.append([M.lugar("puerta_out"), 1.5, "ENTRAR", _vuelve])
	for q in TRAER[va]: var k := "%s%d" % [q[0], va]; if not H.has(k): l.append([M.lugar(q[0]), 1.5, "AGARRAR", _toma.bind(k, q[1], q[2])])
	if va == 21 and not H.has("c8Fila"): l.append([M.lugar("camion"), 3.6, "PREGUNTAR", _pregunta])
	if _bot.visible: l.append([_bot.position, 1.6, "BOTELLA", _la_botella])
	if va == 51 and not H.has("c8Bidones"): l.append([M.lugar_en(Vector2(M.mapa.lugares.fila[6], M.mapa.lugares.fila[7])) + Vector3(0, 0.8, 0), 2.2, "MIRAR", func(): j.dice("c8Bidones")])
	if va >= 51 and not H.has("c8Pintada"): l.append([_pinta, 3.4, "MIRAR", func(): j.dice("c8Pintada")])
	if not H.has("medidor"): l.append([M.lugar("medidor"), 1.0, "REVISAR", func(): H.medidor = true; j.dice("c8Medidor"); _da(4)])
	if not H.has("baul"): l.append([M.lugar("baul"), 1.5, "ABRIR", func(): H.baul = true; j.son.toca("puerta-abre", 0.6); j.dice("c8Baul"); _cura(3)])
	if va >= 51 and not H.has("c8AutoRadio"): l.append([M.lugar("auto_radio"), 1.7, "ESCUCHAR", func(): j.son.toca("radio", 0.8); j.dice("c8AutoRadio")])
	if not H.has("c8Tiza"): l.append([M.lugar_en(M.lugar2("chalk")) + Vector3(0, 0.4, 0), 1.5, "MIRAR", func(): j.dice("c8Tiza")])
	if not H.has("c8Archivo"): l.append([M.lugar("archivo"), 1.8, "MIRAR", func(): j.dice("c8Archivo")])
	var L: Dictionary = M.mapa.lugares
	for i in range(1, 5): if not H.has("carta%d" % i): var q: Array = L["truco%d" % i]; l.append([Vector3(q[0], 0.6, q[-1]), 1.9, "AGARRAR", _carta.bind(i)])
	if not H.has("difunta"):
		if H.get("mochila", {}).get("agua", 0) > 0: l.append([M.lugar("difunta"), 1.8, "DEJAR AGUA", func(): H.difunta = va; H.mochila.agua -= 1; j.son.toca("salpica", 0.7); j.dice("c8Difunta")])
	elif H.difunta < va and not H.has("c8DifuntaDa"): l.append([M.lugar("difunta"), 1.8, "MIRAR", func(): j.dice("c8DifuntaDa"); _cura(6); _da(6)])
	if gato.visible and not H.has("gato_%d" % va): l.append([gato.position + Vector3(0, 0.6, 0), 1.5, "ACARICIAR", _al_gato])
	if negro.visible and not H.has("c8Negro%d" % dia()): l.append([Vector3(negro.position.x, 1.5, negro.position.z), 2.6, "MIRAR", func(): j.dice("c8Negro%d" % dia())])
	for q in tesoros(): if q.como == "escarba" and H.has("cavo" + q.clave): l.append([M.lugar_en(q.p), 1.7, "REVISAR", _desentierra.bind(q)])
	return l
func tesoros() -> Array:
	var l := []; if not afuera(): return l
	var H: Dictionary = j._hechos; var L: Dictionary = j.mundo.mapa.lugares
	for q in TRAER[va]: if not H.has("%s%d" % [q[0], va]): l.append({"clave": "%s%d" % [q[0], va], "p": j.mundo.lugar2(q[0]), "como": "mira"})
	for i in range(1, 5): if not H.has("carta%d" % i): var q: Array = L["truco%d" % i]; l.append({"clave": "carta%d" % i, "p": Vector2(q[0], q[-1]), "como": "mira"})
	for q in [["medidor", "medidor"], ["baul", "baul"]]: if not H.has(q[0]): l.append({"clave": q[0], "p": j.mundo.lugar2(q[1]), "como": "mira"})
	for q in ESCARBA: if not H.has(q[0]): l.append({"clave": q[0], "p": j.mundo.lugar2(q[1]), "como": "escarba", "da": q[2]})
	return l
func _cura(n: int) -> void: j.tomero.vida = mini(Iso5Ajustes.VIDAS, j.tomero.vida + n); j.son.toca("papel", 0.7)
func _cartas() -> int: return range(1, 5).filter(func(i): return j._hechos.has("carta%d" % i)).size()
func _carta(i: int) -> void: j._hechos["carta%d" % i] = true; j.son.toca("papel", 0.7); j.dice("c8Carta%d" % i); j.hud.cartel("CARTAS: %d DE 4" % _cartas())
func _habla(q: String, k: String) -> void:
	var c: Iso5Companero = casa[q]; j.tomero.mira = (c.pos - j.tomero.pos).normalized(); if not c.hace in ["sentado", "come"]: c.mira = -j.tomero.mira
	j.dice(k)

# ---------- adentro ----------
func _tapia() -> void:
	j.tomero.mira = _para_alla(0, 1).normalized(); _quieta = true; for i in 4: j.despues(0.25 + i * 0.55, func(): j.tomero.anima("culatazo", 1.3, 0.08, true); j.son.toca("martillo", 0.7))
	j.despues(2.5, func(): _quieta = false; j._hechos.tapiada = true; j.mundo.muestra("tapia", true); j.tomero._pone("libre"); _faltan())
func _faltan() -> void:
	var H: Dictionary = j._hechos; if va != 10 or H.has("c8Raya"): return
	j.hud.cartel("TAPIÁ LA VENTANA" if not H.has("tapiada") else "MIRÁ QUÉ HAY EN LA DESPENSA" if not H.has("c8Despensa") else "HABLÁ CON CLARA")
	if H.has("tapiada") and H.has("c8Despensa"): var p: Vector2 = j.mundo.casa(2.6, -5.6); clara.anda(p)
func _la_raya() -> void:
	_para(); clara._va = null; clara.mira = _para_alla(0, -1).normalized(); j.dice("c8Raya"); j.despues(0.4, func(): j.mundo.muestra("raya1", true); j.son.toca("papel", 0.8))
	j.al_callar(func(): _quieta = false; j.guarda(10); j.hud.cartel("ANDÁ A DORMIR"))
func _sale() -> void: j.son.toca("puerta-abre", 0.7); _etapa(va + 1, j.mundo.lugar2("puerta_out"))
func _vuelve() -> void:
	if not _alcanza(): j.dice("c8Falta%d" % va, false); return
	if _despiertos(7.0) > 0: j.hud.cartel("NO LOS LLEVES A LA CASA"); return
	j.son.toca("puerta-abre", 0.7); j.despues(0.8, func(): j.son.toca("puerta-cierra", 0.7)); _etapa(va + 1, j.mundo.casa(2.6, -1.6))
func _cena() -> void:
	_para(); j.funde(func():
		var M: Iso8Mundo = j.mundo; for q in CENA: _pon(q, CENA[q], "sentado" if q in ["clara", "madre"] else "come")
		for n in ["platos", "plato_demas", "vela"]: M.muestra(n, true)
		j.tomero.pos = M.casa(9.5, -3.7); j.tomero.mira = _para_alla(-1, 0).normalized(); j.perro.planta(M.casa(9.6, -2.2), _para_alla(-1, -0.6), "sentado"); j.perro.a("sentado", j.perro.pos); mira_a = M.lugar("mesa") + Vector3(0, 0.2, 0); j.tomero.visible = true
		j.despues(1.6, func(): j.dice("c8Cena"); j.al_callar(func(): j.despues(2.2, func(): _quieta = false; mira_a = null; j._hechos.cena = true; j.perro.modo = "sigue"; j.guarda(72); j.hud.cartel("ANDÁ A DORMIR")))))
func _se_van() -> void: _para(); j.son.toca("puerta-abre", 0.7); j.funde(func(): j.sigue_en("garibaldi", 0))

# ---------- afuera ----------
func _afuera() -> void:
	var M: Iso8Mundo = j.mundo; j.tomero.mira = Vector2(0, 1)
	var hay := {}; var hacen := {}; for i in HAY8[va].size(): var k := "s%d_%d" % [va, i]; var h: Array = HAY8[va][i]; hay[k] = h; hacen[k] = TAREAS8[va][i]; if not j._muertos.has(k): j.nuevo(h[0], M.alem(h[1], h[2]), "", k)
	j.pone_a_hacer(hacen, hay)
	if va == 21:
		var f: Array = M.mapa.lugares.fila; for i in fila.size(): fila[i].visible = true; fila[i].planta(Vector2(f[i * 2], f[i * 2 + 1]), (M.lugar2("camion") - Vector2(f[i * 2], f[i * 2 + 1])) if i == 0 else Vector2(f[i * 2 - 2] - f[i * 2], f[i * 2 - 1] - f[i * 2 + 1]))
		for i in HUYEN.size(): var h: Array = HUYEN[i]; j.despues(1.5 + h[3], func(): if va == 21: var c := huyen[i]; c.visible = true; c.planta(M.saca(M.alem(h[1], h[2]), 0.3), Vector2.LEFT); c.anda(M.alem(-104.0, h[2])))
	if va == 71:
		for i in _drones.size():
			var l: Array[Vector2] = []; for q in RONDAS8[i]: l.append(M.alem(q[0], q[1]))
			_drones[i].empieza(l)
		for i in tirados.size(): var c := tirados[i]; var q: Array = TIRADOS[i]; var p := M.alem(q[1], q[2]); c.visible = true; c.position = Vector3(p.x, M.piso(p.x, p.y), p.y); c.rotation = Vector3(0, i * 2.1, 0); c.anima("cae", 1.0, 0.0, true); c.ap.advance(c.dura("cae") - 0.05)
		for z in j.poseidos: var q: Array = hacen.get(z.get_meta("cual", ""), [""]); if q[0] == "tirado": var c := tirados[q[1]]; j.a_comer(z, Vector2(c.position.x, c.position.z))
	j.despues(0.8, func(): if afuera(): j.hud.cartel({21: "BUSCÁ COMIDA Y AGUA", 51: "BUSCÁ REMEDIOS EN LA FARMACIA", 71: "BUSCÁ PILAS EN EL TALLER DE RADIO"}[va]))
	if not j._hechos.has("ay%d" % va): j._hechos["ay%d" % va] = true; j.despues(4.4, func(): if afuera(): j.hud.ayuda({21: "El almacén está a media cuadra, para la derecha. En la mochila entran seis cosas. Lo que sobra en la calle también sirve: mirá, revisá, dejá que el perro busque.", 51: "La farmacia está en la otra cuadra, pasando Patricias Mendocinas.", 71: "El taller está al final, llegando a España. Los drones ven lo que tienen abajo: andá de árbol en árbol, o agachado por la acequia."}[va], 11.0))
func _la_mesa() -> void:
	var f: Array = j.mundo.mapa.lugares.fila; if _bot == null: _bot = j.una_botella()
	var p := Vector2(f[14] - 1.1, f[15] + 0.5); _bot.position = Vector3(p.x, j.mundo.piso(p.x, p.y) + 0.1, p.y); _bot.visible = va == 51 and not j._hechos.has("botella")
func _la_botella() -> void: j._hechos.botella = 1; j.tomero.botellas = 1; _bot.visible = false; j.son.toca("casquillo", 0.5); j.hud.ayuda(j.como_se_tira(), 9.0)
func _pregunta() -> void:
	_para(); for c in fila.slice(0, 4): c.mira = (j.tomero.pos - c.pos).normalized()
	j.dice("c8Fila"); j.al_callar(func(): j.hud.elegir([["DEJARLA", func(): _quieta = false; j._hechos.agua_no = true], ["LLEVAR DOS BIDONES", func(): _quieta = false; _toma("agua_si", "agua", 2)]]))
func _el_gato() -> void:
	var H: Dictionary = j._hechos; var n: int = [21, 51, 71].filter(func(k): return H.has("gato_%d" % k)).size(); if n == 3 or n > 0 and va == 80: H.gato3 = true
	var L: Iso8Mundo = j.mundo; var p := L.lugar({21: "gato1", 51: "gato2"}.get(va, "gato0")); if va == 71: p = L.lugar("difunta") + Vector3(1.6, 0, 0.6)
	gato.visible = afuera() or H.has("gato3"); gato.position = Vector3(p.x, L.alto(p.x, p.z) if afuera() else 0.85, p.z); gato.rotation.y = 0.7
func _al_gato() -> void: j._hechos["gato_%d" % va] = true; j.dice("c8Gato%d" % dia()); j.tomero.hacer("acaricia", 1.4)
## Un auto negro, limpio, cada día más cerca de la casa. No se explica nunca.
func _el_negro() -> void:
	var M: Iso8Mundo = j.mundo; var d := dia(); negro.visible = d in [2, 5, 7]; saco.visible = negro.visible; if not negro.visible: return
	var p := M.lugar2({2: "negro1", 5: "negro0", 7: "negro2"}[d]); negro.position = Vector3(p.x, M.alto(p.x, p.y), p.y); negro.rotation_degrees.y = -6.4 + (180.0 if d != 2 else 0.0); saco.position = negro.position + Vector3(0.2, 0.75, 0); var g := negro.rotation.y
	M._suma({"c": p, "m": Vector2(2.1, 0.85), "r": 0.0, "x": Vector2(cos(g), -sin(g)), "y": Vector2(sin(g), cos(g)), "alto": 1.3, "tipo": ""}); M._caminos()

func musica_() -> String: return "res://musica/%s.mp3" % ("encuentro" if va == 72 and _quieta else "noche" if not afuera() and va >= 70 else "tunuyan" if not afuera() else "miedo")
func avanza(dt: float) -> void:
	_t += dt; if j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso5Tomero = j.tomero; var H: Dictionary = j._hechos; j.son.musica(musica_(), 0.24 if not afuera() else 0.3)
	if not afuera():
		if _quieta or j._fundiendo: return
		var k: String = {10: "c8Llegan", 20: "c8Dia2", 22: "c8Vuelta1", 50: "c8Dia5", 52: "c8Vuelta2", 70: "c8Dia7", 72: "c8Pilas", 80: "c8Lista"}[va]
		if H.has(k) or _t < (5.0 if va == 10 else 1.6):
			if va in [72, 80] and H.get("hay", {}).get("pilas", 0) > 0 and not H.has("c8Bolso"): j.son.sigue("estatica", 0.05)
			return
		_quieta = true; if va == 80: mira_a = j.mundo.lugar("radio") + Vector3(-1.2, 0, 0); j.son.toca("radio", 0.7)
		j.dice(k); if va == 22: j.al_callar(func(): j.dice("c8AguaSi" if H.has("agua_si") else "c8AguaNo"))
		j.al_callar(func(): j.despues(0.05, func(): j.al_callar(_ya_hablaron)) if va == 22 else _ya_hablaron()); return
	for d in _drones: d.avanza(dt)
	for c in huyen: if c.visible and c._va == null: c.visible = false
	if not H.has("sigilo") and _t > 17.0 and not j.hud.hablando() and _despiertos(12.0) == 0: H.sigilo = true; j.hud.ayuda(j.como_se_hace(), 11.0)
	if va == 21: _la_gente(T, H)
	elif va == 51 and _t > 3.0 and not H.has("c8Nadie") and not j.hud.hablando() and T.pos.distance_to(j.mundo.lugar2("puerta_out")) > 7.0: j.dice("c8Nadie")
	elif va == 71: _la_noche(T, H)
	if not _quieta and j.perro.modo == "sigue" and va != 71 and _despiertos(9.0) == 0: j.perro.descubre(9.0, true)
	for x in [-30.0, 20.0, 62.0]: if absf(T.pos.x - x) < 2.0 and not H.has("g%d_%d" % [va, x]) and _despiertos(12.0) == 0 and not _quieta: H["g%d_%d" % [va, x]] = true; j.guarda(va)
func _ya_hablaron() -> void:
	_quieta = false; mira_a = null; j.guarda(va)
	match va:
		10: _faltan(); j.hud.ayuda("Palanca izquierda: caminar. La lupa acerca la cámara. El botón grande hace lo que dice." if j.controles.dedos else "WASD: caminar. E: hacer lo que dice. V o la rueda: acercar la cámara.", 8.0)
		22, 52: j.hud.cartel("ANDÁ A DORMIR"); if va == 22: clara.mira = _para_alla(0, -1).normalized()
		20, 50, 70: j.hud.cartel("SALÍ POR LA PUERTA")
		72: j.hud.cartel("SENTATE A LA MESA")
		80: _ya_tiene_el_bolso()
## Cuando la lista termina, ella ya está en la puerta.
func _ya_tiene_el_bolso() -> void:
	_quieta = true; clara.planta(j.mundo.casa(3.7, -1.5), _para_alla(-0.3, 1).normalized()); var b: MeshInstance3D = j.mundo.objetos.bolso; b.visible = true; mira_a = Vector3(clara.pos.x, 0.9, clara.pos.y)
	j.despues(1.5, func(): j.dice("c8Bolso"); j.al_callar(func(): _quieta = false; mira_a = null; j.guarda(80); j.hud.cartel("SALÍ CON CLARA")))
func _la_gente(T: Iso5Tomero, H: Dictionary) -> void:
	if H.has("c8Huyen") or j.hud.hablando(): return
	for c in huyen: if c.visible and c.pos.distance_to(T.pos) < 4.0: j.dice("c8Huyen"); return
## Al que se lo estaba comiendo le queda la vista en lo que se lleva la luz.
func _se_lo_sacan(c: Iso5Cuerpo) -> void: var p := Vector2(c.position.x, c.position.z); for z in j.poseidos: if z is IsoSPoseido and z.tarea == "come" and z.cosa.distance_to(p) < 0.5: z.ocupa("mira", p)
func _la_noche(T: Iso5Tomero, H: Dictionary) -> void:
	for d in _drones:
		var l := d.foco.distance_to(T.pos)
		if l < 16.0 and not H.has("c8Drones") and not j.hud.hablando(): j.dice("c8Drones")
		if l < Iso8Ajustes.DRON_AVISA and d.alerta <= 0.0 and j.perro._voz <= 0.0 and j.perro.activo: j.perro._voz = 5.0; j.son.toca("perro-grune", 0.7, j.perro.pos)
		if d.cuerpo == null and d.alerta <= 0.05 and l < 22.0: for c in tirados: if c.visible and Vector2(c.position.x, c.position.z).distance_to(d.foco) < 7.0 and Vector2(c.position.x, c.position.z).distance_to(T.pos) > 5.0 and not _drones.any(func(o): return o.cuerpo == c): d.levanta(c); _se_lo_sacan(c); break
	if not H.has("c8Levanta") and _drones.any(func(d): return d.cuerpo != null and d._sube > 3.0 and d.foco.distance_to(T.pos) < 18.0) and not j.hud.hablando(): j.dice("c8Levanta")
