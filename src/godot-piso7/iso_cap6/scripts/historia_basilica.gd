class_name Iso6HistoriaBasilica
extends Iso6Historia
## La basílica de San Francisco por dentro: fray Agustín las recibe, duermen en la sacristía, preguntan por Clara mientras anochece, traban la puerta con los bancos, y aguantan hasta que hay que tocar la campana del patio.
## Los tiempos y los números son los del capítulo publicado (src/godot-piso7/scripts/basilica.gd).
## va: 20 entra, 21 se despertaron, 22 la puerta principal, 23 la horda, 24 le dio la pistola al fraile, 25 en la sacristía, 26 sonó la campana.

const CORRIDO := Vector2(63.0, 15.5) ## la puerta principal
const ALTAR := Vector2(20.3, 15.5)
const BIBLIA := Vector2(25.2, 18.2)
const A_LA_SACRISTIA := Vector2(18.0, 24.7) ## del lado de la nave
const A_LA_NAVE := Vector2(16.0, 24.7)
const A_LA_CALLE := Vector2(13.9, 27.3)
const AL_PATIO := Vector2(5.5, 17.7)
const SOGA := Vector2(10.9, 8.4)
const CAMPANA := Vector2(10.4, 7.6)
const FRAILE := Vector2(57.0, 14.2)
const PREGUNTA := [["oficinista", Vector2(43.6, 23.3), Vector2(0.2, -1), "quieto"], ["joven", Vector2(36.4, 7.0), Vector2(0.3, 1), "quieto"], ["obrero", Vector2(51.0, 6.6), Vector2(-0.5, 1), "quieto"]]
const OTROS := [["viejo", Vector2(39.6, 25.7), Vector2(1, 0), "duerme"], ["madre", Vector2(33.2, 24.0), Vector2(0.5, 0.8), "sentado"], ["rubia", Vector2(46.6, 24.6), Vector2(-0.6, -0.8), "quieto"], ["senora", Vector2(27.7, 16.6), Vector2(-1, 0), "reza"]]
const PELEADORES := [["muchacho", Vector2(28.0, 19.4), Vector2(-0.7, -0.7), "quieto", Vector2(1.6, 2.2)], ["padre", Vector2(34.4, 23.2), Vector2(-0.4, 1), "quieto", Vector2(1.2, -2.2)]]
const HERIDOS := [["marido", Vector2(30.6, 26.3), Vector2(1, 0)], ["esposa", Vector2(49.6, 25.6), Vector2(-1, 0.1)]]
const BANCOS := [[Vector2(57.0, 11.0), Vector2(61.6, 15.5)], [Vector2(57.0, 20.0), Vector2(60.95, 15.5)], [Vector2(54.6, 11.0), Vector2(60.3, 15.5)]] ## dónde están y dónde terminan
const TIROS := ["UNO", "DOS", "TRES", "CUATRO", "CINCO", "SEIS", "SIETE", "OCHO"]
const SOL := [Vector3(2.6, 1.95, 1.15), Vector3(2.5, 1.25, 0.5), Vector3(1.2, 0.85, 1.15), Vector3(0.75, 1.0, 1.8)] ## tarde, sol bajo, crepúsculo y noche: el sol, y la claridad pareja
const PAREJA := [Vector3(0.46, 0.41, 0.40), Vector3(0.36, 0.28, 0.26), Vector3(0.22, 0.185, 0.225), Vector3(0.115, 0.12, 0.165)]

var fraile: Iso6Companero
var muchacho: Iso6Companero
var vecino: Iso6Companero
var senora: Iso6Companero
var refugiados: Array[Iso6Companero] = []
var preguntas: Array[Iso6Companero] = []
var _es := 0.0 ## la hora: 0 tarde, 1 noche
var _espera := INF ## lo que falta para la tercera trompeta
var _busca := false ## fray Agustín corre a buscarla
var _cerro := false
var _bancos := 3 ## los que quedan
var _arrima := -1 ## el que está empujando
var _de := Vector2.ZERO
var _en := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _vuelan := -1.0
var _aguanta := 1.0
var _techo := 1.0
var _entra_t := 0.0
var _atras_t := 0.0
var _llegaron := 0
var _van_tiros := 0
var _tiro_t := 0.0
var _callo_t := -1.0
var _camp := 0
var _soga_t := 0.0
var _hamaca := 0.0
var _heridos: Array[Iso6Poseido] = []
var _golpe_t := 0.0
var _sola := 0 ## las campanadas que da sola
var _soga: MeshInstance3D
var _campana: MeshInstance3D
var _baja_soga := 0.0

func arma(juego: Node) -> void:
	super(juego); _espe(); fraile = _uno("fraile", Vector2.ZERO, Vector2.RIGHT, Vector2(1.8, 0.2))
	for q in PREGUNTA: preguntas.append(_uno(q[0]))
	for q in OTROS: refugiados.append(_uno(q[0]))
	senora = refugiados[3]; muchacho = _uno("muchacho", Vector2.ZERO, Vector2.RIGHT, PELEADORES[0][4]); vecino = _uno("padre", Vector2.ZERO, Vector2.RIGHT, PELEADORES[1][4]); refugiados.append_array(preguntas); refugiados.append(espe)
	var M: Iso6Adentro = j.mundo; _campana = M.piezas.campana; _soga = M.piezas.soga; _campana.position = Vector3(CAMPANA.x, 3.95, CAMPANA.y); _soga.position = Vector3(SOGA.x, 3.9, SOGA.y)

