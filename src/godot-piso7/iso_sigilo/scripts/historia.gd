class_name IsoSHistoria
extends Iso5Historia
## Tres maneras de probar lo nuevo, todas en la cuadra del almacén de suelas: entrar y salir sin que lo vean, mirarlos moverse y pelear para verlos caer. Sin diálogos nuevos.

## Los que están: tipo, x, z, qué hace, qué mira (o por dónde da vueltas).
const FUEGO := Vector2(-92.8, 24.6)
const HAY_ := [["poseido", -90.7, 25.6, "mira", FUEGO], ["gordo", -92.2, 22.5, "mira", FUEGO], ["viejita", -94.9, 25.3, "mira", FUEGO],
	["poseido", -103.7, 19.2, "come", Vector2(-104.4, 18.8)], ["mujer", -105.0, 18.1, "come", Vector2(-104.5, 18.7)],
	["mujer", -91.6, 5.75, "golpea", Vector2(-91.6, 4.9)],
	["poseido", -99.0, 9.5, "vaga", [Vector2(-99.0, 9.5), Vector2(-88.0, 9.4), Vector2(-86.5, 14.5), Vector2(-96.0, 13.4)]],
	["poseido", -87.0, 18.5, "vaga", [Vector2(-87.0, 18.5), Vector2(-77.5, 20.0), Vector2(-79.0, 14.5)]],
	["mujer", -76.5, 9.0, "vaga", [Vector2(-76.5, 9.0), Vector2(-70.5, 8.2), Vector2(-72.0, 14.8)]],
	["gordo", -67.2, 9.4, "nada", Vector2.ZERO], ["viejita", -113.0, 21.0, "vaga", [Vector2(-113.0, 21.0), Vector2(-107.0, 23.0)]]]
## Los que hay para mirar de cerca.
const MUESTRA := [["poseido", -99.5, 20.5, "vaga", [Vector2(-99.5, 20.5), Vector2(-88.0, 19.0), Vector2(-90.0, 14.5)]], ["viejita", -97.0, 13.5, "vaga", [Vector2(-97.0, 12.0), Vector2(-88.0, 12.8), Vector2(-94.0, 18.0)]], ["mujer", -90.0, 17.5, "vaga", [Vector2(-86.0, 17.0), Vector2(-97.0, 18.6)]], ["gordo", -87.5, 21.5, "vaga", [Vector2(-87.5, 21.0), Vector2(-96.0, 21.0)]], ["poseido", -90.8, 25.6, "mira", FUEGO], ["poseido", -103.7, 19.2, "come", Vector2(-104.4, 18.8)], ["mujer", -105.0, 18.1, "come", Vector2(-104.5, 18.7)], ["poseido", -91.6, 5.75, "golpea", Vector2(-91.6, 4.9)]]
var modo := 0 ## 0 sigilo, 1 mirar, 2 pelea
var tanda := 0
var _pasa_t := 0.0
var _corre_t := 0.0
var vistos := 0 ## cuántas veces lo vieron

func arma(juego: Node) -> void: j = juego; remate = "SALISTE"
func sin_fal() -> bool: return true
func desde(cual: int) -> Dictionary: return {"pos": [Vector2(-114.5, 12.5), Vector2(-94.0, 16.5), Vector2(-92.0, 17.0)][cual], "va": cual, "hechos": {}, "muertos": {}, "cartuchos": [10, 24, 70][cual], "balas": 12}
func acomoda(donde: int) -> void:
	va = donde; modo = donde; _t = 0.0; tanda = 0; _pasa_t = 1.5; mira_a = null; guia = null; _quieta = false; j.limpia(); j.tomero.botellas = int(j._hechos.get("botella", 0)); _pone_botella(); j.tomero.agachado = modo == 0; vistos = int(j._hechos.get("vistos", 0))
	if modo < 2: for h in HAY_ if modo == 0 else MUESTRA: _planta(h)
	if modo < 2: j.un_muerto(Vector2(-104.4, 18.7))
	match modo:
		0: j.despues(0.6, func() -> void: if va == 0: j.hud.cartel("SALÍ POR LA GALERÍA" if j._hechos.has("c5RelojCartuchos") else "ENTRÁ AL ALMACÉN SIN QUE TE VEAN")); j.despues(4.2, func() -> void: if va == 0 and not j._hechos.has("c5RelojCartuchos"): j.hud.ayuda(_como_se_hace(), 13.0))
		1: j.despues(0.6, func() -> void: if va == 1: j.hud.cartel("NO TE VEN: ACERCATE Y MIRALOS")); j.despues(4.2, func() -> void: if va == 1: j.hud.ayuda("Con la lupa los ves de más cerca. Si les tirás o los empujás, reaccionan." if j.controles.dedos else "V o la rueda: acercar. Si les tirás o los empujás, reaccionan. Por atrás, E: matar.", 10.0))
		2: j.hud.cartel("PELEÁ: CADA UNO CAE DISTINTO")