func desde(cual: int) -> Dictionary:
	var g := {"pos": [Vector2(61.0, 15.5), Vector2(9.6, 24.6), Vector2(58.0, 15.8), Vector2(58.4, 15.5), Vector2(14.6, 24.7)][cual], "mira": Vector2.LEFT if cual != 2 and cual != 3 else Vector2.RIGHT, "va": 20 + cual + (1 if cual == 4 else 0), "hechos": {}, "muertos": {}, "lleva": {"pistola": cual < 4, "con_revolver": cual == 4, "cargada": Iso6Ajustes.BALAS, "balas": Iso6Ajustes.SUELTAS, "tambor": Iso6Ajustes.TAMBOR, "balas38": Iso6Ajustes.SUELTAS38, "botiquin": 1}}
	if cual > 0: g.hechos.c6Adentro = true; g.hechos.c6Durmio = cual > 1
	if cual == 1: g.hechos.erase("c6Durmio")
	return g
func acomoda(donde: int) -> void:
	super(donde); var M: Iso6Adentro = j.mundo; if donde == 24: va = 25
	_espera = INF; _busca = false; _cerro = donde == 23; _bancos = 0 if donde == 23 else 3; _arrima = -1; _vuelan = -1.0; _aguanta = 1.0; _techo = 1.0; _entra_t = 0.0; _atras_t = 0.0; _llegaron = 0; _van_tiros = 0; _tiro_t = 0.0; _callo_t = -1.0; _camp = 0; _soga_t = 0.0; _hamaca = 0.0; _heridos.clear(); _golpe_t = 0.0; _sola = 0; j.hud.puerta = -1.0; M.olvida(); M.ahi = ""
	_es = 0.0 if donde == 20 else Iso6Ajustes.ANOCHECE[_preguntados()] if donde == 21 else 0.88 if donde == 22 else 1.0; M.gastan = 1.0
	for i in 3: _en[i] = BANCOS[i][1 if _cerro else 0]; _pone_banco(i, 0.0)
	for q in ["puerta1", "puerta2"]: M.abre(q, not _cerro and va < 25, true); M.puertas[q].erase("falta")
	M.abre("sacristia", va < 25, true); M.abre("patio", false, true); M.abre("calle", false, true)
	fraile.planta(FRAILE, Vector2(1, 0.2)); fraile.armado(false); fraile.sigue = false; fraile.apura = 1.25
	for i in 3: preguntas[i].planta(PREGUNTA[i][1], PREGUNTA[i][2], PREGUNTA[i][3])
	for i in 4: refugiados[i].planta(OTROS[i][1], OTROS[i][2], OTROS[i][3])
	for i in 2: var c: Iso6Companero = [muchacho, vecino][i]; c.planta(PELEADORES[i][1], PELEADORES[i][2]); c.sigue = false; c.armado(false)
	for o in amigos: o.visible = true; o.apura = 1.25
	refugiados[2].visible = j.con_rubia
	for h in HERIDOS: var z: Iso6Poseido = j.nuevo(h[0], h[1], "herido"); z.pos = h[1]; z.mira = h[2]; z.tira_(); _heridos.append(z)
	_con_espe()
	match va:
		21: if not _hecho("c6Durmio"): _despiertan()
		22, 23: _al_altar(true)
		25: _al_altar(true); _en_la_sacristia()
	if va == 23: _empieza_la_horda()
	if va == 22: j.hud.cartel("A LA PUERTA PRINCIPAL")

# ---------- la luz: de la tarde a la noche ----------
func _con_la_hora(l: Array) -> Vector3: return l[0].lerp(l[1], _es / 0.35) if _es < 0.35 else l[1].lerp(l[2], (_es - 0.35) / 0.35) if _es < 0.7 else l[2].lerp(l[3], (_es - 0.7) / 0.3)
func hora() -> Dictionary: return {"dia": _con_la_hora(PAREJA) * 1.15, "C_LUNA": _con_la_hora(SOL) * 0.62, "LUNA": Vector3(0.90, lerpf(0.46, 0.26, minf(1.0, _es / 0.6)) if _es < 0.7 else 0.42, -0.17).normalized()}
func noche() -> float: return lerpf(0.10, 0.95 if j.mundo.cuarto(j.josefa.pos) == "patio" else 0.55, _es) # al patio le da la luna
func miedo() -> float: return 0.35 if va in [23, 24] else 0.0
func luces() -> Array:
	var l := []; var M: Iso6Adentro = j.mundo; var ab: float = maxf(M.puertas.puerta1.va, M.puertas.puerta2.va)
	if ab > 0.05: var c := _con_la_hora(SOL) * 0.75 * ab; l.append([Vector3(65.4, 2.4, 15.5), 11.0, Color(c.x, c.y, c.z), Rect2(17, 3, 51, 25)])
	return l
func sombras() -> Array:
	var l: Array = amigos.filter(func(o): return o.visible) + j.poseidos.filter(func(z): return z.vivo()); l.sort_custom(func(a, b): return a.pos.distance_squared_to(j.josefa.pos) < b.pos.distance_squared_to(j.josefa.pos)); return l.slice(0, 2).map(func(o): return Vector4(o.pos.x, o.pos.y, 0.2, 1.5))

# ---------- lo que se puede usar ----------
func _alto(p: Vector2, y := 1.1) -> Vector3: return Vector3(p.x, y, p.y)
func lugares() -> Array:
	var l := []; var M: Iso6Adentro = j.mundo; if quieta(): return l
	if va <= 21:
		if not _busca: l.append([_alto(CORRIDO + Vector2(-0.6, 0)), 1.5, "SALIR", func(): j.dice("c6NoSalir", false)])
		l.append([_alto(Vector2(36, 4.4)), 1.9, "MAUSOLEO", func(): j.dice("c6Mausoleo", false)])
		l.append([_alto(Vector2(11.6, 24.6)), 1.5, "DORMIR", _duermen]); l.append([_alto(Vector2(9.7, 18.0)), 1.0, "CUADRO", _cuadro]); l.append([_alto(Vector2(11.7, 18.0)), 1.0, "CAJONERA", _cajonera])
		for q in [[A_LA_CALLE, "CALLE"], [AL_PATIO, "PATIO"]]: l.append([_alto(q[0]), 1.2, q[1], func(): j.son.toca("puerta-cerrada", 0.7)])
	match va:
		20: if _hecho("c6Adentro"): l.append([fraile.position + Vector3(0, 1.1, 0), 1.8, "HABLAR", func(): _habla(fraile, "c6FraileOtra", _elige_si_descansa)])
		21:
			if not _busca:
				l.append([_alto(BIBLIA), 1.5, "BIBLIA", func(): j.hud.mostrar_pagina(j.dialogos.c6Versiculo[0], func(): j.dice("c6Biblia", false))]); l.append([_alto(Vector2(48, 4.6)), 1.7, "CONFESIONARIO", func(): j.dice("c6Confesionario", false)])
				for i in 3: l.append([_alto(PREGUNTA[i][1]), 1.7, "PREGUNTAR", _pregunta.bind(i)])
				if _espera < 0.0: l.append([senora.position + Vector3(0, 1.0, 0), 1.6, "HABLAR", _la_tercera])
		22, 23:
			if not _cerro: l.append([_alto(CORRIDO + Vector2(-0.8, 0)), 2.6, "CERRAR", _cierra])
			elif _arrima < 0 and _aguanta > 0.0:
				if _bancos > 0 and (va == 22 or _aguanta < _techo - 0.05): var i := _otro_banco(); l.append([_alto(_en[i] + Vector2(-0.4, 0), 0.8), 2.4, "TRABAR · %d" % _bancos, _tapia.bind(i)])
				elif va == 23 and _aguanta < _techo - 0.05: l.append([_alto(Vector2(_adelante(), 15.5)), 2.4, "SOSTENER", _sostiene])
		25, 26:
			if va == 25 and _hecho("c6Quedate"): l.append([_alto(A_LA_CALLE), 1.4, "CALLE", func(): j.dice("c6Calle", false)])
			if va == 25 and _hecho("c6Quedate") and _soga_t <= 0.0 and _camp < Iso6Ajustes.TIRONES: l.append([_alto(SOGA, 1.6), 1.7, "TOCAR", _toca])
			if va == 26 and _hecho("c6SeFueron"): l.append([_alto(A_LA_CALLE), 1.6, "CALLE", _a_la_calle])
	return l

# ---------- la tarde ----------
func _preguntados() -> int: return range(3).filter(func(i): return _hecho("c6Pide%d" % i)).size()
func _elige_si_descansa() -> void:
	_escena = true; j.hud.elige([["DESCANSAR", func(): _escena = true; j.funde(func(): j.josefa.pos = Vector2(10.4, 24.6); _descansan())], ["TODAVÍA NO", func(): _escena = false; j.hud.cartel("LAS FRAZADAS ESTÁN EN LA SACRISTÍA")]])
func _duermen() -> void: _escena = true; j.funde(_descansan)
## Se acuestan en la sacristía: vuelven a estar enteras, y queda guardado.
func _descansan() -> void:
	j.josefa.vida = Iso6Ajustes.VIDAS; espe.vida = Iso6Ajustes.ESPE_VIDAS; j.josefa.mira = Vector2.LEFT
	if va == 21: _con_espe(); _escena = false; j.guarda(21); j.guarda_en_la_cama(); return
	va = 21; _es = Iso6Ajustes.ANOCHECE[0]; j.guarda(21); j._negro = 1.0; j.guarda_en_la_cama(); _despiertan()