func _como_se_hace() -> String:
	if j.controles.dedos: return "Agachado hacés menos ruido y les cuesta más verte. Si no te vio, acercate por la espalda: TIRAR pasa a ser ATACAR."
	if j.controles.palanca: return "B: agacharte. Agachado hacés menos ruido y les cuesta más verte. Si no te vio, acercate por la espalda y matalo con A."
	return "C: agacharte. Agachado hacés menos ruido y les cuesta más verte. Si no te vio, acercate por la espalda y matalo con E."
func _planta(h: Array) -> void:
	var z: IsoSPoseido = j.nuevo(h[0], Vector2(h[1], h[2]), ""); var r: Array[Vector2] = []; if h[4] is Array: r.assign(h[4])
	z.ocupa(h[3], h[4] if h[4] is Vector2 else r[0], r); z.fantasma = modo == 1
func lugares() -> Array:
	var l := []; if j.puede_ahorcar(): var z: IsoSPoseido = j.tomero.de_espaldas(); l.append([z.position + Vector3(0, 1.5, 0), 9.0, "MATAR", j.tomero.ahorca]); return l
	if modo == 0 and not j._hechos.has("botella"): l.append([Vector3(MESA.x, 1.0, MESA.y), 1.5, "BOTELLA", _la_botella])
	if modo == 0 and not j._hechos.has("c5RelojCartuchos"): l.append([j.mundo.lugar("mostrador"), 1.7, "REVISAR", _agarro])
	if modo == 0 and j._hechos.has("c5RelojCartuchos"): var g: Vector2 = j.mundo.lugar2("galeria"); l.append([Vector3(g.x, 1.0, g.y + 0.8), 2.4, "SALIR", _salio])
	return l
## La única que hay: en una mesa de la vereda del café. Sirve para una sola cosa, sacar a los que tapan el paso.
const MESA := Vector2(-109.632, 8.616)
var _brillo := 0.0
var _bot: Node3D
func _pone_botella() -> void:
	if _bot == null: _bot = j.una_botella(); _bot.position = Vector3(MESA.x, 1.0, MESA.y)
	_bot.visible = modo == 0 and not j._hechos.has("botella")
func _la_botella() -> void:
	j._hechos.botella = 1; j.tomero.botellas = 1; _bot.visible = false; j.son.toca("casquillo", 0.5); j.hud.ayuda("Es una sola. Sostené BOTELLA, arrastrá hasta donde tiene que caer y soltá: van a ir a mirar ahí." if j.controles.dedos else "Es una sola. Sostené LB, elegí con la palanca derecha dónde cae y soltá: van a ir a mirar ahí." if j.controles.palanca else "Es una sola. Sostené G, elegí con el mouse dónde cae y soltá: van a ir a mirar ahí.", 9.0)
func _agarro() -> void:
	j.dice("c5RelojCartuchos"); _da(8); j._hechos.botella = j.tomero.botellas; j._hechos.vistos = vistos; j.guarda(0); j.al_callar(func() -> void: j.hud.cartel("AHORA SALÍ POR LA GALERÍA, PARA LA DERECHA"))
func _salio() -> void: remate = "NADIE TE VIO" if vistos == 0 else "SALISTE"; j.son.toca("puerta-abre", 0.6); j.fin()
func lo_vieron() -> void: vistos += 1
func avanza(dt: float) -> void:
	_t += dt; if j._muerto > 0.0 or j.acaba > 0.0: return
	_brillo -= dt; if _brillo < 0.0 and _bot and _bot.visible: _brillo = 1.6; j.chispas.salta(_bot.position + Vector3(0, 0.28, 0), 1, Color("e8ffe0"), 0.05, Vector3.UP, 0.3, 1.8, 0.0) # un destello, para que se vea
	_corre_t = 3.0 if _despiertos(20.0) > 0 else _corre_t - dt; j.son.musica("res://musica/horda.mp3" if _corre_t > 0.0 else "res://musica/miedo.mp3", 0.28)
	if modo == 2 and j.poseidos.filter(func(z): return z.vivo()).size() <= (0 if tanda < 2 else 2): _pasa_t -= dt; if _pasa_t <= 0.0: _tanda()
func _tanda() -> void:
	tanda += 1; _pasa_t = 1.6; j.tomero.vida = mini(Iso5Ajustes.VIDAS, j.tomero.vida + 2); var n := mini(3 + tanda, 8)
	for k in n: var a := randf() * TAU; var p: Vector2 = j.tomero.pos + Vector2(cos(a) * 11.0, sin(a) * 6.0); p.y = clampf(p.y, 9.0, 27.0); j.nuevo(["poseido", "mujer", "poseido", "gordo", "poseido", "viejita", "mujer", "poseido"][k], p, "").viene()
	if tanda == 1: j.hud.ayuda("Tirales, pegales, empujalos. Los que no mueren se levantan." , 7.0)