func _despiertan() -> void: _con_espe(); espe.planta(Vector2(9.2, 25.6), Vector2(0.6, -0.8)); espe.sigue = false; j.josefa.mira = (espe.pos - j.josefa.pos).normalized(); _escena = true; j.despues(1.6, func(): j.dice("c6Durmio"); j.al_callar(func(): _escena = false; espe.sigue = true; j.guarda(21); j.hud.cartel("PREGUNTÁ POR CLARA EN LA NAVE")))
func _cuadro() -> void: j.hud.mostrar_foto("res://iso_cap6/arte/cuadro-1861.png", func(): espe.mira = (Vector2(10.6, 16.0) - espe.pos).normalized(); j.dice("c6Cuadro", false))
func _cajonera() -> void:
	if _hecho("c6Cajonera"): j.dice("c6Vacio", false); return
	j.josefa.hacer("toma0", 0.6, func(): j.dice("c6Cajonera"); _da("balas38", Iso6Ajustes.CAJONERA, "%d BALAS DEL .38" % Iso6Ajustes.CAJONERA))
func _pregunta(i: int) -> void:
	var o := preguntas[i]; if _hecho("c6Pide%d" % i): j.dice("c6PideOtra", false); return
	espe.mira = (o.pos - espe.pos).normalized(); _habla(o, "c6Pide%d" % i, func():
		var n := _preguntados(); j.hud.cartel("%d DE 3" % n); if n < 3: j.guarda(21)
		if n == 2: _espera = 3.0
		if n == 3: j.despues(0.7, func(): j.dice("c6Capaz"); j.al_callar(func(): j.despues(3.0, func(): _golpean(0.9); _busca = true))), true)
func _la_tercera() -> void: if not _hecho("c6Tercera"): _espera = INF; senora.hace = "habla"; j.dice("c6Tercera"); j.al_callar(func(): senora.hace = "reza")

func avanza(dt: float) -> void:
	super(dt); var M: Iso6Adentro = j.mundo; _golpe_t = maxf(0.0, _golpe_t - dt); _soga_t -= dt; if _callo_t >= 0.0: _callo_t += dt
	_mueve_soga(dt); _bancos_avanzan(dt); M.gastan = lerpf(1.0, 0.86, _es / 0.5) if _es < 0.5 else lerpf(0.86, 0.72, (_es - 0.5) * 2.0)
	if j._muerto > 0.0 or j.acaba > 0.0: return
	var horda := va in [23, 24, 25] or va == 26 and not _hecho("c6SeFueron"); j.son.musica("res://musica/lacrimosa.mp3" if horda else "res://musica/miedo.mp3" if va == 22 else "res://musica/basilica.mp3", 0.34); j.son.baja_musica((0.12 if _callo_t >= 0.0 and _callo_t < 5.0 else 0.19) if _camp > 0 else 0.34 if va != 24 else 0.4)
	if va < 23 and M.cuarto(j.josefa.pos) != "patio": j.son.sigue("murmullo", 0.3 if va < 22 else 0.14)
	if quieta(): return
	var T: Iso6Josefa = j.josefa; var c := M.cuarto(T.pos)
	match va:
		20: if not _hecho("c6Adentro") and _t > 0.8 and T.pos.distance_to(fraile.pos) < 4.6: _habla(fraile, "c6Adentro", func(): j.guarda(20); _elige_si_descansa(), true)
		21: _la_tarde(dt, T, c)
		22:
			_es = move_toward(_es, 1.0, dt * 0.05); if not _cerro: _t = 0.0; return
			if _golpe_t <= 0.0: _golpe_t = 4.5; _golpean(0.5)
			if _bancos == 0 and _arrima < 0 or _t > 40.0 and _arrima < 0: _empieza_la_horda()
		23: _resisten(dt)
		24: _corren(dt, T, c)
		25: _en_el_patio(dt, T, c)
		26: _se_van(dt, T, c)
func _la_tarde(dt: float, T: Iso6Josefa, c: String) -> void:
	if c == "nave": _es = move_toward(_es, Iso6Ajustes.ANOCHECE[_preguntados()], dt * 0.022)
	if _espera != INF:
		var antes := _espera; _espera -= dt; if _espera <= 0.0 and antes > 0.0: j.son.toca("trompeta", 0.8); j.sacude(1.5)
		if _espera < -4.0 and c == "nave" and T.pos.distance_to(senora.pos) < 7.0 and not j.hud.hablando(): _la_tercera()
	if _busca and c == "nave":
		var d: float = fraile.pos.distance_to(T.pos); fraile.apura = 3.4
		if d < 1.7: _busca = false; fraile._va = null; fraile.apura = 1.25; _habla(fraile, "c6Ayuda", func(): va = 22; _t = 0.0; _al_altar(); j.guarda(22); j.hud.cartel("A LA PUERTA PRINCIPAL"), true)
		else: fraile.anda(T.pos + (fraile.pos - T.pos).normalized() * 1.2)

# ---------- la puerta y los bancos ----------
## Los demás se juntan contra el altar, y los tres que pueden pelear van para la puerta. ya: están ahí de entrada.
func _al_altar(ya := false) -> void:
	for i in refugiados.size():
		var o := refugiados[i]; var p: Vector2 = j.mundo.saca(Vector2(20.4 + (i % 3) * 1.15, 19.4 + floorf(i / 3) * 1.25), 0.3); o.sigue = false; o.apura = 2.9
		if ya: o.planta(p, Vector2(1, -0.2), "tapa" if o.ap.has_animation("tapa") else "asustada")
		else: o.anda(p, func(): o.hace = "tapa" if o.ap.has_animation("tapa") else "asustada"; o.mira = Vector2(1, -0.2))
	for q in [[muchacho, Vector2(56.0, 13.6)], [vecino, Vector2(56.0, 18.0)], [fraile, Vector2(60.0, 13.9)]]:
		var o: Iso6Companero = q[0]; o.sigue = false; o.apura = 3.2; if q[0] != fraile: o.armado(true)
		if ya: o.planta(q[1], Vector2(1, 0), "quieto")
		else: o.anda(q[1], func(): o.hace = "quieto"; o.mira = Vector2(1, 0))
func _golpean(vol: float) -> void: j.son.toca("portazos", vol, null if vol > 0.7 else CORRIDO); for q in ["puerta1", "puerta2"]: j.mundo.puertas[q]["tiembla"] = 1.0; if j.mundo.cuarto(j.josefa.pos) == "nave" and vol > 0.6: j.sacude(1.0)
## Entre los dos, una hoja cada uno.
func _cierra() -> void:
	_escena = true; j.josefa.pos = Vector2(61.0, 16.5); j.josefa.mira = Vector2.RIGHT; fraile.planta(Vector2(61.0, 14.5), Vector2.RIGHT, "aguanta"); j.son.toca("puerta-cierra", 0.9); for q in ["puerta1", "puerta2"]: j.mundo.abre(q, false)
	j.josefa.hacer("sostiene", 1.3, func(): _cerro = true; _t = 0.0; _escena = false; _golpe_t = 2.0; j.son.toca("portazo", 0.8); j.sacude(1.5); j.hud.cartel("3 BANCOS PARA TRABARLA"); fraile.hace = "aguanta"; fraile.anda(Vector2(61.2, 13.4), func(): fraile.mira = Vector2.RIGHT))
func _otro_banco() -> int: return 3 - _bancos
func _adelante() -> float: return 62.2 - (3 - _bancos) * 0.66 - 0.45
func _pone_banco(i: int, gira: float) -> void:
	var n: MeshInstance3D = j.mundo.piezas["b%d" % (i + 1)]; n.position = Vector3(_en[i].x, 0, _en[i].y); n.rotation = Vector3(0, gira, 0); if _arrima != i and _vuelan < 0.0: j.mundo.bloquea("b%d" % (i + 1), Rect2(_en[i] - Vector2(0.27, 1.5), Vector2(0.54, 3.0)))
## Se pone detrás del banco y lo empuja hasta la puerta.
func _tapia(i: int) -> void: _arrima = i; _de = _en[i]; j.josefa.hacer("banco", Iso6Ajustes.BANCO_TARDA); j.josefa.mira = Vector2.RIGHT; j.son.toca("arrastre", 0.9); j.mundo.bloquea("b%d" % (i + 1))
func _bancos_avanzan(dt: float) -> void:
	var T: Iso6Josefa = j.josefa
	if _arrima >= 0:
		if T.estado != "hace": var queda := _arrima; _arrima = -1; _pone_banco(queda, 0.0); return # la cortaron: queda donde llegó
		var k := smoothstep(0.0, 1.0, clampf(T.t / (Iso6Ajustes.BANCO_TARDA - 0.1), 0.0, 1.0)); _en[_arrima] = _de.lerp(BANCOS[_arrima][1], k); _pone_banco(_arrima, 0.0); T.mira = Vector2.RIGHT; T.pos = T.pos.lerp(_en[_arrima] + Vector2(-0.62, 0), minf(1.0, dt * 14.0))
		if k >= 1.0: var listo := _arrima; _arrima = -1; _pone_banco(listo, 0.0); _bancos -= 1; j.son.toca("golpe", 0.6); T.pos.x = _adelante() - 0.35; if va == 23: _aguanta = minf(_techo, _aguanta + 0.35)
		if _arrima < 0: j.hud.cartel(["", "QUEDA UN BANCO", "QUEDAN 2 BANCOS"][_bancos] if _bancos > 0 else "LA PUERTA ESTÁ TRABADA" if va == 22 else "")
	if _vuelan >= 0.0: # la puerta cede y los tira para los costados
		_vuelan += dt; var k := 1.0 - pow(1.0 - clampf(_vuelan / 0.6, 0.0, 1.0), 2.0); for i in 3: if _en[i].x > 59.0: var a: Vector2 = [Vector2(58.6, 11.6), Vector2(58.4, 20.0), Vector2(56.2, 21.6)][i]; var p: Vector2 = (BANCOS[i][1] as Vector2).lerp(a, k); var n: MeshInstance3D = j.mundo.piezas["b%d" % (i + 1)]; n.position = Vector3(p.x, sin(k * PI) * 0.5, p.y); n.rotation = Vector3(0, [0.9, -1.1, 0.5][i] * k, 0); if k >= 1.0 and _en[i] != a: _en[i] = a; j.mundo.bloquea("b%d" % (i + 1), Rect2(a - Vector2(0.7, 0.8), Vector2(1.4, 1.6)))
		if _vuelan > 0.7: _vuelan = -1.0
func _sostiene() -> void:
	var T: Iso6Josefa = j.josefa; T.pos = Vector2(_adelante() - 0.35, 15.8); T.mira = Vector2.RIGHT; T.hacer("sostiene", 1.0, func(): _aguanta = minf(_techo, _aguanta + Iso6Ajustes.SOSTIENE); _techo = maxf(0.3, _techo - Iso6Ajustes.CEDE); j.son.toca("golpe", 0.5))

# ---------- la horda ----------
func _empieza_la_horda() -> void: va = 23; _t = 0.0; _golpe_t = 0.6; fraile.anda(Vector2(_adelante() - 0.3, 14.4), func(): fraile.hace = "aguanta"; fraile.mira = Vector2.RIGHT); j.hud.cartel("AGUANTEN"); j.son.toca("grito-lejos", 0.9)
func _resisten(dt: float) -> void:
	var antes := _t - dt
	if _aguanta > 0.0:
		_aguanta = maxf(0.0, _aguanta - dt / (Iso6Ajustes.AGUANTA + Iso6Ajustes.AGUANTA_BANCO * (3 - _bancos))); j.hud.puerta = _aguanta; j.hud.techo = _techo; if _golpe_t <= 0.0: _golpe_t = 1.7; _golpean(0.75)
		for q in ["puerta1", "puerta2"]: j.mundo.puertas[q].va = maxf(j.mundo.puertas[q].va, (1.0 - _aguanta) * 0.10)
		if _aguanta <= 0.0 or _t > Iso6Ajustes.HORDA_DURA * Iso6Ajustes.HORDA_ROMPE: _cede()
	for i in 2: if antes < Iso6Ajustes.HERIDOS[i + 1] and _t >= Iso6Ajustes.HERIDOS[i + 1]: _heridos[i].levanta()
	_entran(dt, clampf(_t / Iso6Ajustes.HORDA_DURA, 0.0, 1.0)); if _t >= Iso6Ajustes.HORDA_DURA and j.josefa.estado == "libre": _la_idea()
func _cede() -> void:
	_aguanta = 0.0; _arrima = -1; j.hud.puerta = -1.0; _entra_t = 0.7; _vuelan = 0.0; for i in 3: j.mundo.bloquea("b%d" % (i + 1)); if j.josefa.estado == "hace": j.josefa.suelto()
	for q in ["puerta1", "puerta2"]: j.mundo.abre(q)
	if j.josefa.pos.x > 58.5: j.josefa._empuje = Vector2(-7.0, 0)
	j.sacude(5.0); j.son.toca("madera", 1.0); j.son.toca("portazo", 1.0); j.chispas.salta(_alto(CORRIDO + Vector2(-0.6, 0), 1.2), 26, Color("8a6038"), 4.0, Vector3(-1, 0.6, 0), 1.2, 2.0); j.hud.cartel("¡CEDIÓ LA PUERTA!"); _pelean()
## Los tres pelean cerca de ella, y no se van.
func _pelean() -> void: for o in [fraile, muchacho, vecino]: o._va = null; o.sigue = true; o.armado(true, "pistola" if o == fraile and not j.josefa.pistola and _van_tiros < 8 else "")
func _quienes_cerca() -> int: return _despiertos(3.0)
func _vivos(g: String) -> Array: return j.poseidos.filter(func(z): return z.grupo == g and z.vivo())
func _entran(dt: float, cuanto: float) -> void:
	if _aguanta > 0.0: return
	var k := clampf((cuanto - Iso6Ajustes.HORDA_ROMPE) / (1.0 - Iso6Ajustes.HORDA_ROMPE), 0.0, 1.0); _entra_t -= dt; _atras_t -= dt; var p: Vector2 = j.josefa.pos if va == 23 else fraile.pos; for o in [fraile, muchacho, vecino]: o.hasta = Vector2(clampf(p.x, 24.0, 57.0), clampf(p.y, 9.0, 21.0))
	if _entra_t <= 0.0:
		_entra_t = lerpf(Iso6Ajustes.HORDA_CADA.x, Iso6Ajustes.HORDA_CADA.y, k) * randf_range(0.85, 1.15); if _vivos("horda").size() < roundi(lerpf(Iso6Ajustes.HORDA_JUNTOS.x, Iso6Ajustes.HORDA_JUNTOS.y, k)): var z := _mete("horda"); z.a_ella = _llegaron % 2 == 0; z.viene()
	if _atras_t <= 0.0:
		_atras_t = Iso6Ajustes.HORDA_ATRAS_CADA * randf_range(0.7, 1.3); if _vivos("atras").size() < roundi(Iso6Ajustes.HORDA_ATRAS * k): var z := _mete("atras"); var i := _llegaron; z.llega = 0.8; z.se_queda = true; var q: Array[Vector2] = [Vector2(61.0, 15.5), j.mundo.saca(Vector2(56.5 - (i * 37 % 60) * 0.1, 6.0 + (i * 53 % 190) * 0.1), 0.35)]; z.escucha(ALTAR, q, 0.05)
	for z in j.poseidos.duplicate(): if not z.vivo() and z.estado == "muerto" and z.t > 14.0: j.poseidos.erase(z); z.queue_free() # los que ya cayeron hacen lugar
func _mete(g: String) -> Iso6Poseido: _llegaron += 1; return j.nuevo(["poseido", "mujer", "poseido", "gordo", "viejita", "poseido", "mujer"][_llegaron % 7], Vector2(66.4, 13.4 + (_llegaron * 29 % 42) * 0.1), g)

# ---------- la campana ----------
## Ya son demasiados. Fray Agustín se le acerca y se lo dice; los otros dos los tienen a raya mientras hablan.
func _la_idea() -> void:
	if _aguanta > 0.0: _cede()
	va = 24; _t = 0.0; _van_tiros = 0; _escena = true; j.josefa.suelto(); var T: Iso6Josefa = j.josefa; for z in j.poseidos: if z.vivo() and z.pos.distance_to(T.pos) < 2.4: z.suelta((z.pos - T.pos).normalized())
	fraile.sigue = false; fraile.estado = "libre"; fraile.hace = "habla"; fraile.apura = 3.8; var p: Vector2 = j.mundo.saca(T.pos + Vector2(1.0, 0.1), 0.3); fraile.anda(p, func(): fraile.mira = (T.pos - fraile.pos).normalized())
	j.despues(0.9, func(): if va == 24: T.mira = (fraile.pos - T.pos).normalized(); j.dice("c6Campana"); j.al_callar(_toma_padre))
func _toma_padre() -> void:
	var T: Iso6Josefa = j.josefa; if fraile.pos.distance_to(T.pos) > 1.5: fraile.planta(j.mundo.saca(T.pos + Vector2(1.0, 0.1), 0.3))
	T.mira = (fraile.pos - T.pos).normalized(); fraile.mira = -T.mira; T.hacer("toma0", 1.4); j.son.toca("amartilla", 0.6); j.dice("c6TomePadre"); j.al_callar(func():
		T.suelto(); T.da_pistola(); T.balas38 = maxi(T.balas38, Iso6Ajustes.MINIMAS38 - T.tambor); j.son.toca("revolver-equipa", 0.7); fraile.sigue = true; fraile.hace = "quieto"; _pelean(); _escena = false; _tiro_t = 1.5; _t = 0.0; j.hud.cartel("LE DISTE LA PISTOLA · TE QUEDA EL REVÓLVER")
		j.despues(3.8, func(): if va == 24: j.hud.cartel("CRUZÁ LA SACRISTÍA · TOCÁ LA CAMPANA"))
		for i in refugiados.size(): var o := refugiados[i]; o.apura = 3.4; o.anda(A_LA_NAVE, func(): o.anda(_en_su_lugar(i), func(): o.hace = "quieto")))
func _en_su_lugar(i: int) -> Vector2: return j.mundo.saca(Vector2(12.4 + (i % 4) * 0.9, 21.4 + floorf(i / 4) * 1.1), 0.3)
func _corren(dt: float, T: Iso6Josefa, c: String) -> void:
	_entran(dt, 1.0); _los_tiros(dt, 2 if _t > 4.0 else 1)
	if _t > Iso6Ajustes.HORDA_DEMORA.x and fmod(_t - Iso6Ajustes.HORDA_DEMORA.x, Iso6Ajustes.HORDA_DEMORA.y) < dt: var l := _vivos("atras").filter(func(z): return z.manso()); if l: l[0].sale.clear(); l[0].viene()
	if c == "sacristia" and T.pos.x < 16.4: va = 25; _t = 0.0; T.suelto(); j.son.toca("puerta-cierra", 0.7); _en_la_sacristia(); j.guarda(24)
## La puerta de la nave se cierra atrás: a la sacristía no entra ninguno.
func _en_la_sacristia() -> void:
	j.mundo.abre("sacristia", false); for i in refugiados.size(): var o := refugiados[i]; o.sigue = false; o.hace = "asustada" if o == espe else "quieto"; if o.pos.x > 16.8: o.planta(_en_su_lugar(i), Vector2(1, 0.2), o.hace)
func _los_tiros(dt: float, van: int) -> void:
	_tiro_t -= dt; if _van_tiros >= van or _tiro_t > 0.0: return
	var c: String = j.mundo.cuarto(j.josefa.pos); _tiro_t = randf_range(1.3, 2.0) if c == "nave" else randf_range(1.1, 1.4) if c == "sacristia" else 0.8; _van_tiros += 1
	if c == "nave": if fraile.estado == "libre": fraile.tira()
	j.son.toca("pistola", 0.9 if c == "nave" else 0.5, null, 0.0 if c == "nave" else -0.08); if c != "nave": j.son.baja_musica(0.05); j.despues(0.21, func(): j.son.toca("pistola", 0.18, null, -0.16))
	j.hud.cartel(TIROS[_van_tiros - 1]); if _van_tiros == TIROS.size(): fraile.armado(true); _callo_t = 0.0
func _en_el_patio(dt: float, T: Iso6Josefa, c: String) -> void:
	if not _hecho("c6Quedate"):
		_los_tiros(dt, 3); if _t > 1.5 and c == "sacristia" and not j.hud.hablando(): _escena = true; T.mira = (espe.pos - T.pos).normalized(); espe.mira = -T.mira; j.dice("c6Quedate"); j.al_callar(_se_queda)
		return
	_los_tiros(dt, Iso6Ajustes.TIROS_FRAILE[mini(_camp, 4)])
## Los demás se van por la puerta del costado; Espe no quiere irse sin ella.
func _se_queda() -> void:
	_escena = false; var M: Iso6Adentro = j.mundo; M.abre("calle"); M.abre("patio"); j.son.toca("puerta-abre", 0.6); j.hud.cartel("AL PATIO · TOCÁ LA CAMPANA"); espe.apura = 2.4; espe.anda(AL_PATIO + Vector2(1.2, 0.9), func(): espe.hace = "asustada"; espe.mira = Vector2(-0.4, -1)); var n := 0
	for o in refugiados: if o != espe: n += 1; j.despues(n * 0.45, func(): o.apura = 2.8; o.anda(A_LA_CALLE + Vector2(0, -0.3), func(): o.visible = false))
	j.despues(7.0, func(): if va >= 25: M.abre("calle", false); for o in refugiados: if o != espe: o.visible = false)
## Cada tirón cuesta, y la soga tarda en volver. Los primeros que la oyen llegan por la galería.
func _toca() -> void:
	var T: Iso6Josefa = j.josefa; T.pos = SOGA + Vector2(-0.42, 0.18); T.mira = (SOGA - T.pos).normalized(); j.son.toca("aire", 0.6); T.hacer("soga", 0.95, func():
		_camp += 1; _soga_t = Iso6Ajustes.SOGA_VUELVE; _suena(0.66 + 0.04 * _camp); if _van_tiros < 8: _tiro_t = Iso6Ajustes.TIRO_TRAS_CAMPANA
		if _camp >= Iso6Ajustes.TIRONES: _vienen()
		elif _camp >= 2: _por_la_galeria().viene())
func _suena(vol: float) -> void: _hamaca = minf(1.0, _hamaca + 0.3); j.son.toca("campana", vol); j.sacude(0.8)
var _galeria := 0
func _por_la_galeria() -> Iso6Poseido: _galeria += 1; return j.nuevo(["poseido", "mujer", "gordo", "poseido", "viejita", "mujer"][_galeria % 6], [Vector2(15.9, 4.2), Vector2(4.2, 4.2), Vector2(15.9, 6.4)][_galeria % 3], "patio")
func _mueve_soga(dt: float) -> void:
	_hamaca = move_toward(_hamaca, 0.0, dt * 0.16); var r: float = j.mundo.reloj; _campana.rotation.x = sin(r * 3.4) * 0.75 * _hamaca; var T: Iso6Josefa = j.josefa; var tira := T.ahora == "soga" and T.estado == "hace"; _baja_soga = lerpf(_baja_soga, 0.55 * sin(clampf(T.t / 0.95, 0.0, 1.0) * PI) if tira else 0.0, minf(1.0, dt * 10.0)); _soga.position.y = 3.9 - _baja_soga; _soga.rotation.x = sin(r * 3.4 + 0.6) * 0.05 * _hamaca
## La oyó toda la iglesia: dejan la nave y vienen por la galería, y ya no le hacen caso a ella.
func _vienen() -> void: va = 26; _t = 0.0; _sola = 0; j.hud.cartel("VIENEN TODOS · VOLVÉ CON ESPE"); for z in j.poseidos: if z.vivo() and z.pos.x < 17.0: _a_la_campana(z)
func _a_la_campana(z: Iso6Poseido) -> void: var a := randf() * TAU; z.llega = 0.7; z.se_queda = true; var q: Array[Vector2] = [j.mundo.saca(CAMPANA + Vector2.from_angle(a) * randf_range(1.5, 2.6), 0.3)]; z.escucha(CAMPANA, q, randf_range(0.0, 0.4))
func _se_van(dt: float, T: Iso6Josefa, c: String) -> void:
	_los_tiros(dt, 8); if _t > (_sola + 1) * Iso6Ajustes.CAMPANA_CADA and _sola < 4: _sola += 1; _suena(0.75)
	if _vivos("patio").size() < 9 and _t > _galeria * 0.7: _a_la_campana(_por_la_galeria())
	if c == "sacristia" and not _hecho("volvio") and T.pos.y > 18.0: j._hechos.volvio = true; _escena = true; j.mundo.abre("patio", false); j.son.toca("puerta-cierra", 0.6); T.mira = (espe.pos - T.pos).normalized(); espe.mira = -T.mira; espe.hace = "quieto"; j.despues(0.8, func(): j.dice("c6SeFueron"); j.al_callar(func(): _escena = false; espe.sigue = true; j.hud.cartel("SALÍ POR LA PUERTA DEL COSTADO")))
func _a_la_calle() -> void: _quieta = true; j.mundo.abre("calle"); j.son.toca("puerta-abre", 0.7); guia = A_LA_CALLE + Vector2(0, 0.2); j.despues(0.7, func(): j.funde(func(): guia = null; j.a_otra_parte(13)))
func sale() -> void: super(); j.son.para("murmullo"); j.hud.puerta = -1.0; for i in 3: j.mundo.bloquea("b%d" % (i + 1))
